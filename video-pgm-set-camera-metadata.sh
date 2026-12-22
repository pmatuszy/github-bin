#!/bin/bash
# v. 20261222.155300 - camera profile menu: Samsung models are in "Samsung (submenu)"
# v. 20261220.101906 - [c] on the camera profile question also skips later files with the same Current
# v. 20261220.101524 - [c] skips this file and later files with the same Current until the end of the run
# v. 20261219.231000 - [s] remembers every Current Make/Model/Comment answered for the rest of the run
# v. 20261219.230321 - Current/Proposed title row is separated by dashes; titles are coloured when colours are on
# v. 20261219.225605 - Current/Proposed table uses boxes when installed; plain table otherwise
# v. 20261219.224200 - per-file camera profile with best guess as default; batch size prompt accepts q to quit
# v. 20261219.222601 - mismatch menu defaults to Merge; [s] writes Proposed on later files with the same Current
# v. 20261219.215639 - camera profile menu uses two-digit numbers so the list is easier to read
# v. 20261219.214913 - add camera profiles for the phones, cameras, camcorders, and dashcams already handled by rename
# v. 20261201.105600 - exiftool bar: (N/M this batch, A/B overall) for files that still need a decision
# v. 20261121.124500 - decide menu: [z] change batch size (extends or shortens the current decide round)
# v. 20261121.102400 - empty Make/Model/Comment show as (empty); [a] on empty file = apply this + later empties (still ask when tags exist)
# v. 20261120.080900 - ask at startup whether to include subfolders (-r still includes them without asking)
# v. 20261116.225400 - Processing / apply boxes show absolute Directory + file name
# v. 20261116.160500 - camera profile + decide menus use shared script_arrow_menu
# v. 20261116.144500 - Ctrl-C during decide/prompts also prints SUMMARY (not only during apply)
# v. 20261116.143700 - ask Use colors?; green questions / prompts; highlight (default)
# v. 20261115.115000 - drop Write i/n line; (i/n) already on exiftool bar
# v. 20261115.104500 - pre-scan progress bar (i/n + %)
# v. 20261115.103000 - pre-scan: batch only files that still need a decision
# v. 20261115.102500 - drop Files bar; show i/n on the live exiftool line
# v. 20261115.200000 - SUMMARY top: Script + Version (shared Family-A identity)
# v. 20261115.101500 - SUMMARY Timing: start/finish/wall/processing/prompt-wait
# v. 20261115.101000 - apply-phase progress bars; preserve K vs k in key lists
# v. 20261115.100500 - batch decide: [b] apply answers so far, resume remaining files
# v. 20261115.100000 - batch decide: show question X of Y (file A of B overall)
# v. 20261115.095500 - camera profile menu: no default (Enter asks again)
# v. 20261115.094500 - batch decide-then-apply; Ctrl-C cleans in-flight exiftool write
# v. 20261115.091200 - ask when Make/Model/Comment already set; safe -y (fill empty only)
# v. 20261115.091000 - Contour profile is Contour+2 only (drop ROAM/GPS generics)
# v. 20261115.090000 - initial: set Make/Model/Comment camera profiles (Contour, GoPro, 70mai, custom)
#
# 2026.12.20 - v. 0.1.26 - [c] is also on the camera profile question. It skips this file and every
#   later file whose Current Make, Model, and Comment are the same, until the end of the run.
# 2026.12.20 - v. 0.1.25 - [c] on the tag question skips this file and every later file whose Current
#   Make, Model, and Comment are the same, until the end of the run. A later [s] for that same Current
#   writes Proposed again instead of skipping.
# 2026.12.19 - v. 0.1.24 - [s] on the tag question remembers every answered Current Make, Model, and
#   Comment for the rest of the run. A later file with a Current that was already answered gets the
#   same Proposed tags, even after a different camera was answered in between.
# 2026.12.19 - v. 0.1.23 - The Current / Proposed title row is separated from the tag rows by dashes.
#   Tag, Current, and Proposed are coloured when terminal colours are on.
# 2026.12.19 - v. 0.1.22 - The per-file Current / Proposed table is drawn with boxes when that
#   command is installed. If boxes is missing, root is offered an install; otherwise the same
#   table is printed without a box.
# 2026.12.19 - v. 0.1.21 - Ask for the camera profile on each file, with the best guess as the default.
#   Empty Make/Model/Comment is guessed from Device Model Name, Camera Model Name, Android Model,
#   Handler Description, firmware, and rename.sh filename labels. [s] on the profile question reuses
#   the chosen profile for later files with the same guess. --camera still forces one profile.
#   The batch-size prompt accepts q to quit.
# 2026.12.19 - v. 0.1.20 - When tags already exist but differ, Merge is the default. [s] writes Proposed on this file
#   and on every later file whose Current Make, Model, and Comment are exactly the same.
# 2026.12.19 - v. 0.1.19 - Camera profile menu shows two-digit numbers in brackets; --camera still uses profile ids.
# 2026.12.19 - v. 0.1.18 - Camera profile menu and --camera include the GoPro models, Panasonic HC-X1600,
#   Samsung, Xiaomi, Motorola, LG V20, Canon, and Nikon bodies already recognised by rename.sh.
#   Contour+2, generic GoPro, 70mai-A510, and custom stay. Sony stays on custom until a model is named.
# 2026.12.01 - v. 0.1.17 - exiftool progress shows this batch's write (28/50 this batch) and that file's place among every file that still needed a decision (78/1312 overall)
# 2026.11.16 - v. 0.1.16 - Processing and apply banners show absolute Directory, then the file
#   name (easier to see which folder the batch is working in).
# 2026.11.16 - v. 0.1.15 - Camera profile and per-file decide menus use shared script_arrow_menu;
#   profile menu still has no default; read_key fallback if header is old.
# 2026.11.16 - v. 0.1.14 - Ctrl-C during decide/prompts prints SUMMARY (trap was only set while applying).
# 2026.11.16 - v. 0.1.13 - Ask Use colors? at startup (default Yes); green question/prompt text;
#   highlight "(default)" on menu lines (shared _script_header helpers).
# 2026.11.15 - v. 0.1.12 - drop separate Write i/n line; file index lives only on the exiftool bar
# 2026.11.15 - v. 0.1.12 - SUMMARY prints Script + Version at the top (shared identity helper)
# 2026.11.15 - v. 0.1.11 - pre-scan shows a live progress bar (pct + i/n + filename)
# 2026.11.15 - v. 0.1.10 - pre-scan after profile choice; batch size / Question X of Y cover
#   only files that still need a decision (already-tagged counted once, not as batch slots)
# 2026.11.15 - v. 0.1.9 - apply progress: Write i/n line + (i/n) on exiftool bar; remove Files bar
# 2026.11.15 - v. 0.1.8 - SUMMARY Timing: Started / Finished / wall / processing / prompt-wait
# 2026.11.15 - v. 0.1.7 - apply phase: files bar + exiftool % from *_exiftool_tmp; key lists keep
#   distinct K vs k (rest-of-run Keep)
# 2026.11.15 - v. 0.1.6 - [b] during batch decide: apply queued answers now; current+later files
#   in the batch are asked in the next decide round
# 2026.11.15 - v. 0.1.5 - during batch decide, show Question X of Y in this batch (file A of B overall)
# 2026.11.15 - v. 0.1.4 - camera profile menu has no default; Enter asks again (was silently Contour+2)
# 2026.11.15 - v. 0.1.3 - process in batches: ask all decisions for a batch first, then write;
#   prompt for batch size (default = all when ≤50 files, else 50); Ctrl-C during a write stops
#   exiftool and removes that file's *_exiftool_tmp leftove
# 2026.11.15 - v. 0.1.2 - if Make/Model/Comment already filled but do not match the profile, ask: overwrite [Y], merge empty fields only [m], keep [k], overwrite rest-of-run [a], keep-existing rest-of-run [K]; -y only tags fully empty files (keeps differing existing tags)
# 2026.11.15 - v. 0.1.1 - Contour preset is Contour+2 Camera only (Make=Contour Model=Contour+2); removed Contour / ROAM / GPS generics
# 2026.11.15 - v. 0.1 - initial release: tag video files with camera identity (Make, Model,
#   Comment) so Contour / GoPro / 70mai detection does not rely on filename alone. Profiles
#   Contour+2, GoPro, 70mai-A510, or custom Make/Model. Idempotent: files that already match
#   are skipped. -y / --camera apply without a profile menu; --dry-run; -r; --verbose;
#   per-file prompts; end-of-run summary.
#
# video-pgm-set-camera-metadata.sh
#
# Embed camera Make / Model / Comment on MP4 (and similar) files for later scripts.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--history]
       [-y|--yes] [-r|--recursive] [--dry-run] [--verbose]
       [--batch-size N] [--camera PROFILE]
       [FILE|DIR ...]

Write camera identity into video metadata (Make, Model, Comment) so othe
scripts can detect Contour+2 / GoPro / 70mai without guessing from the file
name alone. Exact matches are skipped. If tags are already filled but diffe
from the profile, you are asked what to do (overwrite / merge empties / keep).

Without --camera, each file asks for its own camera profile. The best guess
is the default: existing Make/Model/Comment first, then Device Model Name,
Camera Model Name, Android Model, Handler Description, firmware, and
rename.sh filename labels such as _GoPro_Mission1_Pro or _Panasonic_HC-X1600.
Enter accepts the guess. --camera PROFILE still forces one profile for the
whole run and skips the per-file profile questions.

Work is batched: for each batch the script asks every decision first, then
writes tags for that batch (so you are not waiting on exiftool between
prompts). Default batch size is all files when there are 50 or fewer;
otherwise 50 (overridable). The batch-size prompt accepts q to quit.

With no FILE or DIR, scan the current directory (not subdirectories unless -r).

Camera profiles (--camera or the per-file menu):
  contour-plus-2  Make=Contour  Model=Contour+2  Comment=Contour+2 Camera
                  (aliases: contour+2, contour2, contour)
  gopro           Make=GoPro    Model=GoPro      Comment=GoPro
  gopro-hero4-silver   Make=GoPro  Model=Hero4 Silver
  gopro-hero6-black    Make=GoPro  Model=Hero6 Black
  gopro-hero7-black    Make=GoPro  Model=Hero7 Black
  gopro-hero10-black   Make=GoPro  Model=Hero10 Black
  gopro-hero12-black   Make=GoPro  Model=Hero12 Black
  gopro-mission1-pro   Make=GoPro  Model=Mission 1 Pro
  panasonic-hc-x1600   Make=Panasonic  Model=HC-X1600
  70mai           Make=70mai    Model=A510       Comment=70mai-A510
                  (alias: 70mai-a510)
  samsung-s5-neo       Make=samsung  Model=SM-G903F
  samsung-s9-plus      Make=samsung  Model=SM-G965U1
  samsung-s21-fe       Make=samsung  Model=SM-G990B
  samsung-s22          Make=samsung  Model=SM-S901B
  samsung-s22-plus     Make=samsung  Model=SM-S906B
  samsung-s22-ultra    Make=samsung  Model=SM-S908B
  samsung-s23          Make=samsung  Model=SM-S911B
  samsung-s23-plus     Make=samsung  Model=SM-S916B
  samsung-s23-ultra    Make=samsung  Model=SM-S918B
  samsung-s23-fe       Make=samsung  Model=SM-S711B
  samsung-s24          Make=samsung  Model=SM-S921B
  samsung-s24-plus     Make=samsung  Model=SM-S926B
  samsung-s24-ultra    Make=samsung  Model=SM-S928B
  samsung-s24-fe       Make=samsung  Model=SM-S721B
  samsung-s25          Make=samsung  Model=SM-S931B
  samsung-s25-plus     Make=samsung  Model=SM-S936B
  samsung-s25-ultra    Make=samsung  Model=SM-S938B
  xiaomi-mi-mix-3-5g   Make=Xiaomi  Model=Mi MIX 3 5G
  xiaomi-mi-10t-pro    Make=Xiaomi  Model=Mi 10T Pro
  motorola-edge-50-fusion  Make=motorola  Model=Edge 50 Fusion
  lg-v20          Make=LG  Model=v20
  canon-ixy-digital-50  Make=Canon  Model=IXY DIGITAL 50
  nikon-coolpix-p900    Make=NIKON  Model=COOLPIX P900
  nikon-d200      Make=NIKON  Model=NIKON D200
  custom          Ask for Make and Model (Comment = Make Model)
  New profiles write Comment as Make plus Model.

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  -y, --yes            Apply without asking. With --camera, use that profile.
                       Without --camera, use each file's guessed profile.
                       Safe: only tags files where Make, Model, and Comment
                       are all empty; keeps differing existing tags. Files
                       with no guess are skipped.
  -r, --recursive      Also scan subdirectories.
  --dry-run            Show what would change; do not write.
  --verbose            Print current tags even when already matching.
  --batch-size N       Decide/apply this many files per batch (default: all
                       if ≤50 files, else 50).
  --camera PROFILE     Force one profile for every file (ids listed above,
                       or custom). Skips per-file profile questions.
  --make TEXT          Custom Make (implies --camera custom when set with --model).
  --model TEXT         Custom Model.

Interactive keys (per file, when not -y) — decisions only; writes run afte
the batch's questions:
  Camera profile (when --camera is not set):
  Enter / guessed number   Accept the guessed profile (default)
  [s] Same guess: use this profile for later files with the same guess
  [b] Begin apply now — write answers so far; ask the rest late
  [z] Change batch size (extends or shortens this decide round)
  [c] Same Current: skip this file and later files with the same Current, until the end of the run
  [n] Skip this file
  [q] Quit (abandons unapplied plans for the current batch)
  If there is no guess, choose a profile number explicitly (no default).

  Empty tags:
  [Y] Apply this file (default)
  [a] Apply this file and every later empty file (still ask when tags exist)
  [b] Begin apply now — write answers so far; ask the rest late
  [z] Change batch size (extends or shortens this decide round)
  [n] Skip this file
  [q] Quit (abandons unapplied plans for the current batch)

  Tags already filled (but not matching the profile):
  [M] Merge — fill only empty fields; keep non-empty Make/Model/Comment (default)
  [s] Same Current as above: write Proposed, for this file and the rest of this run
      Later files with a Current that was already answered with [s] reuse that answer.
  [y] Overwrite with the profile
  [k] Keep current tags on this file
  [c] Same Current: skip this file and later files with the same Current, until the end of the run
  [a] Overwrite this and every later file that differs
  [K] Keep existing tags for the rest of this run (only tag fully empty files)
  [b] Begin apply now — write answers so far; ask the rest late
  [z] Change batch size (extends or shortens this decide round)
  [n] Skip this file
  [q] Quit (abandons unapplied plans for the current batch)

Ctrl-C during a write stops exiftool and removes that file's *_exiftool_tmp.

Needs: exiftool.

Examples:
  $(script_live_basename) .
      Guess a camera profile per file and ask, in batches.

  $(script_live_basename) --camera contour-plus-2 .
      Tag Contour+2 on every video in this directory (asks per batch).

  $(script_live_basename) -y --dry-run .
      Plan guessed profiles for empty files; write nothing.

  $(script_live_basename) -y --camera contour+2 --dry-run .
      Plan Contour+2 tags; write nothing.

  $(script_live_basename) -y --make Contour --model Contour+2 ./clip.mp4
      Set custom Make/Model without asking.

Environment:
  SCM_EXIFTOOL / EXIFLOC / PGM_EXIFTOOL
                       Path to exiftool (else exiftool on PATH).
  SCM_BATCH_SIZE       Default batch size (same as --batch-size).
  SCM_EXIFTOOL_PROGRESS_MIN_BYTES
                       Min file size for exiftool % bar (default 5242880).
EOF
}

# --- after header is sourced ---
scm_ts() {
  date '+[ %Y.%m.%d %H:%M:%S ]'
}

scm_wall_clock_now() {
  date '+%Y.%m.%d %H:%M:%S'
}

scm_format_elapsed() {
  local s="${1:-0}" h m
  (( s < 0 )) && s=0
  h=$(( s / 3600 )); s=$(( s % 3600 ))
  m=$(( s / 60 )); s=$(( s % 60 ))
  if (( h > 0 )); then
    printf '%dh %dm %ds' "$h" "$m" "$s"
  elif (( m > 0 )); then
    printf '%dm %ds' "$m" "$s"
  else
    printf '%ds' "$s"
  fi
}

scm_prompt_wait_begin() {
  SCM_PROMPT_WAIT_MARK=$(date +%s)
}

scm_prompt_wait_end() {
  local now
  [[ -n "${SCM_PROMPT_WAIT_MARK:-}" && "$SCM_PROMPT_WAIT_MARK" -gt 0 ]] || return 0
  now=$(date +%s)
  SCM_PROMPT_WAIT_SEC=$(( SCM_PROMPT_WAIT_SEC + now - SCM_PROMPT_WAIT_MARK ))
  SCM_PROMPT_WAIT_MARK=0
}

scm_proc_begin() {
  SCM_PROC_MARK=$(date +%s)
}

scm_proc_end() {
  local now
  [[ -n "${SCM_PROC_MARK:-}" && "$SCM_PROC_MARK" -gt 0 ]] || return 0
  now=$(date +%s)
  SCM_PROC_SEC=$(( SCM_PROC_SEC + now - SCM_PROC_MARK ))
  SCM_PROC_MARK=0
}

scm_print_selected() {
  echo "$(scm_ts) Selected: $*"
}

scm_read_key() {
  local prompt="$1" default="${2:-}" answer=
  if (( ! script_is_run_interactively )); then
    REPLY="$default"
    return 0
  fi
  if declare -F script_printf_prompt >/dev/null 2>&1; then
    script_printf_prompt "$prompt"
  else
    printf '%s %s' "$(scm_ts)" "$prompt"
  fi
  if [[ -t 0 ]]; then
    scm_prompt_wait_begin
    read -n 1 answer || answer=
    scm_prompt_wait_end
  else
    REPLY="$default"
    return 0
  fi
  echo
  if [[ -z "$answer" ]]; then
    REPLY="$default"
  else
    REPLY="$answer"
  fi
}

scm_arrow_menu_restore_tty() {
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  fi
}

# Prefer shared script_arrow_menu from _script_header.sh.
scm_arrow_menu() {
  if declare -F script_arrow_menu >/dev/null 2>&1; then
    script_arrow_menu "$@"
    return $?
  fi
  echo "$(scm_ts) script_arrow_menu missing — update _script_header.sh." >&2
  REPLY="$(scm_choice "${1:-}")"
  return 1
}

scm_choice() {
  printf '%s\n' "${1,,}"
}

# Capitalise the default key in a [Y/n/a/q]-style list.
# Non-default keys keep the caller's case so K (rest-of-run) stays distinct from k.
scm_k() {
  local key="$1" default="$2"
  if [[ "${key,,}" == "${default,,}" ]]; then
    printf '%s\n' "${key^^}"
  else
    printf '%s\n' "$key"
  fi
}

scm_keys() {
  local default="$1"
  shift
  local k out="" sep=""
  for k in "$@"; do
    out+="${sep}$(scm_k "$k" "$default")"
    sep="/"
  done
  printf '%s\n' "$out"
}

scm_find_exiftool() {
  local p
  for p in "${SCM_EXIFTOOL:-}" "${EXIFLOC:-}" "${PGM_EXIFTOOL:-}"; do
    [[ -n "$p" && -x "$p" ]] && { printf '%s\n' "$p"; return 0; }
  done
  command -v exiftool 2>/dev/null
}

scm_is_video_file() {
  local base="${1##*/}" ext
  ext="${base##*.}"
  ext="${ext,,}"
  case "$ext" in
    mp4|mov|m4v|mkv|avi|webm|mts|m2ts|mpg|mpeg|wmv|3gp)
      return 0 ;;
    *)
      return 1 ;;
  esac
}

scm_collect_from_dir() {
  local dir="$1" f
  if (( RECURSIVE )); then
    while IFS= read -r -d '' f; do
      scm_is_video_file "$f" || continue
      FILES+=("$f")
    done < <(find "$dir" -type f -print0 2>/dev/null)
  else
    shopt -s nullglob nocaseglob
    for f in "$dir"/*; do
      [[ -f "$f" ]] || continue
      scm_is_video_file "$f" || continue
      FILES+=("$f")
    done
    shopt -u nocaseglob
  fi
}

scm_rule() {
  printf '%s\n' "========================================================================"
}

# Absolute directory for a path (file or dir). Falls back to dirname / pwd.
scm_abs_dir() {
  local f="$1" d
  if [[ -d "$f" ]]; then
    d="$f"
  else
    d="$(dirname -- "$f")"
  fi
  if command -v realpath >/dev/null 2>&1; then
    realpath -m -- "$d" 2>/dev/null && return 0
  fi
  if [[ -d "$d" ]]; then
    (cd -- "$d" && pwd -P) 2>/dev/null && return 0
  fi
  printf '%s\n' "$d"
}

scm_question_progress_text() {
  if [[ -n "${SCM_Q_BATCH_POS:-}" && -n "${SCM_Q_BATCH_TOTAL:-}" ]]; then
    printf 'Question %s of %s in this batch  (file %s of %s overall)' \
      "$SCM_Q_BATCH_POS" "$SCM_Q_BATCH_TOTAL" \
      "${SCM_Q_OVERALL_POS:-?}" "${SCM_Q_OVERALL_TOTAL:-?}"
  else
    printf ''
  fi
}

scm_print_processing() {
  local f="$1" prog dir
  echo
  scm_rule
  prog="$(scm_question_progress_text)"
  if [[ -n "$prog" ]]; then
    echo "$(scm_ts) ${prog}"
  fi
  dir="$(scm_abs_dir "$f")"
  echo "$(scm_ts) Directory:  ${dir}"
  echo "$(scm_ts) Processing: ${f##*/}"
  scm_rule
}

scm_print_decide_slot() {
  # One-liner when there is no full Processing banner (already OK / quiet keep).
  local note="${1:-}"
  local prog
  prog="$(scm_question_progress_text)"
  [[ -n "$prog" ]] || return 0
  if [[ -n "$note" ]]; then
    echo "$(scm_ts) ${prog} — ${note}"
  else
    echo "$(scm_ts) ${prog}"
  fi
}

scm_norm_alnum() {
  printf '%s' "$1" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9'
}

# Specific camera profile from free text. Generic GoPro / Contour / 70mai are left to later steps.
scm_profile_id_from_text() {
  local n
  n="$(scm_norm_alnum "$1")"
  [[ -n "$n" ]] || return 1
  case "$n" in
    *HCX1600*) printf '%s\n' panasonic-hc-x1600; return 0 ;;
    *MISSION1PRO*|*GOPROMISSION1*) printf '%s\n' gopro-mission1-pro; return 0 ;;
    *HERO12BLACK*|*GOPROHERO12*) printf '%s\n' gopro-hero12-black; return 0 ;;
    *HERO10BLACK*|*GOPROHERO10*) printf '%s\n' gopro-hero10-black; return 0 ;;
    *HERO7BLACK*|*GOPROHERO7*) printf '%s\n' gopro-hero7-black; return 0 ;;
    *HERO6BLACK*|*GOPROHERO6*) printf '%s\n' gopro-hero6-black; return 0 ;;
    *HERO4SILVER*|*GOPROHERO4*) printf '%s\n' gopro-hero4-silver; return 0 ;;
    *SAMSUNGS25ULTRA*|*SMS938*) printf '%s\n' samsung-s25-ultra; return 0 ;;
    *SAMSUNGS25PLUS*|*SMS936*) printf '%s\n' samsung-s25-plus; return 0 ;;
    *SAMSUNGS25*|*SMS931*) printf '%s\n' samsung-s25; return 0 ;;
    *SAMSUNGS24ULTRA*|*SMS928*) printf '%s\n' samsung-s24-ultra; return 0 ;;
    *SAMSUNGS24PLUS*|*SMS926*) printf '%s\n' samsung-s24-plus; return 0 ;;
    *SAMSUNGS24FE*|*SMS721*) printf '%s\n' samsung-s24-fe; return 0 ;;
    *SAMSUNGS24*|*SMS921*) printf '%s\n' samsung-s24; return 0 ;;
    *SAMSUNGS23ULTRA*|*SMS918*|*GALAXYS23ULTRA*) printf '%s\n' samsung-s23-ultra; return 0 ;;
    *SAMSUNGS23PLUS*|*SMS916*) printf '%s\n' samsung-s23-plus; return 0 ;;
    *SAMSUNGS23FE*|*SMS711*) printf '%s\n' samsung-s23-fe; return 0 ;;
    *SAMSUNGS23*|*SMS911*) printf '%s\n' samsung-s23; return 0 ;;
    *SAMSUNGS22ULTRA*|*SMS908*) printf '%s\n' samsung-s22-ultra; return 0 ;;
    *SAMSUNGS22PLUS*|*SMS906*) printf '%s\n' samsung-s22-plus; return 0 ;;
    *SAMSUNGS22*|*SMS901*) printf '%s\n' samsung-s22; return 0 ;;
    *SAMSUNGS21FE*|*SMG990*|*GALAXYS21FE*) printf '%s\n' samsung-s21-fe; return 0 ;;
    *SAMSUNGS9PLUS*|*SMG965*|*GALAXYS9PLUS*) printf '%s\n' samsung-s9-plus; return 0 ;;
    *SAMSUNGS5NEO*|*SMG903*) printf '%s\n' samsung-s5-neo; return 0 ;;
    *MIMIX35G*|*XIAOMIMIMIX35G*) printf '%s\n' xiaomi-mi-mix-3-5g; return 0 ;;
    *MI10TPRO*|*M2007J3SG*|*XIAOMIMI10TPRO*) printf '%s\n' xiaomi-mi-10t-pro; return 0 ;;
    *EDGE50FUSION*|*MOTOROLAEDGE50FUSION*) printf '%s\n' motorola-edge-50-fusion; return 0 ;;
    *LGV20*) printf '%s\n' lg-v20; return 0 ;;
    *IXYDIGITAL50*|*CANONIXYDIGITAL50*) printf '%s\n' canon-ixy-digital-50; return 0 ;;
    *COOLPIX900*|*NIKONCOOLPIX*) printf '%s\n' nikon-coolpix-p900; return 0 ;;
    *NIKOND200*) printf '%s\n' nikon-d200; return 0 ;;
    *70MAIA510*|*70MAI*) printf '%s\n' 70mai-a510; return 0 ;;
    *CONTOUR2*|*CONTOURPLUS2*|*CONTOUR*) printf '%s\n' contour-plus-2; return 0 ;;
  esac
  return 1
}

scm_gopro_signal() {
  local blob
  blob="$(scm_norm_alnum "${SCM_CUR_MAKE} ${SCM_CUR_MODEL} ${SCM_META_DEVICE_MAKE} ${SCM_META_HANDLER} ${SCM_META_COMPRESSOR} ${1:-}")"
  [[ "$blob" == *GOPRO* ]]
}

scm_profile_id_from_firmware() {
  local pref="${SCM_META_FIRMWARE:-}"
  [[ -n "$pref" ]] || pref="${SCM_META_SOFTWARE:-}"
  pref="${pref%%.*}"
  pref="$(scm_norm_alnum "$pref")"
  case "$pref" in
    HD4) printf '%s\n' gopro-hero4-silver; return 0 ;;
    HD6) printf '%s\n' gopro-hero6-black; return 0 ;;
    HD7) printf '%s\n' gopro-hero7-black; return 0 ;;
    H21) printf '%s\n' gopro-hero10-black; return 0 ;;
    H23) printf '%s\n' gopro-hero12-black; return 0 ;;
    H26) printf '%s\n' gopro-mission1-pro; return 0 ;;
  esac
  return 1
}

scm_set_guess() {
  SCM_GUESS_ID="$1"
  SCM_GUESS_SOURCE="$2"
}

scm_try_guess_text() {
  local text="$1" src="$2" id
  [[ -n "$text" ]] || return 1
  id="$(scm_profile_id_from_text "$text")" || return 1
  scm_set_guess "$id" "$src"
  return 0
}

# Best camera profile for the file just read. Sets SCM_GUESS_ID / SCM_GUESS_SOURCE.
scm_guess_camera_profile() {
  local f="$1" base id pref
  SCM_GUESS_ID=""
  SCM_GUESS_SOURCE=""
  base="${f##*/}"

  if [[ -n "${SCM_CUR_MAKE}${SCM_CUR_MODEL}${SCM_CUR_COMMENT}" ]]; then
    local cur_src=""
    if [[ -n "$SCM_CUR_MODEL" ]]; then
      cur_src="Model = ${SCM_CUR_MODEL}"
    elif [[ -n "$SCM_CUR_MAKE" ]]; then
      cur_src="Make = ${SCM_CUR_MAKE}"
    else
      cur_src="Comment = ${SCM_CUR_COMMENT}"
    fi
    scm_try_guess_text "${SCM_CUR_MAKE} ${SCM_CUR_MODEL} ${SCM_CUR_COMMENT}" "$cur_src" && return 0
  fi
  scm_try_guess_text "${SCM_META_DEVICE_MODEL}" "Device Model Name = ${SCM_META_DEVICE_MODEL}" && return 0
  scm_try_guess_text "${SCM_META_CAMERA_MODEL}" "Camera Model Name = ${SCM_META_CAMERA_MODEL}" && return 0
  scm_try_guess_text "${SCM_META_ANDROID_MODEL}" "Android Model = ${SCM_META_ANDROID_MODEL}" && return 0
  scm_try_guess_text "$base" "filename ${base}" && return 0

  if scm_gopro_signal "$base" || [[ "$(scm_norm_alnum "${SCM_META_FIRMWARE}${SCM_META_SOFTWARE}")" =~ ^(HD4|HD6|HD7|H21|H23|H26) ]]; then
    if id="$(scm_profile_id_from_firmware)"; then
      pref="${SCM_META_FIRMWARE:-$SCM_META_SOFTWARE}"
      scm_set_guess "$id" "firmware ${pref%%.*}"
      return 0
    fi
  fi

  if [[ "$base" =~ ^([Nn][Oo]|[Ee][Vv])[0-9]{8}-[0-9]{6}- ]]; then
    scm_set_guess "70mai-a510" "filename ${base}"
    return 0
  fi
  if [[ "$base" =~ ^[Gg][XxHh][0-9] ]] || [[ "$base" =~ ^[Gg][Pp][Rr]?[0-9] ]] || [[ "$base" =~ ^GOPR[0-9] ]]; then
    scm_set_guess "gopro" "filename ${base}"
    return 0
  fi

  if [[ "$(scm_norm_alnum "${SCM_CUR_MAKE} ${SCM_META_DEVICE_MAKE} ${SCM_META_ANDROID_MAKE}")" == *70MAI* ]]; then
    scm_set_guess "70mai-a510" "Make = $(scm_disp_tag "${SCM_CUR_MAKE:-$SCM_META_DEVICE_MAKE}")"
    return 0
  fi
  if [[ "$(scm_norm_alnum "${SCM_CUR_MAKE} ${SCM_META_DEVICE_MAKE}")" == *CONTOUR* ]]; then
    scm_set_guess "contour-plus-2" "Make = $(scm_disp_tag "${SCM_CUR_MAKE:-$SCM_META_DEVICE_MAKE}")"
    return 0
  fi
  if scm_gopro_signal "$base"; then
    if [[ -n "$SCM_META_HANDLER" ]]; then
      scm_set_guess "gopro" "Handler Description = ${SCM_META_HANDLER}"
    else
      scm_set_guess "gopro" "Make / metadata identifies GoPro"
    fi
    return 0
  fi
  return 1
}

declare -gA SCM_C_OK=()
declare -gA SCM_C_MAKE=()
declare -gA SCM_C_MODEL=()
declare -gA SCM_C_COMMENT=()
declare -gA SCM_C_DEVMAKE=()
declare -gA SCM_C_DEVMODEL=()
declare -gA SCM_C_CAMMODEL=()
declare -gA SCM_C_ANDMAKE=()
declare -gA SCM_C_ANDMODEL=()
declare -gA SCM_C_HANDLER=()
declare -gA SCM_C_COMPRESSOR=()
declare -gA SCM_C_SOFT=()
declare -gA SCM_C_FIRM=()
declare -gA SCM_C_GUESS=()
declare -gA SCM_C_GUESSSRC=()

scm_cache_store_meta() {
  local f="$1"
  SCM_C_OK["$f"]=1
  SCM_C_MAKE["$f"]="$SCM_CUR_MAKE"
  SCM_C_MODEL["$f"]="$SCM_CUR_MODEL"
  SCM_C_COMMENT["$f"]="$SCM_CUR_COMMENT"
  SCM_C_DEVMAKE["$f"]="$SCM_META_DEVICE_MAKE"
  SCM_C_DEVMODEL["$f"]="$SCM_META_DEVICE_MODEL"
  SCM_C_CAMMODEL["$f"]="$SCM_META_CAMERA_MODEL"
  SCM_C_ANDMAKE["$f"]="$SCM_META_ANDROID_MAKE"
  SCM_C_ANDMODEL["$f"]="$SCM_META_ANDROID_MODEL"
  SCM_C_HANDLER["$f"]="$SCM_META_HANDLER"
  SCM_C_COMPRESSOR["$f"]="$SCM_META_COMPRESSOR"
  SCM_C_SOFT["$f"]="$SCM_META_SOFTWARE"
  SCM_C_FIRM["$f"]="$SCM_META_FIRMWARE"
  SCM_C_GUESS["$f"]="$SCM_GUESS_ID"
  SCM_C_GUESSSRC["$f"]="$SCM_GUESS_SOURCE"
}

scm_cache_load_meta() {
  local f="$1"
  [[ -n "${SCM_C_OK[$f]+x}" ]] || return 1
  SCM_CUR_MAKE="${SCM_C_MAKE[$f]}"
  SCM_CUR_MODEL="${SCM_C_MODEL[$f]}"
  SCM_CUR_COMMENT="${SCM_C_COMMENT[$f]}"
  SCM_META_DEVICE_MAKE="${SCM_C_DEVMAKE[$f]}"
  SCM_META_DEVICE_MODEL="${SCM_C_DEVMODEL[$f]}"
  SCM_META_CAMERA_MODEL="${SCM_C_CAMMODEL[$f]}"
  SCM_META_ANDROID_MAKE="${SCM_C_ANDMAKE[$f]}"
  SCM_META_ANDROID_MODEL="${SCM_C_ANDMODEL[$f]}"
  SCM_META_HANDLER="${SCM_C_HANDLER[$f]}"
  SCM_META_COMPRESSOR="${SCM_C_COMPRESSOR[$f]}"
  SCM_META_SOFTWARE="${SCM_C_SOFT[$f]}"
  SCM_META_FIRMWARE="${SCM_C_FIRM[$f]}"
  SCM_GUESS_ID="${SCM_C_GUESS[$f]}"
  SCM_GUESS_SOURCE="${SCM_C_GUESSSRC[$f]}"
  return 0
}

# Sets SCM_CUR_* plus secondary metadata and SCM_GUESS_*. Cached per path.
scm_read_camera_tags() {
  local f="$1" exif out line left tag val
  if scm_cache_load_meta "$f"; then
    return 0
  fi
  SCM_CUR_MAKE=""
  SCM_CUR_MODEL=""
  SCM_CUR_COMMENT=""
  SCM_META_DEVICE_MAKE=""
  SCM_META_DEVICE_MODEL=""
  SCM_META_CAMERA_MODEL=""
  SCM_META_ANDROID_MAKE=""
  SCM_META_ANDROID_MODEL=""
  SCM_META_HANDLER=""
  SCM_META_COMPRESSOR=""
  SCM_META_SOFTWARE=""
  SCM_META_FIRMWARE=""
  SCM_GUESS_ID=""
  SCM_GUESS_SOURCE=""
  exif="$(scm_find_exiftool 2>/dev/null)" || return 1
  out="$("$exif" -api largefilesupport=1 -a -s -G1 \
    -Make -Model -Comment \
    -DeviceManufacturer -DeviceModelName \
    -CameraModelName -AndroidMake -AndroidModel \
    -HandlerDescription -CompressorID -CompressorName \
    -Software -FirmwareVersion \
    -- "$f" 2>/dev/null)" || out=""
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line//$'\r'/}"
    [[ "$line" == *:* ]] || continue
    left="${line%%:*}"
    val="${line#*:}"
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    left="${left%"${left##*[![:space:]]}"}"
    tag="${left##*[[:space:]]}"
    [[ -n "$val" ]] || continue
    case "$tag" in
      Make)
        [[ -n "$SCM_CUR_MAKE" ]] || SCM_CUR_MAKE="$val"
        ;;
      Model)
        [[ -n "$SCM_CUR_MODEL" ]] || SCM_CUR_MODEL="$val"
        ;;
      Comment)
        [[ -n "$SCM_CUR_COMMENT" ]] || SCM_CUR_COMMENT="$val"
        ;;
      DeviceManufacturer)
        [[ -n "$SCM_META_DEVICE_MAKE" ]] || SCM_META_DEVICE_MAKE="$val"
        ;;
      DeviceModelName)
        [[ -n "$SCM_META_DEVICE_MODEL" ]] || SCM_META_DEVICE_MODEL="$val"
        ;;
      CameraModelName)
        [[ -n "$SCM_META_CAMERA_MODEL" ]] || SCM_META_CAMERA_MODEL="$val"
        ;;
      AndroidMake)
        [[ -n "$SCM_META_ANDROID_MAKE" ]] || SCM_META_ANDROID_MAKE="$val"
        ;;
      AndroidModel)
        [[ -n "$SCM_META_ANDROID_MODEL" ]] || SCM_META_ANDROID_MODEL="$val"
        ;;
      HandlerDescription)
        if [[ "$val" == *[Gg]o[Pp]ro* ]]; then
          SCM_META_HANDLER="$val"
        elif [[ -z "$SCM_META_HANDLER" ]]; then
          SCM_META_HANDLER="$val"
        fi
        ;;
      CompressorID|CompressorName)
        if [[ -z "$SCM_META_COMPRESSOR" || "$val" == *[Gg]o[Pp]ro* ]]; then
          SCM_META_COMPRESSOR="$val"
        fi
        ;;
      Software)
        [[ -n "$SCM_META_SOFTWARE" ]] || SCM_META_SOFTWARE="$val"
        ;;
      FirmwareVersion)
        [[ -n "$SCM_META_FIRMWARE" ]] || SCM_META_FIRMWARE="$val"
        ;;
    esac
  done <<< "$out"
  scm_guess_camera_profile "$f" || true
  scm_cache_store_meta "$f"
  return 0
}

scm_tags_match_wanted() {
  local want_make="$1" want_model="$2" want_comment="$3"
  [[ "${SCM_CUR_MAKE}" == "$want_make" ]] || return 1
  [[ "${SCM_CUR_MODEL}" == "$want_model" ]] || return 1
  [[ "${SCM_CUR_COMMENT}" == "$want_comment" ]] || return 1
  return 0
}

# Remember one [s] answer: this Current triple, and the Proposed tags chosen for it.
scm_remember_same_current() {
  local i n
  n=${#SAME_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SAME_CUR_MAKES[$i]}" == "${SCM_CUR_MAKE}" \
      && "${SAME_CUR_MODELS[$i]}" == "${SCM_CUR_MODEL}" \
      && "${SAME_CUR_COMMENTS[$i]}" == "${SCM_CUR_COMMENT}" ]]; then
      SAME_WANT_MAKES[$i]="$SCM_WANT_MAKE"
      SAME_WANT_MODELS[$i]="$SCM_WANT_MODEL"
      SAME_WANT_COMMENTS[$i]="$SCM_WANT_COMMENT"
      SAME_WANT_LABELS[$i]="$SCM_CAMERA_LABEL"
      ALWAYS_SAME_CURRENT=1
      return 0
    fi
  done
  SAME_CUR_MAKES+=("$SCM_CUR_MAKE")
  SAME_CUR_MODELS+=("$SCM_CUR_MODEL")
  SAME_CUR_COMMENTS+=("$SCM_CUR_COMMENT")
  SAME_WANT_MAKES+=("$SCM_WANT_MAKE")
  SAME_WANT_MODELS+=("$SCM_WANT_MODEL")
  SAME_WANT_COMMENTS+=("$SCM_WANT_COMMENT")
  SAME_WANT_LABELS+=("$SCM_CAMERA_LABEL")
  ALWAYS_SAME_CURRENT=1
}

scm_clear_same_current() {
  ALWAYS_SAME_CURRENT=0
  SAME_CUR_MAKES=()
  SAME_CUR_MODELS=()
  SAME_CUR_COMMENTS=()
  SAME_WANT_MAKES=()
  SAME_WANT_MODELS=()
  SAME_WANT_COMMENTS=()
  SAME_WANT_LABELS=()
  SCM_SAME_CURRENT_HIT=0
}

scm_forget_same_current_triple() {
  local i n
  local -a makes=() models=() comments=() want_makes=() want_models=() want_comments=() labels=()
  n=${#SAME_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SAME_CUR_MAKES[$i]}" == "${SCM_CUR_MAKE}" \
      && "${SAME_CUR_MODELS[$i]}" == "${SCM_CUR_MODEL}" \
      && "${SAME_CUR_COMMENTS[$i]}" == "${SCM_CUR_COMMENT}" ]]; then
      continue
    fi
    makes+=("${SAME_CUR_MAKES[$i]}")
    models+=("${SAME_CUR_MODELS[$i]}")
    comments+=("${SAME_CUR_COMMENTS[$i]}")
    want_makes+=("${SAME_WANT_MAKES[$i]}")
    want_models+=("${SAME_WANT_MODELS[$i]}")
    want_comments+=("${SAME_WANT_COMMENTS[$i]}")
    labels+=("${SAME_WANT_LABELS[$i]}")
  done
  SAME_CUR_MAKES=("${makes[@]}")
  SAME_CUR_MODELS=("${models[@]}")
  SAME_CUR_COMMENTS=("${comments[@]}")
  SAME_WANT_MAKES=("${want_makes[@]}")
  SAME_WANT_MODELS=("${want_models[@]}")
  SAME_WANT_COMMENTS=("${want_comments[@]}")
  SAME_WANT_LABELS=("${labels[@]}")
  if (( ${#SAME_CUR_MAKES[@]} == 0 )); then
    ALWAYS_SAME_CURRENT=0
  fi
}

# Remember one [c] answer: later files with this Current are skipped.
scm_remember_skip_current() {
  local i n
  scm_forget_same_current_triple
  n=${#SKIP_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SKIP_CUR_MAKES[$i]}" == "${SCM_CUR_MAKE}" \
      && "${SKIP_CUR_MODELS[$i]}" == "${SCM_CUR_MODEL}" \
      && "${SKIP_CUR_COMMENTS[$i]}" == "${SCM_CUR_COMMENT}" ]]; then
      ALWAYS_SKIP_SAME_CURRENT=1
      return 0
    fi
  done
  SKIP_CUR_MAKES+=("$SCM_CUR_MAKE")
  SKIP_CUR_MODELS+=("$SCM_CUR_MODEL")
  SKIP_CUR_COMMENTS+=("$SCM_CUR_COMMENT")
  ALWAYS_SKIP_SAME_CURRENT=1
}

scm_forget_skip_current_triple() {
  local i n
  local -a makes=() models=() comments=()
  n=${#SKIP_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SKIP_CUR_MAKES[$i]}" == "${SCM_CUR_MAKE}" \
      && "${SKIP_CUR_MODELS[$i]}" == "${SCM_CUR_MODEL}" \
      && "${SKIP_CUR_COMMENTS[$i]}" == "${SCM_CUR_COMMENT}" ]]; then
      continue
    fi
    makes+=("${SKIP_CUR_MAKES[$i]}")
    models+=("${SKIP_CUR_MODELS[$i]}")
    comments+=("${SKIP_CUR_COMMENTS[$i]}")
  done
  SKIP_CUR_MAKES=("${makes[@]}")
  SKIP_CUR_MODELS=("${models[@]}")
  SKIP_CUR_COMMENTS=("${comments[@]}")
  if (( ${#SKIP_CUR_MAKES[@]} == 0 )); then
    ALWAYS_SKIP_SAME_CURRENT=0
  fi
}

scm_clear_skip_current() {
  ALWAYS_SKIP_SAME_CURRENT=0
  SKIP_CUR_MAKES=()
  SKIP_CUR_MODELS=()
  SKIP_CUR_COMMENTS=()
}

# True when Current Make/Model/Comment match a triple remembered by [c].
scm_tags_match_skip_current() {
  local i n
  (( ALWAYS_SKIP_SAME_CURRENT )) || return 1
  n=${#SKIP_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SCM_CUR_MAKE}" == "${SKIP_CUR_MAKES[$i]}" \
      && "${SCM_CUR_MODEL}" == "${SKIP_CUR_MODELS[$i]}" \
      && "${SCM_CUR_COMMENT}" == "${SKIP_CUR_COMMENTS[$i]}" ]]; then
      return 0
    fi
  done
  return 1
}

# True when Current Make/Model/Comment match a triple remembered by [s].
# On a match, restore the Proposed tags and camera label chosen for that Current.
scm_tags_match_same_current() {
  local i n
  SCM_SAME_CURRENT_HIT=0
  (( ALWAYS_SAME_CURRENT )) || return 1
  n=${#SAME_CUR_MAKES[@]}
  for (( i = 0; i < n; i++ )); do
    if [[ "${SCM_CUR_MAKE}" == "${SAME_CUR_MAKES[$i]}" \
      && "${SCM_CUR_MODEL}" == "${SAME_CUR_MODELS[$i]}" \
      && "${SCM_CUR_COMMENT}" == "${SAME_CUR_COMMENTS[$i]}" ]]; then
      SCM_WANT_MAKE="${SAME_WANT_MAKES[$i]}"
      SCM_WANT_MODEL="${SAME_WANT_MODELS[$i]}"
      SCM_WANT_COMMENT="${SAME_WANT_COMMENTS[$i]}"
      SCM_CAMERA_LABEL="${SAME_WANT_LABELS[$i]}"
      SCM_SAME_CURRENT_HIT=1
      return 0
    fi
  done
  return 1
}

scm_tags_all_empty() {
  [[ -z "${SCM_CUR_MAKE}" && -z "${SCM_CUR_MODEL}" && -z "${SCM_CUR_COMMENT}" ]]
}

scm_tags_any_filled() {
  [[ -n "${SCM_CUR_MAKE}" || -n "${SCM_CUR_MODEL}" || -n "${SCM_CUR_COMMENT}" ]]
}

# Merge: keep non-empty current fields; fill empties from wanted. Sets SCM_MERGED_*.
scm_compute_merged_tags() {
  local want_make="$1" want_model="$2" want_comment="$3"
  if [[ -n "$SCM_CUR_MAKE" ]]; then SCM_MERGED_MAKE="$SCM_CUR_MAKE"; else SCM_MERGED_MAKE="$want_make"; fi
  if [[ -n "$SCM_CUR_MODEL" ]]; then SCM_MERGED_MODEL="$SCM_CUR_MODEL"; else SCM_MERGED_MODEL="$want_model"; fi
  if [[ -n "$SCM_CUR_COMMENT" ]]; then SCM_MERGED_COMMENT="$SCM_CUR_COMMENT"; else SCM_MERGED_COMMENT="$want_comment"; fi
}

scm_merged_changes_anything() {
  [[ "$SCM_MERGED_MAKE" != "$SCM_CUR_MAKE" \
    || "$SCM_MERGED_MODEL" != "$SCM_CUR_MODEL" \
    || "$SCM_MERGED_COMMENT" != "$SCM_CUR_COMMENT" ]]
}

scm_disp_tag() {
  local v="$1"
  if [[ -z "$v" ]]; then
    printf '(empty)\n'
  else
    printf '%s\n' "$v"
  fi
}

# Remove exiftool temp beside a file interrupted mid-write.
scm_cleanup_write_temps() {
  local f="$1" dir base t
  [[ -n "$f" ]] || return 0
  dir="$(dirname -- "$f")"
  base="${f##*/}"
  rm -f -- "${f}_exiftool_tmp" "${dir}/${base}_exiftool_tmp" 2>/dev/null || true
  shopt -s nullglob
  for t in "${dir}/${base}"*_exiftool_tmp "${dir}/.${base}"*exiftool*; do
    [[ -e "$t" ]] || continue
    rm -f -- "$t" 2>/dev/null || true
  done
  shopt -u nullglob
}

scm_kill_exiftool_child() {
  local pid="${SCM_EXIFTOOL_PID:-}"
  SCM_EXIFTOOL_PID=""
  [[ -n "$pid" ]] || return 0
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
}

scm_file_size_bytes() {
  local f="$1" s
  s="$(stat -c %s -- "$f" 2>/dev/null || stat -f %z -- "$f" 2>/dev/null)" || return 1
  [[ "$s" =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' "$s"
}

scm_format_bytes_short() {
  local bytes="${1:-0}"
  [[ "$bytes" =~ ^[0-9]+$ ]] || bytes=0
  awk -v b="$bytes" 'BEGIN {
    if (b >= 1073741824) printf "%.2f GiB", b / 1073741824.0
    else if (b >= 1048576) printf "%.1f MiB", b / 1048576.0
    else if (b >= 1024) printf "%.1f KiB", b / 1024.0
    else printf "%d B", b
  }'
}

scm_make_bar() {
  local pct="${1:-0}" bar_w="${2:-20}" filled empty i bar=""
  (( pct < 0 )) && pct=0
  (( pct > 100 )) && pct=100
  filled=$(( pct * bar_w / 100 ))
  empty=$(( bar_w - filled ))
  for (( i = 0; i < filled; i++ )); do bar+="#"; done
  for (( i = 0; i < empty; i++ )); do bar+="-"; done
  printf '%s\n' "$bar"
}

scm_progress_end() {
  if (( SCM_PROGRESS_ACTIVE )); then
    echo
    SCM_PROGRESS_ACTIVE=0
  fi
}

# "(28/50 this batch, 78/1312 overall)". Batch is this write queue. Overall is
# this file's place among files that still needed a decision.
scm_exif_progress_counts() {
  local batch="" overall=""
  if [[ -n "${SCM_APPLY_INDEX:-}" && -n "${SCM_APPLY_TOTAL:-}" ]]; then
    batch="${SCM_APPLY_INDEX}/${SCM_APPLY_TOTAL} this batch"
  fi
  if [[ "${SCM_APPLY_OVERALL_POS:-}" =~ ^[0-9]+$ && "${SCM_APPLY_OVERALL_TOTAL:-}" =~ ^[0-9]+$ ]] && (( SCM_APPLY_OVERALL_TOTAL > 0 )); then
    overall="${SCM_APPLY_OVERALL_POS}/${SCM_APPLY_OVERALL_TOTAL} overall"
  fi
  if [[ -n "$batch" && -n "$overall" ]]; then
    printf ' (%s, %s)' "$batch" "$overall"
  elif [[ -n "$batch" ]]; then
    printf ' (%s)' "$batch"
  elif [[ -n "$overall" ]]; then
    printf ' (%s)' "$overall"
  fi
}

# Run exiftool with a rewriting % bar from growing *_exiftool_tmp (when tty + large enough).
scm_run_exiftool_progress() {
  local dest="$1" phase="$2"
  shift 2
  local expected=0 cur=0 pct=0 pid rc=0 tmp min_b bar width msg base room
  local bar_w=20

  [[ -f "$dest" ]] || return 1
  (( $# >= 1 )) || return 1
  expected="$(scm_file_size_bytes "$dest" 2>/dev/null || echo 0)"
  [[ "$expected" =~ ^[0-9]+$ ]] || expected=0
  tmp="${dest}_exiftool_tmp"
  min_b="${SCM_EXIFTOOL_PROGRESS_MIN_BYTES:-5242880}"
  [[ "$min_b" =~ ^[0-9]+$ ]] || min_b=5242880

  "$@" >/dev/null 2>&1 &
  pid=$!
  SCM_EXIFTOOL_PID=$pid

  if (( expected < min_b )) || [[ ! -t 1 ]]; then
    wait "$pid"
    rc=$?
    SCM_EXIFTOOL_PID=""
    return "$rc"
  fi

  while kill -0 "$pid" 2>/dev/null; do
    cur=0
    if [[ -f "$tmp" ]]; then
      cur="$(scm_file_size_bytes "$tmp" 2>/dev/null || echo 0)"
      [[ "$cur" =~ ^[0-9]+$ ]] || cur=0
    fi
    if (( expected > 0 )); then
      pct=$(( cur * 100 / expected ))
      (( pct > 99 )) && pct=99
    else
      pct=0
    fi
    bar="$(scm_make_bar "$pct" "$bar_w")"
    base="${dest##*/}"
    idx="$(scm_exif_progress_counts)"
    printf -v msg '%s %s  %3d%% [%s]  %s / %s%s' \
      "$(scm_ts)" "$phase" "$pct" "$bar" \
      "$(scm_format_bytes_short "$cur")" "$(scm_format_bytes_short "$expected")" "$idx"
    width="${COLUMNS:-80}"
    [[ "$width" =~ ^[0-9]+$ ]] || width=80
    room=$(( width - ${#msg} - 2 ))
    if (( room >= 8 )) && [[ -n "$base" ]]; then
      if (( ${#base} > room )); then
        base="…${base: -$(( room - 1 ))}"
      fi
      msg+="  ${base}"
    fi
    if (( ${#msg} > width )); then
      msg="${msg:0:width}"
    fi
    printf '\r%s\033[K' "$msg"
    SCM_PROGRESS_ACTIVE=1
    sleep 0.4
  done

  wait "$pid"
  rc=$?
  SCM_EXIFTOOL_PID=""
  if (( rc == 0 && expected > 0 )); then
    bar="$(scm_make_bar 100 "$bar_w")"
    idx="$(scm_exif_progress_counts)"
    printf -v msg '%s %s  %3d%% [%s]  %s / %s%s  %s' \
      "$(scm_ts)" "$phase" 100 "$bar" \
      "$(scm_format_bytes_short "$expected")" "$(scm_format_bytes_short "$expected")" \
      "$idx" "${dest##*/}"
    width="${COLUMNS:-80}"
    [[ "$width" =~ ^[0-9]+$ ]] || width=80
    if (( ${#msg} > width )); then
      msg="${msg:0:width}"
    fi
    printf '\r%s\033[K' "$msg"
    SCM_PROGRESS_ACTIVE=1
  fi
  scm_progress_end
  return "$rc"
}

SCM_SUMMARY_DONE=0

scm_ctrl_c() {
  if declare -F scm_arrow_menu_restore_tty >/dev/null 2>&1; then
    scm_arrow_menu_restore_tty
  elif declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  fi
  echo
  scm_progress_end
  echo "$(scm_ts) Interrupted (Ctrl-C)."
  scm_kill_exiftool_child
  if [[ -n "${SCM_CURRENT_WRITE_FILE:-}" ]]; then
    scm_cleanup_write_temps "$SCM_CURRENT_WRITE_FILE"
    echo "$(scm_ts) Cleaned up in-progress write: ${SCM_CURRENT_WRITE_FILE##*/}"
    SCM_CURRENT_WRITE_FILE=""
  fi
  scm_print_summary
  exit 130
}

# Apply Make/Model/Comment. Returns 0 on success or dry-run.
# Tracks SCM_CURRENT_WRITE_FILE / SCM_EXIFTOOL_PID for Ctrl-C cleanup.
scm_apply_camera_tags() {
  local dest="$1" want_make="$2" want_model="$3" want_comment="$4"
  local exif rc=1
  [[ -f "$dest" ]] || return 1
  if (( DRY_RUN )); then
    echo "$(scm_ts) DRY-RUN would set Make=${want_make} Model=${want_model} Comment=${want_comment}"
    return 0
  fi
  exif="$(scm_find_exiftool 2>/dev/null)" || return 1
  SCM_CURRENT_WRITE_FILE="$dest"
  # -P: do not bump filesystem mtime while writing tags.
  if scm_run_exiftool_progress "$dest" "exiftool" \
    "$exif" -overwrite_original -P -api largefilesupport=1 \
    -Make="$want_make" -Model="$want_model" -Comment="$want_comment" \
    -QuickTime:Make="$want_make" -QuickTime:Model="$want_model" \
    -QuickTime:Comment="$want_comment" \
    -- "$dest"; then
    rc=0
  else
    # Fallback without QuickTime: peers.
    if scm_run_exiftool_progress "$dest" "exiftool" \
      "$exif" -overwrite_original -P -api largefilesupport=1 \
      -Make="$want_make" -Model="$want_model" -Comment="$want_comment" \
      -- "$dest"; then
      rc=0
    else
      rc=1
    fi
  fi
  SCM_CURRENT_WRITE_FILE=""
  (( rc == 0 ))
}

scm_queue_write() {
  PLAN_PATHS+=("$1")
  PLAN_MAKE+=("$2")
  PLAN_MODEL+=("$3")
  PLAN_COMMENT+=("$4")
  PLAN_HOW+=("$5")
  PLAN_OVERALL+=("${SCM_Q_OVERALL_POS:-}")
  PLAN_LABEL+=("${SCM_CAMERA_LABEL}")
}

scm_clear_plans() {
  PLAN_PATHS=()
  PLAN_MAKE=()
  PLAN_MODEL=()
  PLAN_COMMENT=()
  PLAN_HOW=()
  PLAN_OVERALL=()
  PLAN_LABEL=()
}

scm_do_tag_write() {
  local f="$1" make="$2" model="$3" comment="$4" how="$5" label="${6:-$SCM_CAMERA_LABEL}"
  if scm_apply_camera_tags "$f" "$make" "$model" "$comment"; then
    TAGGED=$((TAGGED + 1))
    echo "$(scm_ts) Tagged as ${label} (${how}): ${f##*/}"
    return 0
  fi
  FAILED=$((FAILED + 1))
  echo "$(scm_ts) Failed to write tags: ${f}" >&2
  return 1
}

scm_apply_plans() {
  local i n=${#PLAN_PATHS[@]}
  (( n > 0 )) || {
    echo "$(scm_ts) Nothing to write in this batch."
    return 0
  }
  echo
  scm_rule
  if [[ -n "${SCM_Q_BATCH_NUM:-}" ]]; then
    echo "$(scm_ts) Batch ${SCM_Q_BATCH_NUM}: applying ${n} planned write(s)…"
  else
    echo "$(scm_ts) Applying ${n} planned write(s)…"
  fi
  echo "$(scm_ts) Directory:  $(scm_abs_dir "${PLAN_PATHS[0]}")"
  scm_rule
  trap scm_ctrl_c INT
  # Apply phase: clear decide question counters so banners stay clean.
  SCM_Q_BATCH_POS=""
  SCM_Q_BATCH_TOTAL=""
  SCM_Q_OVERALL_POS=""
  SCM_Q_OVERALL_TOTAL=""
  scm_proc_begin
  SCM_APPLY_TOTAL=$n
  SCM_APPLY_OVERALL_TOTAL="${ACTIONABLE_COUNT:-}"
  for (( i = 0; i < n; i++ )); do
    SCM_APPLY_INDEX=$((i + 1))
    SCM_APPLY_OVERALL_POS="${PLAN_OVERALL[i]:-}"
    scm_do_tag_write \
      "${PLAN_PATHS[i]}" "${PLAN_MAKE[i]}" "${PLAN_MODEL[i]}" "${PLAN_COMMENT[i]}" "${PLAN_HOW[i]}" "${PLAN_LABEL[i]:-}"
  done
  SCM_APPLY_INDEX=""
  SCM_APPLY_TOTAL=""
  SCM_APPLY_OVERALL_POS=""
  SCM_APPLY_OVERALL_TOTAL=""
  scm_proc_end
  trap scm_ctrl_c INT
  scm_clear_plans
}

scm_normalize_camera_id() {
  local id="${1,,}"
  id="${id//_/-}"
  id="${id// /-}"
  # Contour+2 aliases → one id (plus sign or "plus").
  case "$id" in
    contour|contour2|contour+2|contour-plus-2|contour-plus2|contourplus2)
      printf '%s\n' "contour-plus-2"
      return 0
      ;;
  esac
  printf '%s\n' "$id"
}

# id|label|make|model|comment. Empty comment means "Make Model".
# Order is the interactive menu order. custom is added by the menu, not this table.
SCM_PROFILE_ROWS=(
  "contour-plus-2|Contour+2 Camera|Contour|Contour+2|Contour+2 Camera"
  "gopro|GoPro|GoPro|GoPro|GoPro"
  "gopro-hero4-silver|GoPro Hero4 Silver|GoPro|Hero4 Silver|"
  "gopro-hero6-black|GoPro Hero6 Black|GoPro|Hero6 Black|"
  "gopro-hero7-black|GoPro Hero7 Black|GoPro|Hero7 Black|"
  "gopro-hero10-black|GoPro Hero10 Black|GoPro|Hero10 Black|"
  "gopro-hero12-black|GoPro Hero12 Black|GoPro|Hero12 Black|"
  "gopro-mission1-pro|GoPro Mission 1 Pro|GoPro|Mission 1 Pro|"
  "panasonic-hc-x1600|Panasonic HC-X1600|Panasonic|HC-X1600|"
  "70mai-a510|70mai-A510|70mai|A510|70mai-A510"
  "samsung-s5-neo|Samsung Galaxy S5 Neo|samsung|SM-G903F|"
  "samsung-s9-plus|Samsung Galaxy S9+|samsung|SM-G965U1|"
  "samsung-s21-fe|Samsung Galaxy S21 FE 5G|samsung|SM-G990B|"
  "samsung-s22|Samsung Galaxy S22|samsung|SM-S901B|"
  "samsung-s22-plus|Samsung Galaxy S22+|samsung|SM-S906B|"
  "samsung-s22-ultra|Samsung Galaxy S22 Ultra|samsung|SM-S908B|"
  "samsung-s23|Samsung Galaxy S23|samsung|SM-S911B|"
  "samsung-s23-plus|Samsung Galaxy S23+|samsung|SM-S916B|"
  "samsung-s23-ultra|Samsung Galaxy S23 Ultra|samsung|SM-S918B|"
  "samsung-s23-fe|Samsung Galaxy S23 FE|samsung|SM-S711B|"
  "samsung-s24|Samsung Galaxy S24|samsung|SM-S921B|"
  "samsung-s24-plus|Samsung Galaxy S24+|samsung|SM-S926B|"
  "samsung-s24-ultra|Samsung Galaxy S24 Ultra|samsung|SM-S928B|"
  "samsung-s24-fe|Samsung Galaxy S24 FE|samsung|SM-S721B|"
  "samsung-s25|Samsung Galaxy S25|samsung|SM-S931B|"
  "samsung-s25-plus|Samsung Galaxy S25+|samsung|SM-S936B|"
  "samsung-s25-ultra|Samsung Galaxy S25 Ultra|samsung|SM-S938B|"
  "xiaomi-mi-mix-3-5g|Xiaomi Mi MIX 3 5G|Xiaomi|Mi MIX 3 5G|"
  "xiaomi-mi-10t-pro|Xiaomi Mi 10T Pro|Xiaomi|Mi 10T Pro|"
  "motorola-edge-50-fusion|Motorola Edge 50 Fusion|motorola|Edge 50 Fusion|"
  "lg-v20|LG V20|LG|v20|"
  "canon-ixy-digital-50|Canon IXY Digital 50|Canon|IXY DIGITAL 50|"
  "nikon-coolpix-p900|Nikon COOLPIX P900|NIKON|COOLPIX P900|"
  "nikon-d200|Nikon D200|NIKON|NIKON D200|"
)

# Sets SCM_WANT_MAKE / SCM_WANT_MODEL / SCM_WANT_COMMENT / SCM_CAMERA_LABEL from id.
# custom uses SCM_CUSTOM_MAKE / SCM_CUSTOM_MODEL when already set.
scm_set_profile_from_id() {
  local id row pid label make model comment
  id="$(scm_normalize_camera_id "$1")"
  [[ "$id" == 70mai ]] && id="70mai-a510"
  if [[ "$id" == custom ]]; then
    if [[ -z "${SCM_CUSTOM_MAKE:-}" || -z "${SCM_CUSTOM_MODEL:-}" ]]; then
      return 1
    fi
    SCM_WANT_MAKE="$SCM_CUSTOM_MAKE"
    SCM_WANT_MODEL="$SCM_CUSTOM_MODEL"
    SCM_WANT_COMMENT="${SCM_CUSTOM_MAKE} ${SCM_CUSTOM_MODEL}"
    SCM_CAMERA_LABEL="custom (${SCM_WANT_MAKE} / ${SCM_WANT_MODEL})"
    return 0
  fi
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    IFS='|' read -r pid label make model comment <<< "$row"
    [[ "$pid" == "$id" ]] || continue
    SCM_WANT_MAKE="$make"
    SCM_WANT_MODEL="$model"
    if [[ -n "$comment" ]]; then
      SCM_WANT_COMMENT="$comment"
    else
      SCM_WANT_COMMENT="${make} ${model}"
    fi
    SCM_CAMERA_LABEL="$label"
    return 0
  done
  return 1
}

scm_profile_is_samsung() {
  [[ "${1:-}" == samsung-* ]]
}

# Main-menu entries in display order. Samsung profiles collapse into one submenu entry.
# Each item is "id|label"; the submenu id is samsung-submenu.
scm_main_menu_entries() {
  local row pid label samsung_added=0
  SCM_MAIN_MENU_ENTRIES=()
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    pid="${row%%|*}"
    label="${row#*|}"
    label="${label%%|*}"
    if scm_profile_is_samsung "$pid"; then
      if (( ! samsung_added )); then
        label="Samsung (submenu)"
        if scm_profile_is_samsung "${SCM_GUESS_ID:-}"; then
          label="Samsung (submenu) — $(scm_guess_label "$SCM_GUESS_ID")"
        fi
        SCM_MAIN_MENU_ENTRIES+=("samsung-submenu|${label}")
        samsung_added=1
      fi
      continue
    fi
    SCM_MAIN_MENU_ENTRIES+=("${pid}|${label}")
  done
  SCM_MAIN_MENU_ENTRIES+=("custom|Custom Make / Model")
}

scm_samsung_menu_entries() {
  local row pid label
  SCM_SAMSUNG_MENU_ENTRIES=()
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    pid="${row%%|*}"
    scm_profile_is_samsung "$pid" || continue
    label="${row#*|}"
    label="${label%%|*}"
    SCM_SAMSUNG_MENU_ENTRIES+=("${pid}|${label}")
  done
}

# Map a main-menu reply to a profile id, or samsung-submenu.
# Menu keys follow the displayed main menu. Profile ids such as panasonic-hc-x1600 still work.
scm_profile_id_from_choice() {
  local choice="$1" row pid n entry
  case "$choice" in
    c|custom) printf '%s\n' custom; return 0 ;;
    q) printf '%s\n' q; return 0 ;;
  esac
  if [[ "$choice" =~ ^[0-9]+$ ]]; then
    n=$((10#$choice))
    scm_main_menu_entries
    if (( n >= 1 && n <= ${#SCM_MAIN_MENU_ENTRIES[@]} )); then
      entry="${SCM_MAIN_MENU_ENTRIES[n-1]}"
      printf '%s\n' "${entry%%|*}"
      return 0
    fi
    return 1
  fi
  choice="$(scm_normalize_camera_id "$choice")"
  [[ "$choice" == 70mai ]] && choice="70mai-a510"
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    pid="${row%%|*}"
    if [[ "$pid" == "$choice" ]]; then
      printf '%s\n' "$pid"
      return 0
    fi
  done
  return 1
}

scm_samsung_id_from_choice() {
  local choice="$1" n entry row pid
  if [[ "$choice" =~ ^[0-9]+$ ]]; then
    n=$((10#$choice))
    scm_samsung_menu_entries
    if (( n >= 1 && n <= ${#SCM_SAMSUNG_MENU_ENTRIES[@]} )); then
      entry="${SCM_SAMSUNG_MENU_ENTRIES[n-1]}"
      printf '%s\n' "${entry%%|*}"
      return 0
    fi
    return 1
  fi
  choice="$(scm_normalize_camera_id "$choice")"
  scm_profile_is_samsung "$choice" || return 1
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    pid="${row%%|*}"
    if [[ "$pid" == "$choice" ]]; then
      printf '%s\n' "$pid"
      return 0
    fi
  done
  return 1
}

# Two-digit menu key for profile row index (1-based). Custom is the next number.
scm_profile_menu_key() {
  printf '%02d' "$1"
}

scm_profile_menu_key_for_id() {
  local want="$1" n=0 entry
  scm_profile_is_samsung "$want" && want="samsung-submenu"
  scm_main_menu_entries
  for entry in "${SCM_MAIN_MENU_ENTRIES[@]}"; do
    n=$((n + 1))
    if [[ "${entry%%|*}" == "$want" ]]; then
      scm_profile_menu_key "$n"
      return 0
    fi
  done
  return 1
}

scm_samsung_menu_key_for_id() {
  local want="$1" n=0 entry
  scm_samsung_menu_entries
  for entry in "${SCM_SAMSUNG_MENU_ENTRIES[@]}"; do
    n=$((n + 1))
    if [[ "${entry%%|*}" == "$want" ]]; then
      scm_profile_menu_key "$n"
      return 0
    fi
  done
  return 1
}

scm_guess_label() {
  local id="${1:-$SCM_GUESS_ID}" row
  [[ -n "$id" ]] || { printf '%s\n' "none"; return 0; }
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    if [[ "${row%%|*}" == "$id" ]]; then
      row="${row#*|}"
      printf '%s\n' "${row%%|*}"
      return 0
    fi
  done
  printf '%s\n' "$id"
}

scm_apply_remembered_guess_profile() {
  if [[ "${SAME_GUESS_PROFILE}" == custom ]]; then
    SCM_CUSTOM_MAKE="$SAME_GUESS_CUSTOM_MAKE"
    SCM_CUSTOM_MODEL="$SAME_GUESS_CUSTOM_MODEL"
    scm_set_profile_from_id custom
    return $?
  fi
  scm_set_profile_from_id "$SAME_GUESS_PROFILE"
}

scm_remember_guess_profile() {
  SAME_GUESS_ACTIVE=1
  SAME_GUESS_KEY="${SCM_GUESS_ID}"
  if [[ "${SCM_CAMERA_LABEL}" == custom* ]]; then
    SAME_GUESS_PROFILE=custom
    SAME_GUESS_CUSTOM_MAKE="$SCM_WANT_MAKE"
    SAME_GUESS_CUSTOM_MODEL="$SCM_WANT_MODEL"
  else
    SAME_GUESS_PROFILE=""
    local row
    for row in "${SCM_PROFILE_ROWS[@]}"; do
      if [[ "${row#*|}" == "${SCM_CAMERA_LABEL}|"* ]]; then
        SAME_GUESS_PROFILE="${row%%|*}"
        break
      fi
    done
    if [[ -z "$SAME_GUESS_PROFILE" ]]; then
      # Label may not include the trailing fields; match by Make/Model/Comment.
      local pid label make model comment
      for row in "${SCM_PROFILE_ROWS[@]}"; do
        IFS='|' read -r pid label make model comment <<< "$row"
        if [[ "$make" == "$SCM_WANT_MAKE" && "$model" == "$SCM_WANT_MODEL" ]]; then
          SAME_GUESS_PROFILE="$pid"
          break
        fi
      done
    fi
  fi
}

scm_ask_custom_make_model() {
  local make model
  if (( ! script_is_run_interactively )); then
    echo "$(scm_ts) Custom camera needs --make and --model (non-interactive)." >&2
    return 1
  fi
  printf '%s Make: ' "$(scm_ts)"
  scm_prompt_wait_begin
  read -r make || { scm_prompt_wait_end; return 1; }
  scm_prompt_wait_end
  printf '%s Model: ' "$(scm_ts)"
  scm_prompt_wait_begin
  read -r model || { scm_prompt_wait_end; return 1; }
  scm_prompt_wait_end
  make="${make#"${make%%[![:space:]]*}"}"
  make="${make%"${make##*[![:space:]]}"}"
  model="${model#"${model%%[![:space:]]*}"}"
  model="${model%"${model##*[![:space:]]}"}"
  [[ -n "$make" && -n "$model" ]] || {
    echo "$(scm_ts) Make and Model must be non-empty." >&2
    return 1
  }
  SCM_CUSTOM_MAKE="$make"
  SCM_CUSTOM_MODEL="$model"
  return 0
}

# --camera / --make --model force one profile. Otherwise profiles are chosen per file.
scm_choose_camera_profile() {
  if [[ -n "${CAMERA_CLI:-}" ]]; then
    if [[ "$(scm_normalize_camera_id "$CAMERA_CLI")" == custom ]]; then
      if [[ -z "${SCM_CUSTOM_MAKE:-}" || -z "${SCM_CUSTOM_MODEL:-}" ]]; then
        scm_ask_custom_make_model || return 1
      fi
    fi
    scm_set_profile_from_id "$CAMERA_CLI" || {
      echo "$(scm_ts) Unknown --camera: ${CAMERA_CLI}" >&2
      return 1
    }
    SCM_FORCE_CAMERA=1
    return 0
  fi
  if [[ -n "${SCM_CUSTOM_MAKE:-}" && -n "${SCM_CUSTOM_MODEL:-}" ]]; then
    scm_set_profile_from_id custom || return 1
    SCM_FORCE_CAMERA=1
    return 0
  fi
  SCM_FORCE_CAMERA=0
  SCM_CAMERA_LABEL="per file"
  return 0
}

scm_print_guess_lines() {
  local glabel
  if (( SCM_FORCE_CAMERA )); then
    return 0
  fi
  if [[ -n "${SCM_GUESS_ID}" ]]; then
    glabel="$(scm_guess_label "$SCM_GUESS_ID")"
    echo "  Guess: ${glabel}"
    echo "  From: ${SCM_GUESS_SOURCE}"
  else
    echo "  Guess: none"
    echo "  From: no Make/Model/Comment match, and no camera name in metadata or filename"
  fi
}

scm_boxes_available() {
  type -fP boxes >/dev/null 2>&1
}

# Use boxes for the Current / Proposed table when present. If missing, offer an
# install only when this session is root; otherwise keep the plain table.
scm_ensure_boxes() {
  SCM_USE_BOXES=0
  if scm_boxes_available; then
    SCM_USE_BOXES=1
    return 0
  fi
  echo "$(scm_ts) boxes is not installed."
  # _script_header.sh already offers an optional boxes install at startup.
  if declare -F check_if_installed >/dev/null 2>&1; then
    if [[ "$(id -u)" -eq 0 ]]; then
      echo "  Suggest: apt install boxes"
    else
      echo "  Not root — cannot install boxes. Try: apt install boxes"
    fi
  elif (( script_is_run_interactively )) && [[ "$(id -u)" -eq 0 ]] && command -v apt-get >/dev/null 2>&1; then
    echo "  The boxed Current / Proposed table needs boxes."
    if declare -F pgm_prompt_before_apt_install >/dev/null 2>&1 \
      && pgm_prompt_before_apt_install boxes; then
      pgm_apt_install_packages boxes || true
    fi
  elif [[ "$(id -u)" -eq 0 ]]; then
    echo "  Suggest: apt install boxes"
  else
    echo "  Not root — cannot install boxes. Try: apt install boxes"
  fi
  if scm_boxes_available; then
    SCM_USE_BOXES=1
    echo "$(scm_ts) boxes is installed; the Current / Proposed table will use a box."
    return 0
  fi
  echo "$(scm_ts) Using the plain Current / Proposed table."
  return 0
}

# Proposed Make/Model/Comment for a profile id. Empty when there is no guess yet.
scm_profile_proposed_tags() {
  local id="${1:-}" row pid label make model comment
  SCM_PROP_MAKE=""
  SCM_PROP_MODEL=""
  SCM_PROP_COMMENT=""
  [[ -n "$id" ]] || return 1
  id="$(scm_normalize_camera_id "$id")"
  [[ "$id" == 70mai ]] && id="70mai-a510"
  for row in "${SCM_PROFILE_ROWS[@]}"; do
    IFS='|' read -r pid label make model comment <<< "$row"
    [[ "$pid" == "$id" ]] || continue
    SCM_PROP_MAKE="$make"
    SCM_PROP_MODEL="$model"
    if [[ -n "$comment" ]]; then
      SCM_PROP_COMMENT="$comment"
    else
      SCM_PROP_COMMENT="${make} ${model}"
    fi
    return 0
  done
  return 1
}

scm_colors_on() {
  (( ${SCRIPT_USE_COLORS:-0} )) && [[ -n "${SCRIPT_C_G:-}" && -n "${SCRIPT_C_0:-}" ]]
}

# Print TEXT padded to WIDTH. Colour only the visible title, not the padding.
scm_print_title_cell() {
  local text="$1" width="$2"
  if scm_colors_on; then
    printf '%s%-*s%s' "$SCRIPT_C_G" "$width" "$text" "$SCRIPT_C_0"
  else
    printf '%-*s' "$width" "$text"
  fi
}

scm_dash_text() {
  local width="$1" i out=""
  (( width < 1 )) && width=1
  for (( i = 0; i < width; i++ )); do
    out+="-"
  done
  printf '%s' "$out"
}

scm_dash_line() {
  scm_dash_text "$1"
  printf '\n'
}

scm_print_current_proposed() {
  local prop_make="${1:-}" prop_model="${2:-}" prop_comment="${3:-}"
  local cur_make cur_model cur_comment
  local w_tag=10 w_cur=7 w_prop=8
  local line inner
  cur_make="$(scm_disp_tag "$SCM_CUR_MAKE")"
  cur_model="$(scm_disp_tag "$SCM_CUR_MODEL")"
  cur_comment="$(scm_disp_tag "$SCM_CUR_COMMENT")"
  [[ -n "$prop_make" ]] || prop_make="(choose a profile)"
  [[ -n "$prop_model" ]] || prop_model="(choose a profile)"
  [[ -n "$prop_comment" ]] || prop_comment="(choose a profile)"
  for line in "$cur_make" "$cur_model" "$cur_comment" Current; do
    (( ${#line} > w_cur )) && w_cur=${#line}
  done
  for line in "$prop_make" "$prop_model" "$prop_comment" Proposed; do
    (( ${#line} > w_prop )) && w_prop=${#line}
  done

  if (( SCM_USE_BOXES )) && scm_boxes_available; then
    inner=$(( 1 + w_tag + 1 + w_cur + 2 + w_prop + 1 ))
    printf '+%s+\n' "$(scm_dash_text "$inner")"
    printf '| '
    scm_print_title_cell "Tag" "$w_tag"
    printf ' '
    scm_print_title_cell "Current" "$w_cur"
    printf '  '
    scm_print_title_cell "Proposed" "$w_prop"
    printf ' |\n'
    scm_dash_line $(( inner + 2 ))
    printf '| %-10s %-*s  %-*s |\n' "Make" "$w_cur" "$cur_make" "$w_prop" "$prop_make"
    printf '| %-10s %-*s  %-*s |\n' "Model" "$w_cur" "$cur_model" "$w_prop" "$prop_model"
    printf '| %-10s %-*s  %-*s |\n' "Comment" "$w_cur" "$cur_comment" "$w_prop" "$prop_comment"
    printf '+%s+\n' "$(scm_dash_text "$inner")"
  else
    printf '  '
    scm_print_title_cell "" 10
    printf ' '
    scm_print_title_cell "Current" "$w_cur"
    printf '  '
    scm_print_title_cell "Proposed" "$w_prop"
    printf '\n'
    printf '  '
    scm_dash_line $(( 10 + 1 + w_cur + 2 + w_prop ))
    printf '  %-10s %-*s  %s\n' "Make" "$w_cur" "$cur_make" "$prop_make"
    printf '  %-10s %-*s  %s\n' "Model" "$w_cur" "$cur_model" "$prop_model"
    printf '  %-10s %-*s  %s\n' "Comment" "$w_cur" "$cur_comment" "$prop_comment"
  fi
}

scm_print_guess_table() {
  if scm_profile_proposed_tags "${SCM_GUESS_ID:-}"; then
    scm_print_current_proposed "$SCM_PROP_MAKE" "$SCM_PROP_MODEL" "$SCM_PROP_COMMENT"
  else
    scm_print_current_proposed "" "" ""
  fi
}

# Samsung submenu. Return 0 when a Samsung profile is chosen, 1 to go back, 2 to quit.
scm_ask_samsung_submenu() {
  local choice entry label def="" n reply_shown
  local -a menu_items=()

  if scm_profile_is_samsung "${SCM_GUESS_ID:-}"; then
    def="$(scm_samsung_menu_key_for_id "$SCM_GUESS_ID" || true)"
  fi

  while true; do
    echo
    if declare -F script_print_question >/dev/null 2>&1; then
      script_print_question "Samsung camera profile:"
    else
      echo "Samsung camera profile:"
    fi
    echo

    menu_items=()
    scm_samsung_menu_entries
    n=0
    for entry in "${SCM_SAMSUNG_MENU_ENTRIES[@]}"; do
      n=$((n + 1))
      label="${entry#*|}"
      menu_items+=("$(scm_profile_menu_key "$n")|${label}")
    done
    menu_items+=("0|Back to camera profiles" "q|Quit")

    if declare -F script_arrow_menu >/dev/null 2>&1; then
      scm_arrow_menu "$def" "${menu_items[@]}"
    else
      local item mk mlabel
      for item in "${menu_items[@]}"; do
        mk="${item%%|*}"
        mlabel="${item#*|}"
        echo "  [${mk}] ${mlabel}"
      done
      echo
      if [[ -n "$def" ]]; then
        printf '%s Samsung profile [%s]: ' "$(scm_ts)" "$def"
      else
        printf '%s Samsung number: ' "$(scm_ts)"
      fi
      scm_prompt_wait_begin
      read -r REPLY || REPLY=""
      scm_prompt_wait_end
      if [[ -z "${REPLY:-}" && -n "$def" ]]; then
        REPLY="$def"
      fi
    fi

    if [[ -z "${REPLY:-}" ]]; then
      echo "$(scm_ts) Choose a Samsung profile number, 0 to go back, or q."
      continue
    fi
    reply_shown="$REPLY"
    choice="$(scm_choice "$REPLY")"
    case "$choice" in
      0)
        scm_print_selected "0 = Back to camera profiles"
        return 1
        ;;
      q)
        scm_print_selected "q = Quit"
        return 2
        ;;
    esac
    if ! choice="$(scm_samsung_id_from_choice "$choice")"; then
      echo "$(scm_ts) Unknown choice: ${REPLY}. Use a number from the list, 0, or q."
      continue
    fi
    scm_set_profile_from_id "$choice" || continue
    scm_print_selected "${reply_shown} = ${SCM_CAMERA_LABEL}"
    return 0
  done
}

# Choose the profile for this file. Return 0 chosen, 2 quit, 3 begin apply, 4 skip.
# auto=1 uses the guess / same-guess / --camera without asking.
scm_resolve_profile_for_file() {
  local f="$1" auto="${2:-0}"
  local choice row label def="" n keys entry sub_rc
  local -a menu_items=()

  if (( SCM_FORCE_CAMERA )); then
    scm_set_profile_from_id "${CAMERA_CLI:-custom}" || return 1
    return 0
  fi

  # A remembered [s] answer already restored Proposed for this Current.
  if (( SCM_SAME_CURRENT_HIT )); then
    return 0
  fi

  if (( SAME_GUESS_ACTIVE )) && [[ -n "${SCM_GUESS_ID}" && "${SCM_GUESS_ID}" == "${SAME_GUESS_KEY}" ]]; then
    scm_apply_remembered_guess_profile || return 1
    scm_print_processing "$f"
    echo
    scm_print_current_proposed "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"
    echo
    scm_print_guess_lines
    SCM_PROFILE_SAME_GUESS=1
    SCM_TAG_PLAN_NO_BANNER=1
    return 0
  fi

  if (( auto )); then
    if [[ -n "${SCM_GUESS_ID}" ]]; then
      scm_set_profile_from_id "$SCM_GUESS_ID" || return 1
      return 0
    fi
    return 4
  fi

  scm_print_processing "$f"
  echo
  scm_print_guess_table
  echo
  scm_print_guess_lines
  SCM_TAG_PLAN_NO_BANNER=1
  echo
  if [[ -n "${SCM_GUESS_ID}" ]]; then
    def="$(scm_profile_menu_key_for_id "$SCM_GUESS_ID" || true)"
  fi
  if declare -F script_print_question >/dev/null 2>&1; then
    script_print_question "Camera profile for this file (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
  else
    echo "Camera profile for this file (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
  fi
  echo

  while true; do
    menu_items=()
    n=0
    scm_main_menu_entries
    for entry in "${SCM_MAIN_MENU_ENTRIES[@]}"; do
      n=$((n + 1))
      label="${entry#*|}"
      menu_items+=("$(scm_profile_menu_key "$n")|${label}")
    done
    if [[ -n "${SCM_GUESS_ID}" ]]; then
      menu_items+=("s|Same guess: use this profile for later files with the same guess")
    fi
    menu_items+=(
      "b|Begin apply now — write answers so far; ask remaining files later"
      "z|Change batch size (currently ${BATCH_SIZE})"
      "c|Same Current: skip this file and later files with the same Current, until the end of the run"
      "n|Skip this file"
      "q|Quit"
    )
    if declare -F script_arrow_menu >/dev/null 2>&1; then
      scm_arrow_menu "$def" "${menu_items[@]}"
    else
      local item mk mlabel
      for item in "${menu_items[@]}"; do
        mk="${item%%|*}"
        mlabel="${item#*|}"
        echo "  [${mk}] ${mlabel}"
      done
      echo
      if [[ -n "$def" ]]; then
        printf '%s Camera profile [%s]: ' "$(scm_ts)" "$def"
      else
        printf '%s Camera number (no default): ' "$(scm_ts)"
      fi
      scm_prompt_wait_begin
      read -r REPLY || REPLY=""
      scm_prompt_wait_end
      if [[ -z "${REPLY:-}" && -n "$def" ]]; then
        REPLY="$def"
      fi
    fi
    if [[ -z "${REPLY:-}" ]]; then
      echo "$(scm_ts) Choose a profile number, or q."
      continue
    fi
    choice="$(scm_choice "$REPLY")"
    case "$choice" in
      s)
        if [[ -z "${SCM_GUESS_ID}" ]]; then
          echo "$(scm_ts) [s] needs a guess for this file."
          continue
        fi
        # Use the highlighted profile when the arrow menu left one; else the guess.
        if [[ -n "${SCRIPT_ARROW_MENU_LAST_KEY:-}" ]] \
          && choice="$(scm_profile_id_from_choice "$(scm_choice "$SCRIPT_ARROW_MENU_LAST_KEY")")" \
          && [[ "$choice" != q ]]; then
          :
        else
          choice="$SCM_GUESS_ID"
        fi
        if [[ "$choice" == custom ]]; then
          scm_ask_custom_make_model || continue
          scm_set_profile_from_id custom || continue
        else
          scm_set_profile_from_id "$choice" || {
            scm_set_profile_from_id "$SCM_GUESS_ID" || continue
          }
        fi
        scm_print_selected "s = Same guess: use ${SCM_CAMERA_LABEL} for later files with the same guess"
        scm_remember_guess_profile
        echo "$(scm_ts) Later files guessed as $(scm_guess_label "$SCM_GUESS_ID") will use ${SCM_CAMERA_LABEL}."
        return 0
        ;;
      b)
        if (( ${#PLAN_PATHS[@]} == 0 )); then
          echo "$(scm_ts) Nothing queued yet — answer at least one file (or Skip), then [b]."
          continue
        fi
        scm_print_selected "b = Begin apply now (answers so far)"
        echo "$(scm_ts) Stopping decide early — will apply ${#PLAN_PATHS[@]} queued write(s); this file and later ones stay for the next decide round."
        return 3
        ;;
      z)
        scm_print_selected "z = Change batch size"
        scm_prompt_change_batch_size
        if (( SCM_BATCH_SIZE_QUIT )); then
          scm_print_selected "q = Quit"
          echo "$(scm_ts) Quit — abandoning ${#PLAN_PATHS[@]} pending write(s) in this batch."
          scm_clear_plans
          return 2
        fi
        continue
        ;;
      c)
        scm_print_selected "c = Same Current: skip this file and later files with the same Current, until the end of the run"
        scm_remember_skip_current
        echo "$(scm_ts) Later files with this Current Make, Model, and Comment will be skipped until the end of the run."
        return 4
        ;;
      n)
        scm_print_selected "n = Skip this file"
        return 4
        ;;
      q)
        scm_print_selected "q = Quit"
        return 2
        ;;
    esac
    if ! choice="$(scm_profile_id_from_choice "$choice")"; then
      echo "$(scm_ts) Unknown choice: ${REPLY}. Use a number from the list, s, c, n, or q."
      continue
    fi
    case "$choice" in
      samsung-submenu)
        scm_print_selected "${REPLY} = Samsung (submenu)"
        sub_rc=0
        scm_ask_samsung_submenu || sub_rc=$?
        if (( sub_rc == 0 )); then
          return 0
        fi
        if (( sub_rc == 2 )); then
          return 2
        fi
        echo
        if declare -F script_print_question >/dev/null 2>&1; then
          script_print_question "Camera profile for this file (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
        else
          echo "Camera profile for this file (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
        fi
        echo
        continue
        ;;
      custom)
        scm_print_selected "custom = Custom Make / Model"
        scm_ask_custom_make_model || continue
        scm_set_profile_from_id custom || continue
        return 0
        ;;
      *)
        scm_set_profile_from_id "$choice" || continue
        scm_print_selected "${REPLY} = ${SCM_CAMERA_LABEL}"
        return 0
        ;;
    esac
  done
}

scm_print_tag_plan() {
  local f="$1" already_shown=0
  if (( ! SCM_TAG_PLAN_NO_BANNER )); then
    scm_print_processing "$f"
  else
    already_shown=1
  fi
  SCM_TAG_PLAN_NO_BANNER=0
  echo
  scm_print_current_proposed "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"
  echo
  if (( SCM_PROFILE_SAME_GUESS )); then
    echo "  Camera profile: ${SCM_CAMERA_LABEL} (same guess as above)"
    SCM_PROFILE_SAME_GUESS=0
  else
    echo "  Camera profile: ${SCM_CAMERA_LABEL}"
  fi
  if (( ! SCM_FORCE_CAMERA )) && (( ! already_shown )); then
    scm_print_guess_lines
  fi
}

# Decide only (queue writes). Return 2 = quit (abandon current batch plans).
scm_decide_file() {
  local f="$1"
  local def=y keys has_existing=0 auto=0 rc

  scm_read_camera_tags "$f" || {
    scm_print_decide_slot "could not read tags: ${f##*/}"
    echo "$(scm_ts) Could not read tags: ${f}" >&2
    FAILED=$((FAILED + 1))
    return 0
  }

  scm_tags_any_filled && has_existing=1

  # Keep-existing rest-of-run does not need a profile for files that already have tags.
  if (( ALWAYS_KEEP_EXISTING )) && (( has_existing )); then
    KEPT=$((KEPT + 1))
    scm_print_decide_slot "kept existing (no prompt): ${f##*/}"
    echo "$(scm_ts) Kept existing tags (for the rest of this run): ${f##*/}"
    return 0
  fi

  # [c] rest-of-run: same Current as a file already skipped with [c].
  if (( ALWAYS_SKIP_SAME_CURRENT )) && scm_tags_match_skip_current; then
    SKIPPED=$((SKIPPED + 1))
    scm_print_decide_slot "skipped (same Current): ${f##*/}"
    echo "$(scm_ts) Skipped (same Current, for the rest of this run): ${f##*/}"
    return 0
  fi

  auto=0
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    auto=1
  elif (( ALWAYS_APPLY )); then
    auto=1
  elif (( ALWAYS_KEEP_EXISTING )); then
    auto=1
  elif (( ALWAYS_APPLY_EMPTY )) && (( ! has_existing )); then
    auto=1
  elif (( ALWAYS_SAME_CURRENT )) && scm_tags_match_same_current; then
    auto=1
  fi

  SCM_TAG_PLAN_NO_BANNER=0
  SCM_PROFILE_SAME_GUESS=0
  scm_resolve_profile_for_file "$f" "$auto"
  rc=$?
  if (( rc == 2 )); then
    echo "$(scm_ts) Quit — abandoning ${#PLAN_PATHS[@]} pending write(s) in this batch."
    scm_clear_plans
    return 2
  fi
  if (( rc == 3 )); then
    return 3
  fi
  if (( rc == 4 )); then
    if (( auto )); then
      SKIPPED=$((SKIPPED + 1))
      scm_print_decide_slot "no camera guess (skipped): ${f##*/}"
      echo "$(scm_ts) Skipped (no camera guess): ${f##*/}"
    else
      SKIPPED=$((SKIPPED + 1))
      echo "$(scm_ts) Skipped: ${f##*/}"
    fi
    return 0
  fi
  if (( rc != 0 )); then
    FAILED=$((FAILED + 1))
    echo "$(scm_ts) Could not set camera profile: ${f}" >&2
    return 0
  fi

  if scm_tags_match_wanted "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"; then
    ALREADY=$((ALREADY + 1))
    scm_print_decide_slot "already tagged (no prompt): ${f##*/}"
    if (( VERBOSE )); then
      echo "$(scm_ts) Already tagged (${SCM_CAMERA_LABEL}): ${f##*/}"
      printf '  %-10s %s\n' "Make" "$(scm_disp_tag "$SCM_CUR_MAKE")"
      printf '  %-10s %s\n' "Model" "$(scm_disp_tag "$SCM_CUR_MODEL")"
      printf '  %-10s %s\n' "Comment" "$(scm_disp_tag "$SCM_CUR_COMMENT")"
    fi
    return 0
  fi

  NEED=$((NEED + 1))
  scm_tags_any_filled && has_existing=1
  if (( has_existing )); then
    def=m
  fi

  # Rest-of-run: keep existing non-matching tags; only auto-tag fully empty files.
  if (( ALWAYS_KEEP_EXISTING )); then
    if (( has_existing )); then
      KEPT=$((KEPT + 1))
      scm_print_decide_slot "kept existing (no prompt): ${f##*/}"
      echo "$(scm_ts) Kept existing tags (for the rest of this run): ${f##*/}"
      return 0
    fi
    scm_print_tag_plan "$f"
    echo "$(scm_ts) Queued (empty file): ${f##*/}"
    scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "empty file"
    return 0
  fi

  # Rest-of-run: overwrite every mismatch.
  if (( ALWAYS_APPLY )); then
    scm_print_tag_plan "$f"
    echo "$(scm_ts) Queued (overwrite): ${f##*/}"
    scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "overwrite"
    return 0
  fi

  # Rest-of-run: same Current as the file where [s] was chosen → write Proposed.
  if (( ALWAYS_SAME_CURRENT )) && scm_tags_match_same_current; then
    scm_print_tag_plan "$f"
    echo "$(scm_ts) Queued (same Current, write Proposed): ${f##*/}"
    scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "same Current"
    return 0
  fi

  # Rest-of-run: auto-fill fully empty files; still ask when tags already exist.
  if (( ALWAYS_APPLY_EMPTY )) && (( ! has_existing )); then
    scm_print_tag_plan "$f"
    echo "$(scm_ts) Queued (empty file): ${f##*/}"
    scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "empty file"
    return 0
  fi

  # -y / non-interactive: safe — only tag fully empty; keep differing existing tags.
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    scm_print_tag_plan "$f"
    if (( has_existing )); then
      KEPT=$((KEPT + 1))
      echo "$(scm_ts) Kept existing tags (-y does not overwrite): ${f##*/}"
      return 0
    fi
    echo "$(scm_ts) Queued (empty file): ${f##*/}"
    scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "empty file"
    return 0
  fi

  scm_print_tag_plan "$f"
  echo
  local -a menu_opts=() item mk mlabel
  if (( has_existing )); then
    echo "  Tags are already filled but do not match ${SCM_CAMERA_LABEL}."
    menu_opts=(
      "m|Merge — fill only empty fields; keep non-empty Make/Model/Comment"
      "s|Same Current as above: write Proposed, for this file and the rest of this run"
      "y|Overwrite with ${SCM_CAMERA_LABEL}"
      "k|Keep current tags on this file"
      "c|Same Current: skip this file and later files with the same Current, until the end of the run"
      "a|Overwrite this and every later file that differs"
      "R|Keep existing tags for the rest of this run (only tag fully empty files)"
      "b|Begin apply now — write answers so far; ask remaining files later"
      "z|Change batch size (currently ${BATCH_SIZE})"
      "n|Skip this file"
      "q|Quit (abandon this batch's pending writes)"
    )
    keys="$(scm_keys "$def" m s y k c a K b z n q)"
  else
    menu_opts=(
      "y|Apply this file"
      "a|Apply this file and every later empty file (still ask when tags exist)"
      "b|Begin apply now — write answers so far; ask remaining files later"
      "z|Change batch size (currently ${BATCH_SIZE})"
      "n|Skip this file"
      "q|Quit (abandon this batch's pending writes)"
    )
    keys="$(scm_keys "$def" y a b z n q)"
  fi

  if declare -F script_print_question >/dev/null 2>&1; then
    script_print_question "Set camera metadata (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
  else
    echo "Set camera metadata (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
  fi
  echo

  while true; do
    if declare -F script_arrow_menu >/dev/null 2>&1; then
      scm_arrow_menu "$def" "${menu_opts[@]}"
    else
      for item in "${menu_opts[@]}"; do
        mk="${item%%|*}"
        if [[ "$mk" == R ]]; then
          mk_disp="$(scm_k K "$def")"
        else
          mk_disp="$(scm_k "$mk" "$def")"
        fi
        mlabel="${item#*|}"
        if declare -F script_echo_option >/dev/null 2>&1; then
          script_echo_option "  [${mk_disp}] ${mlabel}"
        else
          printf '  [%s] %s\n' "$mk_disp" "$mlabel"
        fi
      done
      echo
      scm_read_key "Set camera metadata [${keys}] (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}): " "$def"
    fi
    case "$(scm_choice "$REPLY")" in
      b)
        if (( ${#PLAN_PATHS[@]} == 0 )); then
          echo "$(scm_ts) Nothing queued yet — answer at least one file (or Skip), then [b]."
          continue
        fi
        scm_print_selected "b = Begin apply now (answers so far)"
        echo "$(scm_ts) Stopping decide early — will apply ${#PLAN_PATHS[@]} queued write(s); this file and later ones stay for the next decide round."
        return 3
        ;;
      z)
        scm_print_selected "z = Change batch size"
        scm_prompt_change_batch_size
        if (( SCM_BATCH_SIZE_QUIT )); then
          scm_print_selected "q = Quit"
          echo "$(scm_ts) Quit — abandoning ${#PLAN_PATHS[@]} pending write(s) in this batch."
          scm_clear_plans
          return 2
        fi
        local _zi _zitem
        for _zi in "${!menu_opts[@]}"; do
          _zitem="${menu_opts[_zi]}"
          if [[ "${_zitem%%|*}" == z ]]; then
            menu_opts[_zi]="z|Change batch size (currently ${BATCH_SIZE})"
            break
          fi
        done
        if declare -F script_print_question >/dev/null 2>&1; then
          script_print_question "Set camera metadata (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
        else
          echo "Set camera metadata (question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL}):"
        fi
        echo
        continue
        ;;
      y)
        if (( has_existing )); then
          scm_print_selected "y = Overwrite with ${SCM_CAMERA_LABEL}"
          echo "$(scm_ts) Queued (overwrite): ${f##*/}"
          scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "overwrite"
        else
          scm_print_selected "y = Apply this file"
          echo "$(scm_ts) Queued (apply): ${f##*/}"
          scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "apply"
        fi
        return 0
        ;;
      m)
        if (( ! has_existing )); then
          echo "$(scm_ts) Merge is only for files that already have some tags."
          continue
        fi
        scm_print_selected "m = Merge — fill only empty fields"
        scm_compute_merged_tags "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"
        if ! scm_merged_changes_anything; then
          KEPT=$((KEPT + 1))
          echo "$(scm_ts) Nothing empty to fill; kept current tags: ${f##*/}"
          return 0
        fi
        printf '  %-10s %-24s %s\n' "Make" "$(scm_disp_tag "$SCM_CUR_MAKE")" "$SCM_MERGED_MAKE"
        printf '  %-10s %-24s %s\n' "Model" "$(scm_disp_tag "$SCM_CUR_MODEL")" "$SCM_MERGED_MODEL"
        printf '  %-10s %-24s %s\n' "Comment" "$(scm_disp_tag "$SCM_CUR_COMMENT")" "$SCM_MERGED_COMMENT"
        echo "$(scm_ts) Queued (merge empties): ${f##*/}"
        scm_queue_write "$f" "$SCM_MERGED_MAKE" "$SCM_MERGED_MODEL" "$SCM_MERGED_COMMENT" "merge empties"
        return 0
        ;;
      s)
        if (( ! has_existing )); then
          echo "$(scm_ts) [s] is only for files that already have some tags."
          continue
        fi
        scm_print_selected "s = Same Current as above: write Proposed, for this file and the rest of this run"
        ALWAYS_APPLY=0
        ALWAYS_APPLY_EMPTY=0
        ALWAYS_KEEP_EXISTING=0
        scm_forget_skip_current_triple
        scm_remember_same_current
        echo "$(scm_ts) Queued (overwrite): ${f##*/}"
        scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "same Current"
        echo "$(scm_ts) Later files with this Current Make, Model, and Comment will get ${SCM_CAMERA_LABEL}."
        return 0
        ;;
      c)
        if (( ! has_existing )); then
          echo "$(scm_ts) [c] is only for files that already have some tags."
          continue
        fi
        scm_print_selected "c = Same Current: skip this file and later files with the same Current, until the end of the run"
        scm_remember_skip_current
        SKIPPED=$((SKIPPED + 1))
        echo "$(scm_ts) Skipped: ${f##*/}"
        echo "$(scm_ts) Later files with this Current Make, Model, and Comment will be skipped until the end of the run."
        return 0
        ;;
      k)
        if (( ! has_existing )); then
          echo "$(scm_ts) No existing tags to keep; use Skip or Apply."
          continue
        fi
        # Capital K is rest-of-run; bare k is this file. scm_choice lowercases — distinguish via REPLY.
        if [[ "$REPLY" == "K" ]]; then
          scm_print_selected "K = Keep existing tags for the rest of this run"
          ALWAYS_KEEP_EXISTING=1
          ALWAYS_APPLY=0
          ALWAYS_APPLY_EMPTY=0
          scm_clear_same_current
          scm_clear_skip_current
          KEPT=$((KEPT + 1))
          echo "$(scm_ts) Kept existing tags: ${f##*/}"
          echo "$(scm_ts) Will keep existing tags for later files; only fully empty files get ${SCM_CAMERA_LABEL}."
          return 0
        fi
        scm_print_selected "k = Keep current tags on this file"
        KEPT=$((KEPT + 1))
        echo "$(scm_ts) Kept existing tags: ${f##*/}"
        return 0
        ;;
      r|R)
        if (( ! has_existing )); then
          echo "$(scm_ts) Unknown choice: ${REPLY}."
          continue
        fi
        scm_print_selected "K = Keep existing tags for the rest of this run"
        ALWAYS_KEEP_EXISTING=1
        ALWAYS_APPLY=0
        ALWAYS_APPLY_EMPTY=0
        scm_clear_same_current
        scm_clear_skip_current
        KEPT=$((KEPT + 1))
        echo "$(scm_ts) Kept existing tags: ${f##*/}"
        echo "$(scm_ts) Will keep existing tags for later files; only fully empty files get ${SCM_CAMERA_LABEL}."
        return 0
        ;;
      a)
        if (( has_existing )); then
          scm_print_selected "a = Overwrite this and every later file that differs"
          ALWAYS_APPLY=1
          ALWAYS_APPLY_EMPTY=0
          ALWAYS_KEEP_EXISTING=0
          scm_clear_same_current
          scm_clear_skip_current
          echo "$(scm_ts) Queued (overwrite): ${f##*/}"
          scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "overwrite"
          echo "$(scm_ts) Will overwrite differing tags with ${SCM_CAMERA_LABEL} on every later file."
        else
          scm_print_selected "a = Apply this file and every later empty file"
          ALWAYS_APPLY_EMPTY=1
          ALWAYS_APPLY=0
          ALWAYS_KEEP_EXISTING=0
          scm_clear_same_current
          scm_clear_skip_current
          echo "$(scm_ts) Queued (apply): ${f##*/}"
          scm_queue_write "$f" "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT" "apply"
          echo "$(scm_ts) Will apply ${SCM_CAMERA_LABEL} to every later empty file; still ask when tags already exist."
        fi
        return 0
        ;;
      n)
        scm_print_selected "n = Skip this file"
        SKIPPED=$((SKIPPED + 1))
        echo "$(scm_ts) Skipped: ${f##*/}"
        return 0
        ;;
      q)
        scm_print_selected "q = Quit"
        echo "$(scm_ts) Quit — abandoning ${#PLAN_PATHS[@]} pending write(s) in this batch."
        scm_clear_plans
        return 2
        ;;
      *)
        echo "$(scm_ts) Unknown choice: ${REPLY}."
        ;;
    esac
  done
}

scm_default_batch_size_for_count() {
  local n="$1"
  if (( n <= 0 )); then
    printf '%s\n' "1"
  elif (( n <= 50 )); then
    printf '%s\n' "$n"
  else
    printf '%s\n' "50"
  fi
}

scm_prescan_progress_line() {
  local done="$1" total="$2" name="$3"
  local pct=0 bar msg width room bar_w=20 base
  if (( total > 0 )); then
    pct=$(( done * 100 / total ))
  fi
  (( pct > 100 )) && pct=100
  bar="$(scm_make_bar "$pct" "$bar_w")"
  base="${name##*/}"
  printf -v msg '%s Pre-scan  %3d%% [%s]  %s/%s' \
    "$(scm_ts)" "$pct" "$bar" "$done" "$total"
  width="${COLUMNS:-80}"
  [[ "$width" =~ ^[0-9]+$ ]] || width=80
  room=$(( width - ${#msg} - 2 ))
  if (( room >= 8 )) && [[ -n "$base" ]]; then
    if (( ${#base} > room )); then
      base="…${base: -$(( room - 1 ))}"
    fi
    msg+="  ${base}"
  fi
  if (( ${#msg} > width )); then
    msg="${msg:0:width}"
  fi
  printf '\r%s\033[K' "$msg"
  SCM_PROGRESS_ACTIVE=1
}

# Count already-tagged; keep only files that still need a decision.
# With --camera, match that profile. Otherwise match the guessed profile.
# Unreadable tags stay actionable so decide can report FAILED. Sets ACTIONABLE / ACTIONABLE_COUNT.
scm_prescan_actionable() {
  local f i n=${#FILES[@]} done match_label
  ACTIONABLE=()
  ALREADY=0
  echo
  if (( SCM_FORCE_CAMERA )); then
    echo "$(scm_ts) Pre-scan: checking ${n} video file(s) against ${SCM_CAMERA_LABEL}…"
  else
    echo "$(scm_ts) Pre-scan: reading tags and guessing a camera profile for ${n} video file(s)…"
  fi
  for (( i = 0; i < n; i++ )); do
    f="${FILES[i]}"
    done=$((i + 1))
    if (( VERBOSE )); then
      scm_progress_end
    else
      scm_prescan_progress_line "$done" "$n" "$f"
    fi
    if ! scm_read_camera_tags "$f"; then
      ACTIONABLE+=("$f")
      continue
    fi
    match_label=""
    if (( SCM_FORCE_CAMERA )); then
      if scm_tags_match_wanted "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"; then
        match_label="$SCM_CAMERA_LABEL"
      fi
    elif [[ -n "${SCM_GUESS_ID}" ]] && scm_set_profile_from_id "$SCM_GUESS_ID"; then
      if scm_tags_match_wanted "$SCM_WANT_MAKE" "$SCM_WANT_MODEL" "$SCM_WANT_COMMENT"; then
        match_label="$SCM_CAMERA_LABEL"
      fi
    fi
    if [[ -n "$match_label" ]]; then
      ALREADY=$((ALREADY + 1))
      if (( VERBOSE )); then
        echo "$(scm_ts) Already tagged (${match_label}): ${f##*/}"
        printf '  %-10s %s\n' "Make" "$(scm_disp_tag "$SCM_CUR_MAKE")"
        printf '  %-10s %s\n' "Model" "$(scm_disp_tag "$SCM_CUR_MODEL")"
        printf '  %-10s %s\n' "Comment" "$(scm_disp_tag "$SCM_CUR_COMMENT")"
      fi
      continue
    fi
    ACTIONABLE+=("$f")
    if (( VERBOSE )) && (( ! SCM_FORCE_CAMERA )); then
      if [[ -n "${SCM_GUESS_ID}" ]]; then
        echo "$(scm_ts) Guess $(scm_guess_label "$SCM_GUESS_ID") (${SCM_GUESS_SOURCE}): ${f##*/}"
      else
        echo "$(scm_ts) Guess none: ${f##*/}"
      fi
    fi
  done
  scm_progress_end
  ACTIONABLE_COUNT=${#ACTIONABLE[@]}
  if (( ! SCM_FORCE_CAMERA )); then
    SCM_CAMERA_LABEL="per file"
    SCM_WANT_MAKE=""
    SCM_WANT_MODEL=""
    SCM_WANT_COMMENT=""
  fi
  echo "$(scm_ts) Pre-scan done: ${ALREADY} already tagged, ${ACTIONABLE_COUNT} need a decision (of ${SCANNED} scanned)."
}

scm_ask_batch_size() {
  local n="$ACTIONABLE_COUNT" def input
  if (( n <= 0 )); then
    BATCH_SIZE=0
    echo "$(scm_ts) Batch size: n/a (nothing needs a decision)."
    return 0
  fi
  def="$(scm_default_batch_size_for_count "$n")"
  if [[ -n "${BATCH_SIZE_CLI:-}" ]]; then
    BATCH_SIZE="$BATCH_SIZE_CLI"
    echo "$(scm_ts) Batch size: ${BATCH_SIZE} (--batch-size)."
    return 0
  fi
  if [[ -n "${SCM_BATCH_SIZE:-}" ]]; then
    if [[ "${SCM_BATCH_SIZE}" =~ ^[1-9][0-9]*$ ]]; then
      BATCH_SIZE="$SCM_BATCH_SIZE"
      echo "$(scm_ts) Batch size: ${BATCH_SIZE} (SCM_BATCH_SIZE)."
      return 0
    fi
    echo "$(scm_ts) Invalid SCM_BATCH_SIZE=${SCM_BATCH_SIZE}; asking interactively." >&2
  fi
  if (( DO_YES )) || (( ! script_is_run_interactively )); then
    BATCH_SIZE="$def"
    echo "$(scm_ts) Batch size: ${BATCH_SIZE} (non-interactive default)."
    return 0
  fi
  echo
  echo "$(scm_ts) Total video files in this run: ${SCANNED}"
  echo "  Already tagged: ${ALREADY}"
  echo "  Need a decision: ${n}"
  if (( n <= 50 )); then
    echo "  Suggested batch size: ${def} (all remaining in one go; ≤ 50)."
  else
    echo "  Suggested batch size: ${def} (of ${n}). Decide first, then write, then next batch."
  fi
  echo "  Enter how many files to decide before applying writes, or q to quit."
  while true; do
    printf '%s Batch size [%s]: ' "$(scm_ts)" "$def"
    scm_prompt_wait_begin
    read -r input || input=""
    scm_prompt_wait_end
    input="${input%"${input##*[![:space:]]}"}"
    input="${input#"${input%%[![:space:]]*}"}"
    if [[ -z "$input" ]]; then
      BATCH_SIZE="$def"
      break
    fi
    if [[ "${input,,}" == q ]]; then
      scm_print_selected "q = Quit"
      echo "$(scm_ts) Quit."
      scm_print_summary
      exit 0
    fi
    if [[ "$input" =~ ^[1-9][0-9]*$ ]]; then
      BATCH_SIZE="$input"
      break
    fi
    echo "$(scm_ts) Enter a positive integer, q to quit, or press Enter for ${def}."
  done
  scm_print_selected "batch size ${BATCH_SIZE}"
}

# After BATCH_SIZE changes mid-decide: refresh question X of Y for the current batch.
scm_refresh_batch_question_totals() {
  local start max_in_batch
  [[ -n "${SCM_Q_OVERALL_POS:-}" && -n "${SCM_Q_BATCH_POS:-}" && -n "${SCM_Q_OVERALL_TOTAL:-}" ]] || return 0
  (( BATCH_SIZE > 0 )) || return 0
  start=$(( SCM_Q_OVERALL_POS - SCM_Q_BATCH_POS + 1 ))
  max_in_batch=$(( SCM_Q_OVERALL_TOTAL - start + 1 ))
  (( max_in_batch < 1 )) && max_in_batch=1
  SCM_Q_BATCH_TOTAL=$BATCH_SIZE
  (( SCM_Q_BATCH_TOTAL > max_in_batch )) && SCM_Q_BATCH_TOTAL=$max_in_batch
  (( SCM_Q_BATCH_TOTAL < SCM_Q_BATCH_POS )) && SCM_Q_BATCH_TOTAL=$SCM_Q_BATCH_POS
}

# Prompt for a new BATCH_SIZE during a per-file question. Caller continues the same prompt.
scm_prompt_change_batch_size() {
  local def input rem start
  SCM_BATCH_SIZE_QUIT=0
  start=$(( SCM_Q_OVERALL_POS - SCM_Q_BATCH_POS + 1 ))
  rem=$(( SCM_Q_OVERALL_TOTAL - start + 1 ))
  def="$BATCH_SIZE"
  (( def < 1 )) && def="$(scm_default_batch_size_for_count "$rem")"
  echo
  echo "$(scm_ts) Current batch size: ${BATCH_SIZE}"
  echo "  Files from the start of this batch to the end of the run: ${rem}"
  echo "  Larger → keep deciding in this round. Smaller → apply sooner (after this file if you are already past the new size)."
  echo "  Enter a new batch size, or q to quit."
  while true; do
    printf '%s New batch size [%s]: ' "$(scm_ts)" "$def"
    scm_prompt_wait_begin
    read -r input || input=""
    scm_prompt_wait_end
    input="${input%"${input##*[![:space:]]}"}"
    input="${input#"${input%%[![:space:]]*}"}"
    if [[ -z "$input" ]]; then
      BATCH_SIZE="$def"
      break
    fi
    if [[ "${input,,}" == q ]]; then
      SCM_BATCH_SIZE_QUIT=1
      return 0
    fi
    if [[ "$input" =~ ^[1-9][0-9]*$ ]]; then
      BATCH_SIZE="$input"
      break
    fi
    echo "$(scm_ts) Enter a positive integer, q to quit, or press Enter for ${def}."
  done
  scm_print_selected "batch size ${BATCH_SIZE}"
  scm_refresh_batch_question_totals
  echo "$(scm_ts) Batch size is now ${BATCH_SIZE} (this round: question ${SCM_Q_BATCH_POS}/${SCM_Q_BATCH_TOTAL})."
}

scm_print_summary() {
  local end_str wall_sec wall_time other_sec
  (( SCM_SUMMARY_DONE )) && return 0
  SCM_SUMMARY_DONE=1
  end_str="$(scm_wall_clock_now)"
  wall_sec=$(( $(date +%s) - ${SCM_SCRIPT_START_EPOCH:-$(date +%s)} ))
  (( wall_sec < 0 )) && wall_sec=0
  other_sec=$(( wall_sec - SCM_PROC_SEC - SCM_PROMPT_WAIT_SEC ))
  (( other_sec < 0 )) && other_sec=0
  wall_time="$(scm_format_elapsed "$wall_sec")"

  echo
  scm_rule
  echo "$(scm_ts) SUMMARY"
  scm_rule
  if declare -F script_summary_print_identity >/dev/null 2>&1; then
    script_summary_print_identity 22
  else
    printf '  %-22s %s\n' "Script:" "$(script_live_basename 2>/dev/null || basename -- "$0")"
    printf '  %-22s %s\n' "Version:" "${SCRIPT_VERSION_NUMBER:-unknown}"
  fi
  if (( SCM_FORCE_CAMERA )); then
    printf '  %-22s %s\n' "Camera profile:" "${SCM_CAMERA_LABEL:-n/a}"
    printf '  %-22s %s\n' "Make / Model:" "${SCM_WANT_MAKE:-?} / ${SCM_WANT_MODEL:-?}"
  else
    printf '  %-22s %s\n' "Camera profile:" "per file (guess as default)"
  fi
  printf '  %-22s %s\n' "Videos scanned:" "$SCANNED"
  printf '  %-22s %s\n' "Batch size:" "${BATCH_SIZE:-n/a}"
  printf '  %-22s %s\n' "Already matching:" "$ALREADY"
  printf '  %-22s %s\n' "Needed a change:" "$NEED"
  printf '  %-22s %s\n' "Tagged:" "$TAGGED"
  printf '  %-22s %s\n' "Kept existing tags:" "$KEPT"
  printf '  %-22s %s\n' "Skipped:" "$SKIPPED"
  printf '  %-22s %s\n' "Failed:" "$FAILED"
  if (( DRY_RUN )); then
    printf '  %-22s %s\n' "Mode:" "dry-run (nothing written)"
  fi
  echo
  echo "--- Timing ---"
  printf '  %-22s %s\n' "Started:" "${SCM_SCRIPT_START_STR:-?}"
  printf '  %-22s %s\n' "Finished:" "$end_str"
  printf '  %-22s %s\n' "Total wall time:" "$wall_time"
  printf '  %-22s %s\n' "Processing time:" "$(scm_format_elapsed "${SCM_PROC_SEC:-0}")  (exiftool writes)"
  printf '  %-22s %s\n' "Prompt/wait time:" "$(scm_format_elapsed "${SCM_PROMPT_WAIT_SEC:-0}")  (interactive prompts)"
  printf '  %-22s %s\n' "Other overhead:" "$(scm_format_elapsed "$other_sec")"
  scm_rule
}

# --- options ---
DO_YES=0
RECURSIVE=0
DRY_RUN=0
VERBOSE=0
ALWAYS_APPLY=0
ALWAYS_APPLY_EMPTY=0
ALWAYS_KEEP_EXISTING=0
ALWAYS_SAME_CURRENT=0
ALWAYS_SKIP_SAME_CURRENT=0
SCM_SAME_CURRENT_HIT=0
SKIP_CUR_MAKES=()
SKIP_CUR_MODELS=()
SKIP_CUR_COMMENTS=()
SAME_CUR_MAKES=()
SAME_CUR_MODELS=()
SAME_CUR_COMMENTS=()
SAME_WANT_MAKES=()
SAME_WANT_MODELS=()
SAME_WANT_COMMENTS=()
SAME_WANT_LABELS=()
SAME_GUESS_ACTIVE=0
SAME_GUESS_KEY=""
SAME_GUESS_PROFILE=""
SAME_GUESS_CUSTOM_MAKE=""
SAME_GUESS_CUSTOM_MODEL=""
SCM_FORCE_CAMERA=0
SCM_USE_BOXES=0
SCM_PROP_MAKE=""
SCM_PROP_MODEL=""
SCM_PROP_COMMENT=""
SCM_TAG_PLAN_NO_BANNER=0
SCM_PROFILE_SAME_GUESS=0
SCM_BATCH_SIZE_QUIT=0
SCM_GUESS_ID=""
SCM_GUESS_SOURCE=""
BATCH_SIZE=0
BATCH_SIZE_CLI=""
CAMERA_CLI=""
SCM_CUSTOM_MAKE=""
SCM_CUSTOM_MODEL=""
SCM_WANT_MAKE=""
SCM_WANT_MODEL=""
SCM_WANT_COMMENT=""
SCM_CAMERA_LABEL=""
SCM_CURRENT_WRITE_FILE=""
SCM_EXIFTOOL_PID=""
SCM_PROGRESS_ACTIVE=0
SCM_SCRIPT_START_EPOCH=0
SCM_SCRIPT_START_STR=""
SCM_PROC_SEC=0
SCM_PROC_MARK=0
SCM_PROMPT_WAIT_SEC=0
SCM_PROMPT_WAIT_MARK=0
SCANNED=0
ALREADY=0
ACTIONABLE=()
ACTIONABLE_COUNT=0
NEED=0
TAGGED=0
KEPT=0
SKIPPED=0
FAILED=0
PLAN_PATHS=()
PLAN_MAKE=()
PLAN_MODEL=()
PLAN_COMMENT=()
PLAN_HOW=()
PLAN_OVERALL=()
PLAN_LABEL=()
FILES=()
POSITIONALS=()

. "${profile_location_dir:-$HOME}/bin/_script_header.sh"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      show_help
      exit 0
      ;;
    -v|--version)
      print_version_banner
      exit 0
      ;;
    --history)
      print_script_history
      exit 0
      ;;
    -y|--yes)
      DO_YES=1
      shift
      ;;
    -r|--recursive)
      RECURSIVE=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --verbose)
      VERBOSE=1
      shift
      ;;
    --batch-size)
      shift
      [[ $# -gt 0 ]] || { echo "$(scm_ts) --batch-size needs a positive integer." >&2; exit 1; }
      BATCH_SIZE_CLI="$1"
      shift
      ;;
    --batch-size=*)
      BATCH_SIZE_CLI="${1#--batch-size=}"
      shift
      ;;
    --camera)
      shift
      [[ $# -gt 0 ]] || { echo "$(scm_ts) --camera needs a profile name." >&2; exit 1; }
      CAMERA_CLI="$1"
      shift
      ;;
    --camera=*)
      CAMERA_CLI="${1#--camera=}"
      shift
      ;;
    --make)
      shift
      [[ $# -gt 0 ]] || { echo "$(scm_ts) --make needs a value." >&2; exit 1; }
      SCM_CUSTOM_MAKE="$1"
      shift
      ;;
    --make=*)
      SCM_CUSTOM_MAKE="${1#--make=}"
      shift
      ;;
    --model)
      shift
      [[ $# -gt 0 ]] || { echo "$(scm_ts) --model needs a value." >&2; exit 1; }
      SCM_CUSTOM_MODEL="$1"
      shift
      ;;
    --model=*)
      SCM_CUSTOM_MODEL="${1#--model=}"
      shift
      ;;
    --)
      shift
      POSITIONALS+=("$@")
      break
      ;;
    -*)
      echo "$(scm_ts) Unknown argument: $1" >&2
      echo "Try: $(script_live_basename) --help" >&2
      exit 1
      ;;
    *)
      POSITIONALS+=("$1")
      shift
      ;;
  esac
done

if [[ -n "$SCM_CUSTOM_MAKE" || -n "$SCM_CUSTOM_MODEL" ]]; then
  if [[ -z "$SCM_CUSTOM_MAKE" || -z "$SCM_CUSTOM_MODEL" ]]; then
    echo "$(scm_ts) Custom camera needs both --make and --model." >&2
    exit 1
  fi
  [[ -n "$CAMERA_CLI" ]] || CAMERA_CLI="custom"
fi

if [[ -n "$BATCH_SIZE_CLI" ]]; then
  if [[ ! "$BATCH_SIZE_CLI" =~ ^[1-9][0-9]*$ ]]; then
    echo "$(scm_ts) --batch-size needs a positive integer (got: ${BATCH_SIZE_CLI})." >&2
    exit 1
  fi
fi

if [[ -f "${BASH_SOURCE[0]}" ]]; then
  chmod 700 "${BASH_SOURCE[0]}" 2>/dev/null || true
fi

print_version_banner

SCRIPT_TS_FN=scm_ts
if declare -F script_ask_colors >/dev/null 2>&1; then
  script_ask_colors "$DO_YES"
fi

SCM_SCRIPT_START_EPOCH=$(date +%s)
SCM_SCRIPT_START_STR="$(scm_wall_clock_now)"
trap scm_ctrl_c INT

if ! scm_find_exiftool >/dev/null; then
  echo "$(scm_ts) exiftool not found (set SCM_EXIFTOOL or install exiftool)." >&2
  exit 1
fi

scm_ensure_boxes

# Subfolders below the chosen folders: ask once (unless -r was given).
if (( ! RECURSIVE )); then
  scm_scan_dirs=()
  if (( ${#POSITIONALS[@]} == 0 )); then
    scm_scan_dirs=(.)
  else
    for p in "${POSITIONALS[@]}"; do
      [[ -d "$p" ]] && scm_scan_dirs+=("$p")
    done
  fi
  if (( ${#scm_scan_dirs[@]} > 0 )); then
    script_scan_subdirs scm_is_video_file "${scm_scan_dirs[@]}"
    script_ask_include_subdirs "Run with -r to include them."
    rc=$?
    (( rc == 2 )) && exit 0
    (( SCRIPT_INCLUDE_SUBDIRS )) && RECURSIVE=1
  fi
fi

if (( ${#POSITIONALS[@]} == 0 )); then
  scm_collect_from_dir .
else
  for p in "${POSITIONALS[@]}"; do
    if [[ -d "$p" ]]; then
      scm_collect_from_dir "$p"
    elif [[ -f "$p" ]]; then
      if scm_is_video_file "$p"; then
        FILES+=("$p")
      else
        echo "$(scm_ts) Not a known video type (skipped): $p" >&2
      fi
    else
      echo "$(scm_ts) Not found: $p" >&2
    fi
  done
fi

if (( ${#FILES[@]} == 0 )); then
  echo "$(scm_ts) No video files to tag."
  exit 0
fi

mapfile -t FILES < <(printf '%s\n' "${FILES[@]}" | LC_ALL=C sort -u)
SCANNED=${#FILES[@]}

scm_choose_camera_profile
rc=$?
if (( rc == 2 )); then
  echo "$(scm_ts) Quit."
  exit 0
fi
if (( rc != 0 )); then
  exit 1
fi

echo
if (( SCM_FORCE_CAMERA )); then
  echo "$(scm_ts) Camera: ${SCM_CAMERA_LABEL}  (Make=${SCM_WANT_MAKE} Model=${SCM_WANT_MODEL})"
else
  echo "$(scm_ts) Camera: per file — best guess is the default; Enter accepts it."
fi
scm_prescan_actionable
scm_ask_batch_size

if (( ACTIONABLE_COUNT <= 0 )); then
  echo
  echo "$(scm_ts) Nothing needs a decision (${ALREADY} already tagged of ${SCANNED} scanned)."
  scm_print_summary
  if (( SCANNED > 0 && ! VERBOSE )); then
    echo "$(scm_ts) Re-run with --verbose to list already-tagged files."
  fi
  exit 0
fi

echo
echo "$(scm_ts) Deciding ${ACTIONABLE_COUNT} of ${SCANNED} video file(s); batch size ${BATCH_SIZE}."
echo "$(scm_ts) Each batch: decide all prompts first, then write."
(( DRY_RUN )) && echo "$(scm_ts) Dry run — nothing will be written."
(( DO_YES )) && echo "$(scm_ts) -y: apply without asking (safe: empty tags only; keep differing existing)."
(( VERBOSE )) && echo "$(scm_ts) Verbose: already-tagged listed during pre-scan."
echo

batch_i=0
file_i=0
quit_run=0
while (( file_i < ACTIONABLE_COUNT )); do
  batch_i=$((batch_i + 1))
  batch_end=$((file_i + BATCH_SIZE))
  (( batch_end > ACTIONABLE_COUNT )) && batch_end=$ACTIONABLE_COUNT
  batch_count=$((batch_end - file_i))
  scm_clear_plans
  echo
  scm_rule
  echo "$(scm_ts) Batch ${batch_i}: files $((file_i + 1))–${batch_end} of ${ACTIONABLE_COUNT} needing a decision — decide (${batch_count} file(s))"
  echo "$(scm_ts) Tip: [b] apply answers so far; [z] change batch size (extends or shortens this round)."
  scm_rule
  SCM_Q_BATCH_NUM=$batch_i
  SCM_Q_BATCH_TOTAL=$batch_count
  SCM_Q_OVERALL_TOTAL=$ACTIONABLE_COUNT
  early_apply=0
  next_file_i=$batch_end
  j=$file_i
  # Re-read BATCH_SIZE each time so [z] can extend or shorten this decide round.
  while (( j < ACTIONABLE_COUNT )); do
    batch_end=$((file_i + BATCH_SIZE))
    (( batch_end > ACTIONABLE_COUNT )) && batch_end=$ACTIONABLE_COUNT
    (( j >= batch_end )) && break
    batch_count=$((batch_end - file_i))
    SCM_Q_BATCH_TOTAL=$batch_count
    SCM_Q_BATCH_POS=$((j - file_i + 1))
    SCM_Q_OVERALL_POS=$((j + 1))
    scm_decide_file "${ACTIONABLE[j]}"
    rc=$?
    if (( rc == 2 )); then
      quit_run=1
      break
    fi
    if (( rc == 3 )); then
      # Apply queued answers; resume decide at this file (not yet answered).
      early_apply=1
      next_file_i=$j
      break
    fi
    (( j++ )) || true
    next_file_i=$j
  done
  if (( quit_run )); then
    break
  fi
  echo "$(scm_ts) Batch ${batch_i}: apply phase"
  scm_apply_plans
  file_i=$next_file_i
  if (( early_apply )); then
    echo "$(scm_ts) Resuming decide at file $((file_i + 1)) of ${ACTIONABLE_COUNT}."
  fi
done

scm_print_summary
if (( SCANNED > 0 && NEED == 0 && TAGGED == 0 && ! VERBOSE )); then
  echo "$(scm_ts) Nothing to change. Re-run with --verbose to list already-tagged files."
fi
exit 0
