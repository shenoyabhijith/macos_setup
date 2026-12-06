inputs:
let
  inherit (inputs) nix-darwin nixpkgs;
  user = "abhijith";
in
nix-darwin.lib.darwinSystem {
  specialArgs = { inherit user; };
  modules = [ ./machine.nix ];
}
