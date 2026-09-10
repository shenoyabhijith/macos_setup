#!/usr/bin/env zsh
# User packages by default; macOS settings and Homebrew require explicit system mode.
set -euo pipefail

DOTFILES="$HOME/.dotfiles"
mode="${1:-home}"
if (( $# > 1 )); then
  print -u2 'Usage: rebuild.sh [home|system|all]'
  exit 2
fi
case "$mode" in
  home|system|all) ;;
  -h|--help)
    print 'Usage: rebuild.sh [home|system|all]'
    print '  home (default): user packages and dotfiles, no sudo'
    print '  system: macOS settings and Homebrew, requires sudo'
    print '  all: build both, then activate system and home'
    exit 0 ;;
  *) print -u2 "Unknown rebuild mode: $mode"; exit 2 ;;
esac
if (( EUID == 0 )); then
  print -u2 'Run rebuild.sh as your normal user; system mode requests sudo itself.'
  exit 1
fi

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

if [[ "$mode" != system ]]; then
  print '==> Building user packages and dotfiles (no sudo)...'
  nix build "$DOTFILES#homeConfigurations.$(id -un).activationPackage" \
    --out-link "$BUILD_DIR/home"
fi
if [[ "$mode" != home ]]; then
  print '==> Building macOS configuration (no sudo)...'
  DARWIN_REBUILD=/run/current-system/sw/bin/darwin-rebuild
  [[ -x "$DARWIN_REBUILD" ]] || DARWIN_REBUILD=darwin-rebuild
  (cd "$BUILD_DIR" && "$DARWIN_REBUILD" build --flake "$DOTFILES")
  print '==> Activating macOS configuration (requires sudo)...'
  sudo "$DARWIN_REBUILD" switch --flake "$DOTFILES"
fi
if [[ "$mode" != system ]]; then
  print '==> Activating user packages and dotfiles (no sudo)...'
  HOME_MANAGER_BACKUP_EXT=hm-bak "$BUILD_DIR/home/activate"
fi
print '==> Done.'
