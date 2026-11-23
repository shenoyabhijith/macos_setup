{ pkgs }:
pkgs.stdenvNoCC.mkDerivation {
  pname = "rex";
  version = "0.1.0-preview.22";
  src = pkgs.fetchurl {
    url = "https://blob.superlogical.com/download/rex/preview/a086db17db8d464627c77e3bb0be6d462668b0ac/rex-darwin-arm64.zip";
    sha256 = "ef0931ba516259372b26b53d32eef535a94b43e81ede5b63489487df3e32f77b";
  };
  nativeBuildInputs = [ pkgs.unzip ];
  sourceRoot = ".";
  dontBuild = true;
  dontFixup = true;
  installPhase = ''
    install -Dm755 rex "$out/bin/rex"
  '';
  meta.platforms = [ "aarch64-darwin" ];
}
