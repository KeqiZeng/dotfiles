#!/usr/bin/env bash

set -euo pipefail

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
data_home=${XDG_DATA_HOME:-"$HOME/.local/share"}
rime_home=${RIME_USER_DIR:-"$data_home/fcitx5/rime"}

link_path() {
  local source_path=$1
  local target_path=$2

  if [[ ! -e "$source_path" && ! -L "$source_path" ]]; then
    printf 'Missing source: %s\n' "$source_path" >&2
    exit 1
  fi

  mkdir -p -- "$(dirname -- "$target_path")"

  if [[ -L "$target_path" ]]; then
    if [[ "$(readlink -f -- "$target_path")" == "$(readlink -f -- "$source_path")" ]]; then
      printf 'Already linked: %s\n' "$target_path"
      return
    fi
    unlink -- "$target_path"
  elif [[ -e "$target_path" ]]; then
    local backup_path="${target_path}.pre-dotfiles"
    if [[ -e "$backup_path" || -L "$backup_path" ]]; then
      printf 'Backup already exists: %s\n' "$backup_path" >&2
      exit 1
    fi
    mv -- "$target_path" "$backup_path"
    printf 'Backed up: %s\n' "$backup_path"
  fi

  ln -s -- "$source_path" "$target_path"
  printf 'Linked: %s -> %s\n' "$target_path" "$source_path"
}

# XDG configuration directories.
for name in bat fastfetch fish kitty stylua tealdeer yazi; do
  link_path "$source_dir/$name" "$config_home/$name"
done

# Applications whose native config is a single file.
link_path \
  "$source_dir/fontconfig/conf.d/10-nerd-font-symbols.conf" \
  "$config_home/fontconfig/conf.d/10-nerd-font-symbols.conf"
link_path "$source_dir/git/.gitconfig" "$HOME/.gitconfig"
link_path "$source_dir/golangci/golangci.yaml" "$HOME/.golangci.yaml"
link_path "$source_dir/starship/starship.toml" "$config_home/starship.toml"
link_path "$source_dir/tokei/.tokeirc" "$HOME/.tokeirc"

# Fcitx keeps its configuration and themes under different XDG roots.
link_path "$source_dir/fcitx/config" "$config_home/fcitx5"
link_path "$source_dir/fcitx/themes" "$data_home/fcitx5/themes"

# Rime shares its data directory with unmanaged dictionaries and generated files,
# so only the files owned by this repository are linked.
rime_files=(
  custom_phrase_ketch.txt
  default.custom.yaml
  easy_de.schema.yaml
  rime_frost.custom.yaml
  rime_frost_double_pinyin_flypy.custom.yaml
  lua/common_charset_filter.lua
  cn_dicts/8105.txt
)

for relative_path in "${rime_files[@]}"; do
  link_path "$source_dir/rime/$relative_path" "$rime_home/$relative_path"
done

printf 'Configuration linked successfully. Restart Fcitx to apply input-method changes.\n'
