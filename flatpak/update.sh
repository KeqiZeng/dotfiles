#!/usr/bin/env bash

set -euo pipefail

if ! command -v flatpak >/dev/null 2>&1; then
  printf 'Required command not found: flatpak\n' >&2
  exit 1
fi

# No --system/--user means Flatpak updates every installation visible to the user.
flatpak update --noninteractive --assumeyes

