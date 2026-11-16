{
  fetchFromGitHub,
  stdenvNoCC,
  bunModules,
}:
let
  src = fetchFromGitHub {
    owner = "monotykamary";
    repo = "pi-math";
    rev = "c78d685f9e7a16d27e77b38e3b224cd7b1bcb575";
    hash = "sha256-8qbERQwMGP9q5LcqItXkVqesSlhZmfIEzKNsVEfjFPM=";
  };
  package = builtins.readFile "${src}/package.json" |> builtins.fromJSON;
in
stdenvNoCC.mkDerivation rec {
  pname = "pi-math";
  version = package.version;
  inherit src;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    packageRoot="$out/lib/node_modules/${pname}"
    mkdir -p "$packageRoot"
    cp -R src package.json "$packageRoot/"
    cp -R ${
      bunModules {
        inherit pname src version;
        hash = "sha256-SFRi19A1TGx1SIJtsQHn8IpkkzPKpZZqVWaZxN520zs=";
      }
    } "$packageRoot/node_modules"

    runHook postInstall
  '';
}
