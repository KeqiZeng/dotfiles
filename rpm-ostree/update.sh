#!/usr/bin/env bash

set -euo pipefail

if ! command -v rpm-ostree >/dev/null 2>&1; then
  printf 'Required command not found: rpm-ostree\n' >&2
  exit 1
fi

rpm-ostree upgrade
printf 'Upgrade staged. Reboot to use the new deployment.\n'

