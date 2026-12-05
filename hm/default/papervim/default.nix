{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.papervim;
  toLua = lib.generators.toLua { };
in
{
  programs.papervim = {
    enable = true;
    defaultEditor = true;

    extraPackages = with pkgs; [
      wl-clipboard
    ];

    lsp = with pkgs; {
      nixd = {
        package = nixd;
        config.settings.nixd = {
          nixpkgs = {
            expr = "import (builtins.getFlake (toString ./.)).inputs.nixpkgs { }";
          };
          options = {
            nixos.expr = lib.mkLuaInline ''('(builtins.getFlake (toString ./.)).nixosConfigurations."%s".options'):format(vim.fn.hostname())'';
            home-manager.expr = lib.mkLuaInline ''('(builtins.getFlake (toString ./.)).nixosConfigurations."%s".options.home-manager.users.type.getSubOptions []'):format(vim.fn.hostname())'';
          };
          formatting.command = [ (lib.getExe nixfmt) ];
        };
      };
      lua_ls = {
        package = lua-language-server;
        config.settings.Lua = {
          completion.postfix = ".";
          diagnostics = {
            disable = [ "redefined-local" ];
            unusedLocalExclude = [ "_*" ];
          };
          hint.setType = true;
          runtime.pathStrict = true;
          type = {
            checkTableShape = true;
            inferParamName = true;
          };
        };
      };
      clangd = {
        package = clang-tools;
        config.settings.cmd = [
          "clangd"
          "--clang-tidy"
          "--experimental-modules-support"
        ];
      };
      jsonls = {
        package = vscode-json-languageserver;
        config.settings.json.schemas = [
          {
            fileMatch = [ "package.json" ];
            url = "https://json.schemastore.org/package.json";
          }
          {
            fileMatch = [ "tsconfig*.json" ];
            url = "https://json.schemastore.org/tsconfig.json";
          }
        ];
      };
      rust_analyzer.config.settings.rust-analyzer = {
        check = {
          command = "clippy";
          extraArgs = [ "--no-deps" ];
        };
        cargo = {
          features = "all";
        };
      };
      ty = { };
      ruff = { };
      fish_lsp = fish-lsp;
      ts_ls = typescript-language-server;
      html = vscode-html-languageserver;
      cssls = vscode-css-languageserver;
      yamlls = yaml-language-server;
      neocmake = neocmakelsp;
      inherit
        tombi
        tinymist
        zls
        mesonlsp
        ;
    };

    treesitter = with pkgs.vimPlugins.nvim-treesitter-parsers; [
      bash
      c
      caddy
      cmake
      cpp
      css
      desktop
      diff
      dtd
      fish
      git_config
      gitcommit
      glsl
      html
      ini
      javascript
      json
      kdl
      kitty
      kotlin
      llvm
      lua
      luadoc
      luau
      make
      markdown
      markdown_inline
      meson
      nix
      objdump
      odin
      proto
      python
      regex
      rust
      scss
      ssh_config
      toml
      typescript
      typst
      vim
      xml
      yaml
      zig
      zsh
      nisba
      wgsl
    ];

    plugins = {
      nvim-lspconfig = { };
      nvim-treesitter = { };
      papervim = {
        package = pkgs.vimUtils.buildVimPlugin {
          pname = "papervim";
          version = "0.1.0";
          src = ./runtime;

          dependencies = [ cfg.plugins.mini-icons.package ];
        };
      };
      papervim-session = {
        config = builtins.readFile ./plugins/papervim/session.lua;
      };
      papervim-ui = { };
      papervim-picker = {
        config = builtins.readFile ./plugins/papervim/picker.lua;
      };
      papervim-theme = {
        config = builtins.readFile ./plugins/papervim/theme.lua |> lib.mkBefore;
      };
      mini-icons = { };
      nvim-autopairs = {
        event = "InsertEnter";
      };
      fyler-nvim = {
        config = builtins.readFile ./plugins/fyler-nvim.lua;
      };
      blink-cmp = {
        config = builtins.readFile ./plugins/blink-cmp.lua;
        event = [
          "InsertEnter"
          "CmdlineEnter"
        ];
      };
      dropbar-nvim = {
        config = builtins.readFile ./plugins/dropbar-nvim.lua;
        event = "BufEnter";
      };
      gitsigns-nvim = { };
      nvim-surround = {
        config = builtins.readFile ./plugins/nvim-surround.lua;
        event = "BufEnter";
      };
      nvim-ts-autotag = {
        event = "InsertEnter";
      };
      render-markdown-nvim = {
        config = builtins.readFile ./plugins/render-markdown.lua;
      };
      which-key-nvim = {
        config = builtins.readFile ./plugins/which-key.lua;
      };
      indentify-nvim = {
        config = builtins.readFile ./plugins/indentify.lua;
      };
      minuet-ai-nvim = {
        settings = {
          provider = "openai_fim_compatible";
          provider_options = {
            openai_fim_compatible = {
              model = "deepseek-v4-flash";
              end_point = "https://api.deepseek.com/beta/completions";
              api_key = lib.mkLuaInline ''
                function()
                  local f = io.open ${toLua config.sops.secrets.deepseek.path}
                  if not f then return end
                  local content = f:read "*a"
                  f:close()
                  return content
                end
              '';
              name = "Deepseek";
              stream = true;
            };
          };
          virtualtext = {
            keymap = {
              accept = "";
              accept_line = "<C-S-L>";
              next = "<C-\\>";
              prev = "<C-S-\\>";
            };
          };
        };
      };
      rose-pine = { };
      catppuccin-nvim = { };
    };
    options = {
      clipboard = "unnamedplus";

      mouse = "ar";
      mousemoveevent = true;

      expandtab = true;
      shiftwidth = 2;
      softtabstop = 2;

      number = true;
      relativenumber = true;
      numberwidth = 1;

      wrap = false;
      cursorline = true;
      showmode = false;

      mousescroll = [
        "ver:1"
        "hor:2"
      ];

      laststatus = 3;
      showtabline = 2;
      cmdheight = 0;
      list = true;
      listchars = {
        trail = "·";
        extends = "󰶻";
        precedes = "󰶺";
        nbsp = "±";
        tab = "󰌒 ";
      };
      fillchars = {
        foldopen = "";
        foldclose = "";
        foldsep = " ";
        foldinner = " ";
        fold = " ";
        vert = " ";
      };
      guicursor = [
        "n-v-sm:block"
        "i-c-ci-ve:ver25"
        "r-cr-o:hor20"
        "a:-Cursor/lCursor"
      ];

      title = true;
      titlestring = "%t";

      incsearch = true;
      ignorecase = true;
      smartcase = true;

      splitright = true;
      splitkeep = "screen";

      whichwrap = "<,>,[,],b,h,l,s";

      undofile = true;
      swapfile = false;
      shada = [
        "!"
        "'0"
        "<0"
        "@0"
        "h"
        "r/tmp/"
        "r/private/"
      ];

      spell = true;
      spelloptions = "noplainbuffer,camel";

      updatetime = 1;

      signcolumn = "yes";
      statuscolumn = ''%s%l%C%{&number || &relativenumber ? " " : ""}'';

      foldlevelstart = 99;
      foldtext = "v:lua.require('papervim.fold')()";
      foldcolumn = "auto";
    };
  };
}
