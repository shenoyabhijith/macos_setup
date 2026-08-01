{
  description = "Abhijiths Declarative macOS System & Home-Manager Dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Ships its own flake, so it is consumed directly rather than repackaged.
    treehouse.url = "github:kunchenguid/treehouse";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, treehouse }:
  let
    # The one username line to change if this isn't your machine.
    # Everything downstream is threaded from it.
    user = "abhsheno";
    hostname = "Abhijiths-MacBook-Pro";
  in {
    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit user; };
      modules = [
        ./configuration.nix
        home-manager.darwinModules.home-manager
        {
          users.users.${user} = {
            name = user;
            home = "/Users/${user}";
          };
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit user inputs; };
          # Move a pre-existing plain file aside instead of silently skipping it,
          # so newly-managed configs actually become symlinks on first switch.
          home-manager.backupFileExtension = "hm-bak";
          home-manager.users.${user} = import ./home.nix;
        }
      ];
    };
  };
}
