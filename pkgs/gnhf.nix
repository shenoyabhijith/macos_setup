{ lib, stdenv, fetchFromGitHub, nodejs, pnpm, pnpmConfigHook, fetchPnpmDeps, makeWrapper }:

stdenv.mkDerivation (finalAttrs: {
  pname = "gnhf";
  version = "0.1.43";

  src = fetchFromGitHub {
    owner = "kunchenguid";
    repo = "gnhf";
    rev = "gnhf-v${finalAttrs.version}";
    hash = "sha256-bNxY0MGkWaHqK5OFcjrqB+WKVR6KdzXR3aV8VuPkEas=";
  };

  nativeBuildInputs = [ nodejs pnpm pnpmConfigHook makeWrapper ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    hash = "sha256-kQHYvZ8LNHGw1pPuTnOTUn26yUY8TmgA0+BO2+cSvLY=";
  };

  buildPhase = ''
    runHook preBuild
    pnpm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/gnhf
    cp -r dist node_modules package.json $out/lib/gnhf/
    makeWrapper ${nodejs}/bin/node $out/bin/gnhf \
      --add-flags $out/lib/gnhf/dist/cli.mjs
    runHook postInstall
  '';

  meta = {
    description = "Orchestrator that keeps coding agents running autonomously";
    homepage = "https://github.com/kunchenguid/gnhf";
    license = lib.licenses.mit;
    mainProgram = "gnhf";
    platforms = lib.platforms.unix;
  };
})
