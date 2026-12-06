{ lib, pkgs, ... }:
{
  imports = [ ./headless.nix ];

  headless = builtins.fromJSON (builtins.readFile ./settings.json);

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;

  # Ardia is installed only on the Mac mini from its official Homebrew tap.
  homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";
    taps = [ "ardia-browser/tap" ];
    casks = [ "ardia" ];
  };

  environment.systemPackages = with pkgs; [
    git
    gh
    jq
    ripgrep
    fd
    tmux
    uv
    nodejs
    pnpm
  ];

  networking.knownNetworkServices = [ "Wi-Fi" ];
  launchd.daemons.tailscaled.serviceConfig.KeepAlive = true;
  networking.dns = [ "192.168.1.1" ];

  system.activationScripts.networking.text = lib.mkAfter ''
    /usr/sbin/networksetup -setmanual "Wi-Fi" "192.168.1.65" "255.255.255.0" "192.168.1.1"
    /usr/sbin/networksetup -setdnsservers "Wi-Fi" "192.168.1.1"
  '';

  system.activationScripts.postActivation.text = lib.mkAfter ''
    /bin/launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist 2>/dev/null || true
    /bin/launchctl enable system/com.apple.screensharing
    /bin/launchctl kickstart -k system/com.apple.screensharing
  '';
}
