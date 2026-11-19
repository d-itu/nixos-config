{ vimUtils, fetchFromGitHub }:
vimUtils.buildVimPlugin {
  pname = "indentify.nvim";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "papervim";
    repo = "indentify.nvim";
    rev = "05edddcde2122dadc83a0cb46ce36c3099467c46";
    hash = "sha256-PhSloQZCcp2n/NVGbNQIUO5Pjb7QeplzakFp0alxpEI=";
  };
}
