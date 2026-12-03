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
    rev = "v0.4.4";
    hash = "sha256-CoL28w8tbm/cs7GVMGilTF+HBzoY8eHLBBE5zuB0t7c=";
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
