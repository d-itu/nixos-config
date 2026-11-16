{ fetchFromGitHub, buildNpmPackage }:
let
  src = fetchFromGitHub {
    owner = "yasuhito";
    repo = "pi-formula";
    rev = "f1f49089231351313b41f3e606e582defef18ced";
    hash = "sha256-sDuN3yokycKaCdet+t2X9mk/DZbFv7FG98JAygknb1M=";
  };
  package = builtins.readFile "${src}/package.json" |> builtins.fromJSON;
in
buildNpmPackage {
  pname = package.name;
  version = package.version;
  inherit src;
  npmDepsHash = "sha256-OJp3FzAEHVL2VhkmJtRi597Rp+E1zd5JL5ZrPn64QAo=";
}
