#!/bin/bash
# v. 20261206.222252 - GPU→CPU prompt defaults to this file and the rest
# v. 20261206.221013 - skip per-file encode confirm when settings apply to all
# v. 20261206.204640 - pick table: Choice prompt only (no per-row toggle menu)
# v. 20261206.204430 - picker table: name, size with aligned /, mtime, Has Signal?
# v. 20261206.203405 - ask before retrying a failed GPU encode on the CPU
# v. 20261206.190353 - show file size as MiB/MB or GiB/GB; auto encoder falls back to libx264 when NVENC rejects the driver
# v. 20261206.164300 - probe width/height/fps via separate ffprobe calls (stable field order)
# v. 20261206.164100 - initial: shrink videos to Signal attachment size (default 200 MiB)
#
# 2026.12.06 - v. 1.0.7 - after h264_nvenc fails, default answer is Yes — this
#   file and the rest (libx264 for the batch), not only the current file.
# 2026.12.06 - v. 1.0.6 - with "Same answers for all files", do not ask again
#   "Encode this file with the settings above?" — the pick list already chose
#   the files; go straight into encoding (still ask when settings are per-file).
# 2026.12.06 - v. 1.0.5 - after the pick table, only All / None / Done / Quit are
#   listed; type a row number at Choice: to toggle (no #N — toggle menu).
# 2026.12.06 - v. 1.0.4 - interactive multi-file pick prints a table (Name, Size
#   with / aligned, Modified, Has Signal?). Rows that already have a matching
#   *_signal*.mp4 start deselected; All selects only files without one.
# 2026.12.06 - v. 1.0.3 - a failed h264_nvenc encode asks whether to retry that
#   file on the CPU (libx264). "Yes for the rest" keeps later files on the CPU.
#   -y and non-interactive runs switch to libx264 without asking.
# 2026.12.06 - v. 1.0.2 - file list and per-file header show size as MiB and MB
#   (GiB and GB at 1 GiB and up). auto uses libx264 when h264_nvenc rejects the
#   installed NVIDIA driver (this ffmpeg wants NVENC API 13.1, driver 610.00+).
# 2026.12.06 - v. 1.0.1 - probe width/height/fps with separate ffprobe calls (csv field
#   order from a combined -show_entries was unstable across ffmpeg builds)
# 2026.12.06 - v. 1.0 - initial release: encode videos to fit Signal's attachment
#   limit (default 200 MiB, optional 100 MiB / custom). Args or current-dir pick;
#   ask colors; resolution / fps / audio (keep default, downsample, or remove);
#   H.264 encode with bitrate sized to duration.
#
# video-pgm-signal-shrink.sh
#
# Shrink video files so they fit under Signal's send limit.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--history]
       [--no_startup_delay] [-y|--yes]
       [--max-mb N] [--resolution keep|4k|1080|720|480]
       [--fps keep|60|50|30|25] [--audio keep|down|remove]
       [--encoder auto|nvenc|x264]
       [FILE|DIR ...]

Encode videos to fit under Signal's attachment size limit so they can be sent
as files. Signal raised the limit from 100 MB to 200 MB (200 MiB). This script
defaults to 200 MiB and leaves a small safety margin.

With FILE/DIR arguments, those inputs are used. With none, videos in the
current directory are listed in a table (name, size, mtime, Has Signal?) and
you pick which to encode. Files that already have a *_signal*.mp4 start
deselected.

Interactive runs ask about colors, max size, whether settings apply to all
files or one-by-one, then (when useful) resolution, fps, and audio.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  --no_startup_delay   Skip random startup delay.
  -y, --yes            Non-interactive defaults (no color prompts; keep
                       resolution/fps/audio unless overridden; max 200 MiB).
  --max-mb N           Target maximum size in MiB (default 200).
  --resolution MODE    keep, 4k (2160), 1080, 720, or 480.
  --fps MODE           keep, 60, 50, 30, or 25.
  --audio MODE         keep (default), down (48k AAC mono-ish stereo 96k→64k),
                       or remove.
  --encoder KIND       auto (default: h264_nvenc if present else libx264),
                       nvenc, or x264. If the GPU encode fails, an interactive
                       run asks before retrying on the CPU. -y retries on the
                       CPU without asking.

Environment:
  SIGNAL_SHRINK_MAX_MB     Same as --max-mb.
  SIGNAL_SHRINK_RESOLUTION Same as --resolution.
  SIGNAL_SHRINK_FPS        Same as --fps.
  SIGNAL_SHRINK_AUDIO      Same as --audio.
  SIGNAL_SHRINK_ENCODER    Same as --encoder.

Examples:
  $(script_live_basename)
  $(script_live_basename) clip.mp4
  $(script_live_basename) --max-mb 100 --resolution 720 --fps 25 clip.mp4
  $(script_live_basename) -y --max-mb 200 ./exports/
EOF
}

HEADER_EXTRA_ARGS=()
while [[ $# -gt 0 ]]; do
  case $1 in
    --no_startup_delay) HEADER_EXTRA_ARGS+=(NO_STARTUP_DELAY); shift ;;
    *) break ;;
  esac
done

# shellcheck disable=SC1091
. "${profile_location_dir:-$HOME}/bin/_script_header.sh" "${HEADER_EXTRA_ARGS[@]}"

while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help) show_help; exit 0 ;;
    -v|--version) print_version_banner; exit 0 ;;
    --history) print_script_history; exit 0 ;;
    *) break ;;
  esac
done

ss_ts() {
  date '+[ %Y.%m.%d %H:%M:%S ]'
}

SCRIPT_TS_FN=ss_ts

ss_arrow_menu() {
  if declare -F script_arrow_menu >/dev/null 2>&1; then
    script_arrow_menu "$@"
    return $?
  fi
  echo "$(ss_ts) script_arrow_menu missing — update _script_header.sh." >&2
  REPLY="${1:-}"
  return 1
}

ss_choice() {
  if declare -F script_arrow_choice >/dev/null 2>&1; then
    script_arrow_choice "$@"
    return $?
  fi
  printf '%s\n' "${1:-}"
}

ss_question() {
  if declare -F script_print_question >/dev/null 2>&1; then
    script_print_question "$@"
  else
    echo
    echo "$(ss_ts) $*"
  fi
}

ss_quit() {
  echo "$(ss_ts) Quit."
  return_code=0
  # shellcheck disable=SC1091
  [[ -f "${profile_location_dir:-$HOME}/bin/_script_footer.sh" ]] && \
    . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit 0
}

ss_need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: required command not found: $1" >&2
    exit 1
  fi
}

# --- defaults / CLI ---------------------------------------------------------

DO_YES=0
MAX_MB="${SIGNAL_SHRINK_MAX_MB:-200}"
RES_MODE="${SIGNAL_SHRINK_RESOLUTION:-}"
FPS_MODE="${SIGNAL_SHRINK_FPS:-}"
AUDIO_MODE="${SIGNAL_SHRINK_AUDIO:-}"
ENCODER="${SIGNAL_SHRINK_ENCODER:-auto}"
MAX_MB_FROM_CLI=0
RES_FROM_CLI=0
FPS_FROM_CLI=0
AUDIO_FROM_CLI=0
ENCODER_FROM_CLI=0
INPUT_ARGS=()
SS_INPUTS=()

ss_need_value() {
  [[ $# -ge 2 && -n "${2:-}" ]] || { echo "ERROR: missing value for $1" >&2; exit 1; }
}

while [[ $# -gt 0 ]]; do
  opt="$1"
  val=""
  case "$opt" in
    --*=*) val="${opt#*=}"; opt="${opt%%=*}"; set -- "$opt" "$val" "${@:2}" ;;
  esac
  case "$1" in
    -y|--yes) DO_YES=1; shift ;;
    --max-mb)
      ss_need_value "$@"; MAX_MB="$2"; MAX_MB_FROM_CLI=1; shift 2 ;;
    --resolution)
      ss_need_value "$@"; RES_MODE="$2"; RES_FROM_CLI=1; shift 2 ;;
    --fps)
      ss_need_value "$@"; FPS_MODE="$2"; FPS_FROM_CLI=1; shift 2 ;;
    --audio)
      ss_need_value "$@"; AUDIO_MODE="$2"; AUDIO_FROM_CLI=1; shift 2 ;;
    --encoder)
      ss_need_value "$@"; ENCODER="$2"; ENCODER_FROM_CLI=1; shift 2 ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do INPUT_ARGS+=("$1"); shift; done
      break
      ;;
    -*)
      echo "ERROR: unknown option: $1" >&2
      echo "Try: $(script_live_basename) --help" >&2
      exit 1
      ;;
    *)
      INPUT_ARGS+=("$1"); shift ;;
  esac
done

case "$ENCODER" in
  auto|nvenc|x264) ;;
  *) echo "ERROR: invalid --encoder: $ENCODER (use auto|nvenc|x264)" >&2; exit 1 ;;
esac

if [[ -n "$RES_MODE" ]]; then
  case "$RES_MODE" in
    keep|4k|2160|1080|720|480) ;;
    *) echo "ERROR: invalid --resolution: $RES_MODE" >&2; exit 1 ;;
  esac
fi
[[ "$RES_MODE" == "2160" ]] && RES_MODE=4k

if [[ -n "$FPS_MODE" ]]; then
  case "$FPS_MODE" in
    keep|60|50|30|25) ;;
    *) echo "ERROR: invalid --fps: $FPS_MODE" >&2; exit 1 ;;
  esac
fi

if [[ -n "$AUDIO_MODE" ]]; then
  case "$AUDIO_MODE" in
    keep|down|downsample|remove|none) ;;
    *) echo "ERROR: invalid --audio: $AUDIO_MODE" >&2; exit 1 ;;
  esac
fi
case "$AUDIO_MODE" in
  downsample) AUDIO_MODE=down ;;
  none) AUDIO_MODE=remove ;;
esac

if [[ ! "$MAX_MB" =~ ^[1-9][0-9]*$ ]] || (( MAX_MB < 1 || MAX_MB > 2048 )); then
  echo "ERROR: --max-mb must be an integer 1..2048 (got ${MAX_MB})" >&2
  exit 1
fi

ss_need_cmd ffmpeg
ss_need_cmd ffprobe

SCRIPT_TS_FN=ss_ts
if declare -F script_ask_colors >/dev/null 2>&1; then
  script_ask_colors "$DO_YES"
fi

# --- probe helpers ----------------------------------------------------------

ss_bytes() {
  local f="$1" b
  b="$(stat -c '%s' -- "$f" 2>/dev/null || true)"
  [[ "$b" =~ ^[0-9]+$ ]] || b=0
  printf '%s\n' "$b"
}

ss_fmt_bytes() {
  # Binary (MiB/GiB) and decimal (MB/GB) so a Signal "MB" limit can be compared.
  local b="$1"
  awk -v b="$b" 'BEGIN {
    if (b+0 >= 1073741824)
      printf "%.2f GiB / %.2f GB", b/1073741824, b/1000000000
    else if (b+0 >= 1048576)
      printf "%.2f MiB / %.2f MB", b/1048576, b/1000000
    else if (b+0 >= 1024)
      printf "%.1f KiB / %.1f KB", b/1024, b/1000
    else
      printf "%d B", b+0
  }'
}

# Same units as ss_fmt_bytes, with / fixed in one column for table rows.
ss_fmt_bytes_col() {
  local b="$1"
  awk -v b="$b" 'BEGIN {
    if (b+0 >= 1073741824)
      printf "%7.2f %-3s / %7.2f %-2s", b/1073741824, "GiB", b/1000000000, "GB"
    else if (b+0 >= 1048576)
      printf "%7.2f %-3s / %7.2f %-2s", b/1048576, "MiB", b/1000000, "MB"
    else if (b+0 >= 1024)
      printf "%7.2f %-3s / %7.2f %-2s", b/1024, "KiB", b/1000, "KB"
    else
      printf "%7d %-3s / %7d %-2s", b+0, "B", b+0, "B"
  }'
}

ss_mtime_fmt() {
  local f="$1" epoch
  epoch="$(stat -c '%Y' -- "$f" 2>/dev/null || true)"
  if [[ ! "$epoch" =~ ^[0-9]+$ ]]; then
    printf '—\n'
    return 0
  fi
  date -d "@${epoch}" '+%Y.%m.%d %H:%M:%S' 2>/dev/null || printf '—\n'
}

# Label like signal200 when dirname/stem_signal*.mp4 exists; empty otherwise.
ss_signal_label() {
  local src="$1" dir base stem preferred name rest
  local -a matches=()
  dir="$(dirname -- "$src")"
  base="${src##*/}"
  stem="${base%.*}"
  stem="${stem%_signal*}"
  preferred="${dir}/${stem}_signal${MAX_MB}.mp4"
  if [[ -f "$preferred" ]]; then
    printf 'signal%s\n' "$MAX_MB"
    return 0
  fi
  shopt -s nullglob
  matches=("${dir}/${stem}_signal"*.mp4)
  shopt -u nullglob
  if (( ${#matches[@]} == 0 )); then
    printf '\n'
    return 1
  fi
  name="${matches[0]##*/}"
  rest="${name#${stem}_}"
  printf '%s\n' "${rest%.mp4}"
  return 0
}

ss_print_pick_table() {
  # args: marks_name — nameref to marks[] parallel to SS_INPUTS
  local -n _marks="$1"
  local i n name name_w=4 sig_w=11 sig size_s mtime_s mark
  local -a names=() sigs=()
  n=${#SS_INPUTS[@]}
  for (( i = 0; i < n; i++ )); do
    name="${SS_INPUTS[i]##*/}"
    names+=("$name")
    (( ${#name} > name_w )) && name_w=${#name}
    sig="$(ss_signal_label "${SS_INPUTS[i]}")"
    [[ -n "$sig" ]] || sig='—'
    sigs+=("$sig")
    (( ${#sig} > sig_w )) && sig_w=${#sig}
  done
  (( name_w > 56 )) && name_w=56
  printf '\n'
  printf '%-3s %-3s  %-*s  %-23s  %-19s  %-*s\n' \
    '#' 'Sel' "$name_w" 'Name' 'Size' 'Modified' "$sig_w" 'Has Signal?'
  printf '%-3s %-3s  %-*s  %-23s  %-19s  %-*s\n' \
    '--' '---' "$name_w" "$(printf '%*s' "$name_w" '' | tr ' ' '-')" \
    '-----------------------' '-------------------' \
    "$sig_w" "$(printf '%*s' "$sig_w" '' | tr ' ' '-')"
  for (( i = 0; i < n; i++ )); do
    if (( _marks[i] )); then mark='[x]'; else mark='[ ]'; fi
    name="${names[i]}"
    if (( ${#name} > name_w )); then
      name="${name:0:$((name_w - 1))}…"
    fi
    size_s="$(ss_fmt_bytes_col "$(ss_bytes "${SS_INPUTS[i]}")")"
    mtime_s="$(ss_mtime_fmt "${SS_INPUTS[i]}")"
    printf '%-3s %-3s  %-*s  %-23s  %-19s  %-*s\n' \
      "$((i + 1))" "$mark" "$name_w" "$name" "$size_s" "$mtime_s" "$sig_w" "${sigs[i]}"
  done
  printf '\n'
}

ss_fmt_seconds() {
  local s="$1" h m sec
  s="${s%.*}"
  [[ "$s" =~ ^[0-9]+$ ]] || s=0
  h=$((s / 3600)); m=$(((s % 3600) / 60)); sec=$((s % 60))
  if (( h > 0 )); then
    printf '%d:%02d:%02d' "$h" "$m" "$sec"
  else
    printf '%d:%02d' "$m" "$sec"
  fi
}

ss_probe_file() {
  # Sets: P_BYTES P_DUR P_W P_H P_FPS P_HAS_AUDIO P_VCODEC P_ACODEC
  local f="$1" rate num den wh
  P_BYTES="$(ss_bytes "$f")"
  P_DUR="$(ffprobe -v error -show_entries format=duration -of csv=p=0 -- "$f" 2>/dev/null | head -1 || true)"
  [[ "$P_DUR" =~ ^[0-9]+([.][0-9]+)?$ ]] || P_DUR=0
  P_W=0; P_H=0; P_FPS=0; P_VCODEC=""
  wh="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height \
    -of csv=p=0:s=x -- "$f" 2>/dev/null | head -1 || true)"
  if [[ "$wh" =~ ^([0-9]+)x([0-9]+)$ ]]; then
    P_W="${BASH_REMATCH[1]}"
    P_H="${BASH_REMATCH[2]}"
  fi
  rate="$(ffprobe -v error -select_streams v:0 -show_entries stream=avg_frame_rate \
    -of csv=p=0 -- "$f" 2>/dev/null | head -1 || true)"
  if [[ "$rate" =~ ^([0-9]+)/([0-9]+)$ ]]; then
    num="${BASH_REMATCH[1]}"; den="${BASH_REMATCH[2]}"
    if (( den > 0 )); then
      P_FPS="$(awk -v n="$num" -v d="$den" 'BEGIN { printf "%.3f", n/d }')"
    fi
  elif [[ "$rate" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
    P_FPS="$rate"
  fi
  P_VCODEC="$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name \
    -of csv=p=0 -- "$f" 2>/dev/null | head -1 || true)"
  P_HAS_AUDIO=0
  P_ACODEC=""
  P_ACODEC="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name \
    -of csv=p=0 -- "$f" 2>/dev/null | head -1 || true)"
  if [[ -n "$P_ACODEC" ]]; then
    P_HAS_AUDIO=1
  fi
}

ss_fps_int() {
  awk -v f="${1:-0}" 'BEGIN { printf "%d", int(f+0.5) }'
}

ss_is_video_ext() {
  local base="${1##*/}" ext
  ext="${base##*.}"
  case "${ext,,}" in
    mp4|mov|m4v|mkv|avi|webm|mts|m2ts|ts|mpg|mpeg) return 0 ;;
    *) return 1 ;;
  esac
}

ss_add_input() {
  local f="$1"
  [[ -f "$f" ]] || return 1
  ss_is_video_ext "$f" || return 1
  # skip our own outputs
  [[ "${f##*/}" == *_signal*.mp4 ]] && return 1
  SS_INPUTS+=("$(readlink -f -- "$f" 2>/dev/null || printf '%s' "$f")")
}

ss_collect_from_dir() {
  local dir="$1" f
  shopt -s nullglob
  for f in "$dir"/*; do
    [[ -f "$f" ]] || continue
    ss_add_input "$f" || true
  done
  shopt -u nullglob
}

# --- gather inputs ----------------------------------------------------------

if (( ${#INPUT_ARGS[@]} > 0 )); then
  for path in "${INPUT_ARGS[@]}"; do
    if [[ -d "$path" ]]; then
      ss_collect_from_dir "$path"
    elif [[ -f "$path" ]]; then
      if ! ss_add_input "$path"; then
        echo "ERROR: not a supported video file: $path" >&2
        exit 1
      fi
    else
      echo "ERROR: not a file or directory: $path" >&2
      exit 1
    fi
  done
else
  ss_collect_from_dir "$(pwd)"
fi

# de-dupe
if (( ${#SS_INPUTS[@]} > 0 )); then
  mapfile -t SS_INPUTS < <(printf '%s\n' "${SS_INPUTS[@]}" | awk 'NF && !seen[$0]++')
fi

if (( ${#SS_INPUTS[@]} == 0 )); then
  echo "$(ss_ts) No input videos found."
  return_code=0
  # shellcheck disable=SC1091
  . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
  exit 0
fi

ss_pick_option_line() {
  if declare -F script_echo_option >/dev/null 2>&1; then
    script_echo_option "$1"
  else
    printf '%s\n' "$1"
  fi
}

ss_pick_files() {
  local i n answer sig
  local -a marks=() keep=()
  n=${#SS_INPUTS[@]}
  (( n <= 1 )) && return 0
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  # Start selected unless a Signal output already exists beside the source.
  for (( i = 0; i < n; i++ )); do
    sig="$(ss_signal_label "${SS_INPUTS[i]}")"
    if [[ -n "$sig" ]]; then
      marks[i]=0
    else
      marks[i]=1
    fi
  done
  while true; do
    ss_print_pick_table marks
    ss_question "Pick videos (type a row number to toggle; Done encodes the marked ones):"
    ss_pick_option_line "  [a] All (only files without a Signal output)"
    ss_pick_option_line "  [n] None"
    ss_pick_option_line "  [D] Done — encode marked (default)"
    ss_pick_option_line "  [q] Quit"
    echo
    if declare -F script_printf_prompt >/dev/null 2>&1; then
      script_printf_prompt "Choice: "
    else
      printf 'Choice: '
    fi
    read -r answer || answer=""
    answer="$(ss_choice "$answer")"
    case "$answer" in
      q) ss_quit ;;
      a)
        for (( i = 0; i < n; i++ )); do
          sig="$(ss_signal_label "${SS_INPUTS[i]}")"
          if [[ -n "$sig" ]]; then
            marks[i]=0
          else
            marks[i]=1
          fi
        done
        ;;
      n)
        for (( i = 0; i < n; i++ )); do marks[i]=0; done
        ;;
      d|'')
        break
        ;;
      *)
        if [[ "$answer" =~ ^[0-9]+$ ]] && (( answer >= 1 && answer <= n )); then
          i=$((answer - 1))
          if (( marks[i] )); then marks[i]=0; else marks[i]=1; fi
        else
          echo "$(ss_ts) Unknown choice: ${answer:-<enter>}."
        fi
        ;;
    esac
  done
  keep=()
  for (( i = 0; i < n; i++ )); do
    (( marks[i] )) && keep+=("${SS_INPUTS[i]}")
  done
  SS_INPUTS=("${keep[@]}")
  if (( ${#SS_INPUTS[@]} == 0 )); then
    echo "$(ss_ts) No videos selected."
    ss_quit
  fi
  echo "$(ss_ts) Will process ${#SS_INPUTS[@]} video(s)."
}

ss_pick_files

# --- global prompts ---------------------------------------------------------

APPLY_MODE=all   # all | per
if (( ! DO_YES )) && (( script_is_run_interactively )) && (( ${#SS_INPUTS[@]} > 1 )); then
  ss_question "How to choose encode settings?"
  ss_arrow_menu a \
    "a|Same answers for all files (default)" \
    "p|Ask per file" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    p) APPLY_MODE=per ;;
    q) ss_quit ;;
    *) APPLY_MODE=all ;;
  esac
fi

ss_ask_max_mb() {
  local custom
  if (( MAX_MB_FROM_CLI )) || (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  ss_question "Signal attachment size target? (limit is 200 MiB since mid-2026)"
  ss_arrow_menu 2 \
    "2|200 MiB — current Signal limit (default)" \
    "1|100 MiB — older/safer margin" \
    "c|Custom MiB" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    1) MAX_MB=100 ;;
    2|'') MAX_MB=200 ;;
    c)
      echo -n "$(ss_ts) Enter max MiB: "
      read -r custom || custom=""
      if [[ "$custom" =~ ^[1-9][0-9]*$ ]] && (( custom >= 1 && custom <= 2048 )); then
        MAX_MB="$custom"
      else
        echo "$(ss_ts) Invalid; keeping ${MAX_MB} MiB."
      fi
      ;;
    q) ss_quit ;;
    *) MAX_MB=200 ;;
  esac
  echo "$(ss_ts) Target max: ${MAX_MB} MiB"
}

ss_ask_max_mb

ss_suggest_res() {
  local h="$1"
  if (( h >= 1600 )); then echo 1080
  elif (( h >= 900 )); then echo 720
  else echo keep
  fi
}

ss_suggest_fps() {
  local fps_i
  fps_i="$(ss_fps_int "$1")"
  if (( fps_i >= 48 )); then echo 25
  else echo keep
  fi
}

ss_ask_resolution() {
  local h="$1" def sug
  if (( RES_FROM_CLI )); then
    RES_MODE="${RES_MODE:-keep}"
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    RES_MODE="${RES_MODE:-keep}"
    return 0
  fi
  sug="$(ss_suggest_res "$h")"
  def=k
  case "$sug" in
    1080) def=1 ;;
    720) def=7 ;;
    480) def=4 ;;
    *) def=k ;;
  esac
  ss_question "Resolution? (source height ${h}p; suggested: ${sug})"
  ss_arrow_menu "$def" \
    "k|Keep source resolution" \
    "1|1080p" \
    "7|720p" \
    "4|480p" \
    "u|4K (2160p) — only if shrinking bitrate, not upsizing" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    k|'') RES_MODE=keep ;;
    1) RES_MODE=1080 ;;
    7) RES_MODE=720 ;;
    4) RES_MODE=480 ;;
    u) RES_MODE=4k ;;
    q) ss_quit ;;
    *) RES_MODE=keep ;;
  esac
}

ss_ask_fps() {
  local fps="$1" sug def fps_i
  if (( FPS_FROM_CLI )); then
    FPS_MODE="${FPS_MODE:-keep}"
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    FPS_MODE="${FPS_MODE:-keep}"
    return 0
  fi
  sug="$(ss_suggest_fps "$fps")"
  fps_i="$(ss_fps_int "$fps")"
  def=k
  [[ "$sug" == "25" ]] && def=2
  ss_question "Frame rate? (source ~${fps_i} fps; suggested: ${sug})"
  ss_arrow_menu "$def" \
    "k|Keep source fps" \
    "2|25 fps" \
    "3|30 fps" \
    "5|50 fps" \
    "6|60 fps" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    k|'') FPS_MODE=keep ;;
    2) FPS_MODE=25 ;;
    3) FPS_MODE=30 ;;
    5) FPS_MODE=50 ;;
    6) FPS_MODE=60 ;;
    q) ss_quit ;;
    *) FPS_MODE=keep ;;
  esac
}

ss_ask_audio() {
  local has="$1"
  if (( AUDIO_FROM_CLI )); then
    AUDIO_MODE="${AUDIO_MODE:-keep}"
    return 0
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    AUDIO_MODE="${AUDIO_MODE:-keep}"
    return 0
  fi
  if (( ! has )); then
    AUDIO_MODE=remove
    echo "$(ss_ts) No audio track — nothing to keep."
    return 0
  fi
  ss_question "Audio?"
  ss_arrow_menu k \
    "k|Keep audio (default)" \
    "d|Downsample audio (AAC 64 kb/s)" \
    "r|Remove audio completely" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    k|'') AUDIO_MODE=keep ;;
    d) AUDIO_MODE=down ;;
    r) AUDIO_MODE=remove ;;
    q) ss_quit ;;
    *) AUDIO_MODE=keep ;;
  esac
}

ss_target_height() {
  case "$1" in
    keep) printf '%s\n' 0 ;;
    4k) printf '%s\n' 2160 ;;
    1080) printf '%s\n' 1080 ;;
    720) printf '%s\n' 720 ;;
    480) printf '%s\n' 480 ;;
    *) printf '%s\n' 0 ;;
  esac
}

ss_pick_encoder() {
  local want="$1" list
  list="$(ffmpeg -hide_banner -encoders 2>/dev/null || true)"
  case "$want" in
    nvenc)
      if grep -q 'h264_nvenc' <<<"$list"; then echo h264_nvenc; return 0; fi
      echo "ERROR: h264_nvenc not available in this ffmpeg." >&2
      exit 1
      ;;
    x264)
      echo libx264
      ;;
    auto|*)
      if grep -q 'h264_nvenc' <<<"$list"; then echo h264_nvenc
      else echo libx264
      fi
      ;;
  esac
}

ss_calc_video_kbps() {
  # args: duration_sec max_mib audio_kbps
  local dur="$1" max_mib="$2" audio_kbps="$3"
  local target_bits video_bps kbps
  # 200 MiB with ~4% margin
  target_bits="$(awk -v m="$max_mib" 'BEGIN { printf "%.0f", m*1024*1024*8*0.96 }')"
  video_bps="$(awk -v bits="$target_bits" -v d="$dur" -v a="$audio_kbps" 'BEGIN {
    if (d < 0.5) d = 0.5
    v = (bits / d) - (a * 1000)
    if (v < 80000) v = 80000
    printf "%.0f", v
  }')"
  kbps=$(( video_bps / 1000 ))
  (( kbps < 80 )) && kbps=80
  printf '%s\n' "$kbps"
}

ss_output_path() {
  local src="$1" dir base stem
  dir="$(dirname -- "$src")"
  base="${src##*/}"
  stem="${base%.*}"
  # strip prior _signalNN suffix
  stem="${stem%_signal*}"
  printf '%s/%s_signal%s.mp4' "$dir" "$stem" "$MAX_MB"
}

ss_build_vf() {
  local src_h="$1" tgt_h fps_mode
  local -a filters=()
  tgt_h="$(ss_target_height "$RES_MODE")"
  if (( tgt_h > 0 )) && (( src_h > 0 )) && (( tgt_h < src_h )); then
    filters+=("scale=-2:${tgt_h}")
  fi
  case "$FPS_MODE" in
    25|30|50|60) filters+=("fps=${FPS_MODE}") ;;
  esac
  if (( ${#filters[@]} == 0 )); then
    printf '\n'
  else
    local IFS=,
    printf '%s\n' "${filters[*]}"
  fi
}

ss_nvenc_driver_hint() {
  echo "$(ss_ts) GPU encode (h264_nvenc) failed." >&2
  echo "$(ss_ts) This ffmpeg wants a newer NVENC API than the driver provides (driver 610.00 or newer for API 13.1)." >&2
}

# 0 = ask on the next GPU failure. 1 = later files stay on libx264.
SS_CPU_AFTER_GPU=0

ss_offer_cpu_after_gpu() {
  local answer
  if (( SS_CPU_AFTER_GPU )); then
    return 0
  fi
  ss_nvenc_driver_hint
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    echo "$(ss_ts) Switching to CPU encoding (libx264)." >&2
    SS_CPU_AFTER_GPU=1
    ENCODER=x264
    return 0
  fi
  ss_question "GPU encode failed. Switch to CPU encoding (libx264)?"
  ss_arrow_menu a \
    "a|Yes — this file and the rest (default)" \
    "y|Yes — this file only" \
    "n|No — leave this file failed" \
    "q|Quit"
  answer="$(ss_choice "$REPLY")"
  case "$answer" in
    a|'')
      SS_CPU_AFTER_GPU=1
      ENCODER=x264
      echo "$(ss_ts) Later files will use libx264." >&2
      return 0
      ;;
    y)
      return 0
      ;;
    q) ss_quit ;;
    *)
      return 1
      ;;
  esac
}

ss_ffmpeg_encode() {
  local src="$1" out="$2" enc="$3" vf="$4" v_kbps="$5"
  local -a ff=(ffmpeg -y -hide_banner -loglevel error -stats -i "$src")

  if [[ -n "$vf" ]]; then
    ff+=(-vf "$vf")
  fi
  case "$enc" in
    h264_nvenc)
      ff+=(-c:v h264_nvenc -preset p4 -rc vbr -b:v "${v_kbps}k" -maxrate "${v_kbps}k" -bufsize "$((v_kbps * 2))k" -pix_fmt yuv420p)
      ;;
    *)
      ff+=(-c:v libx264 -preset medium -b:v "${v_kbps}k" -maxrate "${v_kbps}k" -bufsize "$((v_kbps * 2))k" -pix_fmt yuv420p)
      ;;
  esac
  case "$AUDIO_MODE" in
    remove) ff+=(-an) ;;
    down) ff+=(-c:a aac -b:a 64k -ac 2) ;;
    keep|*) ff+=(-c:a aac -b:a 128k -ac 2) ;;
  esac
  ff+=(-movflags +faststart -- "$out")
  "${ff[@]}"
}

ss_encode_one() {
  local src="$1" out enc vf audio_kbps=0 v_kbps

  out="$(ss_output_path "$src")"
  enc="$(ss_pick_encoder "$ENCODER")"
  vf="$(ss_build_vf "$P_H")"

  case "$AUDIO_MODE" in
    remove) audio_kbps=0 ;;
    down) audio_kbps=64 ;;
    keep|*) audio_kbps=128 ;;
  esac
  if (( ! P_HAS_AUDIO )); then
    AUDIO_MODE=remove
    audio_kbps=0
  fi

  v_kbps="$(ss_calc_video_kbps "$P_DUR" "$MAX_MB" "$audio_kbps")"

  echo "$(ss_ts) Source: ${src##*/}"
  echo "$(ss_ts)   $(ss_fmt_bytes "$P_BYTES")  ${P_W}x${P_H}  ~$(ss_fps_int "$P_FPS") fps  $(ss_fmt_seconds "$P_DUR")  audio=$( ((P_HAS_AUDIO)) && echo yes || echo no )"
  echo "$(ss_ts) Output: ${out##*/}"
  echo "$(ss_ts)   target ≤ ${MAX_MB} MiB  video ~${v_kbps} kb/s  audio=${AUDIO_MODE}  encoder=${enc}  res=${RES_MODE}  fps=${FPS_MODE}"

  echo "$(ss_ts) Encoding..."
  if ! ss_ffmpeg_encode "$src" "$out" "$enc" "$vf" "$v_kbps"; then
    rm -f -- "$out" 2>/dev/null || true
    if [[ "$enc" == h264_nvenc ]] && ss_offer_cpu_after_gpu; then
      enc=libx264
      echo "$(ss_ts) Encoding with libx264..." >&2
      if ! ss_ffmpeg_encode "$src" "$out" "$enc" "$vf" "$v_kbps"; then
        echo "$(ss_ts) ERROR: encode failed for ${src##*/}" >&2
        rm -f -- "$out" 2>/dev/null || true
        return 1
      fi
    else
      echo "$(ss_ts) ERROR: encode failed for ${src##*/}" >&2
      return 1
    fi
  fi

  local out_b
  out_b="$(ss_bytes "$out")"
  echo "$(ss_ts) Done: $(ss_fmt_bytes "$out_b") → $out"
  if (( out_b > MAX_MB * 1024 * 1024 )); then
    echo "$(ss_ts) WARNING: output is still over ${MAX_MB} MiB. Re-run with lower resolution/fps or remove audio." >&2
  fi
  return 0
}

ss_confirm_file() {
  local src="$1"
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  # Files were already chosen in the pick list; shared settings mean encode all.
  if [[ "${APPLY_MODE:-all}" == all ]]; then
    return 0
  fi
  ss_question "Encode this file with the settings above?"
  ss_arrow_menu y \
    "y|Yes — encode (default)" \
    "n|Skip this file" \
    "q|Quit"
  case "$(ss_choice "$REPLY")" in
    n) return 1 ;;
    q) ss_quit ;;
    *) return 0 ;;
  esac
}

# --- process ----------------------------------------------------------------

DONE=0
SKIP=0
FAIL=0
ALREADY=0

CLI_RES="${RES_MODE:-}"
CLI_FPS="${FPS_MODE:-}"
CLI_AUDIO="${AUDIO_MODE:-}"

# Ask shared settings once when APPLY_MODE=all (probe first file for suggestions).
if [[ "$APPLY_MODE" == all ]]; then
  ss_probe_file "${SS_INPUTS[0]}"
  ss_ask_resolution "$P_H"
  ss_ask_fps "$P_FPS"
  ss_ask_audio "$P_HAS_AUDIO"
  ALL_RES="${RES_MODE:-keep}"
  ALL_FPS="${FPS_MODE:-keep}"
  ALL_AUDIO="${AUDIO_MODE:-keep}"
else
  ALL_RES=""
  ALL_FPS=""
  ALL_AUDIO=""
fi

for src in "${SS_INPUTS[@]}"; do
  echo
  ss_probe_file "$src"
  echo "$(ss_ts) === ${src##*/} ===  $(ss_fmt_bytes "$P_BYTES")"
  limit_b=$(( MAX_MB * 1024 * 1024 ))

  if [[ "$APPLY_MODE" == all ]]; then
    RES_MODE="$ALL_RES"
    FPS_MODE="$ALL_FPS"
    AUDIO_MODE="$ALL_AUDIO"
  else
    if (( RES_FROM_CLI )); then RES_MODE="$CLI_RES"; else RES_MODE=""; fi
    if (( FPS_FROM_CLI )); then FPS_MODE="$CLI_FPS"; else FPS_MODE=""; fi
    if (( AUDIO_FROM_CLI )); then AUDIO_MODE="$CLI_AUDIO"; else AUDIO_MODE=""; fi
    ss_ask_resolution "$P_H"
    ss_ask_fps "$P_FPS"
    ss_ask_audio "$P_HAS_AUDIO"
    RES_MODE="${RES_MODE:-keep}"
    FPS_MODE="${FPS_MODE:-keep}"
    AUDIO_MODE="${AUDIO_MODE:-keep}"
  fi

  if (( P_BYTES > 0 && P_BYTES <= limit_b )); then
    if (( DO_YES )) || (( ! script_is_run_interactively )); then
      echo "$(ss_ts) Already ≤ ${MAX_MB} MiB ($(ss_fmt_bytes "$P_BYTES")) — skip."
      ALREADY=$((ALREADY + 1))
      continue
    fi
    ss_question "File is already ≤ ${MAX_MB} MiB ($(ss_fmt_bytes "$P_BYTES")). Encode anyway?"
    ss_arrow_menu n \
      "n|Skip — already small enough (default)" \
      "y|Encode anyway" \
      "q|Quit"
    case "$(ss_choice "$REPLY")" in
      y) ;;
      q) ss_quit ;;
      *)
        SKIP=$((SKIP + 1))
        continue
        ;;
    esac
  fi

  if ! ss_confirm_file "$src"; then
    SKIP=$((SKIP + 1))
    echo "$(ss_ts) Skipped."
    continue
  fi

  if ss_encode_one "$src"; then
    DONE=$((DONE + 1))
  else
    FAIL=$((FAIL + 1))
  fi
done

echo
echo "$(ss_ts) === Summary ==="
echo "$(ss_ts) Encoded: ${DONE}   skipped: ${SKIP}   already small: ${ALREADY}   failed: ${FAIL}"
echo "$(ss_ts) Target max: ${MAX_MB} MiB"

if (( FAIL > 0 )); then
  return_code=1
else
  return_code=0
fi

# shellcheck disable=SC1091
. "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
exit "$return_code"
