{
  stdenvNoCC,
}:
{
  src,
  pluginName,
  version ? "unstable",
}:
stdenvNoCC.mkDerivation {
  pname = "noctalia-${pluginName}";
  inherit src version;

  passthru = {
    inherit pluginName;
  };

  installPhase = ''
    runHook preInstall

    plugins=$out/share/noctalia/plugins
    mkdir -p $plugins
    cp -r . $plugins/${pluginName}

    runHook postInstall
  '';
}
