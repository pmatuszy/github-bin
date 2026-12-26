#!/usr/bin/env bash
# v. 20261226.160720 - install, reinstall, and update questions use the arrow menu
# v. 20261219.195119 - initial release: install latest gyroflow mp4_merge under /usr/local/bin

# 2026.12.26 - v. 1.1 - install, reinstall, and update questions use the shared arrow menu.
#   Up/Down move, Enter or Space accepts, and the listed key still answers at once.
# 2026.12.19 - v. 1.0 - initial release: install latest mp4_merge from gyroflow/mp4-merge
#   GitHub releases under /usr/local/bin and create the mp4_merge symlink
#
# video-pgm-install-mp4_merge.sh
#
# Installs the latest mp4_merge under:
#   /usr/local/bin/mp4_merge-linux64      (x86_64 / amd64)
#   /usr/local/bin/mp4_merge-linux-arm64  (aarch64 / arm64)
#   /usr/local/bin/mp4_merge-linux32      (i686 / i386)
#
# Creates/updates symlink:
#   /usr/local/bin/mp4_merge  ->  the architecture binary above
#
# Official latest release:
#   https://github.com/gyroflow/mp4-merge/releases/latest
#
# The binary has no --version flag. This installer matches the installed
# SHA-256 against GitHub release assets to name the version.
#

show_help() {
  cat <<EOF
Usage: $(script_live_basename) [-h|--help] [-v|--version] [--no_startup_delay]

video-pgm-install-mp4_merge.sh

Options:
  -h, --help           Show this help and exit.
  -v, --version        Print script version and exit.
  --history            Print script changelog from the header and exit.
  --no_startup_delay   Skip random startup delay (recommended for cron).

Environment:
  MP4_MERGE_REPO          GitHub repo for releases (default: gyroflow/mp4-merge).
  MP4_MERGE_INSTALL_DIR   Target directory (default: /usr/local/bin).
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

MP4_MERGE_REPO="${MP4_MERGE_REPO:-gyroflow/mp4-merge}"
INSTALL_DIR="${MP4_MERGE_INSTALL_DIR:-/usr/local/bin}"
GITHUB_API="https://api.github.com/repos/${MP4_MERGE_REPO}"
GITHUB_DOWNLOAD="https://github.com/${MP4_MERGE_REPO}/releases/download"

TMP_WORK_DIR=""
cleanup_tmp_work_dir() {
    if [[ -n "${TMP_WORK_DIR:-}" && -d "${TMP_WORK_DIR}" ]]; then
        rm -rf "${TMP_WORK_DIR}"
    fi
}
trap cleanup_tmp_work_dir EXIT

INSTALL_MP4_MERGE_READ_TIMEOUT="${INSTALL_MP4_MERGE_READ_TIMEOUT:-300}"

flush_stdin() {
    while read -r -t 0.001 -n 10000 _garbage 2>/dev/null; do :; done
}

# Read one key (no Enter). Sets REPLY; empty answer uses default_key.
mp4_merge_read_key() {
    local prompt="$1"
    local default_key="${2:-}"
    local timeout="${3:-${INSTALL_MP4_MERGE_READ_TIMEOUT}}"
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
            ASSET="mp4_merge-linux64"
            ;;
        aarch64|arm64)
            PLATFORM="linux-arm64"
            ASSET="mp4_merge-linux-arm64"
            ;;
        i386|i686)
            PLATFORM="linux-x86"
            ASSET="mp4_merge-linux32"
            ;;
        *)
            echo "ERROR: Unsupported Linux architecture: ${arch}" >&2
            exit 1
            ;;
    esac

    echo "Detected platform: ${PLATFORM}"
    echo "Release asset: ${ASSET}"
}

download_file() {
    local url="$1"
    local output="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -fsSL -A "video-pgm-install-mp4_merge" --max-time 600 "$url" -o "$output"
    elif command -v wget >/dev/null 2>&1; then
        wget -q --user-agent="video-pgm-install-mp4_merge" -O "$output" "$url"
    else
        echo "ERROR: Need curl or wget." >&2
        exit 1
    fi
}

# Requires python3. Prints tag_name from a GitHub release JSON file.
release_tag_from_json_file() {
    local json_file="$1"
    python3 - "$json_file" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
tag = (data.get("tag_name") or "").strip()
if tag:
    print(tag)
PY
}

# Requires python3. Args: json_file asset_name -> stdout digest hex (no sha256: prefix).
release_asset_digest_from_json_file() {
    local json_file="$1" asset="$2"
    python3 - "$asset" "$json_file" <<'PY'
import json, sys
asset, path = sys.argv[1], sys.argv[2]
with open(path, encoding="utf-8") as f:
    data = json.load(f)
releases = data if isinstance(data, list) else [data]
for rel in releases:
    for a in rel.get("assets") or []:
        if a.get("name") != asset:
            continue
        d = (a.get("digest") or "").strip()
        if d.startswith("sha256:"):
            d = d[7:]
        if d:
            print(d.lower())
            raise SystemExit(0)
PY
}

# Requires python3. Args: releases_json_file asset_name sha256_hex -> stdout tag_name or nothing.
find_release_tag_for_asset_digest() {
    local json_file="$1" asset="$2" digest="$3"
    python3 - "$asset" "$digest" "$json_file" <<'PY'
import json, sys
asset, want, path = sys.argv[1], sys.argv[2].lower(), sys.argv[3]
with open(path, encoding="utf-8") as f:
    releases = json.load(f)
if isinstance(releases, dict):
    releases = [releases]
for rel in releases:
    tag = rel.get("tag_name") or ""
    for a in rel.get("assets") or []:
        if a.get("name") != asset:
            continue
        d = (a.get("digest") or "").strip().lower()
        if d.startswith("sha256:"):
            d = d[7:]
        if d == want:
            print(tag)
            raise SystemExit(0)
PY
}

file_sha256_hex() {
    local f="$1"
    sha256sum -- "$f" 2>/dev/null | awk '{print tolower($1)}'
}

# Print the currently installed mp4_merge path (empty if none).
find_installed_mp4_merge() {
    local bin_link="$1"
    local asset_path="${INSTALL_DIR}/${ASSET}"

    if [[ -x "${bin_link}" ]]; then
        printf '%s\n' "${bin_link}"
        return 0
    fi
    if [[ -x "${asset_path}" ]]; then
        printf '%s\n' "${asset_path}"
        return 0
    fi
    if command -v mp4_merge >/dev/null 2>&1; then
        command -v mp4_merge
        return 0
    fi
    return 1
}

# When mp4_merge is missing, ask before downloading (default no; 300s timeout).
prompt_install_if_missing() {
    local latest="$1"

    echo "No mp4_merge found on this system."
    echo "  Latest available version: ${latest}"
    if [[ ! -t 0 ]]; then
        echo "Non-interactive session — not installing (default [N])."
        exit 0
    fi
    echo "Install mp4_merge now?"
    if declare -F script_arrow_menu >/dev/null 2>&1; then
        SCRIPT_ARROW_MENU_TIMEOUT="${INSTALL_MP4_MERGE_READ_TIMEOUT}"
        script_arrow_menu n \
            "y|Yes, install" \
            "n|No (default)" \
            "q|Quit"
        unset SCRIPT_ARROW_MENU_TIMEOUT
    else
        mp4_merge_read_key "Install mp4_merge now? [y/N/q]: " n "${INSTALL_MP4_MERGE_READ_TIMEOUT}"
    fi
    case "${REPLY}" in
        y|Y) echo "Proceeding with install..." ;;
        q|Q) echo "Quitting — no changes made."; exit 0 ;;
        *) echo "Quitting — no changes made."; exit 0 ;;
    esac
}

# If mp4_merge is already installed, show its hash/version and ask: update/install or quit.
prompt_if_already_installed() {
    local latest="$1"
    local latest_digest="$2"
    local releases_json="$3"
    local bin_link="$4"
    local found_exe="" installed_hash="" installed_tag=""
    local reply=""

    if ! found_exe="$(find_installed_mp4_merge "${bin_link}")"; then
        prompt_install_if_missing "${latest}"
        return 0
    fi

    installed_hash="$(file_sha256_hex "${found_exe}")"
    installed_tag="$(find_release_tag_for_asset_digest "${releases_json}" "${ASSET}" "${installed_hash}" 2>/dev/null || true)"

    echo "mp4_merge is already installed:"
    echo "  Command: ${found_exe}"
    echo "  Installed SHA-256: ${installed_hash:-unknown}"
    echo "  Installed version: ${installed_tag:-unknown (hash not found in GitHub releases)}"
    echo "  Latest version:    ${latest}"
    echo "  Latest SHA-256:    ${latest_digest}"

    if [[ -n "${installed_hash}" && "${installed_hash}" == "${latest_digest}" ]]; then
        echo "You already have the latest version."
        echo "Reinstall it anyway?"
        if declare -F script_arrow_menu >/dev/null 2>&1 && [[ -t 0 ]]; then
            script_arrow_menu n \
                "y|Yes, reinstall" \
                "n|No (default)" \
                "q|Quit"
            reply="${REPLY}"
        else
            echo -n "Reinstall it anyway? [y/N/q] "
            read -r -n 1 reply || reply=""
            echo
        fi
    else
        echo "Update/install version ${latest} now?"
        if declare -F script_arrow_menu >/dev/null 2>&1 && [[ -t 0 ]]; then
            script_arrow_menu y \
                "y|Yes, update (default)" \
                "n|No" \
                "q|Quit"
            reply="${REPLY}"
        else
            echo -n "Update/install version ${latest} now? [Y/n/q] "
            read -r -n 1 reply || reply=""
            echo
        fi
    fi

    if [[ -n "${installed_hash}" && "${installed_hash}" == "${latest_digest}" ]]; then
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

verify_mp4_merge_binary() {
    local exe="$1"
    local out=""

    if [[ ! -x "${exe}" ]]; then
        echo "ERROR: Installed mp4_merge is not executable: ${exe}" >&2
        exit 1
    fi
    # mp4_merge has no --version; with no files it prints "No input files!"
    out="$("${exe}" 2>&1 || true)"
    if [[ "${out}" != *"No input files!"* ]]; then
        echo "ERROR: Downloaded mp4_merge did not run as expected:" >&2
        printf '%s\n' "${out}" >&2
        exit 1
    fi
}

main() {
    as_root_check
    detect_platform

    need_cmd python3
    need_cmd sha256sum
    need_cmd chmod
    need_cmd ln
    need_cmd mkdir
    need_cmd rm
    need_cmd mv

    local latest_json_file releases_json_file latest latest_digest url
    local downloaded downloaded_hash bin_link asset_path

    TMP_WORK_DIR="$(mktemp -d)"
    latest_json_file="${TMP_WORK_DIR}/latest.json"
    releases_json_file="${TMP_WORK_DIR}/releases.json"

    echo "Fetching latest release from ${MP4_MERGE_REPO}..."
    download_file "${GITHUB_API}/releases/latest" "${latest_json_file}"
    download_file "${GITHUB_API}/releases?per_page=100" "${releases_json_file}"

    latest="$(release_tag_from_json_file "${latest_json_file}")"
    latest_digest="$(release_asset_digest_from_json_file "${latest_json_file}" "${ASSET}")"
    if [[ -z "${latest}" || -z "${latest_digest}" ]]; then
        echo "ERROR: Could not read latest release metadata for ${ASSET}." >&2
        exit 1
    fi

    url="${GITHUB_DOWNLOAD}/${latest}/${ASSET}"
    bin_link="${INSTALL_DIR}/mp4_merge"
    asset_path="${INSTALL_DIR}/${ASSET}"

    echo "Latest mp4_merge version: ${latest}"
    echo "Latest SHA-256: ${latest_digest}"

    prompt_if_already_installed "${latest}" "${latest_digest}" "${releases_json_file}" "${bin_link}"

    echo "Download URL: ${url}"
    echo "Install target: ${asset_path}"

    downloaded="${TMP_WORK_DIR}/${ASSET}"

    echo "Downloading ${ASSET}..."
    download_file "${url}" "${downloaded}"
    chmod 755 "${downloaded}"

    downloaded_hash="$(file_sha256_hex "${downloaded}")"
    if [[ "${downloaded_hash}" != "${latest_digest}" ]]; then
        echo "ERROR: SHA-256 mismatch for downloaded ${ASSET}." >&2
        echo "  Expected: ${latest_digest}" >&2
        echo "  Got:      ${downloaded_hash}" >&2
        exit 1
    fi

    echo "Testing downloaded mp4_merge..."
    verify_mp4_merge_binary "${downloaded}"

    mkdir -p "${INSTALL_DIR}"

    echo "Installing to ${asset_path}..."
    mv -f "${downloaded}" "${asset_path}"
    chmod 755 "${asset_path}"

    echo "Creating symlink: ${bin_link} -> ${ASSET}"
    ln -sfn "${ASSET}" "${bin_link}"

    echo "Verifying installation..."
    verify_mp4_merge_binary "${bin_link}"

    echo
    echo "mp4_merge installed successfully."
    echo "Version: ${latest}"
    echo "SHA-256: $(file_sha256_hex "${asset_path}")"
    echo "Binary: ${asset_path}"
    echo "Command: ${bin_link}"
}

main "$@"
