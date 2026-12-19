#!/bin/bash
# v. 20261219.153314 - skip password when all targets are mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2023.10.05 - v. 1.1 - added vgchange with 1s delay
# 2023.03.27 - v. 1.0 - bugfix with fsck (instead of hardcoded /dev/mapper/encrypted_luks_device_encrypted.luks2 will use $1)
# 2023.03.20 - v. 0.9 - bugfix with return_code
# 2023.01.26 - v. 0.8 - added script version print
# 2022.12.01 - v. 0.7 - updated run_fsck and forced fsck -y
# 2022.05.23 - v. 0.6 - added healthcheck call at the end
# 2021.09.19 - v. 0.5 - fsck changes and added run_fsck helper
# 2021.08.29 - v. 0.4 - exportfs after both large volumes mounted; added minidlna mount and service restart
# 2021.04.09 - v. 0.3 - bug fix: backup2 and replication2 were not mounted in jail...
# 2020.11.26 - v. 0.2 - added fsck before mounting the disks
# 2020.0x.xx - v. 0.1 - initial release (date unknown)

# zpool export zfs_encrypted_file 2>/dev/null
# zpool import -d /encrypted.zfs -l -a

# zpool status -v

# zfs mount zfs_encrypted_file/encrypted

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

zpool export zfs_encrypted_file 2>/dev/null
If /encrypted, /mnt/luks-raid1-16tb, and /mnt/luks-raid1-16tb_another are already mounted, the password is skipped.
--dismount / -d umounts rclone mounts, bind mounts, and those targets, then closes LUKS and deactivates their LV/VG.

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

echo ; cat  $0|grep -e '# *20[123][0-9]'|head -n 1 | awk '{print "script version: " $5 " (dated "$2")"}' ; echo

PASSWD=""

mapper_is_open() {
  local mapper="$1"
  cryptsetup status "$mapper" >/dev/null 2>&1 || [[ -b "/dev/mapper/${mapper}" ]]
}

umount_if_mounted() {
  local mnt="$1"
  if mountpoint -q "$mnt"; then
    echo "umount ${mnt}"
    umount "$mnt" || fusermount -u "$mnt" || return 1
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
  mountpoint -q /encrypted && mountpoint -q /mnt/luks-raid1-16tb && mountpoint -q /mnt/luks-raid1-16tb_another
}

if (( DO_DISMOUNT )); then
  dismount_rc=0
  umount_if_mounted /mnt/minidlna/MASTER_SOURCE-BBC || dismount_rc=1
  umount_if_mounted /mnt/minidlna/MASTER_SOURCE-SkyPlus || dismount_rc=1
  umount_if_mounted /mnt/minidlna/DivX || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/backup1 || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/replication1 || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/backup2 || dismount_rc=1
  umount_if_mounted /rclone-jail/storage-master/replication2 || dismount_rc=1
  dismount_fs_master /dev/vg_crypto_20230925/lv_crypto_20230925 /mnt/luks-raid1-16tb_another || dismount_rc=1
  dismount_fs_master /dev/vg_crypto/lv_do_luksa_16tb /mnt/luks-raid1-16tb || dismount_rc=1
  dismount_fs_master /encrypted.luks2 /encrypted || dismount_rc=1
  echo
  "${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-raid1-16tb /mnt/luks-raid1-16tb_another || true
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
echo ; echo "==> ###### run_fsck($1)"

echo running fsck on $1 ...

if [ $(lsblk -no FSTYPE $1) == 'ext4' ];then
  fsck.ext4 -f -p $1
else
  fsck      -C -M -R -T $1
fi

return_code=$?
echo "fsck exit code: $return_code"

if (( $return_code != 0 ));then
  echo ; echo "... and once again fsck " ; echo

  if [ $(lsblk -no FSTYPE $1) == 'ext4' ];then
    fsck.ext4 -f -p $1
  else
    fsck      -C -M -R -T $1
  fi
  echo "fsck exit code: $?"
else
  echo "fsck completed"
fi
echo "<== ###### run_fsck($1)"
}
################################################################################
mount_fs_master() {
################################################################################
echo ; echo "==> ########## mount_fs_master($1, $2, $3)"
       echo "==> ########## mount_fs_master($1, $2, $3)"
       echo "==> ########## mount_fs_master($1, $2, $3)"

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

echo "<== ########## mount_fs_master($1, $2, $3)"
echo "<== ########## mount_fs_master($1, $2, $3)"
}

################################################################################

#luks_file_path=/encrypted.luks2

#echo -n "$PASSWD" | cryptsetup luksOpen ${luks_file_path} encrypted_luks_file_in_root -d -
#run_fsck /dev/mapper/encrypted_luks_file_in_root

# echo
# echo '########## /dev/vg_crypto/lv_do_luksa_16tb ==> /mnt/luks-raid1-16tb'
# echo
# echo -n "$PASSWD" | cryptsetup luksOpen /dev/vg_crypto/lv_do_luksa_16tb luks16tb-on-lv -d -

# run_fsck /dev/mapper/luks16tb-on-lv

# echo
# echo '########## /dev/vg_crypto/lv_do_luksa_16tb_another ==> /mnt/luks-raid1-16tb_another'
# echo
# echo -n "$PASSWD" | cryptsetup luksOpen /dev/vg_crypto/lv_do_luksa_16tb_another luks16tb-on-lv_another -d -

# run_fsck /dev/mapper/luks16tb-on-lv_another

if ! all_targets_mounted; then
  vgchange -a y
  sleep 1
fi

mount_fs_master /encrypted.luks2                     	/encrypted 			noatime
mount_fs_master /dev/vg_crypto/lv_do_luksa_16tb      	/mnt/luks-raid1-16tb		noatime
# mount_fs_master /dev/vg_crypto/lv_do_luksa_16tb_another 	/mnt/luks-raid1-16tb_another 	noatime
mount_fs_master /dev/vg_crypto_20230925/lv_crypto_20230925 	/mnt/luks-raid1-16tb_another 	noatime

mountpoint -q /rclone-jail/storage-master/backup1 || mount -o bind,noatime /mnt/luks-raid1-16tb/backup1/rclone_user/_restic /rclone-jail/storage-master/backup1
mountpoint -q /rclone-jail/storage-master/replication1 || mount -o bind,noatime /mnt/luks-raid1-16tb/replication1/rclone_user/_rclone/ /rclone-jail/storage-master/replication1

mountpoint -q /rclone-jail/storage-master/backup2 || mount -o bind,noatime /mnt/luks-raid1-16tb_another/backup2/rclone_user/_restic /rclone-jail/storage-master/backup2
mountpoint -q /rclone-jail/storage-master/replication2 || mount -o bind,noatime /mnt/luks-raid1-16tb_another/replication2/rclone_user/_rclone/ /rclone-jail/storage-master/replication2

"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-raid1-16tb /mnt/luks-raid1-16tb_another

nohup rclone --config /root/rclone.conf mount --daemon --allow-other --read-only local-crypt-local-replication1-rclone:/server/MASTER_SOURCE-BBC /mnt/minidlna/MASTER_SOURCE-BBC &
sleep 3
nohup rclone --config /root/rclone.conf mount --daemon --allow-other --read-only local-crypt-local-replication1-rclone:/server/MASTER_SOURCE-SkyPlus /mnt/minidlna/MASTER_SOURCE-SkyPlus &
sleep 3
nohup rclone --config /root/rclone.conf mount --daemon --allow-other --read-only local-crypt-local-replication2-rclone:/server/DivX /mnt/minidlna/DivX &
sleep 3

# waiting an extra 15s for rclone mount to finish
echo ; echo ; echo "waiting an extra 15s for rclone mount to finish" ; echo
sleep 15

service minidlna restart

echo rescan minidlna
sudo -u minidlna /usr/sbin/minidlnad -r
sleep 2 

/root/bin/healthchecks-encrypted-is-mounted.sh

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
