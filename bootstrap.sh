#!/usr/bin/env bash
# Fresh-machine setup. Gets a bare Mac from "nothing installed" to "this config applied".
# After this runs once, use ./rebuild.sh for every subsequent change.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
HOSTNAME_LABEL="Abhijiths-MacBook-Pro"

# 1. Install Determinate Nix if missing.
if ! command -v nix >/dev/null 2>&1; then
  echo "==> Installing Determinate Nix..."
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --determinate
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
else
  echo "==> Nix already installed."
fi

# 2. Symlink this repo to ~/.dotfiles. Must happen BEFORE the first build:
#    home.nix resolves its config files through ~/.dotfiles via mkOutOfStoreSymlink.
if [ "$DIR" != "$HOME/.dotfiles" ]; then
  echo "==> Linking $DIR -> ~/.dotfiles"
  ln -sfn "$DIR" "$HOME/.dotfiles"
fi

# 3. Warn if the configured user does not match this machine.
CONFIGURED_USER=$(grep -m1 'user = "' "$DIR/flake.nix" | sed 's/.*user = "\(.*\)".*/\1/')
if [ "$CONFIGURED_USER" != "$(whoami)" ]; then
  echo "!!  flake.nix sets user = \"$CONFIGURED_USER\" but you are \"$(whoami)\"."
  echo "!!  Edit the single 'user' line in flake.nix, then re-run."
  exit 1
fi

# 4. Nix needs to trust this git repo when the switch runs as root.
git config --global --get-all safe.directory 2>/dev/null | grep -qx "$HOME/.dotfiles" \
  || git config --global --add safe.directory "$HOME/.dotfiles"

# 5. First switch. darwin-rebuild does not exist yet, so fetch it from the flake.
echo "==> First activation (needs sudo)..."
sudo nix run nix-darwin -- switch --flake "$HOME/.dotfiles#$HOSTNAME_LABEL"

# 6. Personal packages and dotfiles use a separate, unprivileged profile.
"$HOME/.dotfiles/rebuild.sh" home

echo "==> Done. Use ./rebuild.sh from now on."
