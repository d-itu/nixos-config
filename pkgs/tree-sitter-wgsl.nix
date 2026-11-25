{
  fetchFromGitHub,
  runCommand,
  tree-sitter,
}:
tree-sitter.buildGrammar rec {
  language = "wgsl";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "d-itu";
    repo = "tree-sitter-wgsl";
    rev = "d4cd4083364036a4067a94da8522055c1ce6eb5f";
    hash = "sha256-jhHlbzaJnCpnBf5ua06GNOF9bknMTyUhdIisT/xQa54=";
  };
  generate = true;
  installQueries = false;
  passthru.associatedQuery = runCommand "queries-plugin" { } ''
    mkdir -p $out
    cp -r ${src}/nvim/queries $out
  '';
}
