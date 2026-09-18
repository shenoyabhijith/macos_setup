#!/usr/bin/env bash
# Keep Codex sandbox roots free of symlink ancestors. Preserve all runtime data.
set -euo pipefail
codex_home="$1/.codex"
legacy="$1/.dotfiles/agents/codex"
if [ -L "$codex_home" ]; then
  if [ "$(readlink "$codex_home")" != "$legacy" ] || [ ! -d "$legacy" ] || [ -L "$legacy" ]; then
    echo "Refusing to migrate an unexpected Codex home layout." >&2
    exit 1
  fi
  # Move the directory, rather than copying live SQLite databases and sessions.
  unlink "$codex_home"
  if ! mv "$legacy" "$codex_home"; then
    ln -s "$legacy" "$codex_home"
    exit 1
  fi
fi
if [ ! -e "$codex_home" ]; then
  mkdir -p "$codex_home"
fi
if [ ! -d "$codex_home" ] || [ -L "$codex_home" ]; then
  echo "Codex home must be a real directory." >&2
  exit 1
fi
# Preserve existing absolute plugin/config paths after the one-time migration.
if [ ! -e "$legacy" ] && [ ! -L "$legacy" ]; then
  mkdir -p "$(dirname "$legacy")"
  ln -s "$codex_home" "$legacy"
fi
