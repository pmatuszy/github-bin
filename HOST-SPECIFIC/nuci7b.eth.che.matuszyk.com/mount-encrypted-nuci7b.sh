#!/bin/bash
# v. 20261219.145445 - repair fsck inconsistencies with -y and refuse mount if they remain
# v. 20261219.144705 - remount if LUKS mapper is already open after umount without luksClose
# v. 20261219.144220 - prompt with timeout to run smr-disks-timeout.sh before mounting Buffalo SMR disks
# v. 20261219.143657 - mount luks-buffalo2 with SMR-friendly ext4 options (drop writeback/barrier=0/nobh)
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.10.06 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# 2026.05.26 - user-facing messages translated from Polish to English
# 2023.03.27 - v. 0.1 - initial release
#
# mount-encrypted-nuci7b.sh
#
# Unlock and mount nuci7b encrypted volumes, including SMR buffalo2.
# Before vgchange, offer to run smr-disks-timeout.sh for the Buffalo SMR disks.
# Reuse an already-open LUKS mapper so umount without luksClose can be mounted again.
# Repair filesystem inconsistencies before mount; refuse to mount if they remain.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--no_startup_delay]

mount_fs_master /dev/vg_crypto_raidsonic/lv_do_luksa_raidsonic  /mnt/luks-raidsonic noatime

Before vgchange, asks whether to run smr-disks-timeout.sh because the
Buffalo enclosure has SMR disks. Default is Yes; timeout is 300 seconds.
Before each mount, fsck preens the filesystem. If preen cannot repair
inconsistencies, fsck runs again with -y. The volume is mounted only
when the filesystem is consistent.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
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

while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help) show_help; exit 0 ;;
    -v|--version) print_version_banner; exit 0 ;;
    --history) print_script_history; exit 0 ;;
    *) break ;;
  esac
done

echo
read -r -p "Enter password: " -s PASSWD
echo

################################################################################
fsck_exit_is_ok() {
################################################################################
  local rc="${1:-255}"
  # 0 clean, 1 errors corrected, 2 corrected and reboot recommended
  (( rc == 0 || rc == 1 || rc == 2 ))
}
################################################################################
run_fsck_command() {
################################################################################
  local device="$1"
  local mode="$2"
  local fstype
  fstype="$(lsblk -no FSTYPE "$device" | awk 'NF { print; exit }')"

  if [[ "$fstype" == ext4 ]]; then
    if [[ "$mode" == repair ]]; then
      fsck.ext4 -f -y "$device"
    else
      fsck.ext4 -f -p "$device"
    fi
  else
    if [[ "$mode" == repair ]]; then
      fsck -y -C -M -R -T "$device"
    else
      fsck -C -M -R -T "$device"
    fi
  fi
}
################################################################################
run_fsck() {
################################################################################
local device="$1"
local return_code=0

echo ; echo "==> ########## run_fsck($device)"

echo "running fsck on $device ..."

run_fsck_command "$device" preen
return_code=$?
echo "fsck exit code: $return_code (preen)"

if fsck_exit_is_ok "$return_code"; then
  if (( return_code != 0 )); then
    echo
    echo "... verifying filesystem after preen repairs"
    echo
    run_fsck_command "$device" preen
    return_code=$?
    echo "fsck exit code: $return_code (verify)"
    if ! fsck_exit_is_ok "$return_code"; then
      echo "filesystem still has inconsistencies after preen"
      echo "<== ########## run_fsck($device)"
      return 1
    fi
  else
    echo "fsck completed"
  fi
  echo "<== ########## run_fsck($device)"
  return 0
fi

echo
echo "preen fsck could not repair inconsistencies on $device"
echo "running repair fsck (-y) to fix them ..."
echo

run_fsck_command "$device" repair
return_code=$?
echo "fsck exit code: $return_code (repair)"

if ! fsck_exit_is_ok "$return_code"; then
  echo "repair fsck did not leave $device consistent"
  echo "<== ########## run_fsck($device)"
  return 1
fi

echo
echo "... verifying filesystem after repair"
echo
run_fsck_command "$device" preen
return_code=$?
echo "fsck exit code: $return_code (verify)"

if ! fsck_exit_is_ok "$return_code"; then
  echo "filesystem still has inconsistencies after repair"
  echo "<== ########## run_fsck($device)"
  return 1
fi

echo "fsck repair completed"
echo "<== ########## run_fsck($device)"
return 0
}
################################################################################
luks_mapper_matches_source() {
local mapper="$1"
local src="$2"
local status mapped

status="$(cryptsetup status "$mapper" 2>/dev/null)" || return 1
mapped="$(printf '%s\n' "$status" | awk -F': *' '/^[[:space:]]*device:/{print $2; exit}')"
[[ -n "$mapped" ]] || return 1
[[ "$(readlink -f "$mapped")" == "$(readlink -f "$src")" ]]
}
################################################################################
mount_fs_master() {
echo ; echo "==> ########## mount_fs_master($1, $2, $3)"

local mapper="encrypted_luks_device_$(basename "${1}")"
local mapper_path="/dev/mapper/${mapper}"

if mountpoint -q "$2"; then
   echo "$2 is already mounted ... exiting"
   echo "<== ########## mount_fs_master($1, $2, $3)"
   return
fi

if luks_mapper_matches_source "$mapper" "$1"; then
  echo "$mapper is already open for $1; reusing it"
elif [[ -b "$mapper_path" ]]; then
  echo "$mapper_path already exists, but it is not the open LUKS mapping for $1"
  echo  ; echo "CANNOT MOUNT $1 at $2 !!!!!!!"; echo "exiting ..."
  echo "<== ########## mount_fs_master($1, $2, $3)"
  return
else
  if ! echo -n "$PASSWD" | cryptsetup luksOpen "${1}" "$mapper" -d -; then
    echo  ; echo "CANNOT MOUNT $1 at $2 !!!!!!!"; echo "exiting ..."
    echo "<== ########## mount_fs_master($1, $2, $3)"
    return
  fi
fi

if ! run_fsck "$mapper_path"; then
  echo
  echo "CANNOT MOUNT $1 at $2: filesystem is inconsistent and fsck could not repair it"
  echo "exiting ..."
  echo "<== ########## mount_fs_master($1, $2, $3)"
  return
fi

if mount -o "$3" "$mapper_path" "${2}"; then
  echo ; echo "mount of $1 under $2 was SUCCESSFUL" ; echo
else
  echo ; echo "CANNOT MOUNT $1 at $2 !!!!!!!"; echo "exiting ..."
fi

echo "<== ########## mount_fs_master($1, $2, $3)"
}
################################################################################
maybe_run_smr_disks_timeout() {
################################################################################
local smr_script=""
local answer=""
local timeout_sec="${SMR_TIMEOUT_PROMPT_SEC:-300}"

if [[ -f "${profile_location_dir:-$HOME}/bin/smr-disks-timeout.sh" ]]; then
  smr_script="${profile_location_dir:-$HOME}/bin/smr-disks-timeout.sh"
elif [[ -f /root/bin/smr-disks-timeout.sh ]]; then
  smr_script="/root/bin/smr-disks-timeout.sh"
fi

echo
echo "Buffalo enclosure has SMR disks."
echo "smr-disks-timeout.sh raises disk timeouts so firmware pauses are not treated as disk failures."

if [[ -z "$smr_script" ]]; then
  echo "smr-disks-timeout.sh was not found; continuing without raising disk timeouts."
  return
fi

if (( ${script_is_run_interactively:-0} )); then
  read -r -t "$timeout_sec" -n 1 -p "Run smr-disks-timeout.sh before mounting? [Y/n] (timeout ${timeout_sec}s, default Y): " answer || true
  echo
else
  echo "Non-interactive session: running smr-disks-timeout.sh."
  answer="Y"
fi

case "${answer}" in
  n|N)
    echo "Skipping smr-disks-timeout.sh."
    ;;
  *)
    echo "Running ${smr_script} ..."
    if ! bash "$smr_script" --no_startup_delay; then
      echo "smr-disks-timeout.sh failed; continuing with mount."
    fi
    ;;
esac
}
################################################################################

maybe_run_smr_disks_timeout

vgchange -a y
sleep 1

# mount_fs_master /dev/vg_crypto_raidsonic/lv_do_luksa_raidsonic  /mnt/luks-raidsonic noatime
# mount_fs_master /dev/vg_20230906_skasujto/lv_20230906_skasujto  /mnt/luks-temp  noatime
# mount_fs_master /dev/vg_crypto_20230925/lv_crypto_20230925      /mnt/luks-worek noatime

# mount_fs_master /dev/vg_crypto_20230807/lv_luks_20230807   /mnt/luks-raid1-A  noatime
mount_fs_master /dev/vg_crypto_20231205/lv_crypto_20231205   /mnt/luks-raid1-A  noatime

# !!! buffalo2 has SMR disks so we mount them differently !!!!
# Keep noatime; lazytime + commit=60 cut random metadata writes. Default data=ordered and barriers stay on.
mount_fs_master /dev/vg_crypto_buffalo2/lv_do_luksa_buffalo2 /mnt/luks-buffalo2 noatime,lazytime,commit=60,errors=remount-ro

# /mnt/luks-NO-MIRROR SMR !!!!!!
# mount_fs_master /dev/vg_crypto_20240714_NO-MIRRROR/lv_crypto_20240714_NO-MIRRROR /mnt/luks-NO-MIRROR noatime,data=writeback,barrier=0,nobh,errors=remount-ro

echo
"${SCRIPT_DF_BIN:-/bin/df}" -h /encrypted /mnt/luks-buffalo2 /mnt/luks-raidsonic

echo ; echo
echo "restarting NFS server (service often fails at boot because exported filesystems are not mounted yet)"
echo "now that they are mounted, restarting the service..."
echo ; echo
systemctl restart nfs-kernel-server

echo
exportfs -av
echo

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
