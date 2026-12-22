#!/usr/bin/env bash
# v. 20261222.161833 - print the current directory in a box above the AV menu
# v. 20261219.214303 - if a menu script is not executable, say so and suggest chmod +x
# v. 20261219.200742 - after a launched script finishes, return to the same AV menu row
#   (menu redraw speed lives in _script_header.sh)
# v. 20261219.200112 - menu blurbs, ? runs --help and returns to the same row; two-char tags
# v. 20261209.171902 - trap INT/TERM to restore TTY after Ctrl-C in arrow menu
# v. 20261116.161500 - Up/Down arrow menu (shared script_arrow_menu); drop dialog
# v. 20261116.112100 - dialog --menu when dialog is installed (arrows + tags); key menu fallback
# v. 20261115.184800 - keys 10+: letter suffix (v9 then va, vb…); always two chars
# v. 20261115.184700 - column gap: pad left to content width + two spaces before |
# v. 20261115.184500 - key echo: read -s so terminal does not double each letter
# v. 20261115.184300 - column gutter ' | ' between left and right
# v. 20261115.184200 - keys a1..aN / v1..vN / m1.. / t1..; two-column; no default
# v. 20261115.184000 - two-column menu (Audio/Video | rest); no default selection
# v. 20261115.183600 - AV menu: list audio/media/video scripts; single-key pick, no Enter
#
# 2026.12.22 - v. 0.6.3 - Print the current directory in a boxes frame above the AV menu,
#   each time the menu is shown. Without boxes, print the same line without a frame.
# 2026.12.19 - v. 0.6.2 - If a chosen script is not executable, stay in the menu and
#   print the chmod +x command instead of only the shell Permission denied line.
# 2026.12.19 - v. 0.6.1 - After a launched script finishes, reopen the menu on the same
#   row (script name). av.sh stays running instead of replacing itself with exec.
# 2026.12.19 - v. 0.6.0 - Show a short blurb beside each script; [?] runs that script
#   with --help and returns to the same menu row. Two-char tags (t4/…) select the row.
# 2026.12.09 - v. 0.5.1 - Restore cursor/echo on Ctrl-C (av.sh does not source the full
#   header INT trap; shared script_arrow_menu also restores, this is a safety net).
# 2026.11.16 - v. 0.5.0 - Prefer shared script_arrow_menu (Up/Down + Enter; tags a1/v2/…).
#   No dialog(1). Typed two-column key menu remains the non-TTY / missing-helper fallback.
# 2026.11.16 - v. 0.4.0 - when dialog(1) is installed and stdin/stdout are a TTY, use dialog
#   --menu (arrows + Enter; tags a1/v2/…); Esc/Cancel quits. Otherwise keep the typed-key menu.
# 2026.11.15 - v. 0.3.4 - after 9 use a,b,c… (skip q); drop two-digit keys / digit timeout
# 2026.11.15 - v. 0.3.3 - only two spaces before | (drop wide fixed AV_COL_WIDTH padding)
# 2026.11.15 - v. 0.3.2 - silent read + one printf per key (was printing vv for one v)
# 2026.11.15 - v. 0.3.1 - print ' | ' between left and right columns
# 2026.11.15 - v. 0.3.0 - audio a1..aN, video v1..vN, media m1.., tools t1..; typed keys, no Enter
# 2026.11.15 - v. 0.2.0 - two columns: left Audio+Video, right Media/PAR2/rename + Tools; no default
# 2026.11.15 - v. 0.1.0 - initial: scan sibling bin for audio/media/video/par2/ffmpeg/rename; letter keys (skip q = quit)
#
# av.sh
#
# Short launcher: show audio / media / video tools beside this script and run one.
# Above the menu, print the current directory in a box.
# TTY + shared arrow menu: Up/Down + Enter (tags a1/v2/…); [?] shows --help for
# the highlighted row and returns there. After a launched script finishes, the
# menu returns to that same row. Otherwise typed two-char keys, no Enter.
# [q] quits. Typed [?] then a tag shows that script's --help.
#

set -o nounset
set -o pipefail

SCRIPT_VERSION="0.6.3"

# Print the directory av.sh was started in, above the menu.
av_print_current_directory() {
  local line
  line="Current directory: $(pwd)"
  if type -fP boxes >/dev/null 2>&1; then
    if printf '%s\n' "$line" | boxes -d ada-box; then
      printf '\n'
      return 0
    fi
  fi
  printf '%s\n\n' "$line"
}

# av.sh only loads the arrow-menu helpers (not the full header), so install a local
# safety net for Ctrl-C leaving stty -echo / hidden cursor behind.
av_tty_cleanup() {
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  else
    stty sane 2>/dev/null || true
    printf '\033[?25h' 2>/dev/null || true
  fi
}
trap 'av_tty_cleanup; exit 130' INT
trap 'av_tty_cleanup; exit 143' TERM

# 1..9 → digit; 10+ → a,b,c… (q skipped so it never looks like quit).
AV_LETTER_SUFFIXES="abcdefghijklmnoprstuvwxyz"

av_script_dir() {
  local src="${BASH_SOURCE[0]}"
  local dir

  dir="$(cd "$(dirname "$src")" && pwd -P)"
  printf '%s' "$dir"
}

# Load only the shared colors/arrow-menu block from _script_header.sh (not the full header:
# banners, LC_ALL=C, INT trap, apt prompts). Same approach as rename.sh.
av_load_script_arrow_menu() {
  local live_dir="${1-}" hdr="" dir="" block=""

  declare -F script_arrow_menu >/dev/null 2>&1 && return 0
  for dir in "$live_dir" "${profile_location_dir:-$HOME}/bin" "$HOME/bin" "/root/bin"; do
    [[ -n "$dir" && -f "$dir/_script_header.sh" ]] || continue
    hdr="$dir/_script_header.sh"
    break
  done
  [[ -n "$hdr" ]] || return 1
  block="$(sed -n '/^# Shared terminal colors for interactive/,/^# Ask once\./p' "$hdr" 2>/dev/null || true)"
  [[ "$block" == *'script_arrow_menu()'* ]] || return 1
  # shellcheck disable=SC1090
  eval "$block"
  declare -F script_arrow_menu >/dev/null 2>&1
}

# Append basename to nameref array if file exists and is not already listed.
av_add_if_present() {
  local -n _arr=$1
  local path="$2"
  local base already

  [[ -f "$path" && -r "$path" ]] || return 0
  base="$(basename "$path")"
  [[ "$base" == "av.sh" ]] && return 0
  for already in "${_arr[@]+"${_arr[@]}"}"; do
    [[ "$already" == "$base" ]] && return 0
  done
  _arr+=("$base")
}

av_sort_inplace() {
  local -n _arr=$1
  ((${#_arr[@]})) || return 0
  mapfile -t _arr < <(printf '%s\n' "${_arr[@]}" | LC_ALL=C sort)
}

# Collect matching .sh basenames from DIR into group arrays (namerefs).
av_collect() {
  local dir="$1"
  local -n _audio=$2
  local -n _media=$3
  local -n _video=$4
  local -n _tools=$5
  local f base

  _audio=()
  _media=()
  _video=()
  _tools=()

  shopt -s nullglob
  for f in "$dir"/audio-pgm-*.sh; do
    av_add_if_present _audio "$f"
  done
  for f in "$dir"/media-pgm-*.sh; do
    av_add_if_present _media "$f"
  done
  av_add_if_present _media "$dir/rename.sh"
  for f in "$dir"/par2-*.sh; do
    av_add_if_present _media "$f"
  done
  for f in "$dir"/video-pgm-*.sh; do
    base="$(basename "$f")"
    case "$base" in
      video-pgm-install-*|video-pgm-update-*)
        av_add_if_present _tools "$f"
        ;;
      *)
        av_add_if_present _video "$f"
        ;;
    esac
  done
  for f in "$dir"/ffmpeg-*.sh; do
    av_add_if_present _tools "$f"
  done
  shopt -u nullglob

  av_sort_inplace _audio
  av_sort_inplace _media
  av_sort_inplace _video
  av_sort_inplace _tools
}

# Short one-line purpose for NAME. Prefer a known blurb; else the script header.
av_script_blurb() {
  local name="$1"
  local dir="${2:-}"
  local path="" line="" text="" started=0

  case "$name" in
    audio-pgm-loudness.sh) printf '%s' "Scan loudness and optionally loudnorm-normalize"; return 0 ;;
    audio-pgm-speed-loudness.sh) printf '%s' "Speed up speech, speechnorm, write mono audio"; return 0 ;;
    audio-pgm-swap-audio-undo.sh) printf '%s' "Put originals back after audio-pgm-swap-audio.sh"; return 0 ;;
    audio-pgm-swap-audio.sh) printf '%s' "Reorder audio tracks inside a video"; return 0 ;;
    video-pgm-copy-gopro-metadata.sh) printf '%s' "Restore GoPro / GPS metadata after processing"; return 0 ;;
    video-pgm-create-map-video-from-gpx.sh) printf '%s' "Make a moving-map video from a dashcam GPX"; return 0 ;;
    video-pgm-dashcam-pip.sh) printf '%s' "Put rear dashcam picture in a corner of the front"; return 0 ;;
    video-pgm-geotag-missing-media.sh) printf '%s' "Find missing GPS and fill it from GPX/TCX tracks"; return 0 ;;
    video-pgm-gopro-to-gpx.sh) printf '%s' "Save the GoPro GPS track as a .gpx file"; return 0 ;;
    video-pgm-gpx-clean.sh) printf '%s' "Clean a noisy GPX track"; return 0 ;;
    video-pgm-merge-and-make-gpx.sh) printf '%s' "Merge GoPro chapter MP4s and write GPX"; return 0 ;;
    video-pgm-play-terminal.sh) printf '%s' "Play one media file in the terminal"; return 0 ;;
    video-pgm-set-camera-metadata.sh) printf '%s' "Embed camera Make / Model / Comment"; return 0 ;;
    video-pgm-signal-shrink.sh) printf '%s' "Shrink video to fit Signal's send limit"; return 0 ;;
    video-pgm-timelapse.sh) printf '%s' "Make a faster viewing copy of a video"; return 0 ;;
    media-pgm-fix-dates.sh) printf '%s' "Align file times, CreateDate, and name dates"; return 0 ;;
    par2-hash-pgm-create.sh) printf '%s' "Create PAR2 and a hash file for the tree"; return 0 ;;
    par2-pgm-check.sh) printf '%s' "Verify a PAR2 set and detect misnamed files"; return 0 ;;
    rename.sh) printf '%s' "Interactive media/checksum renamer"; return 0 ;;
    ffmpeg-install.sh) printf '%s' "Install or update ffmpeg"; return 0 ;;
    ffmpeg-voice.sh) printf '%s' "Rename voice files, make FLAC, optional transcript"; return 0 ;;
    video-pgm-install-exiftool.sh) printf '%s' "Install the latest ExifTool"; return 0 ;;
    video-pgm-install-mp4_merge.sh) printf '%s' "Install the latest gyroflow mp4_merge"; return 0 ;;
    video-pgm-update-yt-dlp.sh) printf '%s' "Update yt-dlp under /usr/local/bin"; return 0 ;;
  esac

  [[ -n "$dir" ]] && path="${dir}/${name}"
  [[ -n "$path" && -r "$path" ]] || { printf '%s' "see --help"; return 0; }

  while IFS= read -r line || [[ -n "$line" ]]; do
    if (( ! started )); then
      [[ "$line" == "# ${name}" ]] && started=1
      continue
    fi
    [[ "$line" == "#"* ]] || break
    line="${line#\#}"
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" ]] && { [[ -n "$text" ]] && break; continue; }
    [[ "$line" == "$name" ]] && continue
    text+="${text:+ }${line}"
    [[ "$text" == *.* ]] && break
  done < "$path"

  text="${text%%.*}"
  text="${text%"${text##*[![:space:]]}"}"
  if [[ -z "$text" ]]; then
    printf '%s' "see --help"
  else
    printf '%s' "$text"
  fi
}

av_flush_stdin() {
  local discard drained=0 max_drain=256
  [[ -t 0 ]] || return 0
  while (( drained < max_drain )) && IFS= read -r -t 0.02 -n 1 discard; do
    ((++drained))
  done
}

# 1-based index → one-char suffix: 1..9 or a,b,c… (sets av_suffix_out).
av_index_suffix() {
  local n="$1"
  local li

  av_suffix_out=""
  if (( n >= 1 && n <= 9 )); then
    av_suffix_out="$n"
    return 0
  fi
  if (( n >= 10 )); then
    li=$(( n - 10 ))
    if (( li < ${#AV_LETTER_SUFFIXES} )); then
      av_suffix_out="${AV_LETTER_SUFFIXES:li:1}"
      return 0
    fi
  fi
  return 1
}

# True when the shared Up/Down menu can run on this TTY.
av_have_arrow_menu() {
  [[ -t 0 && -t 1 ]] || return 1
  declare -F script_arrow_menu >/dev/null 2>&1
}

# Register ITEM under PREFIX + suffix for 1-based N. Sets av_cell_out.
# Fills key_to_script and appends key|label to av_arrow_opts.
av_item_cell() {
  local prefix="$1"
  local n="$2"
  local name="$3"
  local key label section blurb pad=0

  if ! av_index_suffix "$n"; then
    av_cell_out="  (!) skip $name"
    return 1
  fi
  key="${prefix}${av_suffix_out}"
  key_to_script[$key]="$name"
  case "$prefix" in
    a) section="Audio" ;;
    v) section="Video" ;;
    m) section="Media" ;;
    t) section="Tools" ;;
    *) section="" ;;
  esac
  blurb="$(av_script_blurb "$name" "${av_menu_dir:-}")"
  pad=$(( av_name_width - ${#name} ))
  (( pad < 0 )) && pad=0
  if [[ -n "$section" ]]; then
    label="$(printf '%-5s  %s%*s  %s' "$section" "$name" "$pad" '' "$blurb")"
  else
    label="$(printf '%s%*s  %s' "$name" "$pad" '' "$blurb")"
  fi
  av_arrow_opts+=("${key}|${label}")
  av_cell_out="$(printf '  [%s] %s%*s  %s' "$key" "$name" "$pad" '' "$blurb")"
}

# Longest listed basename, used to line up blurbs.
av_set_name_width() {
  local name
  av_name_width=0
  for name in "$@"; do
    (( ${#name} > av_name_width )) && av_name_width=${#name}
  done
}

# Print one column with blurbs (typed-key fallback). Two columns cannot fit the
# descriptions on a normal terminal, so the typed menu uses the same rows as arrows.
av_print_described_list() {
  local -n _la=$1
  local -n _lv=$2
  local -n _rm=$3
  local -n _rt=$4
  local name n

  if ((${#_la[@]})); then
    printf '  Audio\n'
    n=1
    for name in "${_la[@]}"; do
      av_item_cell a "$n" "$name"
      printf '%s\n' "$av_cell_out"
      ((++n))
    done
  fi
  if ((${#_lv[@]})); then
    ((${#_la[@]})) && printf '\n'
    printf '  Video\n'
    n=1
    for name in "${_lv[@]}"; do
      av_item_cell v "$n" "$name"
      printf '%s\n' "$av_cell_out"
      ((++n))
    done
  fi
  if ((${#_rm[@]})); then
    printf '\n  Media / rename / PAR2\n'
    n=1
    for name in "${_rm[@]}"; do
      av_item_cell m "$n" "$name"
      printf '%s\n' "$av_cell_out"
      ((++n))
    done
  fi
  if ((${#_rt[@]})); then
    printf '\n  Tools / install\n'
    n=1
    for name in "${_rt[@]}"; do
      av_item_cell t "$n" "$name"
      printf '%s\n' "$av_cell_out"
      ((++n))
    done
  fi
}

# Register all scripts into key_to_script + av_arrow_opts (no column print).
av_register_all() {
  local -n _la=$1
  local -n _lv=$2
  local -n _rm=$3
  local -n _rt=$4
  local name n

  if ((${#_la[@]})); then
    n=1
    for name in "${_la[@]}"; do
      av_item_cell a "$n" "$name" || true
      ((++n))
    done
  fi
  if ((${#_lv[@]})); then
    n=1
    for name in "${_lv[@]}"; do
      av_item_cell v "$n" "$name" || true
      ((++n))
    done
  fi
  if ((${#_rm[@]})); then
    n=1
    for name in "${_rm[@]}"; do
      av_item_cell m "$n" "$name" || true
      ((++n))
    done
  fi
  if ((${#_rt[@]})); then
    n=1
    for name in "${_rt[@]}"; do
      av_item_cell t "$n" "$name" || true
      ((++n))
    done
  fi
}

# Read one key silently, then echo it once (avoids "vv" from tty echo + printf).
av_read_char() {
  local __var="$1"
  IFS= read -r -s -n 1 "$__var"
}

# Read a menu choice with no Enter and no default.
# Sets av_choice_key (e.g. a1, va, q, ?a1) or returns 1 if incomplete/invalid start.
av_read_choice() {
  local c d1 help=0
  av_choice_key=""

  av_read_char c || c=
  [[ -z "$c" || "$c" == $'\n' || "$c" == $'\r' ]] && return 1
  c="${c,,}"
  printf '%s' "$c"

  if [[ "$c" == '?' ]]; then
    help=1
    av_read_char c || c=
    [[ -z "$c" || "$c" == $'\n' || "$c" == $'\r' ]] && return 1
    c="${c,,}"
    printf '%s' "$c"
  fi

  case "$c" in
    q)
      av_choice_key=q
      (( help )) && av_choice_key='?q'
      return 0
      ;;
    a|v|m|t)
      av_read_char d1 || d1=
      if [[ -z "$d1" || "$d1" == $'\n' || "$d1" == $'\r' ]]; then
        return 1
      fi
      d1="${d1,,}"
      # 1..9 or letter suffix (a..z except bare quit is only single q).
      if [[ ! "$d1" =~ ^[1-9a-z]$ ]]; then
        printf '%s' "$d1"
        return 1
      fi
      printf '%s' "$d1"
      av_choice_key="${c}${d1}"
      (( help )) && av_choice_key="?${av_choice_key}"
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Shared Up/Down menu. Sets av_choice_key. Empty default = no preferred row mark;
# Enter still accepts the highlighted row. START_KEY restores highlight after --help.
av_arrow_choice() {
  local start_key="${1:-}"
  av_choice_key=""
  ((${#av_arrow_opts[@]} >= 1)) || return 1
  SCRIPT_ARROW_MENU_START_KEY="$start_key"
  SCRIPT_ARROW_MENU_RETURN_KEYS='?'
  script_arrow_menu "" "${av_arrow_opts[@]}" "q|Quit"
  unset SCRIPT_ARROW_MENU_START_KEY SCRIPT_ARROW_MENU_RETURN_KEYS
  av_choice_key="${REPLY:-}"
  [[ -n "$av_choice_key" ]] || return 1
  return 0
}

# 0 when PATH can be executed. Otherwise print the missing execute bit and the fix.
av_suggest_chmod_if_needed() {
  local path="$1"
  if [[ ! -e "$path" ]]; then
    printf 'Missing: %s\n' "$path" >&2
    return 1
  fi
  if [[ ! -x "$path" ]]; then
    printf 'Not executable: %s\n' "$path" >&2
    printf 'Fix: chmod +x %s\n' "$path" >&2
    return 1
  fi
  return 0
}

# Run NAME as a child so av.sh can reopen the menu on the same row afterwards.
# Ctrl-C stops the child; av.sh restores the TTY and returns to the menu.
av_run_chosen() {
  local dir="$1"
  local name="$2"
  local rc=0
  shift 2

  trap 'av_tty_cleanup' INT
  "$dir/$name" "$@"
  rc=$?
  trap 'av_tty_cleanup; exit 130' INT
  av_tty_cleanup
  if (( rc == 126 )); then
    printf 'Permission denied: %s\n' "$dir/$name" >&2
    printf 'Fix: chmod +x %s\n' "$dir/$name" >&2
  fi
  return "$rc"
}

# Show NAME --help, wait for a key, then return to the menu.
av_show_help_and_wait() {
  local dir="$1"
  local name="$2"
  local discard=""

  printf '\n=== %s --help ===\n' "$name"
  if [[ "$name" == "av.sh" ]]; then
    show_help
  elif [[ -f "$dir/$name" ]]; then
    if av_suggest_chmod_if_needed "$dir/$name"; then
      "$dir/$name" --help || true
    fi
  else
    printf 'Missing: %s\n' "$dir/$name" >&2
  fi
  printf '\nPress any key to return to the AV menu...'
  if [[ -t 0 ]]; then
    IFS= read -r -s -n 1 discard || true
  fi
  printf '\n'
}

show_help() {
  cat <<EOF
Usage: $(basename "$0") [-h|--help] [-v|--version] [--] [ARGS...]

List audio / media / video scripts next to this file and run one.

Above the menu, the current directory is printed in a box. If boxes is not
installed, that line is printed without a frame. The directory is printed
again each time the menu is shown.

On a TTY with the shared arrow menu (_script_header.sh):
  Up/Down + Enter to run; tags a1/v2/t4/…; [?] --help for the highlighted row;
  [q] Quit. After --help, any key returns to the same row.
  After a launched script finishes, the menu returns to that same row.

Otherwise typed keys (no Enter, no default) — two chars after the section letter:
  a1..a9, aa..   audio
  v1..v9, va..   video
  m1..m9, ma..   media / rename / PAR2
  t1..t9, ta..   tools / install
  ?a1 / ?t4      show that script's --help, then return to the menu
  q              quit

Any ARGS after the menu options are forwarded to the chosen script.
EOF
}

main() {
  local dir chosen use_arrows=0 rc=0
  local -a audio_scripts media_scripts video_scripts tool_scripts
  local -a forward=()

  declare -gA key_to_script=()
  declare -ga av_arrow_opts=()
  declare -g av_menu_dir=""
  declare -g av_name_width=0
  declare -g av_menu_start=""

  while (($#)); do
    case "$1" in
      -h|--help)
        show_help
        exit 0
        ;;
      -v|--version)
        printf '%s\n' "$SCRIPT_VERSION"
        exit 0
        ;;
      --)
        shift
        forward+=("$@")
        break
        ;;
      -*)
        printf 'Unknown option: %s (try --help)\n' "$1" >&2
        exit 2
        ;;
      *)
        forward+=("$@")
        break
        ;;
    esac
    shift
  done

  dir="$(av_script_dir)"
  av_menu_dir="$dir"
  av_load_script_arrow_menu "$dir" || true
  if [[ -t 1 ]] && declare -F script_colors_init >/dev/null 2>&1; then
    SCRIPT_USE_COLORS=1
    script_colors_init
  fi

  av_collect "$dir" audio_scripts media_scripts video_scripts tool_scripts

  if ((${#audio_scripts[@]} + ${#media_scripts[@]} + ${#video_scripts[@]} + ${#tool_scripts[@]} == 0)); then
    printf 'No audio/media/video scripts found in %s\n' "$dir" >&2
    exit 1
  fi

  av_have_arrow_menu && use_arrows=1

  av_build_menu_maps() {
    key_to_script=()
    av_arrow_opts=()
    av_set_name_width "${audio_scripts[@]+"${audio_scripts[@]}"}" \
      "${video_scripts[@]+"${video_scripts[@]}"}" \
      "${media_scripts[@]+"${media_scripts[@]}"}" \
      "${tool_scripts[@]+"${tool_scripts[@]}"}"
    if (( use_arrows )); then
      av_register_all audio_scripts video_scripts media_scripts tool_scripts
    else
      av_print_current_directory
      printf '=== AV menu ============================================================\n'
      av_print_described_list audio_scripts video_scripts media_scripts tool_scripts
      printf '\n  [q] quit   [?] then a tag for --help   (type a1 / v3 / va / m1 / t2 / q)\n'
      printf '======================================================================\n'
    fi
  }

  av_build_menu_maps

  while true; do
    if (( use_arrows )); then
      av_print_current_directory
      printf 'AV menu — Up/Down move · Enter run · ? help · [q] Quit\n'
      if ! av_arrow_choice "$av_menu_start"; then
        printf 'Arrow menu failed — falling back to typed keys.\n' >&2
        use_arrows=0
        av_build_menu_maps
        continue
      fi
    else
      av_flush_stdin
      printf '(%s) key (no default): ' "$(date '+%Y.%m.%d %H:%M:%S')"
      if ! av_read_choice; then
        printf '\n'
        printf 'Need a key like a1, v2, va, m1, t1, ?t4, or q — no default.\n'
        continue
      fi
      printf '\n'
    fi

    if [[ "$av_choice_key" == q ]]; then
      exit 0
    fi

    if [[ "$av_choice_key" == '?' ]]; then
      av_menu_start="${SCRIPT_ARROW_MENU_LAST_KEY:-}"
      if [[ "$av_menu_start" == q || -z "$av_menu_start" ]]; then
        av_show_help_and_wait "$dir" "av.sh"
      else
        chosen="${key_to_script[$av_menu_start]:-}"
        if [[ -n "$chosen" ]]; then
          av_show_help_and_wait "$dir" "$chosen"
        else
          av_show_help_and_wait "$dir" "av.sh"
        fi
      fi
      (( use_arrows )) || av_build_menu_maps
      continue
    fi

    if [[ "$av_choice_key" == '?'* ]]; then
      av_menu_start="${av_choice_key#\?}"
      if [[ "$av_menu_start" == q ]]; then
        av_show_help_and_wait "$dir" "av.sh"
        continue
      fi
      chosen="${key_to_script[$av_menu_start]:-}"
      if [[ -z "$chosen" ]]; then
        printf 'No script on [%s] — try again (no default).\n' "$av_menu_start"
        continue
      fi
      av_show_help_and_wait "$dir" "$chosen"
      (( use_arrows )) || av_build_menu_maps
      continue
    fi

    av_menu_start="$av_choice_key"
    chosen="${key_to_script[$av_choice_key]:-}"
    if [[ -z "$chosen" ]]; then
      printf 'No script on [%s] — try again (no default).\n' "$av_choice_key"
      continue
    fi
    if ! av_suggest_chmod_if_needed "$dir/$chosen"; then
      (( use_arrows )) || av_build_menu_maps
      continue
    fi
    printf 'Running: %s\n' "$chosen"
    av_run_chosen "$dir" "$chosen" "${forward[@]+"${forward[@]}"}"
    rc=$?
    printf '\nFinished: %s (exit %s)\n' "$chosen" "$rc"
    (( use_arrows )) || av_build_menu_maps
  done
}

main "$@"
