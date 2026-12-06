#!/bin/bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

profile="/System/Library/ColorSync/Profiles/sRGB Profile.icc"
if [[ ! -f "$profile" ]]; then
  echo "sRGB profile not found at: $profile" >&2
  exit 1
fi

convert_one() {
  local image_path="$1"
  [[ -f "$image_path" ]] || return 0

  case "$image_path" in
    *.png|*.PNG|*.jpg|*.JPG|*.jpeg|*.JPEG|*.tif|*.TIF|*.tiff|*.TIFF) ;;
    *) return 0 ;;
  esac

  local current_profile
  current_profile=$(sips -g profile "$image_path" 2>/dev/null | tail -n 1 || true)
  if [[ "$current_profile" == *sRGB* ]]; then
    return 0
  fi

  echo "Converting to sRGB: $image_path"
  sips --matchTo "$profile" "$image_path" >/dev/null
}

if (( $# > 0 )); then
  for image_path in "$@"; do
    convert_one "$image_path"
  done
else
  while IFS= read -r -d '' image_path; do
    convert_one "$image_path"
  done < <(find img -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.tif' -o -iname '*.tiff' \) -print0)
fi
