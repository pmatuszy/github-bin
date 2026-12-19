#!/bin/bash
# v. 20261219.153314 - skip unlock when /encrypted is mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2022.10.19 - v. 0.3 - added sprawdzenie czy dziala server vpn
# 2022.09.30 - v. 0.2 - added wsparcie dla healthcheckow
# 2021.09.06 - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

Operational script (mount-encrypted-rpi3).
If /encrypted is already mounted, cryptsetup is not asked for the password.
--dismount / -d stops vpnserver, umounts /encrypted, and closes the LUKS mapper.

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
    *) echo "Unknown argument: $1" >&2; echo "Try: $(script_live_basename) --help" >&2; exit 1 ;;
  esac
done

if [ -f "$HEALTHCHECKS_FILE" ];then
  HEALTHCHECK_URL=$(cat "$HEALTHCHECKS_FILE" |grep "^`basename $0`"|awk '{print $2}')
fi

luks_file_path=/encrypted.luks2
mapper_name=encrypted_luks_file_in_root

if (( DO_DISMOUNT )); then
  if [[ -x /encrypted/vpnserver/vpnserver ]]; then
    echo "stopping vpnserver"
    /encrypted/vpnserver/vpnserver stop || true
  fi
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
    cryptsetup luksClose "$mapper_name" || exit 1
  else
    echo "${mapper_name} is already closed"
  fi
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted || true
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit 0
fi

if mountpoint -q /encrypted; then
  echo "/encrypted is already mounted; skipping unlock"
else
  cryptsetup luksOpen ${luks_file_path} encrypted_luks_file_in_root
  mount -o noatime /dev/mapper/encrypted_luks_file_in_root /encrypted
fi

"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted

echo startuje vpnserver

/encrypted/vpnserver/vpnserver start

/root/bin/healthchecks-encrypted-is-mounted.sh
/root/bin/healthchecks-vpn-server-is-running.sh

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
