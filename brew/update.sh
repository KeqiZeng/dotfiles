#!/usr/bin/env bash

set -euo pipefail

if ! command -v brew >/dev/null 2>&1; then
  printf 'Required command not found: brew\n' >&2
  exit 1
fi

brew update
brew upgrade
