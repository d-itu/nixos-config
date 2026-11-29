{
  fetchFromGitHub,
  vimUtils,
}:
vimUtils.buildVimPlugin {
  pname = "papervim.ui";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "papervim";
    repo = "ui";
    rev = "71896d76bab1daa83f87133a44b695bc5f22345c";
    hash = "sha256-bVDd7XiHkQhjBxw73nJdervp8v6tRmNF1vrLRB/0WOs=";
  };
}
