{
  fetchFromGitHub,
  runCommand,
  tree-sitter,
}:
tree-sitter.buildGrammar rec {
  language = "nisba";
  version = "0.1.0";
  src = fetchFromGitHub {
    owner = "nisba-dev";
    repo = "tree-sitter-nisba";
    rev = "d156511baca5d6b55f224b57910470736b9e9d70";
    hash = "sha256-/q793gAqWKrU7VSzIbFlNsKXT1fhoNr7czqefPWHIss=";
  };
  generate = true;
  installQueries = false;
  passthru.associatedQuery = runCommand "queries-plugin" { } ''
    mkdir -p $out
    cp -r ${src}/nvim/queries $out
  '';
}
