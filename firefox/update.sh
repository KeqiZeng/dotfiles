#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
OVERRIDES_FILE="${SCRIPT_DIR}/overrides.js"
POLICIES_SOURCE="${SCRIPT_DIR}/policies.json"
PROFILE_PATH_FILE="${SCRIPT_DIR}/firefox-profile-path"
CHROME_SOURCE_DIR="${SCRIPT_DIR}/chrome"
UPSTREAM_URL="${UPSTREAM_URL:-https://raw.githubusercontent.com/yokoffing/Betterfox/main/user.js}"
FIREFOX_SYSTEMCONFIG_DIR="${FIREFOX_SYSTEMCONFIG_DIR:-/var/lib/flatpak/extension/org.mozilla.firefox.systemconfig/x86_64/stable}"
POLICIES_DIR="${FIREFOX_SYSTEMCONFIG_DIR}/policies"
POLICIES_TARGET="${POLICIES_DIR}/policies.json"

if [[ -z "${USER_JS_PATH:-}" ]]; then
    if [[ ! -s "${PROFILE_PATH_FILE}" ]]; then
        printf 'Profile path is not configured; run %s/setup.sh first.\n' "${SCRIPT_DIR}" >&2
        exit 1
    fi
    IFS= read -r FIREFOX_PROFILE_DIR < "${PROFILE_PATH_FILE}"
    USER_JS_PATH="${FIREFOX_PROFILE_DIR}/user.js"
else
    FIREFOX_PROFILE_DIR="$(dirname -- "${USER_JS_PATH}")"
fi

TARGET_DIR="$(dirname -- "${USER_JS_PATH}")"
CSSHACKS_DIR="${FIREFOX_PROFILE_DIR}/chrome/csshacks"
PROFILE_CHROME_DIR="${FIREFOX_PROFILE_DIR}/chrome"

if [[ ! -f "${OVERRIDES_FILE}" ]]; then
    printf 'Override file not found: %s\n' "${OVERRIDES_FILE}" >&2
    exit 1
fi

if [[ ! -f "${POLICIES_SOURCE}" ]]; then
    printf 'Policies file not found: %s\n' "${POLICIES_SOURCE}" >&2
    exit 1
fi

if [[ ! -d "${TARGET_DIR}" ]]; then
    printf 'Firefox profile directory does not exist: %s\n' "${TARGET_DIR}" >&2
    exit 1
fi

if [[ ! -d "${CSSHACKS_DIR}/.git" ]]; then
    printf 'CSS Hacks repository not found; run %s/setup.sh first.\n' "${SCRIPT_DIR}" >&2
    exit 1
fi

if [[ ! -d "${CHROME_SOURCE_DIR}" ]]; then
    printf 'Chrome config directory not found: %s\n' "${CHROME_SOURCE_DIR}" >&2
    exit 1
fi

if command -v jq >/dev/null 2>&1; then
    jq empty "${POLICIES_SOURCE}"
fi

run_privileged() {
    if [[ -w "${POLICIES_DIR}" ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

sync_policies() {
    if [[ -f "${POLICIES_TARGET}" && ! -L "${POLICIES_TARGET}" ]] && \
       cmp -s -- "${POLICIES_SOURCE}" "${POLICIES_TARGET}"; then
        printf 'Policies already synchronized: %s\n' "${POLICIES_TARGET}"
        return
    fi

    run_privileged mkdir -p -- "${POLICIES_DIR}"
    if [[ -L "${POLICIES_TARGET}" ]]; then
        run_privileged rm -- "${POLICIES_TARGET}"
    fi
    run_privileged install -m 0644 -- "${POLICIES_SOURCE}" "${POLICIES_TARGET}"
    printf 'Synchronized %s to %s\n' "${POLICIES_SOURCE}" "${POLICIES_TARGET}"
}

sync_policies

download_file="$(mktemp)"
output_file="$(mktemp "${TARGET_DIR}/.user.js.XXXXXX")"
cleanup() {
    rm -f -- "${download_file}" "${output_file}"
}
trap cleanup EXIT

curl --fail --location --silent --show-error \
    --output "${download_file}" "${UPSTREAM_URL}"

marker_count="$(grep -c 'START: MY OVERRIDES' "${download_file}" || true)"
if [[ "${marker_count}" != 1 ]]; then
    printf 'Unexpected upstream format: found %s override markers (expected 1).\n' "${marker_count}" >&2
    exit 1
fi

# Keep Betterfox through Smoothfox, then replace its empty override section
# with the local overrides. Delay output by one line so the opening border of
# Betterfox's override heading is removed together with that heading.
awk '
    /START: MY OVERRIDES/ { exit }
    NR > 1 { print previous }
    { sub(/\r$/, ""); previous = $0 }
' "${download_file}" > "${output_file}"
cat "${OVERRIDES_FILE}" >> "${output_file}"

if ! grep -q 'Betterfox' "${output_file}" || ! grep -q '^user_pref(' "${output_file}"; then
    printf 'Generated user.js failed validation; existing file was not changed.\n' >&2
    exit 1
fi

chmod 0644 "${output_file}"
mv -- "${output_file}" "${USER_JS_PATH}"
printf 'Updated %s from Betterfox and applied %s\n' "${USER_JS_PATH}" "${OVERRIDES_FILE}"

git -C "${CSSHACKS_DIR}" pull --ff-only
printf 'Updated CSS Hacks repository: %s\n' "${CSSHACKS_DIR}"

while IFS= read -r -d '' chrome_item; do
    item_name="$(basename -- "${chrome_item}")"
    install_target="${PROFILE_CHROME_DIR}/${item_name}"

    if [[ -f "${chrome_item}" ]]; then
        if [[ -d "${install_target}" && ! -L "${install_target}" ]]; then
            printf 'Cannot replace directory with file: %s\n' "${install_target}" >&2
            exit 1
        fi
        if [[ -L "${install_target}" ]]; then
            rm -- "${install_target}"
        fi
        cp -a -- "${chrome_item}" "${install_target}"
    elif [[ -d "${chrome_item}" ]]; then
        if [[ -L "${install_target}" || -f "${install_target}" ]]; then
            rm -- "${install_target}"
        fi
        mkdir -p -- "${install_target}"
        cp -a -- "${chrome_item}/." "${install_target}/"
    fi
    printf 'Synced %s to %s\n' "${chrome_item}" "${install_target}"
done < <(find "${CHROME_SOURCE_DIR}" -mindepth 1 -maxdepth 1 -print0)
