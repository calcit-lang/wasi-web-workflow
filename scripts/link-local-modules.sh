#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODULES_DIR="$ROOT_DIR/.calcit/modules"
SIBLING_DIR="$(cd "$ROOT_DIR/.." && pwd)"

mkdir -p "$MODULES_DIR"

link_module() {
  local name="$1"
  local target_dir="$MODULES_DIR/$name"

  if [[ -f "$target_dir/calcit.cirru" ]]; then
    return 0
  fi

  local local_candidate="$SIBLING_DIR/$name"
  local global_candidate="$HOME/.config/calcit/modules/$name"

  if [[ -f "$local_candidate/calcit.cirru" ]]; then
    rm -rf "$target_dir"
    ln -sfn "$local_candidate" "$target_dir"
    echo "[link-local-modules] linked $name -> $local_candidate"
    return 0
  fi

  if [[ -f "$global_candidate/calcit.cirru" ]]; then
    rm -rf "$target_dir"
    ln -sfn "$global_candidate" "$target_dir"
    echo "[link-local-modules] linked $name -> $global_candidate"
    return 0
  fi

  return 1
}

MISSING=0
for mod in calcit.std calcit.web unionid.calcit; do
  if ! link_module "$mod"; then
    MISSING=1
  fi
done

if [[ "$MISSING" == "1" ]]; then
  if command -v caps >/dev/null 2>&1; then
    echo "[link-local-modules] falling back to caps --strict for remote modules"
    (cd "$ROOT_DIR" && caps --strict)
  fi
fi

for mod in calcit.std calcit.web unionid.calcit; do
  if [[ ! -f "$MODULES_DIR/$mod/calcit.cirru" ]]; then
    echo "error: missing required module '$mod' in $MODULES_DIR/$mod/calcit.cirru" >&2
    exit 1
  fi
done
