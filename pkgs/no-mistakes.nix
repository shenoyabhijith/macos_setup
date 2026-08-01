{ lib, buildGoModule, fetchFromGitHub }:

buildGoModule rec {
  pname = "no-mistakes";
  version = "1.41.2";

  src = fetchFromGitHub {
    owner = "kunchenguid";
    repo = "no-mistakes";
    rev = "v${version}";
    hash = "sha256-taoeI58AZ8mlAYhxlvD+fxU6ZX/WBdM9ghplnkjXZqU=";
  };

  vendorHash = "sha256-NZOYxNYvt4192uqKBdKRxdgrKFvWx3585psdCnRdPSM=";

  # Build only the real entrypoint. The repo carries stale probe programs under
  # .no-mistakes/evidence/ that no longer compile against the current API, and
  # buildGoModule would otherwise try to build them too.
  # Entrypoint per the upstream Makefile: go build -o bin/no-mistakes ./cmd/no-mistakes
  subPackages = [ "cmd/no-mistakes" ];

  # The repo's own test suite asserts on CI workflow files and release
  # tooling, none of which apply to a Nix build.
  doCheck = false;

  # Paths per the upstream Makefile's LDFLAGS. Date is pinned rather than
  # stamped with the real build time so the derivation stays reproducible.
  #
  # TelemetryHost / TelemetryWebsiteID are deliberately NOT set: upstream bakes
  # in Umami analytics defaults at build time, and leaving them empty keeps this
  # build from phoning home.
  ldflags = [
    "-s"
    "-w"
    "-X github.com/kunchenguid/no-mistakes/internal/buildinfo.Version=${version}"
    "-X github.com/kunchenguid/no-mistakes/internal/buildinfo.Commit=v${version}"
    "-X github.com/kunchenguid/no-mistakes/internal/buildinfo.Date=1970-01-01"
  ];

  meta = {
    description = "git push no-mistakes";
    homepage = "https://github.com/kunchenguid/no-mistakes";
    license = lib.licenses.mit;
    mainProgram = "no-mistakes";
    platforms = lib.platforms.unix;
  };
}
