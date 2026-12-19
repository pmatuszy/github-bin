#!/bin/bash
# v. 20261219.153314 - skip password when all targets are mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2023.04.04 - v. 1.0 - bugfix with fsck (instead of hardcoded /dev/mapper/encrypted_luks_device_encrypted.luks2 will use $1)
# 2023.01.26 - v  0.9 - added . "${profile_location_dir:-$HOME}/bin/_script_footer.sh" as it was not there..., fixed script version print
# 2023.01.13 - v  0.8 - a nicer display of the mount command status
# 2022.12.02 - v  0.7 - bugfix with fsck return code
# 2022.11.24 - v  0.6 - added restart of postgress and keepalived
# 2022.11.21 - v  0.5 - a lot of changes - too many to describe here :-)
# 2022.11.20 - v  0.4 - added vgchange -a y
# 2022.11.20 - v  0.3 - added mounting dyskD
# 2022.11.20 - v  0.3 - added mounting dyskD
# 2022.10.11 - v  0.2 - added healthcheck support 
# 2022.07.30 - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

disabled - present but not mounted (USB cable removed from hub)
If /encrypted, /mnt/luks-RaidSonicA, and /mnt/luks-RaidSonicB are already mounted, the password is skipped.
--dismount / -d umounts those targets, closes LUKS, and deactivates their LV/VG.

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

cat  $0|grep -e '# *20[123][0-9]'|head -n 1 | awk '{print "script version: " $5 " (dated "$2")"}' ; echo ; echo

if [ -f "$HEALTHCHECKS_FILE" ];then
  HEALTHCHECK_URL=$(cat "$HEALTHCHECKS_FILE" |grep "^`basename $0`"|awk '{print $2}')
fi

PASSWD=""

mapper_is_open() {
  local mapper="$1"
  cryptsetup status "$mapper" >/dev/null 2>&1 || [[ -b "/dev/mapper/${mapper}" ]]
}

dismount_fs_master() {
  local src="$1"
  local mnt="$2"
  local mapper="encrypted_luks_device_$(basename "${src}")"
  local vg

  echo
  echo "==> dismount ${mnt}"
  if mountpoint -q "$mnt"; then
    if ! umount "$mnt"; then
      echo "CANNOT DISMOUNT ${mnt}: umount failed"
      return 1
    fi
  else
    echo "${mnt} is not mounted"
  fi

  if mapper_is_open "$mapper"; then
    echo "luksClose ${mapper}"
    if ! cryptsetup luksClose "$mapper"; then
      echo "CANNOT DISMOUNT ${mnt}: luksClose failed"
      return 1
    fi
  else
    echo "${mapper} is already closed"
  fi

  if [[ "$src" == /dev/* ]]; then
    vg="$(basename "$(dirname "$src")")"
    if [[ -e "$src" ]]; then
      echo "lvchange -an ${src}"
      lvchange -an "$src" || return 1
    fi
    echo "vgchange -an ${vg}"
    vgchange -an "$vg" || return 1
  fi
}

all_targets_mounted() {
  mountpoint -q /encrypted && mountpoint -q /mnt/luks-RaidSonicA && mountpoint -q /mnt/luks-RaidSonicB
}

if (( DO_DISMOUNT )); then
  dismount_rc=0
  dismount_fs_master /dev/vg_crypto_20221209_RaidSonicB/lv_20221209_RaidSonicB /mnt/luks-RaidSonicB || dismount_rc=1
  dismount_fs_master /dev/vg_crypto_20221208_RaidSonicA/lv_20221208_RaidSonicA /mnt/luks-RaidSonicA || dismount_rc=1
  dismount_fs_master /encrypted.luks2 /encrypted || dismount_rc=1
  echo
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-RaidSonicA /mnt/luks-RaidSonicB || true
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit "$dismount_rc"
fi

if all_targets_mounted; then
  echo
  echo "all target filesystems are already mounted; skipping password"
else
  echo
  read -r -p "Enter password: " -s PASSWD
  echo
fi

################################################################################
run_fsck() {
################################################################################
echo ; echo "==> ########## run_fsck($1)"

echo running fsck on $1 ...

if [ $(lsblk -no FSTYPE $1) == 'ext4' ];then
  fsck.ext4 -f -p $1
else
  fsck      -C -M -R -T $1
fi

return_code=$?
echo "fsck exit code: $return_code (pass 1)"

if (( $return_code != 0 ));then
  echo
  echo ... and once again fsck
  echo

  if [ $(lsblk -no FSTYPE $1) == 'ext4' ];then
    fsck.ext4 -f -p $1
  else
    fsck      -C -M -R -T $1
  fi
  echo "fsck exit code: $? (pass 2)"
else
  echo "fsck completed"
fi
echo "<== ########## run_fsck($1)"
}
################################################################################
mount_fs_master() {
echo ; echo "==> ########## mount_fs_master($1, $2, $3)"

if [ $(mountpoint -q $2 ; echo $?) -eq 0 ] ; then
   echo $1 is already mounted ... exiting
   echo "<== ########## mount_fs_master($1, $2, $3)"
   return 
fi

echo -n "$PASSWD" | cryptsetup luksOpen "${1}" encrypted_luks_device_"$(basename ${1})" -d -

if (( $? != 0 ));then
  echo  ; echo "CANNOT MOUNT $1 at $2 !!!!!!!"; echo "exiting ..."
  echo "<== ########## mount_fs_master($1, $2, $3)"
  return
fi

run_fsck /dev/mapper/encrypted_luks_device_"$(basename ${1})"
mount -o $3 /dev/mapper/encrypted_luks_device_"$(basename ${1})" "${2}"
if (( $? == 0 ));then
  echo ; echo "mount of $1 under $2 was SUCCESSFUL" ; echo
fi

echo "<== ########## mount_fs_master($1, $2, $3)"
}
################################################################################

if ! all_targets_mounted; then
  vgchange -a y
  sleep 1
fi

mount_fs_master /encrypted.luks2                                /encrypted           noatime

echo "restart of keepalived service ..."
systemctl restart keepalived

echo "restart of postgresql service ..."
systemctl restart postgresql

# disabled - present but not mounted (USB cable removed from hub
######## mount_fs_master /dev/vg_crypto_buffalo1/lv_do_luksa_buffalo1               /mnt/luks-buffalo1   noatime

mount_fs_master /dev/vg_crypto_20221208_RaidSonicA/lv_20221208_RaidSonicA  /mnt/luks-RaidSonicA noatime
mount_fs_master /dev/vg_crypto_20221209_RaidSonicB/lv_20221209_RaidSonicB  /mnt/luks-RaidSonicB noatime

# mount_fs_master /dev/vg_crypto_20221114_DyskD/lv_20221114_DyskD          /mnt/luks-dyskD      noatime,data=writeback,barrier=0,nobh,errors=remount-ro

echo
"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-buffalo1 /mnt/luks-RaidSonicA /mnt/luks-RaidSonicB

/root/bin/healthchecks-encrypted-is-mounted.sh

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
