#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_ROOT/skills"

TARGETS=(
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.gemini/config/skills"
)

CHECK_ONLY=0
if [[ "${1:-}" == "--check" ]]; then
  CHECK_ONLY=1
elif [[ -n "${1:-}" ]]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

drift=0
for skill_dir in "$SRC_DIR"/*/; do
  skill_name="$(basename "$skill_dir")"
  for target_root in "${TARGETS[@]}"; do
    dst="$target_root/$skill_name"
    if [[ "$CHECK_ONLY" -eq 1 ]]; then
      if [[ ! -d "$dst" ]]; then
        echo "MISSING: $dst"
        drift=1
      elif ! diff -qr "$skill_dir" "$dst" >/dev/null 2>&1; then
        echo "DIFFERS: $dst"
        diff -ru "$skill_dir" "$dst" || true
        drift=1
      fi
    else
      mkdir -p "$target_root"
      rm -rf "$dst"
      cp -R "${skill_dir%/}" "$dst"
    fi
  done
done

if [[ "$CHECK_ONLY" -eq 1 ]]; then
  if [[ "$drift" -ne 0 ]]; then
    echo "Drift detected. Run ./install.sh to sync." >&2
    exit 1
  fi
  echo "All installed skills match $SRC_DIR."
else
  echo "Synced all skills from $SRC_DIR to:"
  printf '  - %s\n' "${TARGETS[@]}"
fi
