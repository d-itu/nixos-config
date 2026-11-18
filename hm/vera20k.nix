{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.programs.vera20k = {
    enable = lib.mkEnableOption "Red Alert 2: Yuri's Revenge rebuilt in Rust";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.vera20k;
    };

    launcherSettings = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };

  config =
    let
      cfg = config.programs.vera20k;
    in
    lib.mkIf cfg.enable {
      home.packages = [ cfg.package ];

      xdg.configFile."VERA20k/launcher" = {
        enable = cfg.launcherSettings != null;
        text = cfg.launcherSettings;
      };
    };
}
