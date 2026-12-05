#!/usr/bin/env bash

set -euo pipefail

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
apps_file="$source_dir/apps.txt"
flathub_url=https://dl.flathub.org/repo/flathub.flatpakrepo

if ! command -v flatpak >/dev/null 2>&1; then
  printf 'Required command not found: flatpak\n' >&2
  exit 1
fi
if [[ ! -f "$apps_file" ]]; then
  printf 'Application manifest not found: %s\n' "$apps_file" >&2
  exit 1
fi

mapfile -t fedora_remotes < <(
  flatpak remotes --system --columns=name,url \
    | awk -F '\t' '$1 ~ /^fedora(-|$)/ || $2 ~ /(^|\/)registry\.fedoraproject\.org(\/|$)/ { print $1 }'
)

fedora_refs=()
if (( ${#fedora_remotes[@]} > 0 )); then
  while IFS=$'\t' read -r ref origin; do
    for remote in "${fedora_remotes[@]}"; do
      if [[ "$origin" == "$remote" ]]; then
        fedora_refs+=("$ref")
        break
      fi
    done
  done < <(flatpak list --system --columns=ref,origin)
fi

# A pinned runtime is not removed by `flatpak uninstall --unused`. Remove every
# system pin whose pattern matches a Fedora-origin ref before uninstalling it.
mapfile -t system_pins < <(flatpak pin --system)
for pin in "${system_pins[@]}"; do
  for ref in "${fedora_refs[@]}"; do
    if [[ "$ref" == $pin || "runtime/$ref" == $pin || "app/$ref" == $pin ]]; then
      flatpak pin --system --remove "$pin"
      printf 'Unpinned Fedora ref pattern: %s\n' "$pin"
      break
    fi
  done
done

if (( ${#fedora_refs[@]} > 0 )); then
  printf 'Removing Fedora Flatpak refs:\n'
  printf '  %s\n' "${fedora_refs[@]}"
  flatpak uninstall --system --noninteractive --assumeyes -- "${fedora_refs[@]}"
else
  printf 'No installed Fedora Flatpak refs found.\n'
fi

# Remove runtimes and extensions no longer needed after deleting the defaults.
flatpak uninstall --system --unused --noninteractive --assumeyes

for remote in "${fedora_remotes[@]}"; do
  flatpak remote-modify --system --disable "$remote"
  printf 'Disabled system remote: %s\n' "$remote"
done

flatpak remote-add --system --if-not-exists flathub "$flathub_url"
flatpak remote-modify --system --enable flathub

apps=()
while IFS= read -r app_id; do
  app_id=${app_id%%#*}
  app_id=${app_id//[[:space:]]/}
  [[ -n "$app_id" ]] && apps+=("$app_id")
done <"$apps_file"

if (( ${#apps[@]} > 0 )); then
  flatpak install --system --noninteractive --assumeyes flathub "${apps[@]}"
  printf 'Installed %d applications from Flathub.\n' "${#apps[@]}"
else
  printf 'The application manifest is empty; nothing to install.\n'
fi
