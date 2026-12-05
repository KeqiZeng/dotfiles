#!/usr/bin/env bash

set -euo pipefail

script_path=$(readlink -f -- "${BASH_SOURCE[0]}")
source_dir=$(cd -- "$(dirname -- "$script_path")" && pwd)
local_bin="$HOME/.local/bin"
update_command="$local_bin/update"

"$source_dir/rpm-ostree/setup.sh"
"$source_dir/flatpak/setup.sh"
"$source_dir/brew/setup.sh"
"$source_dir/config/setup.sh"
"$source_dir/fonts/setup.sh"
"$source_dir/firefox/setup.sh"

mkdir -p -- "$local_bin"
if [[ -e "$update_command" && ! -L "$update_command" ]]; then
  printf 'Cannot create update command; target already exists: %s\n' \
    "$update_command" >&2
  exit 1
fi
ln -sfn -- "$source_dir/update.sh" "$update_command"
printf 'Linked update command: %s -> %s\n' "$update_command" "$source_dir/update.sh"

printf 'Dotfiles setup completed. Reboot to use the new rpm-ostree deployment.\n'
