{ lib, config, ... }:
let
  color = lib.types.strMatching "#[0-9a-f]{6}";
in
{
  options.terminal.colors = {
    ansi = lib.mkOption {
      type = lib.types.listOf color;
    };
    foreground = lib.mkOption {
      type = color;
    };
    background = lib.mkOption {
      type = color;
    };
    selection = {
      foreground = lib.mkOption {
        type = color;
      };
      background = lib.mkOption {
        type = color;
      };
    };
    cursor = lib.mkOption {
      type = color;
    };
    opacity = lib.mkOption {
      type = lib.types.float;
    };
  };
  config =
    let
      colors = config.terminal.colors;
    in
    {
      programs = {
        kitty.settings =
          (
            lib.range 0 15
            |> map (x: {
              name = "color${toString x}";
              value = builtins.elemAt colors.ansi x;
            })
            |> builtins.listToAttrs
          )
          // {
            inherit (colors) foreground background cursor;
            background_opacity = colors.opacity;
            selection_foreground = colors.selection.foreground;
            selection_background = colors.selection.background;
          };
        ghostty.settings = {
          palette = lib.range 0 15 |> map (x: "${toString x}=${builtins.elemAt colors.ansi x}");
          background-opacity = colors.opacity;
          inherit (colors) foreground background;
          cursor-color = colors.cursor;
          selection-foreground = colors.selection.foreground;
          selection-background = colors.selection.background;
        };
      };
    };
}
