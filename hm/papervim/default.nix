{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.programs.papervim;
  toLua = lib.generators.toLua { };
  optionsInfo =
    pkgs.runCommand "options_info.json" { }
      "${lib.getExe cfg.package} -l <(echo 'io.stdout:write(vim.json.encode(vim.api.nvim_get_all_options_info()))') > $out"
    |> builtins.readFile
    |> builtins.unsafeDiscardStringContext
    |> builtins.fromJSON;
in
{
  options.programs.papervim =
    let
      options = lib.types.submodule {
        options = builtins.mapAttrs (
          name:
          {
            commalist,
            type,
            default,
            ...
          }:
          lib.mkOption {
            type = lib.types.either lib.types.luaInline (
              if commalist then
                lib.types.coercedTo
                  (lib.types.oneOf [
                    (lib.types.listOf lib.types.str)
                    (lib.types.attrsOf lib.types.str)
                  ])
                  (
                    value:
                    lib.concatStringsSep "," (
                      if builtins.typeOf value == "set" then
                        lib.mapAttrsToList (name: value: "${name}:${value}") value
                      else
                        value
                    )
                  )
                  lib.types.commas
              else
                {
                  boolean = lib.types.bool;
                  number = lib.types.number;
                  string = lib.types.str;
                }
                ."${type}"
            );
            inherit default;
          }
        ) optionsInfo;
      };
      plugin = lib.types.submodule (
        { name, config, ... }: {
          options = {
            package = lib.mkOption {
              type = lib.types.nullOr lib.types.package;
              default = pkgs.vimPlugins.${name};
            };
            settings = lib.mkOption {
              type = lib.types.nullOr lib.types.attrs;
              default = null;
            };
            main = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default =
                if (config.package != null) then
                  (
                    (config.package + /lua)
                    |> builtins.readDir
                    |> builtins.attrNames
                    |> builtins.head
                  )
                else
                  null;
            };
            config = lib.mkOption {
              type = lib.types.lines;
              default = lib.optionalString (config.settings != null) ''
                require ${toLua config.main} .setup ${toLua config.settings}
              '';
            };
            event = lib.mkOption {
              type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
              default = null;
            };
            optional = lib.mkOption {
              type = lib.types.bool;
              default = config.event != null;
            };
            compileFlags = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = cfg.compileFlags;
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

      defaultManPager = lib.mkOption {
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

      options = lib.mkOption {
        type = options;
        default = { };
      };

      initLua = lib.mkOption {
        type = lib.types.lines;
        default = "";
      };

      compileFlags = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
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
        |> lib.filterAttrs (_: { package, ... }: package != null)
        |> lib.mapAttrs' (
          _:
          {
            optional,
            compileFlags,
            package,
            ...
          }:
          {
            name = "${cfg.appName}/site/pack/nix/${if optional then "opt" else "start"}/${package.pname}";
            value.source =
              if compileFlags != null then
                package.overrideAttrs {
                  postInstall = ''
                    find $out -type f -name '*.lua' -exec ${lib.getExe luajit} ${compileFlags} {} {} \;
                  '';
                }
              else
                package;
          }
        );
    in
    lib.mkIf cfg.enable {
      assertions = lib.mapAttrsToList (name: { main, settings, ... }: {
        assertion = !(main == null && settings != null);
        message = "papervim plugin ${name}: 'main' must be a string when 'settings' is not null";
      }) cfg.plugins;
      home = {
        packages = [
          pkgs.neovim-unwrapped
          papervim
        ];
        sessionVariables = {
          EDITOR = lib.mkIf cfg.defaultEditor cfg.appName;
          VISUAL = lib.mkIf cfg.defaultEditor cfg.appName;
          MANPAGER = lib.mkIf cfg.defaultManPager "${cfg.appName} +Man!";
        };
      };
      xdg = {
        dataFile = plugins // {
          "${cfg.appName}/site/queries".source = treesitterQueries;
          "${cfg.appName}/site/parser".source = treesitterParsers;
        };
        configFile = {
          "${cfg.appName}/init.lua" =
            if cfg.compileFlags != null then
              { source = compile cfg.compileFlags (pkgs.writeText "init.lua" cfg.initLua); }
            else
              { text = cfg.initLua; };
        };
      };
      programs.papervim = {
        initLua =
          [
            (lib.mkBefore (builtins.readFile ./init.lua))
            ''
              vim.lsp.enable ${
                cfg.lsp
                |> lib.mapAttrsToList (name: lsp: if lsp.enable then name else null)
                |> builtins.filter builtins.isString
                |> toLua
              }
            ''
            (
              cfg.options
              |> lib.filterAttrs (name: value: value != optionsInfo."${name}".default)
              |> lib.mapAttrsToList (name: value: "vim.o.${name} = ${toLua value}")
            )
            (
              cfg.lsp
              |> lib.mapAttrsToList (
                name:
                {
                  config,
                  ...
                }:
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
                _:
                {
                  event,
                  package,
                  config,
                  ...
                }:
                let
                  load = lib.optionalString (package != null) "vim.cmd.packadd ${toLua package.pname}";
                in
                if event == null then
                  config
                else
                  ''
                    lazy(${toLua event}, function()
                      ${load}
                      ${config}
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
