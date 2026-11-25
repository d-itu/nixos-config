{ fetchFromGitHub, buildNpmPackage }:
let
  src = fetchFromGitHub {
    owner = "nicobailon";
    repo = "pi-web-access";
    rev = "f5a745af5bf7c81fa55d47bf86c4afa25ac870e8";
    hash = "sha256-n6/CtO20p42yxKHazXOh0lcI0SjcCdpRmDtwS8f3qCY=";
  };
  package = builtins.readFile "${src}/package.json" |> builtins.fromJSON;
in
buildNpmPackage {
  pname = package.name;
  version = package.version;
  inherit src;
  npmDepsHash = "sha256-kmyoh7lvHssAhSBU2qKqk9ElGgm6Z5BZUtBjy1+hri4=";
}
