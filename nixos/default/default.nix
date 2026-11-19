{
  pkgs,
  lib,
  config,
  ...
}:
{
  imports = [
    ./network
    ./users
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 0;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    plymouth = {
      enable = true;
      font =
        with config.fonts.default.ui;
        pkgs.runCommand "plymouth-font" {
          nativeBuildInputs = [
            pkgs.fontconfig
          ];
          XDG_DATA_DIRS = "${package}/share";
        } "fc-match '${name}' -f %{file} > $out"
        |> builtins.readFile;
      theme = "snowflake";
      themePackages = [ pkgs.snowflake-plymouth ];
      extraConfig = ''
        DeviceScale=1
      '';
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"

      "plymouth.debug=stream:/dev/kmsg"
    ];
  };

  networking = {
    networkmanager.enable = true;
    firewall.enable = false;
  };
  time.timeZone = "Asia/Shanghai";

  environment = {
    systemPackages = with pkgs; [
      gcc
      clang
      gnumake
    ];
    pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];
    shellAliases = lib.mkForce { };
    variables = {
      EDITOR = "nvim";
    };
  };

  services = {
    openssh.generateHostKeys = true;
    displayManager = {
      enable = true;
      sessionPackages = with pkgs; [ niri ];

      noctalia-greeter = with config; {
        enable = true;
        settings = {
          appearance = {
            hide_logo = true;
          };
          cursor = with cursor; {
            theme = name;
            path = "${package}/share/icons";
            inherit size;
          };
          auth.allow_empty_password = true;
        };
      };
    };

    keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = [ "*" ];
          settings = {
            main = {
              capslock = "overload(control, esc)";
              esc = "capslock";
            };
          };
        };
      };
    };

    pipewire = {
      enable = true;
      pulse.enable = true;
    };

    udisks2 = {
      enable = true;
      mountOnMedia = true;
    };
    gvfs.enable = true;
    devmon.enable = true;
  };

  programs = {
    nano.enable = false;

    dconf.enable = true;
    git.enable = true;

    zsh = {
      enable = true;
      enableGlobalCompInit = false;
      setOptions = [ ];
      enableLsColors = false;
      promptInit = "";
    };

    fish = {
      enable = true;
      interactiveShellInit = ''
        set -U fish_greeting
      '';
    };

    steam = {
      enable = true;
      gamescopeSession.enable = true;
      package = pkgs.millennium-steam;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };

    gamescope = {
      enable = true;
    };
  };

  fonts = with pkgs; {
    packages = [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji

      corefonts
    ];
    enableDefaultPackages = false;
    default = {
      ui = {
        name = "SF Pro";
        size = 11;
        package = sf-pro;
      };
      serif = {
        name = "New York";
        size = 11;
        package = ny;
      };
      mono = {
        name = "SF Mono";
        size = 11;
        package = sf-mono;
      };
      code = {
        name = "VictorMono Nerd Font";
        size = 15;
        package = nerd-fonts.victor-mono;
      };
      terminal = {
        name = "Maple Mono";
        size = 15;
        package = maple-mono.truetype;
      };
    };
  };

  cursor = {
    package = pkgs.qogir-cursors;
    name = "Qogir-cursors";
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    trusted-users = [ "@wheel" ];
    substituters = [ "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store" ];
  };

  hardware = {
    graphics.enable = true;
    bluetooth.enable = true;
  };

  security = {
    sudo = {
      wheelNeedsPassword = false;
      extraConfig = ''
        Defaults !env_reset
      '';
    };
    rtkit.enable = true;
  };

  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
}
