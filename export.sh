#!/usr/bin/env bash

set -euo pipefail

script_path=$(readlink -f -- "${BASH_SOURCE[0]}")
source_dir=$(dirname -- "$script_path")
status=0

# Name each executable export script export.sh and place it in a direct subdirectory.
for export_script in "$source_dir"/*/export.sh; do
  [[ -f "$export_script" ]] || continue

  if ! (cd -- "${export_script%/*}" && ./export.sh); then
    printf 'Export failed: %s\n' "${export_script#"$source_dir"/}" >&2
    status=1
  fi
done

exit "$status"
