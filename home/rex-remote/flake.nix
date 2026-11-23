{
  description = "User-owned Rex SSH server on the Mac mini";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/9bc02893134c733dd85de46ee4fb2fac696b5529";
  inputs.home-manager.url = "github:nix-community/home-manager/2e6715977106c498355a70bcefd2c78a33c94558";
  inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs";
  outputs = { nixpkgs, home-manager, ... }: {
    homeConfigurations.abhijith = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs { system = "aarch64-darwin"; };
      modules = [ ({ pkgs, ... }: {
        home.username = "abhijith";
        home.homeDirectory = "/Users/abhijith";
        home.stateVersion = "24.05";
        home.packages = [ (import ./package.nix { inherit pkgs; }) ];
        # SSH's noninteractive PATH may omit the Home Manager profile.
        home.file.".local/bin/rex".source = "${import ./package.nix { inherit pkgs; }}/bin/rex";
      }) ];
    };
  };
}
