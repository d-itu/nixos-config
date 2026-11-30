{ buildNoctaliaPlugin, fetchFromGitHub }:
buildNoctaliaPlugin {
  pname = "steam-launcher";
  src = fetchFromGitHub {
    owner = "d-itu";
    repo = "noctalia-steam-launcher";
    rev = "v0.2.0";
    hash = "sha256-twqyqnIUFaWNJkLkxjoEksh5m8dyxeHBqyhus5T+084=";
  };
}
