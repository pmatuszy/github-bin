#!/bin/bash
# v. 20261219.153314 - skip password when all targets are mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2022.12.14 - v  0.6 - a lot of changes - too many to describe here :-)
# 2021.09.19 - v. 0.5 - fsck changes and added run_fsck helper
# 2021.08.29 - v. 0.4 - exportfs after both large volumes mounted; added minidlna mount and service restart
# 2021.04.09 - v. 0.3 - bug fix: backup2 and replication2 were not mounted in jail...
# 2020.11.26 - v. 0.2 - added fsck before mounting the disks
# 2020.0x.xx - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

icybox was destroyed 07.08.2023
If /encrypted and /mnt/luks-buffalo2 are already mounted, the password is skipped.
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
  mountpoint -q /encrypted && mountpoint -q /mnt/luks-buffalo2
}

if (( DO_DISMOUNT )); then
  dismount_rc=0
  dismount_fs_master /dev/vg_crypto_buffalo2/lv_do_luksa_buffalo2 /mnt/luks-buffalo2 || dismount_rc=1
  dismount_fs_master /encrypted.luks2 /encrypted || dismount_rc=1
  echo
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted || true
  systemctl restart nfs-kernel-server || true
  exportfs -av || true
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

if [ $(lsblk -no FSTYPE /dev/mapper/encrypted_luks_device_encrypted.luks2) == 'ext4' ];then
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

  if [ $(lsblk -no FSTYPE /dev/mapper/encrypted_luks_device_encrypted.luks2) == 'ext4' ];then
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

mount_fs_master /encrypted.luks2                                /encrypted          noatime

# icybox was destroyed 07.08.2023
# mount_fs_master /dev/vg_crypto_icybox10/lv_luks_icybox10 /mnt/luks-icybox10  noatime

# mount_fs_master /dev/vg_crypto_20230807/lv_luks_20230807   /mnt/luks-raid1-A  noatime

# !!! buffalo2 has SMR disks so we mount them differently !!!!
mount_fs_master /dev/vg_crypto_buffalo2/lv_do_luksa_buffalo2    /mnt/luks-buffalo2  noatime,data=writeback,barrier=0,nobh,errors=remount-ro

# mount_fs_master /dev/vg_crypto_20241105/lv_crypto_20241105   /mnt/luks-raid1-A  noatime

echo
# /bin/df -h /encrypted /mnt/luks-buffalo2 /mnt/luks-raidsonic 
"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted 

echo ; echo 
echo "restarting NFS server (service often fails at boot because exported filesystems are not mounted yet)"
echo "now that they are mounted, restarting the service..."
echo ; echo 
systemctl restart nfs-kernel-server

echo 
exportfs -av
echo

/root/bin/healthchecks-encrypted-is-mounted.sh
