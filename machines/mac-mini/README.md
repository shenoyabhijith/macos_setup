# Mac mini configuration

This nested Nix flake is the Mac mini-only nix-darwin configuration.
It preserves the current headless security and networking module in `headless.nix`.
The root flake imports this host as `darwinConfigurations.mac-mini` for validation.
The Mac Pro configuration stays at the repository root and does not import this host module.

On the mini, clone `https://github.com/shenoyabhijith/macos_setup` to `~/.dotfiles`, then build and activate only this host:

```sh
sudo darwin-rebuild switch --flake ~/.dotfiles/machines/mac-mini#mac-mini
```

Ardia is declared only in `machine.nix` through the official `ardia-browser/tap` cask.
