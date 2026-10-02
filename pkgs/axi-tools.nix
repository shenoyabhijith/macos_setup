# The AXI reference CLIs that firstmate's bootstrap requires.
# All four share one shape: kunchenguid repo, pnpm workspace, tag <name>-v<version>,
# and a prebuilt dist/bin/<name>.js entrypoint. Hence one builder rather than
# four near-identical files.
#
# Each release bumps version plus BOTH hashes. Recompute with lib.fakeHash and
# read the "got:" line from the build error.
{ lib, stdenv, fetchFromGitHub, nodejs, pnpm, pnpmConfigHook, fetchPnpmDeps, makeWrapper }:

let
  mkAxiTool = { pname, version, srcHash, depsHash, description }:
    stdenv.mkDerivation (finalAttrs: {
      inherit pname version;

      src = fetchFromGitHub {
        owner = "kunchenguid";
        repo = pname;
        rev = "${pname}-v${version}";
        hash = srcHash;
      };

      nativeBuildInputs = [ nodejs pnpm pnpmConfigHook makeWrapper ];

      pnpmDeps = fetchPnpmDeps {
        inherit (finalAttrs) pname version src;
        fetcherVersion = 4;
        hash = depsHash;
      };

      buildPhase = ''
        runHook preBuild
        pnpm run build
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p $out/lib/${pname}
        cp -r dist node_modules package.json $out/lib/${pname}/
        makeWrapper ${nodejs}/bin/node $out/bin/${pname} \
          --add-flags $out/lib/${pname}/dist/bin/${pname}.js
        runHook postInstall
      '';

      meta = {
        inherit description;
        homepage = "https://github.com/kunchenguid/${pname}";
        license = lib.licenses.mit;
        mainProgram = pname;
        platforms = lib.platforms.unix;
      };
    });
in
{
  gh-axi = mkAxiTool {
    pname = "gh-axi";
    version = "0.1.29";
    srcHash = "sha256-xGabDo12fh+YO1ihSo6fyh8bYiELH+iWRDPZ37dMzNI=";
    depsHash = "sha256-snoKB2/sZmuvqFtmUAVPcyL6hcGX7+EGRN+49wwPX1o=";
    description = "Token-efficient GitHub CLI for agents (AXI)";
  };

  chrome-devtools-axi = mkAxiTool {
    pname = "chrome-devtools-axi";
    version = "0.1.28";
    srcHash = "sha256-ST2x1+KQM4X/3KtbHUr+O5o6m8CLB50SzDVzMLbspno=";
    depsHash = "sha256-UPNA+pa9vaq3S9bH6s7yVoqgtsPJ7iu7eRFfTkpS8UU=";
    description = "Token-efficient Chrome DevTools automation for agents (AXI)";
  };

  tasks-axi = mkAxiTool {
    pname = "tasks-axi";
    version = "0.2.6";
    srcHash = "sha256-nf6KkZEoJ+BD7PeGat/GVk8FQbuAJ0AHR5XuX+bwlZo=";
    depsHash = "sha256-eAubA7AAm25Tet0V1bi5dp1MRPniIW6AsQ463/lJEyc=";
    description = "Token-efficient task tracking for agents (AXI)";
  };

  quota-axi = mkAxiTool {
    pname = "quota-axi";
    version = "0.1.29";
    srcHash = "sha256-yMEFBLD5/ZwbU59lZ0ZBWx26pYGJSck+PD7uashFRLI=";
    depsHash = "sha256-O53HEnorhv1aJqxpFTNuF0gltEG6lrYO6n+mwdzeF70=";
    description = "Token-efficient quota reporting for agents (AXI)";
  };
}
