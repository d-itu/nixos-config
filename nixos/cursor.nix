{
  lib,
  config,
  ...
}:
{
  options = {
    cursor = lib.mkOption {
      type = lib.types.submodule {
        options = {
          package = lib.mkOption {
            type = lib.types.package;
            example = lib.literalExpression "pkgs.vanilla-dmz";
            description = "Package providing the cursor theme.";
          };

          name = lib.mkOption {
            type = lib.types.str;
            example = "Vanilla-DMZ";
            description = "The cursor name within the package.";
          };

          size = lib.mkOption {
            type = lib.types.int;
            default = 32;
            example = 64;
            description = "The cursor size.";
          };
        };
      };
    };
  };
  config = with config.cursor; {
    home-manager.sharedModules = [
      {
        home.pointerCursor = {
          inherit name package size;
        };
        wayland.windowManager.niri.settings.cursor = {
          xcursor-theme = name;
          xcursor-size = size;
        };
      }
    ];
  };
}
