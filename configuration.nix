{ pkgs, user, ... }: {
  # Primary User & Platform
  system.primaryUser = user;
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # Disable nix-darwin management of Nix installer (managed by Determinate Systems)
  nix.enable = false;

  # Touch ID (and Apple Watch) for sudo, so `darwin-rebuild switch` is a
  # fingerprint instead of a typed password. Writes /etc/pam.d/sudo_local, the
  # customization point macOS preserves; editing /etc/pam.d/sudo directly is
  # undone by OS updates.
  security.pam.services.sudo_local.touchIdAuth = true;

  # Touch ID alone does NOT work inside a terminal multiplexer: pam_tid runs
  # detached from the GUI session and cannot reach the sensor, so sudo silently
  # falls back to a typed password. pam_reattach fixes that, and it matters here
  # because the default workflow runs inside herdr. It must be listed before
  # pam_tid, which this option handles.
  security.pam.services.sudo_local.reattach = true;

  # macOS System Defaults
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      KeyRepeat = 2;              # fast key repeat
      InitialKeyRepeat = 15;      # short delay before repeat
      _HIHideMenuBar = true;      # auto-hide the menu bar
      AppleShowAllExtensions = true;
    };
    dock.autohide = true;
    finder.AppleShowAllExtensions = true;
    finder.FXPreferredViewStyle = "Nlsv";  # list view by default
    finder.CreateDesktop = false;          # clean desktop
    trackpad.Clicking = true;              # tap to click
  };

  # Declarative Homebrew Management
  homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";
    brews = [
      "mole"  # `mo`: Mac cleanup/uninstall/optimize/monitor CLI
    ];
    casks = [
      "ghostty"
      "zed"
      "cursor"
      "visual-studio-code"
      "obsidian"
      "tailscale-app"
      "loop"
      "monitorcontrol"
      "opensuperwhisper"   # whisper dictation; arm64 + macOS >= 14
      "mouseless"          # keyboard-driven mouse control; macOS >= 12
      "karabiner-elements" # HID-level key remapping for the Aula F75 keyboard
      # raw developer; CLI exposed via ~/.local/bin/darktable-cli shim.
      # Ad-hoc signed, not Apple-notarized, so Gatekeeper SIGKILLs it under the
      # default quarantine flag; no_quarantine keeps rebuilds from reimposing it.
      { name = "darktable"; args = { no_quarantine = true; }; }
    ];
  };

  system.stateVersion = 4;
}
