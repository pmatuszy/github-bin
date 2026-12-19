#!/bin/bash
# v. 20261219.153314 - skip password when /encrypted is mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260717.220000 - rename zamontuj-encrypted.sh -> mount-encrypted.sh
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - v. 0.6 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2023.02.28 - v. 0.5 - curl with return_code
# 2022.07.01 - v. 0.4 - added call to /root/bin/healthchecks-encrypted-is-mounted.sh at the end
# 2022.06.21 - v. 0.3 - added healthchecks support
# 2021.09.19 - v. 0.2 - added fsck function and password read into variable
# 2021.01.30 - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

Operational script (mount-encrypted).
If /encrypted is already mounted, the password is skipped.
--dismount / -d umounts /encrypted and closes the LUKS mapper.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  -d, --dismount       Umount /encrypted and close the LUKS mapper.
  --no_startup_delay   Skip random startup delay (recommended for cron).
EOF
}

HEADER_EXTRA_ARGS=()
while [[ $# -gt 0 ]]; do
  case $1 in
    --no_startup_delay) HEADER_EXTRA_ARGS+=(NO_STARTUP_DELAY); shift ;;
    *) break ;;
  esac
done

. "${profile_location_dir:-$HOME}/bin/_script_header.sh" "${HEADER_EXTRA_ARGS[@]}"

DO_DISMOUNT=0
while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help) show_help; exit 0 ;;
    -v|--version) print_version_banner; exit 0 ;;
    --history) print_script_history; exit 0 ;;
    -d|--dismount) DO_DISMOUNT=1; shift ;;
    --no_startup_delay) shift ;;
    *) break ;;
  esac
done

if [ -f "$HEALTHCHECKS_FILE" ];then
  HEALTHCHECK_URL=$(cat "$HEALTHCHECKS_FILE" |grep "^`basename $0`"|awk '{print $2}')
fi

PASSWD=""
luks_file_path=/encrypted.luks2
mapper_name=encrypted_luks_file_in_root

if (( DO_DISMOUNT )); then
  echo
  echo "==> dismount /encrypted"
  if mountpoint -q /encrypted; then
    if ! umount /encrypted; then
      echo "CANNOT DISMOUNT /encrypted: umount failed"
      exit 1
    fi
  else
    echo "/encrypted is not mounted"
  fi
  if cryptsetup status "$mapper_name" >/dev/null 2>&1 || [[ -b "/dev/mapper/${mapper_name}" ]]; then
    echo "luksClose ${mapper_name}"
    if ! cryptsetup luksClose "$mapper_name"; then
      echo "CANNOT DISMOUNT /encrypted: luksClose failed"
      exit 1
    fi
  else
    echo "${mapper_name} is already closed"
  fi
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted || true
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit 0
fi

if mountpoint -q /encrypted; then
  echo
  echo "/encrypted is already mounted; skipping password"
else
  echo
  read -r -p "Enter password: " -s PASSWD
  echo
fi

################################################################################
run_fsck() {
################################################################################

echo "################################################################################"

echo
echo running fsck on $1 ...
echo
echo "################################################################################"

fsck -C -M -R -T -V $1

echo
echo ... and once again fsck
echo
fsck $1
}
################################################################################

if mountpoint -q /encrypted; then
  echo "/encrypted is already mounted"
  return_code=0
else
  echo -n "$PASSWD" | cryptsetup luksOpen ${luks_file_path} encrypted_luks_file_in_root -d -
  run_fsck /dev/mapper/encrypted_luks_file_in_root
  mount -o noatime /dev/mapper/encrypted_luks_file_in_root /encrypted
  return_code=$?
fi

"${SCRIPT_CURL_BIN:-/usr/bin/curl}" -fsS -m 100 --retry 10 --retry-delay 10 -o /dev/null "$HEALTHCHECK_URL"/${return_code} 2>/dev/null

"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted
echo

/root/bin/healthchecks-encrypted-is-mounted.sh

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
exit ${return_code}
