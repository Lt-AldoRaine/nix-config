#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="@WALLPAPER_DIR@"
DEFAULT_WALLPAPER="@DEFAULT_WALLPAPER@"
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/wallpaper-path.txt"
LEGACY_STATE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-index"

apply_wallpaper() {
  local path="$1"
  mkdir -p "$(dirname "$STATE_FILE")"
  printf '%s\n' "$path" >"$STATE_FILE"
  case "${path,,}" in
    *.gif) awww img "$path" --transition-type fade --transition-duration 0.45 & ;;
  esac
  matugen image "$path" --mode dark --source-color-index 0 -q &
}

if [[ "${1:-}" == "--set" ]]; then
  selected="${2:?"--set requires a wallpaper path"}"
  apply_wallpaper "$selected"
  exit 0
fi

mapfile -t WALLPAPERS < <(
  find "$WALLPAPER_DIR" -maxdepth 1 -type f \( \
    -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \
  \) | sort
)

if ((${#WALLPAPERS[@]} == 0)); then
  echo "No wallpapers found in $WALLPAPER_DIR" >&2
  exit 1
fi

index_for_path() {
  local target="$1"
  local i
  for i in "${!WALLPAPERS[@]}"; do
    if [[ "${WALLPAPERS[$i]}" == "$target" ]]; then
      echo "$i"
      return 0
    fi
  done
  return 1
}

current_index=0
if [[ -f "$STATE_FILE" ]]; then
  state="$(cat "$STATE_FILE")"
  if matched_index="$(index_for_path "$state")"; then
    current_index="$matched_index"
  fi
elif [[ -f "$LEGACY_STATE" ]]; then
  state="$(cat "$LEGACY_STATE")"
  if [[ "$state" =~ ^[0-9]+$ ]]; then
    current_index="$state"
  elif matched_index="$(index_for_path "$state")"; then
    current_index="$matched_index"
  fi
fi

if [[ "${1:-}" == "--init" ]]; then
  if index_for_path "$DEFAULT_WALLPAPER" >/dev/null 2>&1; then
    current_index="$(index_for_path "$DEFAULT_WALLPAPER")"
  fi
else
  current_index=$(( (current_index + 1) % ${#WALLPAPERS[@]} ))
fi

selected="${WALLPAPERS[$current_index]}"
apply_wallpaper "$selected"
