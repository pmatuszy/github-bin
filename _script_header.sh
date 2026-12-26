#!/bin/bash
# v. 20261226.160720 - script_arrow_menu: M and m stay different keys; optional SCRIPT_ARROW_MENU_TIMEOUT; apt install question uses the arrow menu
# v. 20261222.085055 - script_arrow_menu: a menu that does not fit on screen must not fail under set -e and the ERR trap
# v. 20261219.201725 - script_arrow_menu: always draw the full menu; drop the short on-screen window
# v. 20261219.201125 - script_arrow_menu: keep fast Up/Down redraw on-screen; window a menu taller than the terminal
# v. 20261219.200742 - script_arrow_menu: faster redraw (no sed/tput per line; rewrite only moved rows)
# v. 20261219.200112 - script_arrow_menu: two-char keys (t4), optional ? return, start highlight
# v. 20261209.171902 - script_arrow_menu: restore TTY on Ctrl-C; redraw by real line count (multi-line labels)
# v. 20261206.173936 - optional boxes/figlet: detect a tty before the install prompt; no error box when skipped
# v. 20261120.090500 - script_resolve_tool_bin; SCRIPT_CURL_BIN / SCRIPT_DF_BIN (known path, else type -P)
# v. 20261120.084500 - SCRIPT_ENV_BIN: /bin/env, else /usr/bin/env, else type -P env (scripts must not hard-code /bin/env)
# v. 20261120.080900 - script_scan_subdirs / script_ask_include_subdirs for subfolder questions at startup
# v. 20261117.155100 - tighter startup: one blank after version box; ask_colors no extra blank
# v. 20261117.084500 - SCRIPT_HEADER_QUIET=1 skips figlet / Interactive / version box
# v. 20261116.181000 - script_arrow_menu: Space selects like Enter
# v. 20261116.154800 - script_arrow_menu: fewer blank lines (no gap before hint / after select)
# v. 20261116.151500 - shared script_arrow_menu (Up/Down + Enter) for interactive prompts
# v. 20261116.143700 - shared terminal colors: ask Use colors?, green questions, highlight (default)
# v. 20261115.200000 - SUMMARY helpers: Script + Version identity; Family-A begin/end chrome
# v. 20261021.210400 - Usage/help use script_live_basename from _script_self_update.sh
# v. 20261021.143500 - after seal, keep CALLER_SCRIPT* / $0 as the live script (not .deleteme.*.seal.*)
# v. 20261020.205600 - seal files named .deleteme.*; seal failure falls back to live script
# v. 20261020.205000 - seal caller to temp before banner so in-place cp cannot splice bash source
# v. 20261020.202500 - self-update: watch live bin/ path (copy overwrite), not git checkout alone
# v. 20261020.202200 - source _script_self_update.sh: detect on-disk script replace while running
# v. 20260916.130951 - print_version_banner: draw box rules with sed; tr truncated ─ to one invalid byte
# v. 20260811.095711 - print_script_history: paged --history from caller changelog heade
# v. 20260731.211609 - ask before apt install (default Y, no timeout); no silent auto-install
# v. 20260722.084451 - let scripts continue with plain banners when optional boxes or figlet installation fails
# v. 20260716.173600 - print_version_banner uses CALLER_SCRIPT version fields
# v. 20260716.163300 - versioning v. YYYYMMDD.HH24MISS; parse first # v. YYYYMMDD.HHMMSS line

# 2026.12.26 - v. 1.79.160720 - script_arrow_menu keeps M and m as different answers when both
#                        are listed. A typed key still matches without regard to case when only
#                        one of those letters is on the menu. SCRIPT_ARROW_MENU_TIMEOUT, in
#                        seconds, accepts the default when nobody answers. The apt install
#                        question uses the same menu, so Up/Down and the typed key both work.
# 2026.12.22 - v. 1.78.085055 - script_arrow_menu: if the menu does not fit on screen, the fit
#                        check returns success. Under set -e and the ERR trap, rename.sh
#                        otherwise stopped at "Use colors?" with
#                        "FAILED COMMAND: (( menu_start_row + rows <= term_lines ))".
# 2026.12.19 - v. 1.77.201725 - script_arrow_menu: always print the full list. A menu taller
#                        than the terminal stays complete in the scrollback. Up/Down still
#                        rewrites only the changed rows when the whole menu fits on screen.
# 2026.12.19 - v. 1.76.201125 - script_arrow_menu: Up/Down still rewrites only the changed rows.
#                        If the list is taller than the terminal, show a window that fits so
#                        redraw does not scroll and corrupt the menu.
# 2026.12.19 - v. 1.75.200742 - script_arrow_menu: faster Up/Down redraw. Strip ANSI in bash,
#                        cache terminal width, and rewrite only the two changed rows when each
#                        item occupies a known number of visual lines.
# 2026.12.19 - v. 1.74.200112 - script_arrow_menu: listed keys may be longer than one character
#                        (av.sh tags a1/t4/…); SCRIPT_ARROW_MENU_RETURN_KEYS (e.g. ?) returns
#                        without selecting; SCRIPT_ARROW_MENU_START_KEY restores the highlight.
# 2026.12.09 - v. 1.73.171902 - script_arrow_menu: trap INT/TERM/EXIT to restore stty + cursor
#                        after Ctrl-C; redraw uses measured visual rows (embedded newlines and
#                        terminal wrap) plus clear-to-end so multi-line Yes/No labels do not spam.
# 2026.12.06 - v. 1.72.173936 - boxes and figlet are optional. A real terminal is detected before
#                        that check, so an interactive root session is asked to install them.
#                        A skipped or non-interactive run continues with plain text and does not
#                        print the "not found" / "Non-interactive session" error box.
# 2026.11.17 - v. 1.71.155100 - Startup spacing: version box content no longer ends with two
#                        blank lines; after the banner leave one blank. script_ask_colors no longer
#                        prints an extra leading blank (that made a double gap before Use colors?).
# 2026.11.17 - v. 1.70.084500 - SCRIPT_HEADER_QUIET=1 (or yes/true): skip figlet, "Interactive
#                        session…", and the boxes version dump. Still seals, sets traps, and
#                        script_is_run_interactively. Used when merge spawns play-terminal for a
#                        short join/seam stitch so the merge banner is not reprinted every clip.
# 2026.11.16 - v. 1.69.181000 - script_arrow_menu: Space accepts the highlighted row (same as Enter).
# 2026.11.16 - v. 1.69.154800 - script_arrow_menu: drop blank line before the hint and after select.
# 2026.11.16 - v. 1.69.151500 - Shared script_arrow_menu: Up/Down highlight, Enter select;
#                        letter keys still work; used by AV interactive prompts.
# 2026.11.16 - v. 1.68.143700 - Shared interactive colors: SCRIPT_USE_COLORS, script_ask_colors,
#                        script_print_question, script_echo_option (green "(default)"), script_printf_prompt.
#                        Scripts set SCRIPT_TS_FN to their timestamp helper and call script_ask_colors after the banner.
# 2026.11.15 - v. 1.67.200000 - script_summary_begin/end + script_summary_print_identity for shared
#                        end-of-run SUMMARY chrome (Script + Version at top)
# 2026.10.21 - v. 1.66.210400 - script_live_basename lives in _script_self_update.sh; help/Usage should call it
#                        instead of basename "$0" so .deleteme.*.seal.* never appears
# 2026.10.21 - v. 1.65.143500 - after seal re-exec, CALLER_SCRIPT / CALLER_SCRIPT_BASENAME / $0 (bash 5+)
#                        stay on the live script path so Command/Equivalent lines never print .deleteme.*.seal.*
# 2026.10.20 - v. 1.64.205600 - seal copies use .deleteme.<script>.seal.XXXXXX; if the seal cannot be created (read-only dir), continue on the live script without failing startup
# 2026.10.20 - v. 1.63.205000 - seal CALLER_SCRIPT to a temp copy before banners/delay (in-place cp into bin/ must not feed bash mixed old/new source); still watch the live path for [R]/[C]/[Q]
# 2026.10.20 - v. 1.62.202500 - self-update watches the running script path (destination after copy into bin/); git pull in a checkout does not count until that live file is overwritten
# 2026.10.20 - v. 1.61.202200 - source sibling _script_self_update.sh for CALLER_SCRIPT: notice git pull / file replace mid-run (DEBUG trap, [R]/[C]/[Q])
# 2026.09.16 - v. 1.60.130951 - print_version_banner: horizontal rules via sed 's/ /─/g'; tr is byte-wise and reduced the 3-byte ─ (U+2500) to a lone 0xE2, so banners printed invalid UTF-8
# 2026.07.31 - v. 1.59.211609 - check_if_installed: prompt before apt (default Y; no timeout; no auto-install)
# 2026.07.22 - v. 1.58.084451 - boxes/figlet checks are errexit-safe and fall back to plain startup text
# 2026.07.15 - v. 1.57.210402 - profile_location_dir: export only when set; no default to $HOME
# 2026.07.15 - v. 1.57.210401 - export profile_location_dir (default: $HOME or /root)
# 2026.07.05 - v. 1.57.210400 - fix caller script detection (BASH_SOURCE[1] was _script_header.sh inside function)
# 2026.06.27 - v. 1.56 - prompts: timestamp only; script version stays in window title (not script_version_in_prompt)
# 2026.06.18 - v. 1.55 - PuTTY/window title: script version at front of title ba
# 2026.06.18 - v. 1.54 - resolve caller script via BASH_SOURCE; export SCRIPT_VERSION_NUMBER; PuTTY title + prompt helpe
# 2026.06.02 - v. 1.53 - accept --no_startup_delay as alias for NO_STARTUP_DELAY (skip random delay when sourced with that flag)
# 2026.04.21 - v. 1.52 - ctrl_c STY guard; quote $0 in version/tty; year-agnostic changelog grep; -n STY; indent; contract blurb
# 2025.10.28 - v. 1.51- now we set LC_ALL for scripts to have proper separators in numbers (like ,.)
# 2023.10.10 - v. 1.5 - bugfix: removed hardcoded HEALTHCHECKS_FILE
# 2023.05.22 - v. 1.4 - added printing of the script name, added NO_STARTUP_DELAY startup paramete
# 2023.04.11 - v. 1.3 - added printing of the script name
# 2023.02.17 - v. 1.2 - added SCRIPT_VERSION env variable
# 2023.02.10 - v. 1.1 - changed check_if_installed with the option to provide the package name to be installed
# 2023.02.07 - v. 1.0 - added check_if_installed function and checks for figlet and boxes utils
# 2023.01.25 - v. 0.9 - added script_is_run_interactively env variable
# 2023.01.24 - v. 0.8 - added return_code environment variable
# 2023.01.15 - v. 0.7 - change $0 to basename $0 to have a shorter line
# 2022.10.27 - v. 0.6 - but fix for "tcScrTitleEnd" variable
# 2022.05.16 - v. 0.5 - small bug fix with STY unbound variable
# 2022.05.11 - v. 0.4 - set set -o options
# 2021.07.05 - v. 0.3 - added figlet displaying the current script name
# 2020.09.15 - v. 0.2 - initial release
# 2020.09.15 - v. 0.1 - initial release
#
# _script_header.sh
#
# Provide shared startup, version, dependency-check, and terminal helpers.
# print_script_history (--history): paged dump of the caller script's header changelog.
#
# Contract: sourced (not executed) by sibling scripts. Enables nounset and pipefail,
# sets LC_ALL=C, defines check_if_installed and ctrl_c, optionally installs boxes/figlet when root
# (after interactive [Y/n] prompt), sets GNU Screen window title when STY is set, optional RANDOM_DELAY when not on a tty.

if [[ "$0" = "/bin/bash" ]] || [[ "$0" = "/usr/bin/bash" ]] || [[ "$0" = "/usr/local/bin/bash" ]] ; then
  echo do not run the script standalone - only from the script ...
  return 1
fi

# exit when your script tries to use undeclared variables
set -o nounset
set -o pipefail

# set this to get proper numbers with separators - especially for smart*sh scripts which do calculations
export LC_ALL=C

_script_header_resolve_caller_script() {
  local p="" dir base found i

  # When this runs inside a function, BASH_SOURCE[1] is _script_header.sh (the call site),
  # not the script that sourced us — walk the stack and skip header frames.
  for (( i=1; i < ${#BASH_SOURCE[@]}; i++ )); do
    p="${BASH_SOURCE[i]}"
    [[ "$(basename "$p")" == "_script_header.sh" ]] && continue
    if [[ "$p" == */* && -r "$p" ]]; then
      dir="$(cd "$(dirname "$p")" && pwd -P)"
      base="$(basename "$p")"
      printf '%s/%s' "$dir" "$base"
      return 0
    fi
    if [[ -r "./$p" ]]; then
      dir="$(cd "$(dirname "./$p")" && pwd -P)"
      base="$(basename "$p")"
      printf '%s/%s' "$dir" "$base"
      return 0
    fi
    found="$(type -P "$p" 2>/dev/null || true)"
    if [[ -n "$found" && -r "$found" ]]; then
      printf '%s' "$found"
      return 0
    fi
  done

  p="${0:-}"
  if [[ "$p" == */* && -r "$p" ]]; then
    dir="$(cd "$(dirname "$p")" && pwd -P)"
    base="$(basename "$p")"
    printf '%s/%s' "$dir" "$base"
    return 0
  fi
  if [[ -r "./$p" ]]; then
    dir="$(cd "$(dirname "./$p")" && pwd -P)"
    base="$(basename "$p")"
    printf '%s/%s' "$dir" "$base"
    return 0
  fi
  found="$(type -P "$p" 2>/dev/null || true)"
  if [[ -n "$found" && -r "$found" ]]; then
    printf '%s' "$found"
    return 0
  fi
  printf '%s' "$p"
}

CALLER_SCRIPT="$(_script_header_resolve_caller_script)"
export CALLER_SCRIPT
CALLER_SCRIPT_BASENAME="$(basename "$CALLER_SCRIPT")"
export CALLER_SCRIPT_BASENAME

# Path of the env binary (never bare "env": interactive PGM shells define an env function).
# Order: /bin/env, /usr/bin/env, then type -P env (ignores functions/aliases).
# Scripts call it as: "$SCRIPT_ENV_BIN" VAR=value ... command
script_resolve_env_bin() {
  local p
  for p in /bin/env /usr/bin/env; do
    if [[ -x "$p" && ! -d "$p" ]]; then
      SCRIPT_ENV_BIN="$p"
      return 0
    fi
  done
  p="$(type -P env 2>/dev/null || true)"
  if [[ -n "$p" && -x "$p" ]]; then
    SCRIPT_ENV_BIN="$p"
    return 0
  fi
  SCRIPT_ENV_BIN=/usr/bin/env
  echo "WARNING: no env binary found (/bin/env, /usr/bin/env, type -P env); commands that need it will fail." >&2
  return 1
}
script_resolve_env_bin || true

# script_resolve_tool_bin VAR TOOL PATH...
# Sets VAR to the first executable PATH, else type -P TOOL (ignores shell functions such as df),
# else the first PATH (so the error names a real path). Returns 1 when nothing was found.
script_resolve_tool_bin() {
  local var="$1" tool="$2" p
  shift 2
  for p in "$@"; do
    if [[ -x "$p" && ! -d "$p" ]]; then
      printf -v "$var" '%s' "$p"
      return 0
    fi
  done
  p="$(type -P "$tool" 2>/dev/null || true)"
  if [[ -n "$p" && -x "$p" ]]; then
    printf -v "$var" '%s' "$p"
    return 0
  fi
  printf -v "$var" '%s' "${1:-/usr/bin/$tool}"
  return 1
}
# Scripts call "${SCRIPT_CURL_BIN:-/usr/bin/curl}" and "${SCRIPT_DF_BIN:-/bin/df}".
script_resolve_tool_bin SCRIPT_CURL_BIN curl /usr/bin/curl /bin/curl || true
script_resolve_tool_bin SCRIPT_DF_BIN df /bin/df /usr/bin/df || true

# Seal early (before banners / random delay) so an in-place overwrite of the live
# caller cannot splice bash's remaining source reads. Re-execs once from a temp copy.
_SCRIPT_SELF_UPDATE_HELPER="$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/_script_self_update.sh"
if [[ -f "${_SCRIPT_SELF_UPDATE_HELPER}" ]]; then
  # shellcheck source=/dev/null
  . "${_SCRIPT_SELF_UPDATE_HELPER}"
  # Pass CALLER_SCRIPT only. setup clears foreign inherited SCRIPT_SELF_* and, when sealed for
  # this same script, switches watch/identity to SCRIPT_SELF_LIVE_PATH.
  script_self_update_setup "$CALLER_SCRIPT"
  # Seal re-exec leaves $0 as .deleteme.*.seal.*; prefer the live name for display/CLI.
  if declare -F script_self_update_apply_live_identity >/dev/null 2>&1; then
    script_self_update_apply_live_identity
  fi
fi
unset _SCRIPT_SELF_UPDATE_HELPER

# script_live_basename is defined in _script_self_update.sh (sourced above when present).
# Fallback if that helper file is missing (unusual).
if ! declare -F script_live_basename >/dev/null 2>&1; then
  script_live_basename() {
    local base
    if [[ -n "${SCRIPT_SELF_LIVE_PATH:-}" ]]; then
      base="$(basename -- "${SCRIPT_SELF_LIVE_PATH}")"
    else
      base="$(basename -- "${CALLER_SCRIPT_BASENAME:-${0:-}}")"
    fi
    case "$base" in
      .deleteme.*.seal.*)
        base="${base#.deleteme.}"
        base="${base%.seal.*}"
        ;;
    esac
    printf '%s\n' "$base"
  }
fi

SCRIPT_VERSION_NUMBER="$(
  LC_ALL=C grep -m1 -E '^# v\. [0-9]{8}\.[0-9]{6} - ' "$CALLER_SCRIPT" 2>/dev/null \
    | sed -E -n 's/^# v\. ([0-9]{8}\.[0-9]{6}) - .*/\1/p'
)"
SCRIPT_VERSION_DATE="$(
  if [[ "$SCRIPT_VERSION_NUMBER" =~ ^([0-9]{4})([0-9]{2})([0-9]{2})\.([0-9]{2})([0-9]{2})([0-9]{2})$ ]]; then
    printf '%s.%s.%s %s:%s:%s' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}" \
      "${BASH_REMATCH[4]}" "${BASH_REMATCH[5]}" "${BASH_REMATCH[6]}"
  fi
)"
if [[ -z "$SCRIPT_VERSION_NUMBER" ]]; then
  SCRIPT_VERSION_NUMBER="$(
    LC_ALL=C grep -m1 '^# [0-9]' "$CALLER_SCRIPT" 2>/dev/null \
      | sed -E -n 's/^# [0-9]{4}\.[0-9]{2}\.[0-9]{2} - v\. ([0-9]+(\.[0-9]+)*) - .*/\1/p'
  )"
  SCRIPT_VERSION_DATE="$(
    LC_ALL=C grep -m1 '^# [0-9]' "$CALLER_SCRIPT" 2>/dev/null \
      | sed -E -n 's/^# ([0-9]{4}\.[0-9]{2}\.[0-9]{2}) - v\. .*/\1/p'
  )"
fi
[[ -n "$SCRIPT_VERSION_NUMBER" ]] || SCRIPT_VERSION_NUMBER=unknown
export SCRIPT_VERSION_NUMBER SCRIPT_VERSION_DATE

print_version_banner() {
  local ver=unknown date= title verline width=60
  ver="${SCRIPT_VERSION_NUMBER:-unknown}"
  date="${SCRIPT_VERSION_DATE:-}"
  title="$(script_live_basename)"
  if [[ -n "$date" && "$ver" != unknown ]]; then
    verline="Version: ${ver} (${date})"
  else
    verline="Version: ${ver}"
  fi
  printf '┌%*s┐\n' "$width" '' | sed 's/ /─/g'
  printf '│ %-*.*s │\n' $((width - 2)) $((width - 2)) "$title"
  printf '│ %-*.*s │\n' $((width - 2)) $((width - 2)) "$verline"
  printf '└%*s┘\n' "$width" '' | sed 's/ /─/g'
}

# --- End-of-run SUMMARY chrome (shared across media / audio / video tools) ---

script_summary_rule() {
  printf '%s\n' '========================================================================'
}

# Print Script + Version as the first two summary fields (Family A).
# Optional $1 = label column width (default 22).
script_summary_print_identity() {
  local width="${1:-22}"
  local name ve

  if declare -F script_live_basename >/dev/null 2>&1; then
    name="$(script_live_basename)"
  else
    name="$(basename -- "${CALLER_SCRIPT_BASENAME:-${0:-script}}")"
  fi
  ver="${SCRIPT_VERSION_NUMBER:-unknown}"
  if [[ -n "${SCRIPT_VERSION_DATE:-}" && "$ver" != unknown ]]; then
    ver="${ver} (${SCRIPT_VERSION_DATE})"
  fi
  printf '  %-*s %s\n' "$width" "Script:" "$name"
  printf '  %-*s %s\n' "$width" "Version:" "$ver"
}

# Open a SUMMARY block (rules + timestamped title) and print Script/Version.
script_summary_begin() {
  local width="${1:-22}"
  echo
  script_summary_rule
  printf '[ %s ] SUMMARY\n' "$(date '+%Y.%m.%d %H:%M:%S')"
  script_summary_rule
  script_summary_print_identity "$width"
}

script_summary_end() {
  script_summary_rule
}

# Changelog lines from the caller script header (new # v. YYYYMMDD… and old # YYYY.MM.DD - v. …).
# Lenient: other # comments and blank lines in the preamble are skipped so mid-heade
# notes do not truncate the list; the first non-comment code line ends the scan.
script_collect_history_lines() {
  local script="${1:-${CALLER_SCRIPT:-}}"
  [[ -n "$script" && -r "$script" ]] || return 1
  awk '
    NR == 1 && /^#!/ { next }
    /^# v\. [0-9]{8}\.[0-9]{6}[[:space:]]*-/ {
      sub(/^#[[:space:]]*/, "")
      print
      next
    }
    /^# [0-9]{4}\.[0-9]{2}\.[0-9]{2}[[:space:]]*-[[:space:]]*v\./ {
      sub(/^#[[:space:]]*/, "")
      print
      next
    }
    /^#/ { next }
    /^[[:space:]]*$/ { next }
    { exit }
  ' "$script"
}

script_history_page_size() {
  local rows
  rows="$(tput lines 2>/dev/null || true)"
  [[ "$rows" =~ ^[0-9]+$ ]] || rows="${LINES:-24}"
  [[ "$rows" =~ ^[0-9]+$ ]] || rows=24
  if (( rows < 8 )); then
    printf '%s\n' 5
  else
    printf '%s\n' $(( rows - 3 ))
  fi
}

# Print caller script changelog. TTY stdout: one page at a time; More? [Y/n/q]
# (default Y, 200s). Answers from /dev/tty (SCRIPT_HISTORY_TTY override for tests).
# Piped stdout: full dump.
print_script_history() {
  local -a lines=()
  local total page i end answer timeout=200
  local script_name script_path tty_dev hist_tty_fd=-1

  script_path="${CALLER_SCRIPT:-}"
  [[ -n "$script_path" && -r "$script_path" ]] || script_path="${BASH_SOURCE[1]:-${BASH_SOURCE[0]}}"
  script_name="$(basename -- "${CALLER_SCRIPT_BASENAME:-$script_path}")"

  mapfile -t lines < <(script_collect_history_lines "$script_path")
  total=${#lines[@]}

  if (( total == 0 )); then
    echo "${script_name}: no changelog entries found in header." >&2
    return 1
  fi

  if (( total == 1 )); then
    printf '%s changelog (1 entry):\n' "$script_name"
  else
    printf '%s changelog (%d entries):\n' "$script_name" "$total"
  fi

  tty_dev="${SCRIPT_HISTORY_TTY:-${LOUDNESS_HISTORY_TTY:-/dev/tty}}"
  if [[ ! -t 1 || ! -r "$tty_dev" ]]; then
    printf '%s\n' "${lines[@]}"
    return 0
  fi
  exec {hist_tty_fd}<"$tty_dev" || {
    printf '%s\n' "${lines[@]}"
    return 0
  }

  page="$(script_history_page_size)"
  i=0
  while (( i < total )); do
    end=$(( i + page ))
    (( end > total )) && end=$total
    printf '%s\n' "${lines[@]:i:end-i}"
    i=$end
    (( i >= total )) && break

    printf '[%s] More history? [Y/n/q] (%d/%d shown): ' \
      "$(date '+%Y.%m.%d %H:%M:%S')" "$i" "$total"
    answer=""
    if ! IFS= read -r -n 1 -t "$timeout" -u "$hist_tty_fd" answer; then
      answer=Y
    fi
    echo
    case "${answer^^}" in
      Q)
        printf '[%s] Selected: quit\n' "$(date '+%Y.%m.%d %H:%M:%S')"
        exec {hist_tty_fd}<&-
        return 0
        ;;
      N)
        printf '[%s] Selected: no (stop)\n' "$(date '+%Y.%m.%d %H:%M:%S')"
        exec {hist_tty_fd}<&-
        return 0
        ;;
      *)
        printf '[%s] Selected: yes (more)\n' "$(date '+%Y.%m.%d %H:%M:%S')"
        ;;
    esac
  done
  exec {hist_tty_fd}<&-
  return 0
}

# Optional suffix for prompt timestamps; version belongs in the window title only.
script_version_in_prompt() {
  :
}

script_version_title_prefix() {
  if [[ -n "${SCRIPT_VERSION_NUMBER:-}" && "${SCRIPT_VERSION_NUMBER}" != unknown ]]; then
    printf 'v%s ' "$SCRIPT_VERSION_NUMBER"
  fi
}

#######################################################################################
function ctrl_c() {
  echo
  echo "** Trapped CTRL-C - cleaning up...."
  echo
  if declare -F script_arrow_menu_restore_tty >/dev/null 2>&1; then
    script_arrow_menu_restore_tty
  else
    stty sane 2>/dev/null || true
    printf '\033[?25h' 2>/dev/null || true
  fi
  if [ -n "${STY:-}" ]; then    # checking if we are running within screen
    # I am setting the screen window title to the script name
    echo -ne "${tcScrTitleStart}${CALLER_SCRIPT_BASENAME}${tcScrTitleEnd}"
  fi
  exit 130
}
#######################################################################################
#######################################################################################
# Prompt before apt-get install. Default Y on Enter; waits indefinitely (no timeout).
# Returns 0 if the user agrees, 1 if declined or install is not possible.
pgm_prompt_before_apt_install() {
  local pkg_list="" pkg

  if ((${#@} == 0)); then
    return 1
  fi

  for pkg in "$@"; do
    pkg_list+="${pkg} "
  done
  pkg_list="${pkg_list% }"

  if ! command -v apt-get &>/dev/null; then
    echo "(PGM) apt-get not found; cannot install: ${pkg_list}" >&2
    return 1
  fi

  if (( ! ${script_is_run_interactively:-0} )); then
    echo "(PGM) Non-interactive session — not installing: ${pkg_list}" >&2
    return 1
  fi

  if [ "$(id -u)" -ne 0 ]; then
    echo "(PGM) Not root — cannot install: ${pkg_list}. Try: apt install ${pkg_list}" >&2
    return 1
  fi

  echo "Install package(s) ${pkg_list} now?"
  if declare -F script_arrow_menu >/dev/null 2>&1; then
    script_arrow_menu y \
      "y|Yes, install (default)" \
      "n|No"
    ans="$REPLY"
  else
    read -r -p "Install package(s) ${pkg_list} now? [Y/n]: " ans
  fi
  case "${ans}" in
    n|N|no|NO)
      echo "(PGM) Skipped installation of: ${pkg_list}"
      return 1
      ;;
    ''|y|Y|yes|YES)
      return 0
      ;;
    *)
      echo "(PGM) Skipped installation of: ${pkg_list}"
      return 1
      ;;
  esac
}

pgm_apt_install_packages() {
  echo "#######################################################"
  apt-get -y install "$@" || true
  echo "#######################################################"
}

function check_if_installed() {
  local cmd="$1"
  local install_package="${2:-BRAK}"
  local requirement="${3:-REQUIRED}"
  local pkg

  if type -fP "${cmd}" &>/dev/null; then
    return 0
  fi

  if [ "${install_package}" != "BRAK" ]; then
    pkg="${install_package}"
  else
    pkg="${cmd}"
  fi

  # Cosmetic helpers (boxes, figlet). Missing them is not a failure: plain text is used.
  # Ask only on a real terminal. Do not print the required-tool error box.
  if [[ "${requirement}" == "OPTIONAL" ]]; then
    if (( ${script_is_run_interactively:-0} )) && pgm_prompt_before_apt_install "${pkg}"; then
      echo "Proceeding with install..."
      pgm_apt_install_packages "${pkg}"
    fi
    type -fP "${cmd}" &>/dev/null
    return $?
  fi

  echo
  echo "#######################################################"
  echo "(PGM) ${cmd} not found."

  if pgm_prompt_before_apt_install "${pkg}"; then
    echo "Proceeding with install..."
    pgm_apt_install_packages "${pkg}"
  fi
  echo "#######################################################"
  echo

  if ! type -fP "${cmd}" &>/dev/null; then
    echo "(PGM) I can't find ${cmd} utility... exiting ..." >&2
    exit 1
  fi
  return 0
}
#######################################################################################

# if we are run non-interactively - do not set the terminal title
export tcScrTitleStart="\ek"
export tcScrTitleEnd="\033\\"

# Nested helpers (merge → play-terminal stitch) set SCRIPT_HEADER_QUIET=1 to skip the loud startup.
_SCRIPT_HEADER_QUIET=0
case "${SCRIPT_HEADER_QUIET:-}" in
  1|yes|YES|true|TRUE|on|ON) _SCRIPT_HEADER_QUIET=1 ;;
esac

# The install prompt below reads script_is_run_interactively. Set it before that prompt.
# The tty block further down still prints the banner and applies RANDOM_DELAY.
script_is_run_interactively=0
if tty >/dev/null 2>&1; then
  script_is_run_interactively=1
fi
export script_is_run_interactively

check_if_installed boxes BRAK OPTIONAL || true
check_if_installed figlet BRAK OPTIONAL || true

tty 2>&1 >/dev/null
if (( $? == 0 )); then
  echo -ne "\033]0;$(script_version_title_prefix)${CALLER_SCRIPT_BASENAME}\007"
  if (( ! _SCRIPT_HEADER_QUIET )); then
    if type -fP figlet &>/dev/null; then
      figlet -w 280 "${CALLER_SCRIPT_BASENAME}"
    else
      printf '%s\n' "${CALLER_SCRIPT_BASENAME}"
    fi
  fi
fi

if [ -n "${STY:-}" ]; then    # checking if we are running within screen
  # I am setting the screen window title to the script name
  echo -ne "${tcScrTitleStart}$(script_version_title_prefix)${CALLER_SCRIPT_BASENAME}${tcScrTitleEnd}"
fi

# trap ctrl-c and call ctrl_c()
trap ctrl_c INT

[[ -n "${profile_location_dir:-}" ]] && export profile_location_di

export HEALTHCHECKS_FILE=/root/bin/healthchecks-ids.txt
export return_code=123      # default placeholder; scripts set real exit code
export RANDOM_DELAY=0
export MAX_RANDOM_DELAY_IN_SEC=${MAX_RANDOM_DELAY_IN_SEC:-50}

export SCRIPT_VERSION_TMP=$(
  echo "script name: ${CALLER_SCRIPT}" ;
  if [[ "${SCRIPT_VERSION_NUMBER}" != unknown ]]; then
    echo "script version: ${SCRIPT_VERSION_NUMBER} (dated ${SCRIPT_VERSION_DATE})" ;
  else
    echo "script version: unknown" ;
  fi
  echo "current date : $(date '+%Y.%m.%d %H:%M:%S')"
  echo "script is run on $(hostname)"
)

if type -fP boxes &>/dev/null; then
  SCRIPT_VERSION="$(printf '%s\n' "${SCRIPT_VERSION_TMP}" | boxes -s 50x3 -a c -d ada-box)"
else
  SCRIPT_VERSION="${SCRIPT_VERSION_TMP}"
fi
export SCRIPT_VERSION


FORCE_NO_STARTUP_DELAY_var=0

if [ $# -ne 0 ];then      # if there is an argument supplied we gonna check what is that
  case $1 in
    NO_STARTUP_DELAY|--no_startup_delay)
         FORCE_NO_STARTUP_DELAY_var=1
       ;;
    *)
       ;;
  esac
fi

tty 2>&1 >/dev/null
if (( $? != 0 )) ; then      # we set RANDOM_DELAY only when running NOT from terminal
  script_is_run_interactively=0
  export RANDOM_DELAY=$((RANDOM % $MAX_RANDOM_DELAY_IN_SEC ))
  if (( $FORCE_NO_STARTUP_DELAY_var != 1 && ! _SCRIPT_HEADER_QUIET )); then
    sleep $RANDOM_DELAY
  fi
else
  script_is_run_interactively=1
  if (( ! _SCRIPT_HEADER_QUIET )); then
    echo "Interactive session detected: I will NOT introduce RANDOM_DELAY..."
    echo
    echo "${SCRIPT_VERSION}"
    echo
  fi
fi
unset _SCRIPT_HEADER_QUIET

#######################################################################################
# Shared terminal colors for interactive audio / media / video scripts.
# Set SCRIPT_TS_FN to a timestamp function name (e.g. mfd_ts), then call script_ask_colors.
#######################################################################################
SCRIPT_USE_COLORS=0
SCRIPT_C_G=""
SCRIPT_C_0=""
# Optional: name of a zero-arg function that prints "[ YYYY.MM.DD HH:MM:SS ]"
SCRIPT_TS_FN="${SCRIPT_TS_FN:-}"

script_colors_init() {
  SCRIPT_C_G=""
  SCRIPT_C_0=""
  if (( SCRIPT_USE_COLORS )) && [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
    SCRIPT_C_G=$'\033[32m'
    SCRIPT_C_0=$'\033[0m'
  else
    SCRIPT_USE_COLORS=0
  fi
}

script_ts_now() {
  if [[ -n "${SCRIPT_TS_FN:-}" ]] && declare -F "${SCRIPT_TS_FN}" >/dev/null 2>&1; then
    "${SCRIPT_TS_FN}"
  else
    date '+[ %Y.%m.%d %H:%M:%S ]'
  fi
}

# Timestamp (normal) + question text (green when colors on).
script_print_question() {
  if (( SCRIPT_USE_COLORS )); then
    printf '%s %s%s%s\n' "$(script_ts_now)" "$SCRIPT_C_G" "$*" "$SCRIPT_C_0"
  else
    printf '%s %s\n' "$(script_ts_now)" "$*"
  fi
}

# Menu option line; highlight "(default)" / related markers in green when colors are on.
script_echo_option() {
  local line="$*"
  if (( SCRIPT_USE_COLORS )); then
    if [[ "$line" == *'(default)'* ]]; then
      line="${line//(default)/${SCRIPT_C_G}(default)${SCRIPT_C_0}}"
    elif [[ "$line" == *'(oldest - default)'* ]]; then
      line="${line//(oldest - default)/${SCRIPT_C_G}(oldest - default)${SCRIPT_C_0}}"
    elif [[ "$line" == *', default)'* ]]; then
      line="${line//, default)/, ${SCRIPT_C_G}default${SCRIPT_C_0})}"
    elif [[ "$line" == *' is the default'* ]]; then
      line="${line// is the default/${SCRIPT_C_G} is the default${SCRIPT_C_0}}"
    fi
  fi
  printf '%s\n' "$line"
}

# Timestamp (normal) + prompt (green) for single-key reads (no newline).
script_printf_prompt() {
  local prompt="$*"
  if (( SCRIPT_USE_COLORS )); then
    printf '%s %s%s%s' "$(script_ts_now)" "$SCRIPT_C_G" "$prompt" "$SCRIPT_C_0"
  else
    printf '%s %s' "$(script_ts_now)" "$prompt"
  fi
}


#######################################################################################
# Shared Up/Down arrow menu for interactive audio / media / video scripts.
# Usage: script_arrow_menu DEFAULT_KEY "key|label" "key|label" ...
# Sets REPLY to the chosen key (lowercase). Up/Down move; Enter or Space accepts;
# pressing a listed key accepts immediately (keys may be longer than one character).
# When two listed keys differ only by case, such as M and m, REPLY keeps that case.
# Digits 1/2 map to y/n when those keys are options and 1/2 are not.
# SCRIPT_ARROW_MENU_TIMEOUT, in seconds, accepts the default when nobody answers.
# SCRIPT_ARROW_MENU_START_KEY highlights that row without marking it default.
# SCRIPT_ARROW_MENU_RETURN_KEYS (e.g. "?") returns that key in REPLY and leaves
# SCRIPT_ARROW_MENU_LAST_KEY as the highlighted option. Non-TTY: static list + one-key read.
# Up/Down rewrites only the two changed rows when the whole menu fits on screen.
# The full list is always printed, including when it is taller than the terminal.
#######################################################################################
SCRIPT_ARROW_STTY=""

script_arrow_menu_restore_tty() {
  printf '\033[?25h' 2>/dev/null || true
  if [[ -n "${SCRIPT_ARROW_STTY:-}" ]]; then
    stty "$SCRIPT_ARROW_STTY" 2>/dev/null || true
    SCRIPT_ARROW_STTY=""
  else
    # Fallback when Ctrl-C hit before stty -g was saved, or restore already ran.
    stty sane 2>/dev/null || true
  fi
}

# Terminal width for wrap-aware row counting (floor 20, default 80).
# Prefer COLUMNS so a redraw does not spawn tput on every arrow key.
script_arrow_cols() {
  local cols="${COLUMNS:-}"
  if [[ ! "$cols" =~ ^[0-9]+$ ]] || (( cols < 20 )); then
    cols="$(tput cols 2>/dev/null || true)"
  fi
  if [[ ! "$cols" =~ ^[0-9]+$ ]] || (( cols < 20 )); then
    cols=80
  fi
  printf '%s' "$cols"
}

# Terminal height (floor 8, default 24). Prefer LINES so a redraw does not spawn tput.
script_arrow_lines() {
  local lines="${LINES:-}"
  if [[ ! "$lines" =~ ^[0-9]+$ ]] || (( lines < 8 )); then
    lines="$(tput lines 2>/dev/null || true)"
  fi
  if [[ ! "$lines" =~ ^[0-9]+$ ]] || (( lines < 8 )); then
    lines=24
  fi
  printf '%s' "$lines"
}

# Cursor row (1-based) from ESC[6n into SCRIPT_ARROW_CURSOR_ROW. 0 if the terminal stays silent.
script_arrow_cursor_row() {
  local ch="" buf=""
  SCRIPT_ARROW_CURSOR_ROW=0
  [[ -t 0 && -t 1 ]] || return 1
  printf '\033[6n'
  while IFS= read -r -n 1 -t 0.08 ch; do
    buf+="$ch"
    [[ "$ch" == R ]] && break
    (( ${#buf} > 32 )) && break
  done
  if [[ "$buf" =~ \[([0-9]+)\;[0-9]+R ]]; then
    SCRIPT_ARROW_CURSOR_ROW="${BASH_REMATCH[1]}"
    return 0
  fi
  return 1
}

# Visible length of TEXT after dropping ANSI CSI sequences. Sets SCRIPT_ARROW_VISIBLE_LEN.
script_arrow_visible_len() {
  local s="$1" re=$'\033\\[[0-9;]*[A-Za-z]'
  while [[ "$s" =~ $re ]]; do
    s="${s/"${BASH_REMATCH[0]}"/}"
  done
  SCRIPT_ARROW_VISIBLE_LEN=${#s}
}

# How many terminal rows a text block occupies (explicit newlines + wrap at COLS).
script_arrow_visual_rows() {
  local text="$1" cols="${2:-80}" line len rows=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    len=${#line}
    if (( len <= 0 )); then
      ((++rows)) || true
    else
      (( rows += (len + cols - 1) / cols )) || true
    fi
  done <<< "$text"
  (( rows < 1 )) && rows=1
  printf '%s' "$rows"
}

script_arrow_choice() {
  local c="${1,,}"
  c="${c//$'\r'/}"
  c="${c//$'\n'/}"
  printf '%s' "$c"
}

# How many listed keys become WANT after lowercasing. Used while a menu is open.
script_arrow_menu_case_count() {
  local want="$1" k n=0
  want="$(script_arrow_choice "$want")"
  for k in "${keys[@]}"; do
    [[ "$(script_arrow_choice "$k")" == "$want" ]] && ((++n)) || true
  done
  printf '%s' "$n"
}

# REPLY for menu row IDX. Ordinary keys stay lowercase. A key keeps its own case
# when another listed key differs only by case.
script_arrow_menu_reply_idx() {
  local idx="$1" key
  key="${keys[idx]}"
  if (( $(script_arrow_menu_case_count "$key") > 1 )); then
    REPLY="$key"
  else
    REPLY="$(script_arrow_choice "$key")"
  fi
}

# Find the row for typed text. An exact key wins. Otherwise the match ignores case,
# and the first listed key wins when two keys differ only by case and the typed
# letter matches neither exactly.
# Sets SCRIPT_ARROW_MATCH_I, SCRIPT_ARROW_MATCH_EXACT, SCRIPT_ARROW_MATCH_LONGER.
script_arrow_menu_match_typed() {
  local typed_raw="$1" typed_lc i k
  typed_lc="$(script_arrow_choice "$typed_raw")"
  SCRIPT_ARROW_MATCH_I=-1
  SCRIPT_ARROW_MATCH_EXACT=0
  SCRIPT_ARROW_MATCH_LONGER=0
  for (( i = 0; i < ${#keys[@]}; i++ )); do
    k="${keys[i]}"
    if [[ "$k" == "$typed_raw" ]]; then
      SCRIPT_ARROW_MATCH_EXACT=1
      SCRIPT_ARROW_MATCH_I=$i
    elif [[ "$k" == "$typed_raw"* ]]; then
      SCRIPT_ARROW_MATCH_LONGER=1
    fi
  done
  if (( SCRIPT_ARROW_MATCH_EXACT )); then
    return 0
  fi
  for (( i = 0; i < ${#keys[@]}; i++ )); do
    k="$(script_arrow_choice "${keys[i]}")"
    if [[ "$k" == "$typed_lc" ]]; then
      if (( ! SCRIPT_ARROW_MATCH_EXACT )); then
        SCRIPT_ARROW_MATCH_EXACT=1
        SCRIPT_ARROW_MATCH_I=$i
      fi
    elif [[ "$k" == "$typed_lc"* ]]; then
      SCRIPT_ARROW_MATCH_LONGER=1
    fi
  done
}

script_arrow_key_disp() {
  local key="$1" def="$2"
  if [[ "$(script_arrow_choice "$key")" == "$(script_arrow_choice "$def")" ]]; then
    printf '%s' "${key^^}"
  else
    printf '%s' "$key"
  fi
}

script_arrow_def_mark() {
  local key="$1" def="$2" label="${3:-}"
  [[ "$(script_arrow_choice "$key")" == "$(script_arrow_choice "$def")" ]] || return 0
  [[ "$label" == *'(default)'* || "$label" == *'(oldest - default)'* ]] && return 0
  printf ' (default)'
}

script_arrow_flush_stdin() {
  local discard drained=0
  while (( drained < 256 )) && IFS= read -r -t 0.02 -n 1 discard; do
    ((++drained)) || true
  done
}

script_arrow_menu_has_key() {
  local want="$1" k
  shift
  for k in "$@"; do
    [[ "$(script_arrow_choice "$k")" == "$want" ]] && return 0
  done
  return 1
}

# True when KEY is listed in SCRIPT_ARROW_MENU_RETURN_KEYS (space-separated).
script_arrow_menu_is_return_key() {
  local want="$1" k
  want="$(script_arrow_choice "$want")"
  [[ -n "$want" ]] || return 1
  for k in ${SCRIPT_ARROW_MENU_RETURN_KEYS:-}; do
    [[ "$(script_arrow_choice "$k")" == "$want" ]] && return 0
  done
  return 1
}

# $1 = default key (may be empty = no default; Enter still accepts highlight).
# Remaining: "key|label" options.
script_arrow_menu() {
  local def_key="${1:-}"
  shift
  local -a keys=() labels=()
  local item i n idx=0
  local byte="" c2="" c3="" ch="" accepted=0
  local rows=0 has_y=0 has_n=0 has_1=0 has_2=0
  local key_disp mark line cols=80 hint_start=0 hint_rows=0
  local mark_txt="" body="" first_line="" rest=""
  local term_lines=24 menu_start_row=0 menu_on_screen=0
  local -a item_start=() item_rows=()

  for item in "$@"; do
    keys+=("${item%%|*}")
    labels+=("${item#*|}")
  done
  n=${#keys[@]}
  (( n > 0 )) || {
    REPLY="$(script_arrow_choice "$def_key")"
    return 1
  }

  def_key="$(script_arrow_choice "$def_key")"
  if [[ -n "$def_key" ]]; then
    for (( i = 0; i < n; i++ )); do
      if [[ "$(script_arrow_choice "${keys[i]}")" == "$def_key" ]]; then
        idx=$i
        break
      fi
    done
  fi
  if [[ -n "${SCRIPT_ARROW_MENU_START_KEY:-}" ]]; then
    local start_key
    start_key="$(script_arrow_choice "$SCRIPT_ARROW_MENU_START_KEY")"
    for (( i = 0; i < n; i++ )); do
      if [[ "$(script_arrow_choice "${keys[i]}")" == "$start_key" ]]; then
        idx=$i
        break
      fi
    done
  fi
  SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"

  for (( i = 0; i < n; i++ )); do
    case "$(script_arrow_choice "${keys[i]}")" in
      y) has_y=1 ;;
      n) has_n=1 ;;
      1) has_1=1 ;;
      2) has_2=1 ;;
    esac
  done

  if [[ ! -t 0 || ! -t 1 ]]; then
    for (( i = 0; i < n; i++ )); do
      key_disp="$(script_arrow_key_disp "${keys[i]}" "$def_key")"
      mark="$(script_arrow_def_mark "${keys[i]}" "$def_key" "${labels[i]}")"
      if declare -F script_echo_option >/dev/null 2>&1; then
        script_echo_option "  [${key_disp}] ${labels[i]}${mark}"
      else
        printf '  [%s] %s%s\n' "$key_disp" "${labels[i]}" "$mark"
      fi
    done
    echo
    if [[ -n "$def_key" ]]; then
      if declare -F script_printf_prompt >/dev/null 2>&1; then
        script_printf_prompt "Choice: "
      else
        printf 'Choice: '
      fi
    else
      printf 'Choice: '
    fi
    script_arrow_flush_stdin
    byte=""
    if [[ "${SCRIPT_ARROW_MENU_TIMEOUT:-}" =~ ^[0-9]+$ ]] && (( SCRIPT_ARROW_MENU_TIMEOUT > 0 )); then
      read -t "$SCRIPT_ARROW_MENU_TIMEOUT" -n 1 byte || byte=""
    else
      read -n 1 byte || byte=""
    fi
    echo
    ch="$(script_arrow_choice "$byte")"
    if [[ -z "$ch" && -n "$def_key" ]]; then
      REPLY="$def_key"
      return 0
    fi
    if (( has_y && has_n && ! has_1 && ! has_2 )); then
      case "$ch" in
        1) ch=y ;;
        2) ch=n ;;
      esac
    fi
    script_arrow_menu_match_typed "$byte"
    if (( SCRIPT_ARROW_MATCH_EXACT && SCRIPT_ARROW_MATCH_I >= 0 )); then
      script_arrow_menu_reply_idx "$SCRIPT_ARROW_MATCH_I"
      return 0
    fi
    if [[ "$byte" != "$ch" ]]; then
      script_arrow_menu_match_typed "$ch"
      if (( SCRIPT_ARROW_MATCH_EXACT && SCRIPT_ARROW_MATCH_I >= 0 )); then
        script_arrow_menu_reply_idx "$SCRIPT_ARROW_MATCH_I"
        return 0
      fi
    fi
    REPLY="$ch"
    return 0
  fi

  # Emit a (possibly multi-line) block, count visual rows into `rows`.
  # ANSI color codes are stripped before width math so wrap counts match the screen.
  script_arrow_menu_emit() {
    local block="$1" cols="$2" line len
    while IFS= read -r line || [[ -n "$line" ]]; do
      printf '%s\n' "$line"
      script_arrow_visible_len "$line"
      len=$SCRIPT_ARROW_VISIBLE_LEN
      if (( len <= 0 )); then
        ((++rows)) || true
      else
        (( rows += (len + cols - 1) / cols )) || true
      fi
    done <<< "$block"
  }

  script_arrow_menu_item_meta() {
    local j="$1"
    local key_lc
    key_lc="${keys[j],,}"
    key_lc="${key_lc//$'\r'/}"
    key_lc="${key_lc//$'\n'/}"
    if [[ -n "$def_key" && "$key_lc" == "$def_key" ]]; then
      key_disp="${keys[j]^^}"
    else
      key_disp="${keys[j]}"
    fi
    mark_txt=""
    if [[ -n "$def_key" && "$key_lc" == "$def_key" ]]; then
      if [[ "${labels[j]}" != *'(default)'* && "${labels[j]}" != *'(oldest - default)'* ]]; then
        mark_txt=' (default)'
      fi
    fi
    body="${labels[j]}${mark_txt}"
    first_line="${body%%$'\n'*}"
    if [[ "$body" == *$'\n'* ]]; then
      rest="${body#*$'\n'}"
    else
      rest=""
    fi
  }

  script_arrow_menu_print_item() {
    local j="$1" highlight="$2"
    script_arrow_menu_item_meta "$j"
    if (( highlight )); then
      if (( SCRIPT_USE_COLORS )); then
        script_arrow_menu_emit \
          " ${SCRIPT_C_G}>${SCRIPT_C_0} [${key_disp}] ${SCRIPT_C_G}${first_line}${SCRIPT_C_0}" \
          "$cols"
        if [[ -n "$rest" ]]; then
          script_arrow_menu_emit "${SCRIPT_C_G}${rest}${SCRIPT_C_0}" "$cols"
        fi
      else
        script_arrow_menu_emit " > [${key_disp}] ${first_line}" "$cols"
        if [[ -n "$rest" ]]; then
          script_arrow_menu_emit "$rest" "$cols"
        fi
      fi
    else
      line="   [${key_disp}] ${first_line}"
      if declare -F script_echo_option >/dev/null 2>&1 && [[ "$line" == *'(default)'* || "$line" == *'(oldest - default)'* ]]; then
        script_echo_option "$line"
        script_arrow_visible_len "$line"
        if (( SCRIPT_ARROW_VISIBLE_LEN <= 0 )); then
          ((++rows)) || true
        else
          (( rows += (SCRIPT_ARROW_VISIBLE_LEN + cols - 1) / cols )) || true
        fi
      else
        script_arrow_menu_emit "$line" "$cols"
      fi
      if [[ -n "$rest" ]]; then
        script_arrow_menu_emit "$rest" "$cols"
      fi
    fi
  }

  # Partial row rewrite is safe only while the whole last draw is still on screen.
  script_arrow_menu_note_fit() {
    term_lines="$(script_arrow_lines)"
    menu_on_screen=0
    if (( menu_start_row > 0 )); then
      if (( menu_start_row + rows <= term_lines )); then
        menu_on_screen=1
      fi
    elif (( rows + 2 <= term_lines )); then
      menu_on_screen=1
    fi
    return 0
  }

  script_arrow_menu_draw() {
    local j
    cols="$(script_arrow_cols)"
    rows=0
    item_start=()
    item_rows=()
    for (( j = 0; j < n; j++ )); do
      item_start[j]=$rows
      script_arrow_menu_print_item "$j" "$(( j == idx ))"
      item_rows[j]=$(( rows - item_start[j] ))
    done
    hint_start=$rows
    if (( SCRIPT_USE_COLORS )); then
      script_arrow_menu_emit \
        "  ${SCRIPT_C_G}Up/Down move · Enter/Space select · or press a listed key${SCRIPT_C_0}" \
        "$cols"
    else
      script_arrow_menu_emit \
        "  Up/Down move · Enter/Space select · or press a listed key" \
        "$cols"
    fi
    hint_rows=$(( rows - hint_start ))
    script_arrow_menu_note_fit
  }

  script_arrow_menu_redraw() {
    if (( rows > 0 )); then
      # Move to the top of the previous draw, then erase everything below.
      printf '\033[%dA\033[J' "$rows"
    fi
    script_arrow_menu_draw
  }

  # Rewrite only the two rows whose highlight changed. Falls back to a full redraw
  # when the terminal size changed, the menu does not fit on screen, or geometry is unknown.
  script_arrow_menu_redraw_move() {
    local old="$1" new="$2" now_cols now_lines up i r
    now_cols="$(script_arrow_cols)"
    now_lines="$(script_arrow_lines)"
    if (( rows <= 0 )) || (( ! menu_on_screen )) || [[ "$now_cols" != "$cols" ]] \
      || [[ "$now_lines" != "$term_lines" ]] || (( ${#item_rows[@]} != n )); then
      script_arrow_menu_redraw
      return 0
    fi
    cols="$now_cols"
    # Cursor sits just below the hint. Rewrite the old row, then the new row.
    for i in "$old" "$new"; do
      up=$(( rows - item_start[i] ))
      (( up > 0 )) && printf '\033[%dA' "$up"
      for (( r = 0; r < item_rows[i]; r++ )); do
        printf '\033[2K'
        if (( r + 1 < item_rows[i] )); then
          printf '\033[1B'
        fi
      done
      if (( item_rows[i] > 1 )); then
        printf '\033[%dA' $(( item_rows[i] - 1 ))
      fi
      printf '\r'
      # print_item appends to `rows`; keep the stored total stable during a move.
      local saved_rows=$rows
      rows=0
      script_arrow_menu_print_item "$i" "$(( i == new ))"
      rows=$saved_rows
      # After printing item_rows lines, cursor is at the line after this item.
      up=$(( rows - item_start[i] - item_rows[i] ))
      (( up > 0 )) && printf '\033[%dB' "$up"
    done
  }

  SCRIPT_ARROW_STTY="$(stty -g 2>/dev/null || true)"
  stty -echo -icanon min 1 time 0 2>/dev/null || true
  printf '\033[?25l'
  # Preserve caller INT trap (e.g. av.sh safety net or header ctrl_c).
  local prev_int_trap
  prev_int_trap="$(trap -p INT)"
  # Always restore TTY if the menu is interrupted or exits for any reason.
  trap 'script_arrow_menu_restore_tty' EXIT
  trap 'script_arrow_menu_restore_tty; trap - EXIT; exit 130' INT
  trap 'script_arrow_menu_restore_tty; trap - EXIT; exit 143' TERM
  script_arrow_flush_stdin
  cols="$(script_arrow_cols)"
  term_lines="$(script_arrow_lines)"
  if script_arrow_cursor_row && (( SCRIPT_ARROW_CURSOR_ROW > 0 )); then
    menu_start_row=$SCRIPT_ARROW_CURSOR_ROW
  else
    # Late cursor reports must not be read as menu keys.
    script_arrow_flush_stdin
    menu_start_row=0
  fi
  script_arrow_menu_draw

  local typed="" exact=0 longer=0 match_i=-1 k="" old_idx=0
  local menu_timeout="${SCRIPT_ARROW_MENU_TIMEOUT:-}"
  while (( ! accepted )); do
    byte=""
    if [[ -n "$typed" ]]; then
      # Incomplete multi-char tag (e.g. "t" of "t4"): wait briefly for the rest.
      IFS= read -r -t 0.9 -n 1 byte || byte=""
      if [[ -z "$byte" ]]; then
        script_arrow_menu_match_typed "$typed"
        if (( SCRIPT_ARROW_MATCH_EXACT && ! SCRIPT_ARROW_MATCH_LONGER && SCRIPT_ARROW_MATCH_I >= 0 )); then
          idx=$SCRIPT_ARROW_MATCH_I
          script_arrow_menu_reply_idx "$idx"
          SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
          accepted=1
          script_arrow_menu_redraw
          break
        fi
        typed=""
        continue
      fi
    elif [[ "$menu_timeout" =~ ^[0-9]+$ ]] && (( menu_timeout > 0 )); then
      if ! IFS= read -r -t "$menu_timeout" -n 1 byte; then
        if [[ -n "$def_key" ]]; then
          REPLY="$def_key"
        else
          script_arrow_menu_reply_idx "$idx"
        fi
        SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
        accepted=1
        break
      fi
    else
      IFS= read -r -n 1 byte || byte=""
    fi
    if [[ "$byte" == $'\033' ]]; then
      typed=""
      c2=""
      c3=""
      IFS= read -r -t 0.05 -n 1 c2 || c2=""
      if [[ "$c2" == '[' || "$c2" == 'O' ]]; then
        IFS= read -r -t 0.05 -n 1 c3 || c3=""
        case "$c3" in
          A)
            old_idx=$idx
            if (( idx > 0 )); then
              idx=$((idx - 1))
            fi
            SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
            if (( idx != old_idx )); then
              script_arrow_menu_redraw_move "$old_idx" "$idx"
            fi
            continue
            ;;
          B)
            old_idx=$idx
            if (( idx < n - 1 )); then
              idx=$((idx + 1))
            fi
            SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
            if (( idx != old_idx )); then
              script_arrow_menu_redraw_move "$old_idx" "$idx"
            fi
            continue
            ;;
        esac
      fi
      continue
    fi

    # Enter, Space, or empty (timeout) accept the highlighted row.
    if [[ -z "$byte" || "$byte" == $'\n' || "$byte" == $'\r' || "$byte" == ' ' ]]; then
      script_arrow_menu_reply_idx "$idx"
      SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
      accepted=1
      break
    fi

    ch="$(script_arrow_choice "$byte")"
    if [[ -z "$typed" ]] && (( has_y && has_n && ! has_1 && ! has_2 )); then
      case "$ch" in
        1) ch=y; byte=y ;;
        2) ch=n; byte=n ;;
      esac
    fi

    if [[ -z "$typed" ]] && script_arrow_menu_is_return_key "$ch"; then
      REPLY="$ch"
      SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
      accepted=1
      break
    fi

    typed+="$byte"
    script_arrow_menu_match_typed "$typed"
    exact=$SCRIPT_ARROW_MATCH_EXACT
    longer=$SCRIPT_ARROW_MATCH_LONGER
    match_i=$SCRIPT_ARROW_MATCH_I
    if (( exact && ! longer && match_i >= 0 )); then
      idx=$match_i
      script_arrow_menu_reply_idx "$idx"
      SCRIPT_ARROW_MENU_LAST_KEY="$(script_arrow_choice "${keys[idx]}")"
      accepted=1
      script_arrow_menu_redraw
      break
    fi
    if (( exact || longer )); then
      continue
    fi
    typed=""
  done

  trap - EXIT INT TERM
  script_arrow_menu_restore_tty
  if [[ -n "$prev_int_trap" ]]; then
    eval "$prev_int_trap"
  elif declare -F ctrl_c >/dev/null 2>&1; then
    trap ctrl_c INT
  fi
  return 0
}

#######################################################################################
# Subfolders: count matching files below the chosen folders (depth 2 and deeper), then
# ask once whether to include them.
#   script_scan_subdirs PRED_FN DIR...   PRED_FN gets each file path ("" = every file).
#     Sets SCRIPT_SUB_FILE_COUNT, SCRIPT_SUB_DIR_COUNT, SCRIPT_SUB_PARENTS (folders holding matches).
#   script_ask_include_subdirs HINT      Sets SCRIPT_INCLUDE_SUBDIRS=1 on yes. Returns 2 on Quit.
#     -y or non-interactive: no question (default No); prints HINT instead.
#######################################################################################
script_scan_subdirs() {
  local pred="$1" d f p
  local -A seen=()
  shift
  SCRIPT_SUB_FILE_COUNT=0
  SCRIPT_SUB_PARENTS=()
  SCRIPT_INCLUDE_SUBDIRS=0
  for d in "$@"; do
    [[ -d "$d" ]] || continue
    while IFS= read -r -d '' f; do
      if [[ -n "$pred" ]] && ! "$pred" "$f"; then
        continue
      fi
      (( SCRIPT_SUB_FILE_COUNT++ )) || true
      p="${f%/*}"
      if [[ -z "${seen[$p]:-}" ]]; then
        seen[$p]=1
        SCRIPT_SUB_PARENTS+=("$p")
      fi
    done < <(find "$d" -mindepth 2 -type f -print0 2>/dev/null)
  done
  SCRIPT_SUB_DIR_COUNT=${#SCRIPT_SUB_PARENTS[@]}
}

script_ask_include_subdirs() {
  local hint="${1:-}" summary
  SCRIPT_INCLUDE_SUBDIRS=0
  (( SCRIPT_SUB_FILE_COUNT > 0 )) || return 0
  summary="${SCRIPT_SUB_FILE_COUNT} file(s) in ${SCRIPT_SUB_DIR_COUNT} subfolder(s)"
  if (( ${DO_YES:-0} )) || (( ! script_is_run_interactively )); then
    echo "$(script_ts_now) Subfolders not included (${summary}). ${hint}"
    return 0
  fi
  echo
  script_print_question "Subfolders also contain ${summary}. Include them?"
  script_arrow_menu n \
    "n|No — only this folder (default)" \
    "y|Yes — include subfolders" \
    "q|Quit"
  case "${REPLY,,}" in
    q)
      echo "$(script_ts_now) Quit."
      return 2
      ;;
    y)
      SCRIPT_INCLUDE_SUBDIRS=1
      echo "$(script_ts_now) Including subfolders."
      ;;
    *)
      echo "$(script_ts_now) Only this folder."
      ;;
  esac
  return 0
}

# Ask once. Default Yes. Pass 1 as $1 when -y / non-interactive should skip (colors off).
# Returns via exit 0 on Quit. Sets SCRIPT_USE_COLORS and color codes.
script_ask_colors() {
  local do_yes="${1:-0}"
  SCRIPT_USE_COLORS=0
  script_colors_init
  if (( do_yes )) || (( ! script_is_run_interactively )); then
    return 0
  fi
  if [[ ! -t 1 || ! -t 0 ]] || [[ -n "${NO_COLOR:-}" ]]; then
    return 0
  fi
  SCRIPT_USE_COLORS=1
  script_colors_init
  # Banner already left one blank after the version box — do not add another.
  script_print_question "Use colors in the terminal?"
  script_arrow_menu y \
    "y|Yes" \
    "n|No" \
    "q|Quit"
  case "$(script_arrow_choice "$REPLY")" in
    y|"") SCRIPT_USE_COLORS=1 ;;
    n) SCRIPT_USE_COLORS=0 ;;
    q)
      echo "$(script_ts_now) Quit."
      return_code=0
      if [[ -f "${profile_location_dir:-$HOME}/bin/_script_footer.sh" ]]; then
        # shellcheck disable=SC1090
        . "${profile_location_dir:-$HOME}/bin/_script_footer.sh"
      fi
      exit 0
      ;;
    *) SCRIPT_USE_COLORS=1 ;;
  esac
  script_colors_init
}
