#!/bin/bash
# v. 20261219.153314 - skip password when /encrypted is mounted; add --dismount/-d
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2023.03.27 - v. 0.6 - bugfix with fsck (instead of hardcoded /dev/mapper/encrypted_luks_device_encrypted.luks2 will use $1)
# 2023.03.21 - v. 0.5 - small cosmetic changes, like adding _script_footer.sh execution
# 2023.01.26 - v. 0.5 - added script version print
# 2023.01.16 - v. 0.4 - enable SMR script, starting vpn just after mouting /encrypted and before other volumes
# 2023.01.05 - v. 0.3 - a lot of changes - too many to describe here :-)
# 2022.06.24 - v. 0.2 - added healthchecks support and grep -v grep 
# 2021.01.30 - v. 0.1 - initial release (date unknown)

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount] [--no_startup_delay]

Operational script (mount-encrypted-zurich).
If /encrypted is already mounted, the password is skipped.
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
    *) break ;;
  esac
done

cat  $0|grep -e '# *20[123][0-9]'|head -n 1 | awk '{print "script version: " $5 " (dated "$2")"}' ; echo

if [ -f "$HEALTHCHECKS_FILE" ];then
  HEALTHCHECK_URL=$(cat "$HEALTHCHECKS_FILE" |grep "^`basename $0`"|awk '{print $2}')
fi

PASSWD=""

if (( DO_DISMOUNT )); then
  mapper_name="encrypted_luks_device_encrypted.luks2"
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
echo ; echo "==> ########## run_fsck($1)"

echo running fsck on $1 ...

if [ $(lsblk -no FSTYPE $1) == 'ext4' ];then
  fsck.ext4 -f $1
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
    fsck.ext4 -f $1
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

mount_fs_master /encrypted.luks2                                /encrypted            noatime

echo ; echo startuje vpnserver
/encrypted/vpnserver/vpnserver start
echo ; echo 
ps -ef |grep vpnserver | grep -v grep
echo ; echo

/root/bin/healthchecks-encrypted-is-mounted.sh
/root/bin/healthchecks-vpn-server-is-running.sh



exit

########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27
########## exiting: below was for external disks, moved to nuci7b on 2023-03-27


/root/bin/smr-disks-timeout.sh

input_from_user=""
read -t 300 -n 1 -p "Do you want to mount main encrypted volumes? [Y/n/q]: " input_from_user
echo
if [ "${input_from_user}" == 'q' -o  $"{input_from_user}" == 'Q' -o "${input_from_user}" == 'n' -o  $"{input_from_user}" == 'N' ]; then
  echo  ; echo "no, exiting" ; echo 
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit 1
fi

vgchange -a y
sleep 1

mount_fs_master /dev/vg_crypto_20221114_DyskD/lv_20221114_DyskD /mnt/luks-lv-icybox-A noatime,data=writeback,barrier=0,nobh,errors=remount-ro

"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-lv-icybox-A

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
