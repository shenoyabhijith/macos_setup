{ config, lib, pkgs, ... }:
let
  cfg = config.headless;
  inherit (lib) mkOption types;
  ext = cfg.extras;
  extra = description: mkOption {
    type = types.bool;
    default = true;
    inherit description;
  };
in
{
  disabledModules = [ "system/applications.nix" ];

  options.headless = {
    user = mkOption { type = types.strMatching "[a-z_][a-z0-9_-]*"; };
    hostName = mkOption { type = types.nullOr (types.strMatching "[A-Za-z0-9][A-Za-z0-9-]{0,62}"); default = null; };
    sshKeys = mkOption { type = types.listOf (types.strMatching "(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp[0-9]+|sk-ssh-ed25519@openssh.com|sk-ecdsa-sha2-nistp256@openssh.com) [A-Za-z0-9+/=]+( .*)?"); default = [ ]; };
    keyOnlySsh = mkOption { type = types.bool; default = true; };
    autoLogin = mkOption { type = types.bool; default = true; };
    tailscale.enable = mkOption { type = types.bool; default = false; };
    extras = {
      neverSleep = extra "Never sleep the machine or its disks; only the display sleeps.";
      startAfterPowerLoss = extra "Start up again by itself after a power cut.";
      wakeOnLan = extra "Wake for network access.";
      powerNapOff = extra "Power Nap off.";
      spotlightOff = extra "Spotlight indexing off on every volume.";
      siriOff = extra "Turn Siri off for the user.";
    };
  };

  config = {
    assertions = [
      { assertion = !(cfg.keyOnlySsh && cfg.sshKeys == [ ]); message = "headless.keyOnlySsh needs at least one SSH key."; }
      { assertion = !(lib.any (lib.hasSuffix " example-key-replaced-by-setup") cfg.sshKeys); message = "headless.sshKeys still holds the template example key."; }
    ];
    nix.enable = false;
    system.primaryUser = cfg.user;
    users.users.${cfg.user} = {
      home = lib.mkDefault "/Users/${cfg.user}";
      openssh.authorizedKeys.keys = cfg.sshKeys;
    };
    system.build.applications = pkgs.buildEnv {
      name = "system-applications";
      paths = config.environment.systemPackages;
      pathsToLink = [ "/Applications" ];
    };
    system.activationScripts.applications.text = "";
    services.openssh.enable = true;
    services.openssh.extraConfig = "ClientAliveInterval 60\nClientAliveCountMax 3";
    environment.etc =
      let
        determinateHook = "\n# Nix\nif [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then\n    . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'\nfi\n# End Nix\n\n        \n";
        known.knownSha256Hashes = [ (builtins.hashString "sha256" determinateHook) ];
      in {
        zshrc = known;
        bashrc = known;
        "ssh/sshd_config.d/000-headless.conf".text = lib.optionalString cfg.keyOnlySsh ''
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          PermitRootLogin no
        '';
        "headless/settings.json".text = builtins.toJSON {
          inherit (cfg) user hostName keyOnlySsh autoLogin extras;
          tailscale = cfg.tailscale.enable;
        };
      };
    system.activationScripts.postActivation.text = lib.mkAfter ''
      defaults write /Library/Preferences/com.apple.loginwindow LoginwindowText -string "Managed by nix-darwin"
    '';
  };
}
