{ fetchFromGitHub, buildNpmPackage }:
let
  src = fetchFromGitHub {
    owner = "nicobailon";
    repo = "pi-subagents";
    rev = "d75001352364e7ae0a48d8ebd1d4aa16bab2e5c7";
    hash = "sha256-pEt3r+Mm5P21lJXzGhP60Zuz3fKy6sJm+2w+VfFwqLY=";
  };
  package = builtins.readFile "${src}/package.json" |> builtins.fromJSON;
in
buildNpmPackage {
  pname = package.name;
  version = package.version;
  inherit src;
  dontNpmBuild = true;
  npmDepsHash = "sha256-pZQPUGZnAfMRvexq7y26RamFFdzUhYo/T/vye8Fdwsc=";
}
