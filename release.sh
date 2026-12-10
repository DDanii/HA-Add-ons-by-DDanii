#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s <addon-folder>\n' "$0" >&2
    exit 2
fi

addon_name=$1
addon_name=${addon_name%/}
if [[ "$addon_name" == */* || "$addon_name" == "." || "$addon_name" == ".." ]]; then
    printf 'Expected an add-on folder name, not a path: %s\n' "$addon_name" >&2
    exit 2
fi

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
addon_dir="$repo_root/$addon_name"
config_file="$addon_dir/config.json"
readme_file="$addon_dir/README.md"

if [[ ! -d "$addon_dir" || ! -f "$config_file" || ! -f "$readme_file" ]]; then
    printf 'Add-on folder must contain config.json and README.md: %s\n' "$addon_name" >&2
    exit 2
fi

sed -i '/^[[:space:]]*"stage"[[:space:]]*:[[:space:]]*"experimental",[[:space:]]*$/d' "$config_file"
sed -i '/"description"[[:space:]]*:/ s/[Dd][Ee][Vv][Ee][Ll][Oo][Pp][Mm][Ee][Nn][Tt][[:space:]]*//g' "$config_file"
sed -i '/^This app is under development, not recommended for usage, expect nonfuctionality and datalosses\.$/d' "$readme_file"

python3 -m json.tool "$config_file" >/dev/null

cd "$repo_root"
git add -A
git commit -m "release $addon_name"
git push