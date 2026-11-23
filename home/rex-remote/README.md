# Rex remote access

Rex 0.1.0-preview.22 is pinned by its official archive SHA-256 in package.nix.
All connections use existing OpenSSH configuration and keys.
No Rex TCP listener or anonymous access is enabled.

## MacBook

home.nix imports package.nix into the existing Home Manager environment.
Apply with ~/.dotfiles/rebuild.sh home.

## Mac mini

The minimal Home Manager declaration is mirrored at /Users/abhijith/.dotfiles/home/rex-remote.
It installs only Rex and a managed ~/.local/bin/rex link for SSH discovery.
Build with nix build path:/Users/abhijith/.dotfiles/home/rex-remote#homeConfigurations.abhijith.activationPackage --out-link /tmp/rex-home-result.
Apply as abhijith with /tmp/rex-home-result/activate.
Rex starts its personal server on the first authenticated SSH connection.
No macOS system activation is needed.

## Raspberry Pi

The official preview apt repository installs /usr/bin/rex.
DietPi masks systemd-logind and has no root user manager, so rex server install cannot enable a personal user service.
rex-root-personal.service runs the same personal root server with a mode-0600 Unix socket through the system manager instead.
Its installed path is /etc/systemd/system/rex-root-personal.service.
It is enabled under multi-user.target.
The existing SSH alias already authenticates as root; no account access was expanded.

## Saved CLI hosts

- raspberry-pi: ssh://pi, falling back to ssh://pi-ts.
- macmini: ssh://macmini.

The running Mac GUI is 0.1.0-snapshot.2097 and keeps its own host list.
The documented CLI host list does not synchronize into that older GUI.
Pi is connected in that GUI, but Mac mini GUI addition remains unverified because its Add Remote Host action is disabled in the observed window.
CLI connections and terminal commands were verified on both machines.
