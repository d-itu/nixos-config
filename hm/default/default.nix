{
  pkgs,
  lib,
  config,
  osConfig,
  ...
}:
{
  imports = [
    ./noctalia
    ./code-agent
    ./kitty
    ./millennium
    ./yazi
    ./niri
    ./papervim
    ./zen-browser
    ./sops
    ./ghostty
    ./vera20k
  ];
  home = {
    backupFileExtension = "backup";
    pointerCursor = {
      enable = true;
      gtk.enable = true;
    };
    shellAliases = {
      ls = "ls --color=tty";
      ll = "ls -lh";
      la = "ls -lha";
      py = "python";
      nvim = "papervim";
    };
  };
  xdg = {
    mimeApps.enable = true;
    terminal-exec.enable = true;
  };
  gtk = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3";
    };
    iconTheme =
      let
        variant = "dracula";
      in
      {
        package = pkgs.tela-icon-theme.overrideAttrs {
          installPhase = ''
            runHook preInstall

            patchShebangs install.sh

            cp src/scalable/apps/zen-browser.svg src/scalable/apps/zen-twilight.svg

            mkdir -p $out/share/icons
            ./install.sh -d $out/share/icons ${variant}
            jdupes -l -r $out/share/icons

            runHook postInstall
          '';
        };
        name = "Tela-${variant}";
      };
    font = osConfig.fonts.default.ui;
  };
  qt =
    let
      settings = {
        Appearance = {
          color_scheme_path = "${config.home.homeDirectory}/.config/qt6ct/colors/noctalia.conf";
          custom_palette = true;
          icon_theme = config.gtk.iconTheme.name;
        };
        Fonts = with osConfig.fonts.default; {
          fixed = with mono; "\"${name},${toString size}\"";
          general = with ui; "\"${name},${toString size}\"";
        };
        Interface = {
          dialog_buttons_have_icons = 0;
        };
      };
    in
    {
      enable = true;
      platformTheme.name = "qtct";
      qt5ctSettings = settings;
      qt6ctSettings = settings;
    };
  dconf.settings = {
    "org/gnome/desktop/wm/preferences" = {
      button-layout = ":";
    };
    "org/gnome/desktop/privacy" = {
      remember-recent-files = false;
    };
  };
  programs = {
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "Host github.com" = {
          Hostname = "ssh.github.com";
          Port = 443;
          User = "git";
        };
      };
    };
    git = {
      enable = true;
      settings = {
        user = {
          name = config.home.username;
        };
        init = {
          defaultBranch = "main";
        };
        pull = {
          rebase = true;
        };
      };
    };
    direnv.enable = true;

    zsh = {
      setOptions = lib.mkForce [
        "share_history"
        "inc_append_history"
        "auto_cd"
        "extended_glob"
        "hist_fcntl_lock"
        "hist_ignore_dups"
        "hist_ignore_space"
        "no_append_history"
        "no_extended_history"
        "no_hist_expire_dups_first"
        "no_hist_find_no_dups"
        "no_hist_ignore_all_dups"
        "no_hist_save_no_dups"
      ];
      completionInit = "autoload -Uz compinit; compinit";
      plugins = [
        {
          name = "zsh-autopair";
          src = pkgs.zsh-autopair;
          file = "share/zsh/zsh-autopair/autopair.zsh";
        }
      ];
      initContent = builtins.readFile ./zsh/init.zsh;
    };
    starship = {
      enableFishIntegration = false;
      presets = [ "nerd-font-symbols" ];
      settings = {
        format = lib.concatStrings [
          "$status"
          "$cmd_duration"
          "$jobs"
          "$nix_shell"
          "$directory"
          "$git_branch"
          "$git_commit"
          "$git_state"
        ];
        add_newline = false;

        git_branch = {
          format = "[$symbol$branch(:$remote_branch)]($style) ";
          style = "bright-purple bold";
          truncation_length = 16;
          only_attached = true;
        };
        git_commit = {
          format = "[ $hash$tag]($style) ";
          style = "bright-purple bold";
        };

        nix_shell.format = "[$symbol$state(\($name\))]($style) ";

        cmd_duration = {
          format = "[$duration]($style) ";
          show_milliseconds = true;
        };

        status = {
          disabled = false;
          format = "[$status]($style) ";
        };

        directory = {
          format = "[$read_only]($read_only_style)[$path]($style) ";
          style = "bright-blue bold";
          read_only = "󰌾 ";
          read_only_style = "bright-red";
        };
      };
    };
    fish = {
      interactiveShellInit = builtins.readFile ./fish/interactive.fish;
      functions = {
        fish_should_add_to_history = ''
          string match -qr '^ ' -- $argv[1]; and return 1
          string match -qr '^rm' -- $argv[1]; and return 1
          return 0
        '';
      };
    };
    jujutsu = {
      settings = {
        user = config.programs.git.settings.user;
        ui = {
          default-command = [ "status" ];
        };
        aliases = {
          e = [ "edit" ];
        };
        remotes = {
          origin.auto-track-bookmarks = "main|master|v*";
          upstream.auto-track-bookmarks = "main|master";
        };
      };
    };
    zathura = {
      options = {
        font = with osConfig.fonts.default.mono; "${name} ${toString size}";
        guioptions = "v";
        recolor-keephue = true;
        selection-clipboard = "clipboard";
        window-title-basename = true;
      };
      extraConfig = ''
        include noctaliarc
      '';
    };

    less = {
      enable = true;
      options = {
        emouse = "all";
        chop-long-lines = true;
        use-color = true;
        no-vbell = true;
        SILENT = true;
        RAW-CONTROL-CHARS = true;
      };
      config = ''
        #command
        h left-scroll
        l right-scroll
      '';
    };

    spicetify = {
      enabledExtensions = with pkgs.spicetify.extensions; [
        adblockify
        hidePodcasts
      ];
      wayland = true;
    };
  };
  i18n.inputMethod = {
    type = "fcitx5";
    fcitx5 = {
      addons = with pkgs; [
        qt6Packages.fcitx5-chinese-addons
        fcitx5-anthy
        fcitx5-hangul
      ];
      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "pinyin";
          "Groups/0/Items/2".Name = "anthy";
          "Groups/0/Items/3".Name = "hangul";
        };
        globalOptions = {
          "Hotkey/TriggerKeys" = {
            "0" = "Super+space";
          };
          "Hotkey/AltTriggerKeys" = {
            "0" = "Super+Shift_L";
          };
        };
        addons = {
          classicui.globalSection = {
            Font = with config.gtk.font; "${name} ${toString (size * 1.4)}";
            Theme = "noctalia";
          };
          pinyin.globalSection = {
            CloudPinyinEnabled = true;
          };
          cloudpinyin.globalSection = {
            Backend = "Baidu";
          };
          anthy.sections = {
            General = {
              CandidateLayout = "Horizontal";
              NTriggersToShowCandWin = 1;
            };
          };
          hangul.globalSection = {
            Keyboard = "Romaja";
          };
        };
      };
      waylandFrontend = true;
    };
  };

  terminal.colors = {
    ansi = [
      "#31303c"
      "#d55e69"
      "#a0b049"
      "#d7a868"
      "#6c8ebf"
      "#9e82c9"
      "#73af9c"
      "#d0c8ce"

      "#7c7a80"
      "#e9948f"
      "#c0d461"
      "#fad791"
      "#9ab9e1"
      "#c3a6e9"
      "#9ac2b8"
      "#f0ecea"
    ];
    opacity = 0.71;
    cursor = "#d4d6e9";
    foreground = "#dee2e5";
    background = "#1e1c22";
    selection = {
      foreground = "#efe2ca";
      background = "#4f405a";
    };
  };

  sops.age.sshKeyPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
}
