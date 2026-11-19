{ lib, pkgs, ... }:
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
      papervim = { };
      mini-icons = { };
      nvim-autopairs = {
        event = "InsertEnter";
      };
      fyler-nvim = {
        config = builtins.readFile ./plugins/fyler-nvim.lua;
        event = "BufEnter";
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
        event = "FileType";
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
    };
    initLua = lib.mkMerge [
      (builtins.readFile ./init.lua)
      (lib.mkBefore "vim.cmd.colorscheme 'fruitparade'")
    ];
  };
}
