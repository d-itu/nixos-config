{
  fetchFromGitHub,
  vimUtils,
}:
vimUtils.buildVimPlugin {
  pname = "papervim.picker";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "papervim";
    repo = "picker";
    rev = "a52a50e66fb2829c538ef4745d393523de006ad3";
    hash = "sha256-OY4hQqxeR7ovU2CLrlxPTgEMRENDaJ/aBUstue3iU1o=";
  };
}
