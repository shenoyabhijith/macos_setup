{ lib, stdenvNoCC, fetchurl }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "grok-build";
  version = "1.0.25";

  src = fetchurl {
    url = "https://x.ai/cli/grok-${finalAttrs.version}-macos-aarch64";
    hash = "sha256-nvSkCtYMalF4plyvOcKhSOapjQ0tNQsQMp3uNNkZXZw=";
  };

  dontUnpack = true;
  dontStrip = true; # Preserve the vendor-signed Mach-O binary.
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/grok"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/grok" --version
    runHook postInstallCheck
  '';

  meta = {
    description = "Official Grok Build coding agent";
    homepage = "https://x.ai/build";
    license = lib.licenses.unfree;
    platforms = [ "aarch64-darwin" ];
    mainProgram = "grok";
  };
})
