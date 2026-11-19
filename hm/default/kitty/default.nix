{
  lib,
  config,
  osConfig,
  ...
}:
{
  programs.kitty = {
    font = osConfig.fonts.default.terminal;
    settings = {
      include = lib.mkIf (builtins.elem "kitty" config.programs.noctalia.settings.theme.templates.builtin_ids) "themes/noctalia.conf";
    };
    extraConfig = builtins.readFile ./kitty.conf;
  };
}
