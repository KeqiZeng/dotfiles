#!/usr/bin/env bash

set -euo pipefail

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
brewfile="$source_dir/Brewfile"
temporary=$(mktemp "${TMPDIR:-/tmp}/Brewfile.XXXXXX")
trap 'rm -f -- "$temporary"' EXIT

if ! command -v brew >/dev/null 2>&1; then
  printf 'Required command not found: brew\n' >&2
  exit 1
fi

HOMEBREW_BUNDLE_DUMP_NO_FLATPAK=1 \
HOMEBREW_BUNDLE_DUMP_NO_CARGO=1 \
HOMEBREW_BUNDLE_DUMP_NO_GO=1 \
HOMEBREW_BUNDLE_DUMP_NO_KREW=1 \
HOMEBREW_BUNDLE_DUMP_NO_MAS=1 \
HOMEBREW_BUNDLE_DUMP_NO_NPM=1 \
HOMEBREW_BUNDLE_DUMP_NO_UV=1 \
HOMEBREW_BUNDLE_DUMP_NO_VSCODE=1 \
HOMEBREW_BUNDLE_DUMP_NO_WINGET=1 \
HOMEBREW_BUNDLE_NO_DESCRIBE=1 \
  brew bundle dump --file="$temporary" --force

mv -- "$temporary" "$brewfile"
trap - EXIT
printf 'Updated %s with Homebrew formulae, casks, and taps.\n' "$brewfile"
