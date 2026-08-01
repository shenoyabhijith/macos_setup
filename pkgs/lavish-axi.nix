{ lib, stdenv, fetchFromGitHub, nodejs, pnpm, pnpmConfigHook, fetchPnpmDeps, makeWrapper }:

stdenv.mkDerivation (finalAttrs: {
  pname = "lavish-axi";
  version = "0.1.45";

  src = fetchFromGitHub {
    owner = "kunchenguid";
    repo = "lavish-axi";
    rev = "lavish-axi-v${finalAttrs.version}";
    hash = "sha256-XJQHsmmSFajQGQopirzOQdR0ztN36ZcC7te2+IjrlFM=";
  };

  nativeBuildInputs = [ nodejs pnpm pnpmConfigHook makeWrapper ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    hash = "sha256-DLCtgOtlPHe3GA1P0xfjJ1X1eJhFkH/hQcoEt+5b164=";
  };

  buildPhase = ''
    runHook preBuild
    pnpm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/lavish-axi
    cp -r dist node_modules package.json $out/lib/lavish-axi/
    makeWrapper ${nodejs}/bin/node $out/bin/lavish-axi \
      --add-flags $out/lib/lavish-axi/dist/cli.mjs
    runHook postInstall
  '';

  meta = {
    description = "Editor for agent-generated HTML artifacts; AXI reference implementation";
    homepage = "https://github.com/kunchenguid/lavish-axi";
    license = lib.licenses.mit;
    mainProgram = "lavish-axi";
    platforms = lib.platforms.unix;
  };
})
