{ config, pkgs, user, inputs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  # Edit-in-place: ~/... points straight at the real file in this repo, so
  # changes are live immediately with no rebuild (and no sudo).
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/${path}";
  axi = pkgs.callPackage ./pkgs/axi-tools.nix { };
  axiCommunity = pkgs.callPackage ./pkgs/axi-community.nix { };
in

{
  imports = [ ./home/codex-runtime.nix ];

  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.05";

  # CLI Tools installed via Nix
  home.packages = with pkgs; [
    (import ./home/rex-remote/package.nix { inherit pkgs; })
    starship
    (pkgs.callPackage ./pkgs/grok-build.nix { }) # official Grok Build CLI
    zoxide
    eza
    fd
    ripgrep
    fzf
    yazi
    git
    gh
    lazygit
    neovim
    jq
    uv           # the only sanctioned Python installer; pip is blocked by nix-guard
    pass         # AGENTS.md routes all secrets here; ~/.password-store holds real entries
    htop
    mactop
    ffmpeg
    yt-dlp
    p7zip
    imagemagick  # photo grading pipeline; darktable itself is a cask (no darwin build in nixpkgs)
    gmic
    exiftool
    jdk17        # android-reverse-engineering (cctv APK decompile)
    jadx         # android-reverse-engineering (APK → Java)
    inputs.treehouse.packages.${pkgs.stdenv.hostPlatform.system}.default   # git worktree pool manager
    (pkgs.callPackage ./pkgs/no-mistakes.nix { })      # git push guard
    (pkgs.callPackage ./pkgs/gnhf.nix { })             # autonomous agent orchestrator
    (pkgs.callPackage ./pkgs/lavish-axi.nix { })       # HTML artifact editor (AXI)
    axi.gh-axi                                         # the four AXI CLIs firstmate's
    axi.chrome-devtools-axi                            # bootstrap requires
    axi.tasks-axi
    axi.quota-axi
    axiCommunity.sqlite-axi                            # read-only sqlite querying (AXI)
    axiCommunity.cyber-mux                             # drive tmux/herdr panes (AXI)
    mdcat
    zsh-autosuggestions
  ];

  programs.home-manager.enable = true;

  # App configs (runtime state like logs/sockets/sessions stays outside the repo,
  # in the plain ~/.config/<app> directory alongside these links)
  home.file.".config/ghostty/config".source = link ".config/ghostty/config";
  home.file.".config/herdr/config.toml".source = link ".config/herdr/config.toml";
  home.file.".config/karabiner/karabiner.json".source = link ".config/karabiner/karabiner.json";

  # darktable is a cask, so its CLI lives inside the app bundle rather than on
  # PATH; ~/.local/bin is already on PATH, so this shim makes it reachable.
  home.file.".local/bin/darktable-cli".source = link ".local/bin/darktable-cli";
  home.file.".local/bin/docparse".source = link ".local/bin/docparse";
  home.file.".local/bin/docparse".force = true;

  # One AGENTS.md is the single source of truth; every tool's expected filename
  # points at it, so there is only ever one file to maintain.
  home.file.".claude/CLAUDE.md".source = link "AGENTS.md";
  home.file.".claude/AGENTS.md".source = link "AGENTS.md";
  home.file.".codex/AGENTS.md".source = link "AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source = link "AGENTS.md";
  home.file.".gemini/GEMINI.md".source = link "AGENTS.md";
  home.file.".pi/AGENTS.md".source = link "AGENTS.md";
  home.file.".grok/AGENTS.md".source = link "AGENTS.md";

  # Referenced by AGENTS.md, read on demand rather than loaded every session.
  # Kept under .config/agents rather than $HOME: the home directory root stays
  # clean, holding only the macOS defaults and dotfiles.
  home.file.".config/agents/OPINIONS.md".source = link ".config/agents/OPINIONS.md";
  home.file.".config/agents/VOICE.md".source = link ".config/agents/VOICE.md";

  # Skills: detailed guidance loaded on demand, keeping AGENTS.md itself lean.
  home.file.".claude/skills/nix-system".source = link ".claude/skills/nix-system";
  home.file.".claude/skills/research-workflow".source = link ".claude/skills/research-workflow";
  home.file.".claude/skills/firstmate".source = link ".claude/skills/firstmate";
  home.file.".claude/skills/gnhf".source = link ".claude/skills/gnhf";
  home.file.".claude/skills/axi-tools".source = link ".claude/skills/axi-tools";
  home.file.".claude/skills/feedback-loop".source = link ".claude/skills/feedback-loop";
}
