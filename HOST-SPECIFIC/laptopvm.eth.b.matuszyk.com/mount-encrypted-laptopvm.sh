#!/bin/bash
# v. 20261219.153314 - skip password when /mnt/luks_buffalo3 is mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2021.09.19 - v. 0.5 - fsck changes and added run_fsck helper
# 2021.08.29 - v. 0.4 - exportfs after both large volumes mounted; added minidlna mount and service restart
# 2021.04.09 - v. 0.3 - bug fix: backup2 and replication2 were not mounted in jail...
# 2020.11.26 - v. 0.2 - added fsck before mounting the disks
# 2020.0x.xx - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

Operational script (mount-encrypted-laptopvm).
If /mnt/luks_buffalo3 is already mounted, the password is skipped.
--dismount / -d umounts it, closes LUKS, and deactivates the LV/VG.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  -d, --dismount       Umount, close LUKS, and deactivate the target LV/VG.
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

PASSWD=""
laptop_src=/dev/vg_crypto_buffalo3/lv_do_luksa_buffalo3
laptop_mnt=/mnt/luks_buffalo3
laptop_mapper=luks_buffalo3

if (( DO_DISMOUNT )); then
  echo
  echo "==> dismount ${laptop_mnt}"
  if mountpoint -q "$laptop_mnt"; then
    if ! umount "$laptop_mnt"; then
      echo "CANNOT DISMOUNT ${laptop_mnt}: umount failed"
      exit 1
    fi
  else
    echo "${laptop_mnt} is not mounted"
  fi
  if cryptsetup status "$laptop_mapper" >/dev/null 2>&1 || [[ -b "/dev/mapper/${laptop_mapper}" ]]; then
    echo "luksClose ${laptop_mapper}"
    if ! cryptsetup luksClose "$laptop_mapper"; then
      echo "CANNOT DISMOUNT ${laptop_mnt}: luksClose failed"
      exit 1
    fi
  else
    echo "${laptop_mapper} is already closed"
  fi
  if [[ -e "$laptop_src" ]]; then
    echo "lvchange -an ${laptop_src}"
    lvchange -an "$laptop_src" || exit 1
  fi
  echo "vgchange -an vg_crypto_buffalo3"
  vgchange -an vg_crypto_buffalo3 || exit 1
  "${SCRIPT_DF_BIN:-/bin/df}" -h "$laptop_mnt" || true
  exit 0
fi

if mountpoint -q "$laptop_mnt"; then
  echo
  echo "${laptop_mnt} is already mounted; skipping password"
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

echo
echo '########## /dev/vg_crypto/lv_do_luksa_16tb ==> /mnt/luks-raid1-16tb'
echo
if mountpoint -q /mnt/luks_buffalo3; then
  echo "/mnt/luks_buffalo3 is already mounted"
else
  echo -n "$PASSWD" | cryptsetup luksOpen /dev/vg_crypto_buffalo3/lv_do_luksa_buffalo3 luks_buffalo3 -d -
  run_fsck /dev/vg_crypto_buffalo3/lv_do_luksa_buffalo3
  mount -o noatime /dev/mapper/luks_buffalo3 /mnt/luks_buffalo3
fi

"${SCRIPT_DF_BIN:-/bin/df}" -h /mnt/luks_buffalo3
