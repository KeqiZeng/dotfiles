#!/usr/bin/env bash

set -euo pipefail

script_path=$(readlink -f -- "${BASH_SOURCE[0]}")
source_dir=$(cd -- "$(dirname -- "$script_path")" && pwd)

"$source_dir/rpm-ostree/update.sh"
"$source_dir/flatpak/update.sh"
"$source_dir/brew/update.sh"
"$source_dir/firefox/update.sh"

if ! command -v fwupdmgr >/dev/null 2>&1; then
  printf 'Required command not found: fwupdmgr\n' >&2
  exit 1
fi
fwupdmgr refresh --force
fwupdmgr update

printf 'Dotfiles update completed. Reboot to apply staged system or firmware updates.\n'
