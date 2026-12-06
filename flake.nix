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
    # Personal packages and dotfiles activate as the user, independently of macOS.
    homeConfigurations.${user} = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "aarch64-darwin";
        config.allowUnfree = true;
      };
      extraSpecialArgs = { inherit user inputs; };
      modules = [ ./home.nix ];
    };

    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit user; };
      modules = [
        ./configuration.nix
        {
          users.users.${user} = {
            name = user;
            home = "/Users/${user}";
          };
        }
      ];
    };

    # The mini has its own isolated host flake and can clone this repository
    # without affecting the Mac Pro's root configuration.
    darwinConfigurations.mac-mini =
      (import ./machines/mac-mini/flake.nix inputs);
  };
}
