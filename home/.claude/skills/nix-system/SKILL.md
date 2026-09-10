---
name: nix-system
description: This Mac is managed declaratively via a nix-darwin + home-manager flake at ~/.dotfiles. Load this BEFORE installing any package, running brew install / npm install -g / pip install / pipx install / cargo install, changing a macOS system default (Dock, Finder, trackpad, keyboard repeat, etc.), or adding a new app config file. Triggers include "install X", "can you install", "add a package", "set up X on my machine", "change this Mac setting".
---

# Nix-managed system

This Mac is managed declaratively by a nix-darwin + home-manager flake at `~/.dotfiles`.
Treat it as the single source of truth. The goal is a machine reproducible from the flake alone, not a snapshot of whatever happens to be installed.

## Repo layout

- `flake.nix` is the entry point. It defines `user` once and threads it everywhere.
- `configuration.nix` is system-level config: macOS defaults and Homebrew.
- `home.nix` is user-level config: packages and the symlinks below.
- `home/` mirrors your home directory, so the path in the repo is the path on disk.
  `home/.config/ghostty/config` becomes `~/.config/ghostty/config`.
- `bootstrap.sh` sets up a fresh machine. `rebuild.sh` applies changes after that.

## Editing files under `home/` needs no rebuild

`home.nix` links these with `mkOutOfStoreSymlink`, so `~/...` points straight at the real file in the repo.
Edit it and the change is live immediately, with no rebuild and no sudo.
This covers `AGENTS.md`, the skills, ghostty, and herdr.
Some apps still need a restart to reread their config, but nothing needs a Nix rebuild.

## What does require a rebuild

- **No imperative package installs.** Never `brew install`, `brew install --cask`, or `nix profile install`.
  Add the package to `configuration.nix` (`homebrew.casks` / `homebrew.brews`) or `home.nix` (`home.packages`).
- **No ad hoc system settings.** Do not change a macOS default via `defaults write` or System Settings.
  Add it to `system.defaults` in `configuration.nix`.
- **Adding a brand new managed config file** means a new `home.file` entry in `home.nix`, which needs one rebuild.
  Editing an already-linked file does not.

## Applying and validating

- Run `~/.dotfiles/rebuild.sh` for `home.nix`, CLI packages, and new managed dotfiles.
  It builds and activates standalone Home Manager as the normal user, without sudo.
- Run `~/.dotfiles/rebuild.sh system` for `configuration.nix`, macOS defaults, or Homebrew declarations.
  It builds without sudo, then requests sudo for system activation.
- Run `~/.dotfiles/rebuild.sh all` to build both configurations before activating either.
- Do not run the whole script with sudo or add passwordless sudo rules for package installation.
- The system activation step needs interactive authentication, so the user runs that step themselves.
  Build the system configuration first before asking them to activate it.

## Traps that have already bitten

- **`onActivation.cleanup = "uninstall"` is set.** Anything installed outside the flake is silently removed on the next switch.
  This already broke `obsidian-cli` and `zsh-autosuggestions`. A working `brew install` is not done until it is declared.
- **Flakes only see git-tracked files.** A new file under `~/.dotfiles` must be `git add`-ed before a build will see it.
  Untracked files fail with "not tracked by Git".
- **Never leave a managed config path missing.** Removing a live symlink before the next switch leaves the app running on defaults.
- **Secrets.** `agents/`, `config/aws/`, `config/kube/`, and similar hold real credentials and are gitignored.
  Check `git diff --cached` before any commit here.
- Commit `~/.dotfiles` once verified. Nix warns on every build while the tree is dirty, and this repo is the portability story.
