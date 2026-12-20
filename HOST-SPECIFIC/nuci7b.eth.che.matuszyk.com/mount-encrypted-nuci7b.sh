#!/bin/bash
# v. 20261220.210736 - dismount: release NFS exports first, show what keeps a busy mount, and honor a path after --dismount
# v. 20261220.210050 - do not treat "device is in use" fsck abort as inconsistency; mount when the device is already mounted or busy
# v. 20261219.153154 - skip password when both targets are mounted; add --dismount/-d
# v. 20261219.152642 - stamp only the main mount, fsck, SMR, NFS, and exportfs steps
# v. 20261219.150315 - print end-of-run SUMMARY with timings like the other scripts
# v. 20261219.145445 - repair fsck inconsistencies with -y and refuse mount if they remain
# v. 20261219.144705 - remount if LUKS mapper is already open after umount without luksClose
# v. 20261219.144220 - prompt with timeout to run smr-disks-timeout.sh before mounting Buffalo SMR disks
# v. 20261219.143657 - mount luks-buffalo2 with SMR-friendly ext4 options (drop writeback/barrier=0/nobh)
# v. 20261120.090500 - curl/df via SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261006.183955 - disk listing uses /bin/df so a shell df function cannot hide the byte count
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260716.164840 - add -h/--help, -v/--version, --no_startup_delay

# 2026.12.20 - dismount releases NFS exports first, shows what keeps a busy mount, and honors a path after --dismount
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
# If fsck aborts because the device is in use, that is not an inconsistency:
# mount the device at the requested path, or bind it there if it is mounted elsewhere.
# Print a SUMMARY with timings at the end of the run.
# Stamp only the main steps with [ YYYY.MM.DD HH:MM:SS ].
# Skip the password when /mnt/luks-raid1-A and /mnt/luks-buffalo2 are already mounted.
# --dismount / -d umounts those targets, closes LUKS, and deactivates their LV/VG.
# A path after --dismount limits the dismount to that mount point.
# Before umount, NFS exports are released and the NFS server is stopped.
# A busy umount lists the processes and nested mounts that are using it.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [-d|--dismount [MOUNTPOINT]] [--no_startup_delay]

mount_fs_master /dev/vg_crypto_raidsonic/lv_do_luksa_raidsonic  /mnt/luks-raidsonic noatime

Before vgchange, asks whether to run smr-disks-timeout.sh because the
Buffalo enclosure has SMR disks. Default is Yes; timeout is 300 seconds.
Before each mount, fsck preens the filesystem. If preen cannot repair
inconsistencies, fsck runs again with -y. The volume is mounted only
when the filesystem is consistent.
A SUMMARY with timings is printed at the end.
Main steps are stamped with [ YYYY.MM.DD HH:MM:SS ].
If /mnt/luks-raid1-A and /mnt/luks-buffalo2 are already mounted, the
password, SMR prompt, and vgchange are skipped.

--dismount / -d umounts those two targets, closes their LUKS mappers,
and deactivates their LV and VG. Other volume groups stay active.
--dismount /mnt/luks-buffalo2 or --dismount /mnt/luks-raid1-A dismounts
only that mount point.
Before umount, NFS exports are released with exportfs -ua and
nfs-kernel-server is stopped, because an export can keep the mount busy.
A busy umount stops that volume, leaves its mapper and VG open, and
lists the processes and nested mounts using it.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  -d, --dismount [MOUNTPOINT]
                       Umount, close LUKS, and deactivate the target LV/VG.
                       With MOUNTPOINT, dismount only that mount point.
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

# Started before the header so the startup delay counts as wait time.
MOUNT_SCRIPT_START_NS="$(LC_ALL=C date +%s.%N 2>/dev/null || date +%s)"
. "${profile_location_dir:-$HOME}/bin/_script_header.sh" "${HEADER_EXTRA_ARGS[@]}"

DO_DISMOUNT=0
DISMOUNT_TARGET=""
SAW_DISMOUNT_PATH=0
while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help) show_help; exit 0 ;;
    -v|--version) print_version_banner; exit 0 ;;
    --history) print_script_history; exit 0 ;;
    -d|--dismount) DO_DISMOUNT=1; shift ;;
    --no_startup_delay) shift ;;
    /mnt/luks-buffalo2|/mnt/luks-buffalo2/|/mnt/luks-raid1-A|/mnt/luks-raid1-A/)
      SAW_DISMOUNT_PATH=1
      DISMOUNT_TARGET="${1%/}"
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      show_help >&2
      exit 1
      ;;
  esac
done
if (( SAW_DISMOUNT_PATH && ! DO_DISMOUNT )); then
  echo "Mount point $DISMOUNT_TARGET is only accepted together with --dismount." >&2
  exit 1
fi

MOUNT_PROCESSING_SEC=0
MOUNT_PROC_MARK=""
MOUNT_SUMMARY_DONE=0
MOUNT_MODE="mount"
MOUNT_SMR_RESULT="not started"
MOUNT_RAID_RESULT="not attempted"
MOUNT_BUFFALO_RESULT="not attempted"
MOUNT_NFS_RESULT="not attempted"
MOUNT_EXPORTFS_RESULT="not attempted"
PASSWD=""

mount_ts() {
  date '+[ %Y.%m.%d %H:%M:%S ]'
}

mount_now_ns() {
  LC_ALL=C date +%s.%N 2>/dev/null || date +%s
}

mount_format_wall_clock() {
  local ns="$1"
  date -d "@${ns%.*}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || date -r "${ns%.*}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null \
    || printf '%s\n' "${ns%.*}"
}

mount_format_duration_sec() {
  local sec="${1:-0}"
  awk -v s="${sec}" 'BEGIN {
    if (s < 0) s = 0
    h = int(s / 3600)
    m = int((s - h * 3600) / 60)
    x = s - h * 3600 - m * 60
    if (h > 0) printf "%dh %02dm %05.2fs", h, m, x
    else if (m > 0) printf "%dm %05.2fs", m, x
    else printf "%.2f s", s
  }'
}

mount_summary_kv() {
  printf '  %-22s %s\n' "${1}:" "$2"
}

mount_processing_begin() {
  MOUNT_PROC_MARK="$(mount_now_ns)"
}

mount_processing_end() {
  local t_end
  [[ -n "${MOUNT_PROC_MARK:-}" ]] || return 0
  t_end="$(mount_now_ns)"
  MOUNT_PROCESSING_SEC="$(awk -v acc="${MOUNT_PROCESSING_SEC:-0}" -v t0="${MOUNT_PROC_MARK}" -v t1="${t_end}" \
    'BEGIN { printf "%.6f", acc + (t1 - t0) }')"
  MOUNT_PROC_MARK=""
}

mount_print_summary() {
  local end_ns total_sec wait_sec
  (( MOUNT_SUMMARY_DONE )) && return 0
  MOUNT_SUMMARY_DONE=1
  mount_processing_end
  end_ns="$(mount_now_ns)"
  total_sec="$(awk -v s0="${MOUNT_SCRIPT_START_NS:-0}" -v s1="${end_ns}" 'BEGIN { printf "%.6f", s1 - s0 }')"
  wait_sec="$(awk -v t="${total_sec}" -v p="${MOUNT_PROCESSING_SEC:-0}" 'BEGIN { w = t - p; if (w < 0) w = 0; printf "%.6f", w }')"

  if declare -F script_summary_begin >/dev/null 2>&1; then
    script_summary_begin 22
  else
    echo
    echo "--- Run summary ---"
    mount_summary_kv "Script" "$(script_live_basename 2>/dev/null || basename -- "$0")"
    mount_summary_kv "Version" "${SCRIPT_VERSION_NUMBER:-unknown}"
  fi
  mount_summary_kv "Mode" "${MOUNT_MODE}"
  mount_summary_kv "SMR timeouts" "${MOUNT_SMR_RESULT}"
  mount_summary_kv "/mnt/luks-raid1-A" "${MOUNT_RAID_RESULT}"
  mount_summary_kv "/mnt/luks-buffalo2" "${MOUNT_BUFFALO_RESULT}"
  mount_summary_kv "NFS restart" "${MOUNT_NFS_RESULT}"
  mount_summary_kv "exportfs" "${MOUNT_EXPORTFS_RESULT}"
  echo
  echo "--- Timing ---"
  mount_summary_kv "Started" "$(mount_format_wall_clock "${MOUNT_SCRIPT_START_NS}")"
  mount_summary_kv "Finished" "$(date '+%Y.%m.%d %H:%M:%S')"
  mount_summary_kv "Total wall time" "$(mount_format_duration_sec "${total_sec}")"
  if [[ "$MOUNT_MODE" == dismount ]]; then
    mount_summary_kv "Processing time" "$(mount_format_duration_sec "${MOUNT_PROCESSING_SEC:-0}")  (umount, luksClose, LV/VG, NFS)"
  else
    mount_summary_kv "Processing time" "$(mount_format_duration_sec "${MOUNT_PROCESSING_SEC:-0}")  (SMR setup, vgchange, unlock, fsck, mount, NFS)"
  fi
  mount_summary_kv "Other/wait time" "$(mount_format_duration_sec "${wait_sec}")  (prompts, startup delay, overhead)"
  if declare -F script_summary_end >/dev/null 2>&1; then
    script_summary_end
  else
    echo
  fi
}

all_targets_mounted() {
  mountpoint -q /mnt/luks-raid1-A && mountpoint -q /mnt/luks-buffalo2
}

mapper_is_open() {
  local mapper="$1"
  cryptsetup status "$mapper" >/dev/null 2>&1 || [[ -b "/dev/mapper/${mapper}" ]]
}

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
  local fstype rc
  fstype="$(lsblk -no FSTYPE "$device" | awk 'NF { print; exit }')"
  FSCK_LAST_OUTPUT=""

  if [[ "$fstype" == ext4 ]]; then
    if [[ "$mode" == repair ]]; then
      FSCK_LAST_OUTPUT="$(fsck.ext4 -f -y "$device" 2>&1)"
    else
      FSCK_LAST_OUTPUT="$(fsck.ext4 -f -p "$device" 2>&1)"
    fi
  else
    if [[ "$mode" == repair ]]; then
      FSCK_LAST_OUTPUT="$(fsck -y -C -M -R -T "$device" 2>&1)"
    else
      FSCK_LAST_OUTPUT="$(fsck -C -M -R -T "$device" 2>&1)"
    fi
  fi
  rc=$?
  [[ -n "$FSCK_LAST_OUTPUT" ]] && printf '%s\n' "$FSCK_LAST_OUTPUT"
  return "$rc"
}

# e2fsck exit 8 with "is in use" / "is mounted" means it could not open the device
# exclusively. That does not mean the filesystem is inconsistent.
fsck_output_says_in_use() {
  printf '%s\n' "${FSCK_LAST_OUTPUT:-}" | grep -Eqi 'is in use|is mounted'
}

FSCK_BUSY=0

same_block_device() {
  local a="$1" b="$2"
  [[ -b "$a" && -b "$b" ]] || return 1
  [[ "$(stat -Lc '%t:%T' "$a" 2>/dev/null)" == "$(stat -Lc '%t:%T' "$b" 2>/dev/null)" ]]
}

# Print mount points where this whole block device is visible in this namespace.
# Bind mounts of a subdirectory (SOURCE contains "[/...]") are not listed,
# because binding one of those would expose only that subdirectory.
mounted_targets_for_device() {
  local device="$1" src target
  [[ -b "$device" ]] || return 0
  while read -r src target; do
    [[ -n "$src" && -n "$target" ]] || continue
    [[ "$src" == *'['* ]] && continue
    if same_block_device "$device" "$src"; then
      printf '%s\n' "$target"
    fi
  done < <(findmnt -rn -o SOURCE,TARGET 2>/dev/null)
}
################################################################################
run_fsck() {
################################################################################
local device="$1"
local return_code=0
FSCK_BUSY=0

echo "$(mount_ts) fsck start $device"

run_fsck_command "$device" preen
return_code=$?

if fsck_exit_is_ok "$return_code"; then
  if (( return_code != 0 )); then
    echo "$(mount_ts) fsck preen exit $return_code; verifying"
    run_fsck_command "$device" preen
    return_code=$?
    echo "$(mount_ts) fsck verify exit $return_code"
    if ! fsck_exit_is_ok "$return_code"; then
      echo "$(mount_ts) filesystem still has inconsistencies after preen"
      return 1
    fi
  else
    echo "$(mount_ts) fsck exit 0"
  fi
  return 0
fi

if fsck_output_says_in_use; then
  echo "$(mount_ts) fsck preen exit $return_code: $device is in use, so fsck could not check it"
  FSCK_BUSY=1
  return 1
fi

echo "$(mount_ts) fsck preen exit $return_code; starting repair (-y)"

run_fsck_command "$device" repair
return_code=$?
echo "$(mount_ts) fsck repair exit $return_code; verifying"

if ! fsck_exit_is_ok "$return_code"; then
  if fsck_output_says_in_use; then
    echo "$(mount_ts) fsck repair exit $return_code: $device is in use, so fsck could not check it"
    FSCK_BUSY=1
    return 1
  fi
  echo "$(mount_ts) repair fsck did not leave $device consistent"
  return 1
fi

run_fsck_command "$device" preen
return_code=$?
echo "$(mount_ts) fsck verify exit $return_code"

if ! fsck_exit_is_ok "$return_code"; then
  echo "$(mount_ts) filesystem still has inconsistencies after repair"
  return 1
fi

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
echo
echo "$(mount_ts) ==> mount $2"

local mapper="encrypted_luks_device_$(basename "${1}")"
local mapper_path="/dev/mapper/${mapper}"

if mountpoint -q "$2"; then
   echo "$(mount_ts) $2 is already mounted"
   MOUNT_LAST_RESULT="already mounted"
   return
fi

if luks_mapper_matches_source "$mapper" "$1"; then
  echo "$(mount_ts) mapper already open; reusing it"
elif [[ -b "$mapper_path" ]]; then
  echo "$(mount_ts) CANNOT MOUNT $1 at $2: mapper exists for a different device"
  MOUNT_LAST_RESULT="CANNOT MOUNT (mapper mismatch)"
  return
else
  if ! echo -n "$PASSWD" | cryptsetup luksOpen "${1}" "$mapper" -d -; then
    echo "$(mount_ts) CANNOT MOUNT $1 at $2: luksOpen failed"
    MOUNT_LAST_RESULT="CANNOT MOUNT (luksOpen failed)"
    return
  fi
fi

local -a existing_mounts=()
local existing=""
mapfile -t existing_mounts < <(mounted_targets_for_device "$mapper_path")
if (( ${#existing_mounts[@]} )); then
  existing="${existing_mounts[0]}"
  echo "$(mount_ts) $mapper_path is already mounted at $existing; skipping fsck"
  if [[ ! -d "$2" ]]; then
    mkdir -p "$2"
  fi
  if mount --bind "$existing" "$2"; then
    echo "$(mount_ts) bind-mounted $existing at $2"
    MOUNT_LAST_RESULT="SUCCESSFUL (bind from $existing)"
  else
    echo "$(mount_ts) CANNOT MOUNT $1 at $2: bind mount from $existing failed"
    MOUNT_LAST_RESULT="CANNOT MOUNT (bind mount failed)"
  fi
  return
fi

if ! run_fsck "$mapper_path"; then
  if (( FSCK_BUSY )); then
    echo "$(mount_ts) $mapper_path is in use, but it is not mounted at $2"
    echo "$(mount_ts) skipping fsck and trying to mount $mapper_path at $2"
    if command -v fuser >/dev/null 2>&1; then
      fuser -v "$mapper_path" 2>&1 || true
    fi
    if [[ ! -d "$2" ]]; then
      mkdir -p "$2"
    fi
    if mount -o "$3" "$mapper_path" "$2"; then
      echo "$(mount_ts) mount $2 SUCCESSFUL (fsck skipped because the device was in use)"
      MOUNT_LAST_RESULT="SUCCESSFUL (fsck skipped: device in use)"
    else
      echo "$(mount_ts) CANNOT MOUNT $1 at $2: device is in use and mount failed"
      MOUNT_LAST_RESULT="CANNOT MOUNT (device in use)"
    fi
    return
  fi
  echo "$(mount_ts) CANNOT MOUNT $1 at $2: filesystem is inconsistent and fsck could not repair it"
  MOUNT_LAST_RESULT="CANNOT MOUNT (fsck failed)"
  return
fi

if mount -o "$3" "$mapper_path" "${2}"; then
  echo "$(mount_ts) mount $2 SUCCESSFUL"
  MOUNT_LAST_RESULT="SUCCESSFUL"
else
  echo "$(mount_ts) CANNOT MOUNT $1 at $2: mount failed"
  MOUNT_LAST_RESULT="CANNOT MOUNT (mount failed)"
fi
}
show_mount_users() {
  local mnt="$1"
  echo "$(mount_ts) mounts under $mnt:"
  findmnt -R -o TARGET,SOURCE,FSTYPE "$mnt" 2>/dev/null || echo "  (findmnt showed no mounts)"
  echo "$(mount_ts) processes using $mnt:"
  if command -v fuser >/dev/null 2>&1; then
    if ! fuser -vm "$mnt" 2>&1; then
      echo "  fuser found no process using $mnt"
    fi
  else
    echo "  fuser is not installed"
  fi
  if command -v lsof >/dev/null 2>&1; then
    echo "$(mount_ts) open files under $mnt:"
    lsof +f -- "$mnt" 2>/dev/null || echo "  lsof found no open files under $mnt"
  fi
}

release_nfs_before_dismount() {
  echo
  echo "$(mount_ts) releasing NFS exports before dismount"
  if command -v exportfs >/dev/null 2>&1; then
    if exportfs -ua; then
      echo "$(mount_ts) exportfs -ua released NFS exports"
      MOUNT_EXPORTFS_RESULT="unexported before dismount"
    else
      echo "$(mount_ts) exportfs -ua failed"
      MOUNT_EXPORTFS_RESULT="unexport failed"
    fi
  else
    echo "$(mount_ts) exportfs is not installed"
  fi

  echo "$(mount_ts) stopping NFS server before dismount"
  if systemctl stop nfs-kernel-server; then
    echo "$(mount_ts) NFS server stopped"
    MOUNT_NFS_RESULT="stopped before dismount"
  else
    echo "$(mount_ts) NFS server stop failed"
    MOUNT_NFS_RESULT="stop failed"
  fi
}

################################################################################
dismount_fs_master() {
################################################################################
local src="$1"
local mnt="$2"
local mapper="encrypted_luks_device_$(basename "${src}")"
local vg
vg="$(basename "$(dirname "$src")")"

echo
echo "$(mount_ts) ==> dismount $mnt"

if mountpoint -q "$mnt"; then
  echo "$(mount_ts) umount $mnt"
  if ! umount "$mnt"; then
    echo "$(mount_ts) CANNOT DISMOUNT $mnt: umount failed (target is busy)"
    show_mount_users "$mnt"
    MOUNT_LAST_RESULT="CANNOT DISMOUNT (umount failed: target is busy)"
    return
  fi
else
  echo "$(mount_ts) $mnt is not mounted"
fi

if mapper_is_open "$mapper"; then
  echo "$(mount_ts) luksClose $mapper"
  if ! cryptsetup luksClose "$mapper"; then
    echo "$(mount_ts) CANNOT DISMOUNT $mnt: luksClose failed"
    MOUNT_LAST_RESULT="CANNOT DISMOUNT (luksClose failed)"
    return
  fi
else
  echo "$(mount_ts) $mapper is already closed"
fi

if [[ -e "$src" ]]; then
  echo "$(mount_ts) lvchange -an $src"
  if ! lvchange -an "$src"; then
    echo "$(mount_ts) CANNOT DISMOUNT $mnt: lvchange failed"
    MOUNT_LAST_RESULT="CANNOT DISMOUNT (lvchange failed)"
    return
  fi
else
  echo "$(mount_ts) $src is already inactive"
fi

echo "$(mount_ts) vgchange -an $vg"
if ! vgchange -an "$vg"; then
  echo "$(mount_ts) CANNOT DISMOUNT $mnt: vgchange failed"
  MOUNT_LAST_RESULT="CANNOT DISMOUNT (vgchange failed)"
  return
fi

MOUNT_LAST_RESULT="dismounted, LUKS closed, LV/VG inactive"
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
  echo "$(mount_ts) smr-disks-timeout.sh was not found; continuing without raising disk timeouts."
  MOUNT_SMR_RESULT="not found; continued without raising timeouts"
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
    echo "$(mount_ts) Skipping smr-disks-timeout.sh."
    MOUNT_SMR_RESULT="skipped"
    ;;
  *)
    echo "$(mount_ts) Running ${smr_script} ..."
    mount_processing_begin
    if ! bash "$smr_script" --no_startup_delay; then
      echo "$(mount_ts) smr-disks-timeout.sh failed; continuing with mount."
      MOUNT_SMR_RESULT="failed; continued with mount"
    else
      MOUNT_SMR_RESULT="ran ${smr_script}"
    fi
    mount_processing_end
    ;;
esac
}
################################################################################

if (( DO_DISMOUNT )); then
  MOUNT_MODE="dismount"
  MOUNT_SMR_RESULT="not used for dismount"
  mount_processing_begin
  release_nfs_before_dismount

  if [[ -z "$DISMOUNT_TARGET" || "$DISMOUNT_TARGET" == /mnt/luks-buffalo2 ]]; then
    MOUNT_LAST_RESULT="not attempted"
    dismount_fs_master /dev/vg_crypto_buffalo2/lv_do_luksa_buffalo2 /mnt/luks-buffalo2
    MOUNT_BUFFALO_RESULT="${MOUNT_LAST_RESULT}"
  else
    MOUNT_BUFFALO_RESULT="not selected"
  fi

  if [[ -z "$DISMOUNT_TARGET" || "$DISMOUNT_TARGET" == /mnt/luks-raid1-A ]]; then
    MOUNT_LAST_RESULT="not attempted"
    dismount_fs_master /dev/vg_crypto_20231205/lv_crypto_20231205 /mnt/luks-raid1-A
    MOUNT_RAID_RESULT="${MOUNT_LAST_RESULT}"
  else
    MOUNT_RAID_RESULT="not selected"
  fi
else
  if all_targets_mounted; then
    echo
    echo "$(mount_ts) all target filesystems are already mounted; skipping password"
    MOUNT_SMR_RESULT="skipped; filesystems already mounted"
  else
    echo
    read -r -p "Enter password: " -s PASSWD
    echo
    maybe_run_smr_disks_timeout
    mount_processing_begin
    vgchange -a y
    sleep 1
  fi

  if [[ -z "${MOUNT_PROC_MARK:-}" ]]; then
    mount_processing_begin
  fi

# mount_fs_master /dev/vg_crypto_raidsonic/lv_do_luksa_raidsonic  /mnt/luks-raidsonic noatime
# mount_fs_master /dev/vg_20230906_skasujto/lv_20230906_skasujto  /mnt/luks-temp  noatime
# mount_fs_master /dev/vg_crypto_20230925/lv_crypto_20230925      /mnt/luks-worek noatime

# mount_fs_master /dev/vg_crypto_20230807/lv_luks_20230807   /mnt/luks-raid1-A  noatime
  MOUNT_LAST_RESULT="not attempted"
  mount_fs_master /dev/vg_crypto_20231205/lv_crypto_20231205   /mnt/luks-raid1-A  noatime
  MOUNT_RAID_RESULT="${MOUNT_LAST_RESULT}"

# !!! buffalo2 has SMR disks so we mount them differently !!!!
# Keep noatime; lazytime + commit=60 cut random metadata writes. Default data=ordered and barriers stay on.
  MOUNT_LAST_RESULT="not attempted"
  mount_fs_master /dev/vg_crypto_buffalo2/lv_do_luksa_buffalo2 /mnt/luks-buffalo2 noatime,lazytime,commit=60,errors=remount-ro
  MOUNT_BUFFALO_RESULT="${MOUNT_LAST_RESULT}"
fi

# /mnt/luks-NO-MIRROR SMR !!!!!!
# mount_fs_master /dev/vg_crypto_20240714_NO-MIRRROR/lv_crypto_20240714_NO-MIRRROR /mnt/luks-NO-MIRROR noatime,data=writeback,barrier=0,nobh,errors=remount-ro

echo
df_paths=()
for df_path in /encrypted /mnt/luks-buffalo2 /mnt/luks-raidsonic; do
  if [[ -e "$df_path" ]]; then
    df_paths+=("$df_path")
  else
    echo "$(mount_ts) df: $df_path does not exist"
  fi
done
if (( ${#df_paths[@]} )); then
  "${SCRIPT_DF_BIN:-/bin/df}" -h "${df_paths[@]}"
fi

if (( DO_DISMOUNT )); then
  echo
  echo "$(mount_ts) starting NFS server again after dismount"
  if systemctl start nfs-kernel-server; then
    MOUNT_NFS_RESULT="${MOUNT_NFS_RESULT}; started again"
  else
    echo "$(mount_ts) NFS server start failed"
    MOUNT_NFS_RESULT="${MOUNT_NFS_RESULT}; start failed"
  fi

  echo
  echo "$(mount_ts) exportfs -av"
  if exportfs -av; then
    MOUNT_EXPORTFS_RESULT="${MOUNT_EXPORTFS_RESULT}; exported again"
  else
    echo "$(mount_ts) exportfs failed (an export path may belong to a dismounted filesystem)"
    MOUNT_EXPORTFS_RESULT="${MOUNT_EXPORTFS_RESULT}; export again failed"
  fi
else
  echo
  echo "$(mount_ts) restarting NFS server"
  if systemctl restart nfs-kernel-server; then
    MOUNT_NFS_RESULT="restarted"
  else
    echo "$(mount_ts) NFS server restart failed"
    MOUNT_NFS_RESULT="restart failed"
  fi

  echo
  echo "$(mount_ts) exportfs -av"
  if exportfs -av; then
    MOUNT_EXPORTFS_RESULT="ok"
  else
    echo "$(mount_ts) exportfs failed"
    MOUNT_EXPORTFS_RESULT="failed"
  fi
fi
echo

mount_processing_end
mount_print_summary

. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
