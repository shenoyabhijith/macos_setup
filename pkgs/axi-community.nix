# Community AXI CLIs, deliberately a short list rather than the whole axi.md
# directory: each one is third-party code that runs with agent privileges on a
# machine holding real credentials, so it earns its place by actual use.
#
#   sqlite-axi  capped read-only sqlite querying (portfolio.db, market.db)
#   cyber-mux   drive tmux / herdr / WezTerm panes
#
# These do not share a shape with pkgs/axi-tools.nix: those are all kunchenguid
# pnpm repos, while sqlite-axi is npm and cyber-mux is a pnpm workspace under a
# different owner and tag convention. Hence a second file rather than another
# parameter on that builder.
#
# Each release bumps version plus its hash(es). Recompute with lib.fakeHash and
# read the "got:" line from the build error.
{ lib
, stdenv
, fetchFromGitHub
, fetchurl
, buildNpmPackage
, nodejs
, makeWrapper
, python3
}:

{
  sqlite-axi = buildNpmPackage rec {
    pname = "sqlite-axi";
    version = "0.1.0";

    src = fetchFromGitHub {
      owner = "SSBrouhard";
      repo = "sqlite-axi";
      rev = "v${version}";
      hash = "sha256-JSw6wiP7N55jjdr4m7R9Ho2O9jON7QgFeMjWesZ3Wn0=";
    };

    npmDepsHash = "sha256-ATZ/TcHxwIKKDouDeq6lrIykmucHm/8JeLx/L2Nemj0=";

    # better-sqlite3 is a native module and needs node-gyp's toolchain.
    nativeBuildInputs = [ python3 ];
    makeCacheWritable = true;

    meta = {
      description = "Query SQLite with capped read-only operations (AXI)";
      homepage = "https://github.com/SSBrouhard/sqlite-axi";
      mainProgram = "sqlite-axi";
      platforms = lib.platforms.unix;
    };
  };

  # Built from the published npm tarball rather than the GitHub repo. The repo is
  # a turbo monorepo whose build shells out to pnpm and fetches @pnpm/exe from
  # the network, which the Nix sandbox forbids. The npm tarball already ships the
  # built dist/, so there is nothing to compile - only `commander` has to be
  # vendored, since dist/cli.mjs imports it rather than bundling it.
  cyber-mux = stdenv.mkDerivation (finalAttrs: {
    pname = "cyber-mux";
    version = "0.3.0";

    src = fetchurl {
      url = "https://registry.npmjs.org/cyber-mux/-/cyber-mux-${finalAttrs.version}.tgz";
      hash = "sha256-1n2he9wn0syaoYXFAudYsKco3iPuZZfquFfF3Fg3yTU=";
    };

    commander = fetchurl {
      url = "https://registry.npmjs.org/commander/-/commander-14.0.3.tgz";
      hash = "sha256-WElwPFAODzJOsBNA2L2h+exI/De7e+lxLrDdUqrZL2w=";
    };

    nativeBuildInputs = [ makeWrapper ];

    unpackPhase = ''
      runHook preUnpack
      tar xzf $src
      mkdir -p package/node_modules/commander
      tar xzf ${finalAttrs.commander} -C package/node_modules/commander --strip-components=1
      cd package
      runHook postUnpack
    '';

    dontBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/lib/cyber-mux
      cp -r dist bin node_modules package.json $out/lib/cyber-mux/
      makeWrapper ${nodejs}/bin/node $out/bin/cyber-mux \
        --add-flags "$out/lib/cyber-mux/bin/cyber-mux.mjs"
      runHook postInstall
    '';

    meta = {
      description = "Control tmux, herdr and WezTerm panes (AXI)";
      homepage = "https://github.com/cyberuni/cyber-mux";
      mainProgram = "cyber-mux";
      platforms = lib.platforms.unix;
    };
  });
}
