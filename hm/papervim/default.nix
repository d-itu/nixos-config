{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.programs.papervim;
in
{
  options.programs.papervim =
    let
      plugin = lib.types.submodule (
        { name, config, ... }: {
          options = {
            package = lib.mkOption {
              type = lib.types.package;
              default = pkgs.vimPlugins.${name};
            };
            config = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
            event = lib.mkOption {
              type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
              default = null;
            };
            optional = lib.mkOption {
              type = lib.types.bool;
              default = config.event != null;
            };
            compileFlag = lib.mkOption {
              type = lib.types.str;
              default = cfg.compileFlag;
            };
          };
        }
      );
      server = lib.types.submodule {
        options = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          package = lib.mkOption {
            type = lib.types.nullOr lib.types.package;
            default = null;
          };
          config = lib.mkOption {
            type = lib.types.nullOr lib.types.anything;
            default = null;
          };
        };
      };
    in
    {
      enable = lib.mkEnableOption "papervim";
      package = lib.mkPackageOption pkgs "neovim" { default = "neovim-unwrapped"; };

      defaultEditor = lib.mkOption {
        type = lib.types.bool;
        default = false;
      };

      appName = lib.mkOption {
        type = lib.types.nonEmptyStr;
        default = "papervim";
      };

      plugins = lib.mkOption {
        type = lib.types.attrsOf plugin;
        default = { };
      };

      treesitter = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
      };

      lsp = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.coercedTo lib.types.package (package: { inherit package; }) server
        );
        default = { };
      };

      extraPackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
      };

      initLua = lib.mkOption {
        type = lib.types.lines;
        default = "";
      };

      compileFlag = lib.mkOption {
        type = lib.types.str;
        default = "-bg";
      };
    };
  config =
    let
      luajit = cfg.package.drvAttrs.lua;
      papervim = pkgs.papervim.override {
        neovim-unwrapped = cfg.package;
        extraPackages =
          cfg.extraPackages
          ++ (
            cfg.lsp
            |> builtins.attrValues
            |> map (lib.getAttr "package")
            |> builtins.filter lib.isDerivation
          );
        inherit (cfg) appName;
      };
      toLua = lib.generators.toLua { };
      compile =
        flag: src: pkgs.runCommand (baseNameOf src) { } "${lib.getExe luajit} ${flag} ${src} $out";
      treesitterParsers = pkgs.symlinkJoin {
        name = "parser";
        paths = map (treesitter: treesitter + /parser) cfg.treesitter;
      };
      treesitterQueries = pkgs.symlinkJoin {
        name = "queries";
        paths = map (treesitter: treesitter.associatedQuery + /queries) cfg.treesitter;
      };
      plugins =
        cfg.plugins
        |> lib.mapAttrs' (
          name:
          {
            optional,
            compileFlag,
            package,
            ...
          }:
          {
            name = "${cfg.appName}/site/pack/paper/${if optional then "opt" else "start"}/${name}";
            value.source =
              if compileFlag != null then
                package.overrideAttrs {
                  postInstall = ''
                    find $out -type f -name '*.lua' -exec ${lib.getExe luajit} ${compileFlag} {} {} \;
                  '';
                }
              else
                package;
          }
        );
    in
    lib.mkIf cfg.enable {
      home = {
        packages = [
          pkgs.neovim-unwrapped
          papervim
        ];
        sessionVariables = lib.mkIf cfg.defaultEditor {
          EDITOR = cfg.appName;
          VISUAL = cfg.appName;
        };
      };
      xdg = {
        dataFile = plugins // {
          "${cfg.appName}/site/queries".source = treesitterQueries;
          "${cfg.appName}/site/parser".source = treesitterParsers;
        };
        configFile = {
          "${cfg.appName}/init.lua" =
            if cfg.compileFlag != null then
              { source = compile cfg.compileFlag (pkgs.writeText "init.lua" cfg.initLua); }
            else
              { text = cfg.initLua; };
        };
      };
      programs.papervim = {
        initLua =
          [
            (lib.mkBefore (builtins.readFile ./init.lua))
            (lib.mkBefore ''
              vim.lsp.enable ${
                cfg.lsp
                |> lib.mapAttrsToList (name: lsp: if lsp.enable then name else null)
                |> builtins.filter builtins.isString
                |> toLua
              }
            '')
            (
              cfg.lsp
              |> lib.mapAttrsToList (
                name:
                {
                  config,
                  ...
                }:
                let
                in
                if config != null then
                  ''
                    vim.lsp.config(${toLua name}, ${toLua config})
                  ''
                else
                  null
              )
              |> builtins.filter (x: x != null)
              |> lib.concatStrings
              |> lib.mkBefore
            )
            (
              cfg.plugins
              |> lib.mapAttrsToList (
                name:
                {
                  event,
                  config,
                  ...
                }:
                let
                  content = if config == null then "" else config;
                in
                if event == null then
                  content
                else
                  ''
                    lazy(${toLua event}, function()
                      vim.cmd.packadd ${toLua name}
                      ${content}
                    end)
                  ''
              )
              |> lib.concatStrings
            )
          ]
          |> lib.flatten
          |> lib.mkMerge;
      };
    };
}
