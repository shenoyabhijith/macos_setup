{ config, lib, pkgs, ... }:
{
  # Codex rejects writable sandbox roots below a symlinked home directory.
  home.activation.codexRealHome = lib.hm.dag.entryBetween
    [ "linkGeneration" ] [ "writeBoundary" ] ''
      run ${pkgs.bash}/bin/bash ${./codex-real-home.sh} ${lib.escapeShellArg config.home.homeDirectory}
    '';
}
