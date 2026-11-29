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
    rev = "60c07b7a205b44a89afaa72b42b82b9aeadfc7da";
    hash = "sha256-ZKwbpfWVkTbAlXY+PAObllE+VFlklc2nr0hz4tWoQm0=";
  };
}
