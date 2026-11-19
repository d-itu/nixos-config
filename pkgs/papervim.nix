{
  lib,
  writeShellScriptBin,
  neovim-unwrapped,

  appName ? "papervim",
  extraPackages ? [ ],
}:
writeShellScriptBin appName ''
  NVIM_APPNAME=${appName} PATH=$PATH:${lib.makeBinPath extraPackages} exec ${lib.getExe neovim-unwrapped} "$@"
''
