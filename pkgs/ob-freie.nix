{
  stdenvNoCC,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation rec {
  pname = "ob-freie";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "crzfub";
    repo = "OB-Freie";
    rev = "v.${version}";
    hash = "sha256-aT6QxrBQVNL0mcLwyjFbd5t15Rln1yxKIwINI0TZPio=";
  };

  installPhase = ''
    mkdir -p $out/share/fonts
    cp -r OBFreie/font/ttf $out/share/fonts/truetype
    cp -r OBFreie/font/otf $out/share/fonts/opentype
    cp -r OBFreie/font/woff2 $out/share/fonts/woff2
  '';
}
