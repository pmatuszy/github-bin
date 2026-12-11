#!/usr/bin/env bash
# v. 20261206.162900 - extract: fall back to python3 tarfile when GNU tar fails (openat2/ENOSYS)
# v. 20261120.084500 - run_exiftool via "$SCRIPT_ENV_BIN" (/bin/env, else /usr/bin/env, else type -P env)
# v. 20261117.091500 - run_exiftool: always /bin/env (never bare env)
# v. 20260811.095711 - add --history (paged changelog via _script_header.sh print_script_history)
# v. 20260805.091802 - install/reinstall prompts: show [q] quit in [y/N/q] and [Y/n/q]

# 2026.12.06 - v. 1.11 - extract via python3 tarfile when GNU tar fails (openat2 ENOSYS on
#   some kernels/hosts: "Cannot open/mkdir: Function not implemented")
# 2026.11.17 - v. 1.10 - run_exiftool always uses /bin/env (PGM interactive shells define an
#   env function; do not probe type -t / fall back to bare env).
# 2026.08.05 - v. 1.9 - install/reinstall/update prompts: print [q] quit option; handle q/Q explicitly
# 2026.07.16 - v. 1.8 - add -h/--help, -v/--version, --no_startup_delay
# 2026.07.15 - v. 1.8 - run_exiftool: use env unless it is a bash function (then /bin/env)
# 2026.07.15 - v. 1.7 - run_exiftool: call /bin/env (not bare env — a bash function named env breaks -ver)
# 2026.06.26 - v. 1.6 - run exiftool/perl with C.UTF-8 (or C) to avoid locale warnings on minimal systems
# 2026.06.17 - v. 1.5 - tarball downloads from SourceForge (exiftool.org tar.gz returns 404)
# 2026.06.14 - v. 1.4 - when ExifTool not found: prompt to install [y/N] default N, 300s timeout
# 2026.05.31 - v. 1.3 - update/reinstall prompt reads a single key (no Enter required)
# 2026.05.31 - v. 1.2 - fix "tmpdir: unbound variable" in EXIT trap (global TMP_WORK_DIR + guarded cleanup)
# 2026.05.31 - v. 1.1 - if exiftool already installed: print version and ask to update/reinstall or quit
# 2026.05.31 - v. 1.0 - initial release: install latest ExifTool under /usr/local and create symlinks
#
# video-pgm-install-exiftool.sh
#
# Installs the latest ExifTool under:
#   /usr/local/Image-ExifTool-<version>
#
# Creates/updates symlinks:
#   /usr/local/exiftool      -> /usr/local/Image-ExifTool-<version>
#   /usr/local/bin/exiftool  -> /usr/local/exiftool/exiftool
#
# Official latest version:
#   https://exiftool.org/ver.txt
#
# Full Linux/Unix tarball (since ~2026, not hosted on exiftool.org):
#   https://downloads.sourceforge.net/project/exiftool/Image-ExifTool-<version>.tar.gz
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--no_startup_delay]

video-pgm-install-exiftool.sh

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

set -euo pipefail

BASE_URL="https://exiftool.org"
VERSION_URL="${BASE_URL}/ver.txt"
DOWNLOAD_BASE="https://downloads.sourceforge.net/project/exiftool"
INSTALL_BASE="/usr/local"
BIN_DIR="/usr/local/bin"

TMP_WORK_DIR=""
cleanup_tmp_work_dir() {
    if [[ -n "${TMP_WORK_DIR:-}" && -d "${TMP_WORK_DIR}" ]]; then
        rm -rf "${TMP_WORK_DIR}"
    fi
}
trap cleanup_tmp_work_dir EXIT

INSTALL_EXIFTOOL_READ_TIMEOUT="${INSTALL_EXIFTOOL_READ_TIMEOUT:-300}"

flush_stdin() {
    while read -r -t 0.001 -n 10000 _garbage 2>/dev/null; do :; done
}

# Read one key (no Enter). Sets REPLY; empty answer uses default_key.
exiftool_read_key() {
    local prompt="$1"
    local default_key="${2:-}"
    local timeout="${3:-${INSTALL_EXIFTOOL_READ_TIMEOUT}}"
    local answer=""

    if [[ ! -t 0 ]]; then
        REPLY="$default_key"
        return 0
    fi

    printf '%s' "$prompt"
    flush_stdin
    if [[ "$timeout" =~ ^[0-9]+$ ]] && (( timeout > 0 )); then
        read -t "$timeout" -n 1 answer || answer=""
    else
        read -n 1 answer || answer=""
    fi
    echo
    if [[ -z "$answer" ]]; then
        REPLY="$default_key"
    else
        REPLY="$answer"
    fi
}

need_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $1" >&2
        exit 1
    fi
}

# Perl warns when LANG/LC_* point at locales not generated on the system (common on minimal VMs).
exiftool_pick_locale() {
    local loc
    while IFS= read -r loc; do
        [[ -n "$loc" ]] || continue
        if locale -a 2>/dev/null | LC_ALL=C grep -Fxq "$loc"; then
            printf '%s' "$loc"
            return 0
        fi
    done <<'EOF'
C.UTF-8
C.utf8
POSIX
C
EOF
    printf '%s' 'C'
}

run_exiftool() {
    local lc
    lc="$(exiftool_pick_locale)"
    # Always "$SCRIPT_ENV_BIN" — interactive PGM shells define a bash function named env.
    "$SCRIPT_ENV_BIN" LC_ALL="$lc" LANG="$lc" LANGUAGE= "$@"
}

as_root_check() {
    if [[ "${EUID}" -ne 0 ]]; then
        echo "ERROR: Please run as root, for example:" >&2
        echo "  sudo bash $0" >&2
        exit 1
    fi
}

detect_platform() {
    local os arch

    os="$(uname -s)"
    arch="$(uname -m)"

    if [[ "${os}" != "Linux" ]]; then
        echo "ERROR: This installer is for Linux only. Detected OS: ${os}" >&2
        exit 1
    fi

    case "${arch}" in
        x86_64|amd64)
            PLATFORM="linux-x86_64"
            ;;
        i386|i686)
            PLATFORM="linux-x86"
            ;;
        aarch64|arm64)
            PLATFORM="linux-arm64"
            ;;
        armv7l|armv6l|arm)
            PLATFORM="linux-arm"
            ;;
        *)
            echo "ERROR: Unsupported Linux architecture: ${arch}" >&2
            exit 1
            ;;
    esac

    echo "Detected platform: ${PLATFORM}"
    echo "Note: ExifTool official Linux/Unix package is Perl-based and not CPU-specific."
}

download_file() {
    local url="$1"
    local output="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$output"
    elif command -v wget >/dev/null 2>&1; then
        wget -q "$url" -O "$output"
    else
        echo "ERROR: Need curl or wget." >&2
        exit 1
    fi
}

get_latest_version() {
    local version

    version="$(download_file "${VERSION_URL}" - | tr -d '[:space:]')"

    if [[ ! "${version}" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
        echo "ERROR: Invalid ExifTool version received: '${version}'" >&2
        exit 1
    fi

    echo "${version}"
}

exiftool_archive_url() {
    local version="$1"
    printf '%s/Image-ExifTool-%s.tar.gz' "${DOWNLOAD_BASE}" "${version}"
}

# Print the currently installed exiftool version (empty if none/unreadable).
get_installed_version() {
    local exe="$1"
    local v=""

    [[ -n "${exe}" ]] || return 0
    if [[ -x "${exe}" ]] || command -v "${exe}" >/dev/null 2>&1; then
        v="$(run_exiftool "${exe}" -ver 2>/dev/null | tr -d '[:space:]')" || v=""
    fi
    echo "${v}"
}

# When ExifTool is missing, ask before downloading (default no; 300s timeout).
prompt_install_if_missing() {
    local latest="$1"

    echo "No ExifTool found on this system."
    echo "  Latest available version: ${latest}"
    if [[ ! -t 0 ]]; then
        echo "Non-interactive session — not installing (default [N])."
        exit 0
    fi
    exiftool_read_key "Install ExifTool now? [y/N/q]: " n "${INSTALL_EXIFTOOL_READ_TIMEOUT}"
    case "${REPLY}" in
        y|Y) echo "Proceeding with install..." ;;
        q|Q) echo "Quitting — no changes made."; exit 0 ;;
        *) echo "Quitting — no changes made."; exit 0 ;;
    esac
}

# Extract Image-ExifTool-*.tar.gz into the current directory.
# Prefer GNU tar; on failure (notably openat2 ENOSYS: "Function not implemented"),
# fall back to python3's tarfile module, which does not use openat2.
extract_exiftool_archive() {
    local archive="$1"
    local extracted_dir="$2"
    local tar_rc=0
    local tar_err=""
    local enosys=0
    local err_lines=0

    rm -rf "${extracted_dir}"
    tar_err="$(mktemp "${TMP_WORK_DIR:-/tmp}/tar-extract.XXXXXX")"

    echo "Extracting with tar..."
    set +e
    tar -xzf "$archive" 2>"$tar_err"
    tar_rc=$?
    set -e

    if (( tar_rc == 0 )) && [[ -x "${extracted_dir}/exiftool" ]]; then
        rm -f "$tar_err"
        return 0
    fi

    if [[ -s "$tar_err" ]]; then
        err_lines="$(wc -l <"$tar_err" | tr -d ' ')"
        if grep -Fq 'Function not implemented' "$tar_err"; then
            enosys=1
        fi
        # ENOSYS floods thousands of identical lines — show a short sample only.
        if (( enosys )) && (( err_lines > 20 )); then
            head -n 8 "$tar_err" >&2
            echo "... (${err_lines} tar error lines; truncated)" >&2
            tail -n 3 "$tar_err" >&2
        else
            cat "$tar_err" >&2
        fi
    fi
    rm -f "$tar_err"

    if (( tar_rc != 0 )); then
        echo "WARNING: tar extract failed (exit ${tar_rc})." >&2
        if (( enosys )); then
            echo "WARNING: This looks like GNU tar openat2/ENOSYS (common on some kernels/hosts)." >&2
        fi
    elif [[ ! -x "${extracted_dir}/exiftool" ]]; then
        echo "WARNING: tar reported success but ${extracted_dir}/exiftool is missing." >&2
    fi

    echo "Falling back to python3 tarfile extract..."
    need_cmd python3
    rm -rf "${extracted_dir}"
    python3 - "$archive" <<'PY'
import sys
import tarfile

archive = sys.argv[1]
with tarfile.open(archive, "r:gz") as tf:
    tf.extractall(".")
PY

    if [[ ! -x "${extracted_dir}/exiftool" ]]; then
        echo "ERROR: Extracted exiftool executable not found after tar and python3 fallback." >&2
        exit 1
    fi
    echo "Python extract succeeded."
}

# If exiftool is already installed, show its version and ask: update/install or quit.
prompt_if_already_installed() {
    local latest="$1"
    local bin_link="$2"
    local found_exe="" installed=""
    local reply=""

    if command -v exiftool >/dev/null 2>&1; then
        found_exe="$(command -v exiftool)"
    elif [[ -x "${bin_link}" ]]; then
        found_exe="${bin_link}"
    fi

    if [[ -z "${found_exe}" ]]; then
        prompt_install_if_missing "${latest}"
        return 0
    fi

    installed="$(get_installed_version "${found_exe}")"
    echo "ExifTool is already installed:"
    echo "  Command: ${found_exe}"
    echo "  Installed version: ${installed:-unknown}"
    echo "  Latest version:    ${latest}"

    if [[ -n "${installed}" && "${installed}" == "${latest}" ]]; then
        echo "You already have the latest version."
        echo -n "Reinstall it anyway? [y/N/q] "
    else
        echo -n "Update/install version ${latest} now? [Y/n/q] "
    fi

    read -r -n 1 reply || reply=""
    echo

    if [[ -n "${installed}" && "${installed}" == "${latest}" ]]; then
        case "${reply}" in
            y|Y|yes|YES) echo "Reinstalling..." ;;
            q|Q) echo "Quitting — no changes made."; exit 0 ;;
            *) echo "Quitting — no changes made."; exit 0 ;;
        esac
    else
        case "${reply}" in
            q|Q|n|N|no|NO) echo "Quitting — no changes made."; exit 0 ;;
            *) echo "Proceeding with update/install..." ;;
        esac
    fi
}

main() {
    as_root_check
    detect_platform

    need_cmd perl
    need_cmd tar
    need_cmd gzip
    need_cmd ln
    need_cmd mkdir
    need_cmd rm

    local version archive url extracted_dir target_dir current_link bin_link

    version="$(get_latest_version)"
    archive="Image-ExifTool-${version}.tar.gz"
    url="$(exiftool_archive_url "${version}")"

    extracted_dir="Image-ExifTool-${version}"
    target_dir="${INSTALL_BASE}/${extracted_dir}"
    current_link="${INSTALL_BASE}/exiftool"
    bin_link="${BIN_DIR}/exiftool"

    echo "Latest ExifTool version: ${version}"

    prompt_if_already_installed "${version}" "${bin_link}"

    echo "Download URL: ${url}"
    echo "Install target: ${target_dir}"

    TMP_WORK_DIR="$(mktemp -d)"

    cd "$TMP_WORK_DIR"

    echo "Downloading ${archive}..."
    download_file "$url" "$archive"

    extract_exiftool_archive "$archive" "$extracted_dir"

    echo "Testing downloaded ExifTool..."
    run_exiftool perl "${extracted_dir}/exiftool" -ver >/dev/null

    if [[ -d "${target_dir}" ]]; then
        echo "Target already exists: ${target_dir}"
        echo "Leaving existing directory in place."
    else
        echo "Installing to ${target_dir}..."
        mv "${extracted_dir}" "${target_dir}"
    fi

    echo "Creating symlink: ${current_link} -> ${target_dir}"
    ln -sfn "${target_dir}" "${current_link}"

    mkdir -p "${BIN_DIR}"

    echo "Creating symlink: ${bin_link} -> ${current_link}/exiftool"
    ln -sfn "${current_link}/exiftool" "${bin_link}"

    echo "Verifying installation..."
    run_exiftool "${bin_link}" -ver

    echo
    echo "ExifTool installed successfully."
    echo "Version: $(run_exiftool "${bin_link}" -ver)"
    echo "Directory: ${target_dir}"
    echo "Current symlink: ${current_link}"
    echo "Command: ${bin_link}"
}

main "$@"
