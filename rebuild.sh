#!/usr/bin/env zsh
# Rebuild and activate the nix-darwin + home-manager config in this repo.
#
# You only need this when changing a package list, a macOS default, or the nix
# files themselves. Files under home/ are live symlinks (mkOutOfStoreSymlink) —
# editing those takes effect immediately, no rebuild required.
set -euo pipefail

DOTFILES="$HOME/.dotfiles"
DARWIN_REBUILD="/run/current-system/sw/bin/darwin-rebuild"
[ -x "$DARWIN_REBUILD" ] || DARWIN_REBUILD="darwin-rebuild"

echo "==> Building (no sudo — catches errors before touching the system)..."
# This build is only a pre-flight check and the result is never read (the switch
# below activates from the flake). darwin-rebuild has no --no-link, and it drops a
# ./result symlink in whatever directory you happened to run this from — each one a
# GC root pinning a whole system closure. So build in a scratch dir we then delete,
# which leaves the auto GC root dangling for the next nix gc to reap.
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
(cd "$BUILD_DIR" && "$DARWIN_REBUILD" build --flake "$DOTFILES")

echo "==> Build OK. Activating (needs sudo)..."
sudo "$DARWIN_REBUILD" switch --flake "$DOTFILES"

echo "==> Done. Open a new terminal to pick up any new binaries."
