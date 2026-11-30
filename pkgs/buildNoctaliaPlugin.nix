{
  stdenvNoCC,
}:
{
  src,
  pname,
  manifest ? builtins.readFile "${src}/plugin.toml" |> fromTOML,
  version ? manifest.version,
  ...
}:
stdenvNoCC.mkDerivation {
  pname = "noctalia-${pname}";
  inherit src version;

  passthru = {
    inherit manifest;
    pluginName = pname;
  };

  installPhase = ''
    runHook preInstall

    cp -r . $out

    runHook postInstall
  '';
}
