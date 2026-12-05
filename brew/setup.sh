#!/usr/bin/env bash

set -euo pipefail

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
brewfile="$source_dir/Brewfile"

if [[ ! -f "$brewfile" ]]; then
  printf 'Homebrew bundle not found: %s\n' "$brewfile" >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  if ! command -v curl >/dev/null 2>&1; then
    printf 'Required command not found: curl\n' >&2
    exit 1
  fi

  printf 'Homebrew is not installed; starting the official installer.\n'
  /bin/bash -c "$(curl -fsSL \
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  brew_executable=
  for candidate in \
    /home/linuxbrew/.linuxbrew/bin/brew \
    /opt/homebrew/bin/brew \
    /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then
      brew_executable=$candidate
      break
    fi
  done
  if [[ -z "$brew_executable" ]]; then
    printf 'Homebrew installation finished, but brew could not be found.\n' >&2
    exit 1
  fi

  eval "$("$brew_executable" shellenv bash)"
fi

brew bundle --file="$brewfile"
