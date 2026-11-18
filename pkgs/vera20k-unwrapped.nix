{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  alsa-lib,
}:
let
  src = fetchFromGitHub {
    owner = "YuriPlanet";
    repo = "vera20k";
    rev = "06063ca20563257f217f171af2c360ee6dc48e8a";
    hash = "sha256-skhGS1y7j6958u/GKXG5wgDgCLPax2CaRPN/7Brsmy8=";
  };
  cargoToml = builtins.readFile (src + /Cargo.toml) |> fromTOML;
  package = cargoToml.package;
in
rustPlatform.buildRustPackage rec {
  pname = "${package.name}-unwrapped";
  version = package.version;

  inherit src;

  cargoLock.lockFile = src + /Cargo.lock;
  cargoBuildFlags = [
    "-p"
    package.name
  ];
  nativeBuildInputs = [
    pkg-config
  ];

  PKG_CONFIG_PATH = lib.makeSearchPathOutput "dev" "lib/pkgconfig" [ alsa-lib ];

  meta.mainProgram = "vera20k";
}
