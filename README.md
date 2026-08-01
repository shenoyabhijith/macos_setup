# 🚀 Reproducible macOS Workstation Setup (Nix + nix-darwin + Home-Manager)

A complete, production-grade blueprint for setting up and managing a modern macOS environment declaratively using **Nix Flakes**, **nix-darwin**, **Home-Manager**, and centralized **Dotfiles**.

---

## 🏛️ System Architecture

```mermaid
flowchart TD
    subgraph Central Repository [~/.dotfiles]
        Flake[flake.nix] --> Darwin[darwin/default.nix\n- System Preferences\n- Dock Autohide\n- Homebrew Casks]
        Flake --> Home[home-manager\n(home/default.nix)\n- CLI Utilities\n- Shell Configs\n- Symlink Engine]
    end

    subgraph Managed System State
        Darwin --> macOSDefaults[macOS Workstation State]
        Darwin --> GUIApps[Casks: Ghostty, Zed, Cursor, VSCode, Obsidian]
        Home --> NixStore[/nix/store Binaries:\nripgrep, fd, eza, zoxide, starship, yazi, neovim]
        Home --> AgentConfigs[Symlinked Dotfiles:\n~/.claude, ~/.gemini, ~/.codex, ~/.hermes, ~/.ghostty]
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
- **Terminal**: Ghostty + Catppuccin Mocha + Herdr

---

## Step 1: Ghostty & Terminal Styling

Configured Ghostty in `~/.config/ghostty/config` for clean glassmorphism and frameless aesthetic:

```ini
font-family = FiraCode Nerd Font
theme = light:catppuccin-latte,dark:catppuccin-mocha
window-theme = auto
window-decoration = false
macos-titlebar-style = hidden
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
├── zshrc -> ~/.zshrc
├── bashrc -> ~/.bashrc
├── gitconfig -> ~/.gitconfig
├── tmux.conf -> ~/.tmux.conf
├── ssh/config -> ~/.ssh/config
├── config/
│   ├── ghostty/
│   ├── herdr/
│   ├── opencode/
│   └── starship.toml
└── agents/
    ├── claude/
    ├── gemini/
    ├── codex/
    ├── hermes/
    └── pi/
```

### Transparent Symlinking:
Each path in your home directory (`~`) points back to `~/.dotfiles` via symbolic link:
```bash
ln -s ~/.dotfiles/config/ghostty ~/.config/ghostty
ln -s ~/.dotfiles/agents/claude ~/.claude
ln -s ~/.dotfiles/agents/gemini ~/.gemini
```

---

## Step 4: Nix & nix-darwin Setup

### 1. Install Nix via Determinate Systems Installer:
```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

### 2. Flake Entry Point (`flake.nix`):
```nix
{
  description = "Abhijith's Declarative macOS System & Home-Manager Dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
  let
    username = "abhsheno";
    hostname = "Abhijiths-MacBook-Pro";
  in {
    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      modules = [
        ./darwin/default.nix
        home-manager.darwinModules.home-manager
        {
          users.users.${username} = {
            name = username;
            home = "/Users/${username}";
          };
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.${username} = import ./home/default.nix;
        }
      ];
    };
  };
}
```

---

## Step 5: Daily Usage & Rebuilding

Whenever you update package declarations or dotfile configurations inside `~/.dotfiles`:

```bash
# Rebuild & switch to updated configuration
sudo nix run nix-darwin -- switch --flake ~/.dotfiles
```

---
*Created automatically by Antigravity AI assistant.*
