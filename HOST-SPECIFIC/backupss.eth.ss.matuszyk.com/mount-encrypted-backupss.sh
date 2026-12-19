#!/bin/bash
# v. 20261219.153314 - skip password when all targets are mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2025.11.04 - v. 0.1 - changed -y to -p in fsck.ext4
# 2023.03.27 - v. 0.1 - initial release

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

-C: Display the progress, so you know that something is happening.
If /encrypted, /mnt/luks-raid1-encA, and /mnt/luks-raid1-encB are already mounted, the password is skipped.
--dismount / -d umounts bind mounts and those targets, closes LUKS, and deactivates their LV/VG.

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

umount_if_mounted() {
  local mnt="$1"
  if mountpoint -q "$mnt"; then
    echo "umount ${mnt}"
    umount "$mnt" || return 1
  fi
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
  mountpoint -q /encrypted && mountpoint -q /mnt/luks-raid1-encA && mountpoint -q /mnt/luks-raid1-encB
}

if (( DO_DISMOUNT )); then
  dismount_rc=0
  if [[ -x /encrypted/vpnserver/vpnserver ]]; then
    echo "stopping vpnserver"
    /encrypted/vpnserver/vpnserver stop || true
  fi
  umount_if_mounted /rclone-jail/storage-master/replicationA || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/replicationB || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/backupA || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/backupB || dismount_rc=1
  dismount_fs_master /dev/vg_crypto_encB/lv_do_luksa_encB /mnt/luks-raid1-encB || dismount_rc=1
  dismount_fs_master /dev/vg_crypto_encA/lv_do_luksa_encA /mnt/luks-raid1-encA || dismount_rc=1
  dismount_fs_master /encrypted.luks2 /encrypted || dismount_rc=1
  echo
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-raid1-encA /mnt/luks-raid1-encB || true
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
  # -C: Display the progress, so you know that something is happening.
  # -M: Don't do anything if the partition is mounted
  # -f: Force a check even if the system thinks that it's not needed.
  fsck      -C -M -R -T -y $1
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
     # -C: Display the progress, so you know that something is happening.
     # -M: Don't do anything if the partition is mounted
     # -f: Force a check even if the system thinks that it's not needed.
    fsck      -C -M -R -T -y $1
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

mount_fs_master /encrypted.luks2                         /encrypted            noatime
mount_fs_master /dev/vg_crypto_encA/lv_do_luksa_encA     /mnt/luks-raid1-encA  noatime
mount_fs_master /dev/vg_crypto_encB/lv_do_luksa_encB     /mnt/luks-raid1-encB  noatime

sleep 1

mountpoint -q /rclone-jail/storage-master/replicationA || mount -o bind,noatime /mnt/luks-raid1-encA/replication/rclone-user/_rclone /rclone-jail/storage-master/replicationA
mountpoint -q /rclone-jail/storage-master/replicationB || mount -o bind,noatime /mnt/luks-raid1-encB/replication/rclone-user/_rclone /rclone-jail/storage-master/replicationB
mountpoint -q /rclone-jail/storage-master/backupA || mount -o bind,noatime /mnt/luks-raid1-encA/backup/rclone-user/_restic      /rclone-jail/storage-master/backupA
mountpoint -q /rclone-jail/storage-master/backupB || mount -o bind,noatime /mnt/luks-raid1-encB/backup/rclone-user/_restic      /rclone-jail/storage-master/backupB

echo
"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-raid1-encA /mnt/luks-raid1-encB \
      /rclone-jail/storage-master/replicationA /rclone-jail/storage-master/replicationB \
      /rclone-jail/storage-master/backupA /rclone-jail/storage-master/backupB

echo ; echo startuje vpnserver ; echo
/encrypted/vpnserver/vpnserver start
/root/bin/healthchecks-vpn-server-is-running.sh
/root/bin/healthchecks-smartd.sh

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
