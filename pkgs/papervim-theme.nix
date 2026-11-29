{
  fetchFromGitHub,
  vimUtils,
}:
vimUtils.buildVimPlugin {
  pname = "papervim.theme";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "papervim";
    repo = "theme";
    rev = "99f43f9f75014ff6a1923e533125e184b378fd26";
    hash = "sha256-wT7J92G7KSlrcfhz5JxPs8qbJ6VlgVOIP61gPGpgXk8=";
  };
}
