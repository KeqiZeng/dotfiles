#!/usr/bin/env bash

set -euo pipefail

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
packages_file="$source_dir/packages.txt"

if ! command -v rpm-ostree >/dev/null 2>&1; then
  printf 'Required command not found: rpm-ostree\n' >&2
  exit 1
fi
if [[ ! -f "$packages_file" ]]; then
  printf 'Package manifest not found: %s\n' "$packages_file" >&2
  exit 1
fi

packages=()
base_removals=()
while IFS= read -r package_name; do
  package_name=${package_name%%#*}
  package_name=${package_name//[[:space:]]/}
  [[ -z "$package_name" ]] && continue
  if [[ "$package_name" == !* ]]; then
    base_removals+=("${package_name#!}")
  else
    packages+=("$package_name")
  fi
done <"$packages_file"

if (( ${#base_removals[@]} > 0 )); then
  install_options=()
  for package_name in "${packages[@]}"; do
    install_options+=(--install "$package_name")
  done
  rpm-ostree override remove "${install_options[@]}" -- "${base_removals[@]}"
  printf 'Removed %d base RPM packages and layered %d RPM packages. Reboot to use the new deployment.\n' \
    "${#base_removals[@]}" "${#packages[@]}"
elif (( ${#packages[@]} > 0 )); then
  rpm-ostree install --idempotent --assumeyes -- "${packages[@]}"
  printf 'Layered %d RPM packages. Reboot to use the new deployment.\n' \
    "${#packages[@]}"
else
  printf 'The package manifest is empty; nothing to apply.\n'
fi
