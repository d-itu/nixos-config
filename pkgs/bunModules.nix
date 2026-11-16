{
  stdenvNoCC,
  bun,
}:
{
  version,
  pname,
  src,
  hash,

  workspaces ? null,
}:
let
  filterWorkspaces = if workspaces == null then "" else "--filter=${workspaces}";
in
stdenvNoCC.mkDerivation {
  inherit version src;
  pname = pname + "-modules";

  nativeBuildInputs = [ bun ];

  dontConfigure = true;
  dontFixup = true;

  buildPhase = ''
    runHook preBuild

    export BUN_INSTALL_CACHE_DIR=$(mktemp -d)

    bun install \
        ${filterWorkspaces} \
        --force \
        --frozen-lockfile \
        --ignore-scripts \
        --linker=hoisted \
        --no-progress

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -R ./node_modules $out

    runHook postInstall
  '';

  outputHashAlgo = "sha256";
  outputHashMode = "recursive";
  outputHash = hash;
}
