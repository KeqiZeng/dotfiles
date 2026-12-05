#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
UPDATE_SCRIPT="${SCRIPT_DIR}/update.sh"
PROFILE_PATH_FILE="${SCRIPT_DIR}/firefox-profile-path"
CHROME_SOURCE_DIR="${SCRIPT_DIR}/chrome"
CSSHACKS_REPOSITORY="${CSSHACKS_REPOSITORY:-https://github.com/MrOtherGuy/firefox-csshacks.git}"

# Override these when the Flatpak installation or profile layout differs:
# FIREFOX_PROFILE_NAME=my_profile FIREFOX_PROFILE_ROOT=/another/path ./setup.sh
FIREFOX_PROFILE_NAME="${FIREFOX_PROFILE_NAME:-ketchz_hardening}"
FIREFOX_PROFILE_ROOT="${FIREFOX_PROFILE_ROOT:-${HOME}/.var/app/org.mozilla.firefox/config/mozilla/firefox}"
FIREFOX_PROFILE_DIR="${FIREFOX_PROFILE_DIR:-${FIREFOX_PROFILE_ROOT}/${FIREFOX_PROFILE_NAME}}"

if [[ ! -x "${UPDATE_SCRIPT}" ]]; then
    printf 'Update script not found or not executable: %s\n' "${UPDATE_SCRIPT}" >&2
    exit 1
fi

if [[ ! -d "${CHROME_SOURCE_DIR}" ]]; then
    printf 'Chrome config directory not found: %s\n' "${CHROME_SOURCE_DIR}" >&2
    exit 1
fi

find_profile_path() {
    local profiles_ini="${FIREFOX_PROFILE_ROOT}/profiles.ini"
    [[ -f "${profiles_ini}" ]] || return 0

    awk -F= -v wanted="${FIREFOX_PROFILE_NAME}" '
        /^\[/ {
            if (matched && path != "") {
                print path
                matched = 0
                exit
            }
            matched = 0
            path = ""
            next
        }
        $1 == "Name" { matched = substr($0, index($0, "=") + 1) == wanted }
        $1 == "Path" { path = substr($0, index($0, "=") + 1) }
        END { if (matched && path != "") print path }
    ' "${profiles_ini}"
}

setup_profile() {
    local csshacks_dir profile_chrome_dir profile_path_temp registered_path
    registered_path="$(find_profile_path)"

    if [[ -n "${registered_path}" ]]; then
        if [[ "${registered_path}" = /* ]]; then
            FIREFOX_PROFILE_DIR="${registered_path}"
        else
            FIREFOX_PROFILE_DIR="${FIREFOX_PROFILE_ROOT}/${registered_path}"
        fi
        printf 'Using existing Firefox profile: %s (%s)\n' \
            "${FIREFOX_PROFILE_NAME}" "${FIREFOX_PROFILE_DIR}"
    else
        if ! command -v flatpak >/dev/null 2>&1; then
            printf 'flatpak is required to create the Firefox profile.\n' >&2
            exit 1
        fi
        if flatpak ps --columns=application 2>/dev/null | grep -qx 'org.mozilla.firefox'; then
            printf 'Close Firefox before creating profile %s.\n' "${FIREFOX_PROFILE_NAME}" >&2
            exit 1
        fi

        mkdir -p -- "${FIREFOX_PROFILE_ROOT}"
        flatpak run org.mozilla.firefox -CreateProfile \
            "${FIREFOX_PROFILE_NAME} ${FIREFOX_PROFILE_DIR}"
        printf 'Created Firefox profile: %s (%s)\n' \
            "${FIREFOX_PROFILE_NAME}" "${FIREFOX_PROFILE_DIR}"
    fi

    profile_chrome_dir="${FIREFOX_PROFILE_DIR}/chrome"
    csshacks_dir="${profile_chrome_dir}/csshacks"
    mkdir -p -- "${profile_chrome_dir}"

    if [[ -d "${csshacks_dir}/.git" ]]; then
        printf 'CSS Hacks repository already exists: %s\n' "${csshacks_dir}"
    elif [[ -e "${csshacks_dir}" || -L "${csshacks_dir}" ]]; then
        printf 'Cannot clone CSS Hacks; path already exists and is not a Git repository: %s\n' \
            "${csshacks_dir}" >&2
        exit 1
    else
        git clone -- "${CSSHACKS_REPOSITORY}" "${csshacks_dir}"
    fi

    profile_path_temp="$(mktemp "${SCRIPT_DIR}/.firefox-profile-path.XXXXXX")"
    printf '%s\n' "${FIREFOX_PROFILE_DIR}" > "${profile_path_temp}"
    mv -- "${profile_path_temp}" "${PROFILE_PATH_FILE}"
    printf 'Recorded Firefox profile path in %s\n' "${PROFILE_PATH_FILE}"

    "${UPDATE_SCRIPT}"
}

setup_profile
