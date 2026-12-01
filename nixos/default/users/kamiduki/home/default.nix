{
  pkgs,
  ...
}:
{
  home = {
    packages = with pkgs; [
      sops

      brightnessctl
      python3
      luajit
      tree-sitter
      file
      zip
      unzip
      tokei
      typst
      tombi
      nixfmt
      meson
      cmake
      pkg-config
      rustToolchain
      zig
      uv
      ty
      ruff
      poppler-utils
      pdfgrep
      drift-player

      # gui
      nautilus
      resources
      localsend
    ];
    sessionVariables = {
      NIXOS_OZONE_WL = 1;
    };
    stateVersion = "26.05";
  };
  programs = {
    git.settings.user.email = "kamiduki_0@outlook.com";

    bun.enable = true;
    fish.enable = true;
    jujutsu.enable = true;
    gh.enable = true;
    kitty.enable = true;
    ghostty.enable = true;
    zathura.enable = true;
    btop.enable = true;
    zoxide.enable = true;
    ripgrep.enable = true;
    fd.enable = true;
    fastfetch.enable = true;
    pi-coding-agent.enable = true;
    spicetify.enable = true;
    millennium.enable = true;
    noctalia.enable = true;
    yazi.enable = true;
    zen-browser.enable = true;
    vera20k.enable = true;
  };

  wayland.windowManager.niri.enable = true;

  i18n.inputMethod.enable = true;

  sops = {
    defaultSopsFile = ./secrets/secrets.yaml;
    secrets =
      (
        [
          "access_key_id"
          "secret_access_key"
          "account_id"
        ]
        |> map (key: {
          name = "r2/${key}";
          value = {
            inherit key;
            sopsFile = ./secrets/r2.yaml;
          };
        })
        |> builtins.listToAttrs
      )
      // {
        wallhaven = { };
        deepseek = { };
      };
  };
}
