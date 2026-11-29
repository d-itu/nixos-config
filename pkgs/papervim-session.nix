{
  fetchFromGitHub,
  vimUtils,
}:
vimUtils.buildVimPlugin {
  pname = "papervim.session";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "papervim";
    repo = "session";
    rev = "8004dd709c71c07c2cf5c34c9e6efacba8b58af0";
    hash = "sha256-FnAQt3BvHJ47XbkRlZmKNX28iSj+AO/uQP+qd+zbxig=";
  };
}
