{
  vimPlugins,
  ...
}:
builtins.toJSON {
  "$schema" = "https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json";
  runtime = {
    pathStrict = true;
    version = "LuaJIT";
  };
  diagnostics = {
    unusedLocalExclude = [ "_*" ];
    disable = [ "redefined-local" ];
  };
  workspace = {
    library = with vimPlugins; [
      "$VIMRUNTIME/lua"
      "\${workspaceFolder}/hm/default/papervim/runtime/lua"
      "\${3rd}/luv/library"
      "${papervim-theme}/lua"
      "${papervim-session}/lua"
      "${blink-cmp}/lua"
      "${fyler-nvim}/lua"
    ];
    checkThirdParty = false;
  };
}
