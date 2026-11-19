{
  pkgs,
  config,
  ...
}:
let
  wallpapers = "${config.home.homeDirectory}/Pictures/Wallpapers";
  wallpapers-dark = "${wallpapers}/dark";
  wallpapers-light = "${wallpapers}/light";

  nixWallpapers =
    dir: names:
    names
    |> map (
      name:
      let
        pkg = pkgs.nixos-artwork.wallpapers."${name}";
      in
      {
        name = "${dir}/${name}.png";
        value.source = "${pkg}/share/backgrounds/nixos/nix-wallpaper-${name}.png";
      }
    )
    |> builtins.listToAttrs;
  mkWallpapers =
    args:
    { }
    // (args.nixos.dark |> nixWallpapers wallpapers-dark)
    // (args.nixos.light |> nixWallpapers wallpapers-light);

  localPlugins = {
    clock = {
      id = "local/clock";
      name = "Paper Clock";
      version = "0.1.0";
      plugin_api = 32;
      icon = "clock";
      widget = [
        {
          id = "clock";
          entry = ./plugins/clock.luau;
        }
      ];
    };
    snowflake = {
      id = "local/snowflake";
      name = "Snowflake";
      version = "0.1.0";
      plugin_api = 32;
      icon = "snowflake";
      widget = [
        {
          id = "snowflake";
          entry = pkgs.writeText "widget.luau" ''
            function update()
              barWidget.setImage("${config.programs.noctalia.settings.theme.templates.user.snowflake.output_path}", true, 20)
            end
          '';
        }
      ];
    };
  };

  plugins = with pkgs.noctaliaPlugins; [
    wallhaven
    lyrics
  ];
  formatToml = pkgs.formats.toml { };
in
{
  home.file = mkWallpapers {
    nixos.dark = [
      "dracula"
      "gear"
      "simple-dark-gray"
      "nineish-dark-gray"
    ];
    nixos.light = [
      "simple-light-gray"
      "nineish"
    ];
  };

  xdg.dataFile =
    pkgs.lib.mapAttrs' (name: manifest: {
      name = "noctalia/plugins/${name}/plugin.toml";
      value.source = formatToml.generate "plugin.toml" manifest;
    }) localPlugins
    // (
      plugins
      |> map (plugin: {
        name = "noctalia/plugins/${plugin.pluginName}";
        value.source = plugin + /share/noctalia/plugins/${plugin.pluginName};
      })
      |> builtins.listToAttrs
    );

  sops = {
    secrets = {
      wallhaven = {
        sopsFile = ./secrets/secrets.yaml;
      };
    };
    templates."noctalia/secrets.toml" = {
      file = formatToml.generate "secrets.toml" {
        plugin_settings = {
          "noctalia/wallhaven" = {
            api_key = config.sops.placeholder.wallhaven;
          };
        };
      };
      path = "${config.xdg.configHome}/noctalia/secrets.toml";
    };
  };

  programs.noctalia = {
    systemd.enable = true;
    settings = {
      plugins.enabled =
        map (
          plugin:
          (plugin + /share/noctalia/plugins/${plugin.pluginName}/plugin.toml |> builtins.readFile |> fromTOML)
          .id
        ) plugins
        ++ pkgs.lib.mapAttrsToList (name: _: "local/${name}") localPlugins;
      plugin_settings = {
        "noctalia/wallhaven" = {
          browser_placement = "floating";
        };
      };

      theme = {
        mode = "auto";
        source = "wallpaper";
        terminal_colors = "standard";
        templates = {
          builtin_ids = [
            "btop"
            "gtk3"
            "gtk4"
            "qt"
          ];
          community_ids = [
            "zathura"
            "steam"
          ];
          user = {
            snowflake = {
              input_path = ./templates/snowflake.svg;
              output_path = "${config.xdg.stateHome}/noctalia/snowflake.svg";
            };
            fcitx5 = {
              input_path = ./templates/fcitx5/theme.conf;
              output_path = "$XDG_DATA_HOME/fcitx5/themes/noctalia/theme.conf";
              post_hook = pkgs.writeShellScript "apply.sh" ''
                busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui >/dev/null 2>&1 || true
              '';
            };
          };
        };
      };

      notification = {
        background_opacity = 0.32;
        newest_on_edge = true;
      };

      shell = {
        font_family = config.gtk.font.name;
        niri_overview_type_to_launch_enabled = true;
        show_close_buttons = false;
        password_style = "random";
        launcher = {
          categories = false;
          providers = {
            session.global = true;
            calculator.global = false;
          };
        };
        panel = {
          borders = false;
          control_center_placement = "floating";
          wallpaper_placement = "floating";
          session_placement = "floating";
        };
        screen_corners = {
          enabled = true;
          size = 18;
        };
        popup_borders = false;
        polkit_agent = true;
        greeter_sync.auto_sync = true;
      };

      system.monitor = {
        disk_poll_seconds = 0;
        memory_poll_seconds = 3;
      };

      wallpaper = {
        directory_dark = wallpapers-dark;
        directory_light = wallpapers-light;
        automation = {
          enabled = true;
          interval_seconds = 16200;
        };
      };

      backdrop = {
        enabled = true;
        blur_intensity = 1.0;
        tint_intensity = 0.1;
      };

      widget = {
        "local/snowflake" = {
          type = "local/snowflake:snowflake";
          actions = {
            left = "panel-toggle wallpaper";
            right = "panel-toggle clipboard";
          };
        };
        workspaces = {
          active_pill_size = 3.0;
          pill_scale = 0.7;
          show_labels = false;
        };
        active_window = {
          icon_size = 22;
          max_length = 420;
        };
        media = {
          art_size = 90;
          capsule = true;
          capsule_opacity = 0.91;
          hide_when_no_media = true;
          show_progress = true;
          title_scroll = "on_hover";
        };
        notifications.hide_when_no_unread = true;
        battery = {
          display_mode = "graphic";
          scale = 0.9;
        };
        privacy.hide_inactive = true;
        brightness.peek = true;
        volume.peek = true;
        "local/clock" = {
          type = "local/clock:clock";
          actions = {
            left = "panel-toggle control-center calendar";
            right = "panel-toggle control-center notifications";
          };
        };
        tray.colorize_icons = true;
      };

      bar.default = {
        start = [
          "local/snowflake"
          "workspaces"
          "active_window"
        ];
        center = [ "media" ];
        end = [
          "tray"
          "privacy"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "local/clock"
          "notifications"
        ];
        background_opacity = 0.0;
        margin_ends = 0;
        radius = 0;
        shadow = false;
        thickness = 30;
      };

      dock = {
        enabled = true;
        smart_auto_hide = true;
        launcher_position = "start";
        background_opacity = 0.31;
        border_width = 0.5;
        margin_edge = 11;
        reserve_space = false;
        radius = 22;
        inactive_opacity = 1.0;
        inactive_scale = 1.0;
        magnification_scale = 1.7;
        icon_shadow = true;
        show_dots = true;
        show_instance_count = false;
        pinned = [
          "org.gnome.Nautilus"
          "zen-twilight"
        ];
      };

      osd = {
        orientation = "vertical";
        position_vertical = "center_right";
        background_opacity = 0.16;
        border_width = 0.5;
      };

      audio.enable_overdrive = true;
      battery.warning_threshold = 30;
      location.auto_locate = true;

      lockscreen.blurred_desktop = true;
    };
  };
}
