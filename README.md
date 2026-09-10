# 🚀 Reproducible macOS Workstation Setup (Nix + nix-darwin + Home-Manager)

A complete, production-grade blueprint for setting up and managing a modern macOS environment declaratively using **Nix Flakes**, **nix-darwin**, **Home-Manager**, and centralized **Dotfiles**.

---

## 🏛️ System Architecture

```mermaid
flowchart TD
    subgraph repo["Central Repository (~/.dotfiles)"]
        Flake["flake.nix"] --> Darwin["configuration.nix<br/>System preferences<br/>Dock autohide<br/>Homebrew casks"]
        Flake --> Home["home.nix (home-manager)<br/>CLI utilities<br/>App configs<br/>Symlink engine"]
    end

    subgraph state["Managed System State"]
        Darwin --> macOSDefaults["macOS workstation state"]
        Darwin --> GUIApps["Casks: Ghostty, Zed, Cursor, VSCode, Obsidian"]
        Home --> NixStore["nix store binaries<br/>ripgrep, fd, eza, zoxide, starship, yazi, neovim, uv, pass"]
        Home --> AgentConfigs["Out-of-store symlinks<br/>~/.claude, ~/.codex, ~/.config/ghostty, ~/.config/herdr"]
    end
```

---

## 📋 Table of Contents
1. [Overview & Prerequisites](#overview--prerequisites)
2. [Step 1: Ghostty & Terminal Styling](#step-1-ghostty--terminal-styling)
3. [Step 2: Homebrew Cleanup](#step-2-homebrew-cleanup)
4. [Step 3: Centralized Dotfiles Repository](#step-3-centralized-dotfiles-repository)
5. [Step 4: Nix & nix-darwin Setup](#step-4-nix--nix-darwin-setup)
6. [Step 5: Daily Usage & Rebuilding](#step-5-daily-usage--rebuilding)

---

## Overview & Prerequisites

This setup replaces manual ad-hoc configuration with a reproducible system codebase. Rebuilding your workstation on any new Mac takes minutes.

- **OS**: macOS (Apple Silicon `aarch64-darwin`)
- **Package Management**: Nixpkgs + Home-Manager
- **System Settings**: `nix-darwin`
- **Terminal**: Ghostty + Rose Pine Moon + Herdr

---

## Step 1: Ghostty & Terminal Styling

Configured Ghostty in `~/.config/ghostty/config` for clean glassmorphism and frameless aesthetic:

```ini
font-family = FiraCode Nerd Font
theme = Rose Pine Moon
window-theme = auto
window-decoration = auto
macos-titlebar-style = hidden
macos-non-native-fullscreen = true
background-opacity = 0.90
background-blur-radius = 20
window-padding-x = 14
window-padding-y = 12
window-padding-balance = true
```

---

## Step 2: Homebrew Cleanup

Audit and prune obsolete formulae and casks to keep the system lean before Nix takeover:

```bash
# Remove unneeded CLI utilities
brew uninstall felinks e2fsprogs colima ddgr mitmproxy

# Remove duplicate / obsolete Casks
brew uninstall --cask warp gns3 neon-vision-editor ollama-app orbstack cmux copilot-cli orca pearcleaner lunar

# Prune unneeded dependencies
brew autoremove && brew cleanup
```

---

## Step 3: Centralized Dotfiles Repository

Organize configurations inside `~/.dotfiles`:

```text
~/.dotfiles/
├── flake.nix            # entry point; pins inputs, defines `user` once
├── configuration.nix    # system level: macOS defaults, Homebrew casks
├── home.nix             # user level: packages and symlinks
├── bootstrap.sh         # fresh-machine setup (installs Nix, first switch)
├── rebuild.sh           # user packages by default; system/all modes for macOS
├── pkgs/                # derivations for tools not in nixpkgs
│   ├── axi-community.nix
│   ├── axi-tools.nix
│   ├── gnhf.nix
│   ├── lavish-axi.nix
│   └── no-mistakes.nix
└── home/                # mirrors your home dir: repo path == path on disk
    ├── AGENTS.md        # single source of truth for all agent harnesses
    ├── .claude/
    │   ├── hooks/       # nix-guard.sh, firstmate-nudge.sh
    │   └── skills/
    └── .config/
        ├── agents/      # OPINIONS.md, VOICE.md
        ├── ghostty/
        └── herdr/
```

### Edit-in-place symlinking

Rather than copying config into the read-only Nix store, `home.nix` links it with
`mkOutOfStoreSymlink`, so each path under `~` points straight at the real file in
this repo:

```nix
link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/${path}";

home.file.".config/ghostty/config".source = link ".config/ghostty/config";
home.file.".claude/CLAUDE.md".source      = link "AGENTS.md";
home.file.".codex/AGENTS.md".source       = link "AGENTS.md";
```

Editing those files takes effect immediately, with no rebuild and no sudo. One
`AGENTS.md` feeds every harness, so there is only ever one file to maintain.
A rebuild is only needed for package lists, macOS defaults, or newly linked files.

---

## Step 4: Nix & nix-darwin Setup

### 1. Install Nix via Determinate Systems Installer:
```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

### 2. Flake Entry Point (`flake.nix`):

[flake.nix](flake.nix) exposes two independent configurations using the same pinned inputs:

- `homeConfigurations.abhsheno` manages personal CLI packages and dotfiles through standalone Home Manager.
- `darwinConfigurations.Abhijiths-MacBook-Pro` manages macOS settings and Homebrew through nix-darwin.

Home Manager is not embedded in nix-darwin, so a system switch does not reactivate an older user package set.

---

## Step 5: Daily Usage & Rebuilding

For CLI packages in `home.nix` or newly declared dotfiles:

```bash
# Build and activate the user profile, without sudo
~/.dotfiles/rebuild.sh
```

For macOS settings or Homebrew declarations in `configuration.nix`:

```bash
# Build without sudo, then authenticate for system activation
~/.dotfiles/rebuild.sh system
```

Use `~/.dotfiles/rebuild.sh all` when changing both configurations.
It builds both before activating either.
Run the script as your normal user; system activation requests sudo itself.
Existing files under `home/` are linked live and do not need a rebuild.

The first default rebuild migrates personal packages into `~/.nix-profile`.
That directory is already on this workstation's shell PATH.
The next system rebuild retires the old system-managed user package profile; it does not require migration to happen before user package installs work.

---
*Created automatically by Antigravity AI assistant.*
