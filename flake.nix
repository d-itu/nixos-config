{
  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    millennium = {
      url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wl-send-key = {
      url = "github:d-itu/wl-send-key";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
      };
    };
    snowflake-plymouth = {
      url = "github:d-itu/flake-plymouth";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    papervim = {
      url = "git+file:///home/kamiduki/repo/lua/papervim?rev=ea3962dfb4acf3dcc64ee5f5dc5c4fe0db5101c4";
      flake = false;
    };
    pi-web-access = {
      url = "github:nicobailon/pi-web-access?rev=d47dc040552505e3b135d0136a0b15eaf4bdba52";
      flake = false;
    };
    remote_pi = {
      url = "github:jacobaraujo7/remote_pi";
      flake = false;
    };
    millennium-material-theme = {
      url = "github:kuska1/Material-Theme";
      flake = false;
    };
    sometimes = {
      url = "github:d-itu/sometimes";
      flake = false;
    };
    drift = {
      url = "github:socatlolmeow/drift";
      flake = false;
    };
    noctalia-official-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      sops-nix,
      apple-fonts,
      millennium,
      rust-overlay,
      firefox-addons,
      spicetify-nix,
      wl-send-key,
      zen-browser,
      papervim,
      noctalia-official-plugins,
      millennium-material-theme,
      pi-web-access,
      sometimes,
      drift,
      remote_pi,
      snowflake-plymouth,
      ...
    }:
    let
      lib = nixpkgs.lib;
      mkModules =
        dir:
        builtins.readDir dir
        |> lib.mapAttrs' (
          name: type: {
            name = (if type == "directory" then lib.id else lib.removeSuffix ".nix") name;
            value = dir + /${name};
          }
        );
    in
    {
      packages.x86_64-linux =
        let
          pkgs = import nixpkgs { system = "x86_64-linux"; };
          callPackage = pkgs.lib.callPackageWith (pkgs // packages);
          packages = {
            millennium-material-theme = callPackage ./pkgs/millennium-material-theme.nix {
              src = millennium-material-theme;
            };
            pi-web-access = callPackage ./pkgs/pi-web-access.nix { src = pi-web-access; };
            pi-apply-patch = callPackage ./pkgs/pi-apply-patch.nix { };
            pi-formula = callPackage ./pkgs/pi-formula.nix { };
            pi-math = callPackage ./pkgs/pi-math.nix { };
            pi-subagents = callPackage ./pkgs/pi-subagents.nix { };
            qogir-cursors = callPackage ./pkgs/qogir-cursors.nix { };
            sometimes = callPackage ./pkgs/sometimes.nix { src = sometimes; };
            drift = callPackage ./pkgs/drift.nix { src = drift; };
            bunModules = callPackage ./pkgs/bunModules.nix { };
            mkNoctaliaPlugin = callPackage ./pkgs/mkNoctaliaPlugin.nix { };
            remote_pi-extension = callPackage ./pkgs/remote_pi-extension.nix {
              src = "${remote_pi}/pi-extension";
            };
            cockpit_server = callPackage ./pkgs/cockpit_server.nix { src = remote_pi; };
            anaki = callPackage ./pkgs/anaki.nix { };
            vera20k-unwrapped = callPackage ./pkgs/vera20k-unwrapped.nix { };
            vera20k = callPackage ./pkgs/vera20k.nix { };
            indentify-nvim = callPackage ./pkgs/indentify-nvim.nix { };
            papervim = callPackage ./pkgs/papervim.nix { };
          };
        in
        packages;
      overlays.default =
        prev: final:
        let
          localPackages = self.packages.${prev.stdenv.hostPlatform.system};
          rustToolchain = prev.rust-bin.selectLatestNightlyWith (
            toolchain:
            toolchain.default.override {
              extensions = [
                "rust-src"
                "rust-analyzer"
              ];
            }
          );
          rustPlatform = prev.makeRustPlatform {
            cargo = rustToolchain;
            rustc = rustToolchain;
          };
          rustAttrs =
            attrs:
            let
              appDeps = rustPlatform.importCargoLock (
                attrs.cargoLock or { lockFile = "${attrs.src}/Cargo.lock"; }
              );
              stdDeps = rustPlatform.importCargoLock {
                lockFile = "${rustToolchain}/lib/rustlib/src/rust/library/Cargo.lock";
              };
            in
            {
              doCheck = false;
              cargoDeps = prev.runCommand "cargo-vendor-dir" { } ''
                mkdir -p "$out"
                cp -rs ${appDeps}/. "$out"
                for crate in ${stdDeps}/*/; do
                  ln -sfn "$crate" "$out/$(basename "$crate")"
                done
              '';
              CARGO_PROFILE_RELEASE_LTO = "fat";
              CARGO_PROFILE_RELEASE_CODEGEN_UNITS = 1;
              CARGO_PROFILE_RELEASE_PANIC = "abort";
              RUSTFLAGS = [
                "-Zshare-generics=y"
                "-Zunstable-options"
                "-Cpanic=immediate-abort"
              ];
              cargoBuildFlags = (attrs.cargoBuildFlags or [ ]) ++ [
                "-Zbuild-std=core,std,alloc,panic_abort"
                "-Zbuild-std-features="
              ];
            };
          rustPkg = pkg: (pkg.override { inherit rustPlatform; }).overrideAttrs rustAttrs;
        in
        {
          lib = final.lib // home-manager.lib;
          spicetify = spicetify-nix.legacyPackages.${prev.stdenv.hostPlatform.system};
          wl-send-key = wl-send-key.packages.${prev.stdenv.hostPlatform.system}.default;
          snowflake-plymouth = snowflake-plymouth.packages.${prev.stdenv.hostPlatform.system}.default;
          inherit rustToolchain;
          sometimes = rustPkg localPackages.sometimes;
          vera20k = localPackages.vera20k.override {
            vera20k-unwrapped = rustPkg localPackages.vera20k-unwrapped;
          };
          lua-format = rustPkg final.lua-format;
          blink-cmp-fuzzy = rustPkg final.blink-cmp-fuzzy;
          drift-player = localPackages.drift;
          inherit (localPackages) qogir-cursors millennium-material-theme papervim;
          cockpit_server = localPackages.cockpit_server.override { anaki = rustPkg localPackages.anaki; };
          vimPlugins = lib.recursiveUpdate final.vimPlugins {
            papervim = final.vimUtils.buildVimPlugin {
              pname = "papervim";
              version = "0.1.0";
              doCheck = false;
              src = papervim;
            };
            blink-cmp = (final.vimPlugins.blink-cmp.override { inherit rustPlatform; }).overrideAttrs (attrs: {
              passthru = attrs.passthru // {
                blink-fuzzy-lib = attrs.passthru.blink-fuzzy-lib.overrideAttrs rustAttrs;
              };
            });
            nvim-treesitter.parsers = {
              nisba = final.neovimUtils.grammarToPlugin (
                final.tree-sitter.buildGrammar rec {
                  language = "nisba";
                  version = "0.1.0";
                  src = final.fetchFromGitHub {
                    owner = "nisba-dev";
                    repo = "tree-sitter-nisba";
                    rev = "d156511baca5d6b55f224b57910470736b9e9d70";
                    hash = "sha256-/q793gAqWKrU7VSzIbFlNsKXT1fhoNr7czqefPWHIss=";
                  };
                  generate = true;
                  installQueries = false;
                  passthru.associatedQuery = final.runCommand "queries-plugin" { } ''
                    mkdir -p $out
                    cp -r ${src}/nvim/queries $out
                  '';
                }
              );
              wgsl = final.neovimUtils.grammarToPlugin (
                final.tree-sitter.buildGrammar rec {
                  language = "wgsl";
                  version = "0.1.0";
                  src = final.fetchFromGitHub {
                    owner = "d-itu";
                    repo = "tree-sitter-wgsl";
                    rev = "d4cd4083364036a4067a94da8522055c1ce6eb5f";
                    hash = "sha256-jhHlbzaJnCpnBf5ua06GNOF9bknMTyUhdIisT/xQa54=";
                  };
                  generate = true;
                  installQueries = false;
                  passthru.associatedQuery = final.runCommand "queries-plugin" { } ''
                    mkdir -p $out
                    cp -r ${src}/nvim/queries $out
                  '';
                }
              );

            };
            inherit (localPackages) indentify-nvim;
          };
          piPlugins = {
            inherit (localPackages)
              pi-web-access
              pi-apply-patch
              pi-formula
              pi-math
              pi-subagents
              ;
            remote_pi = localPackages.remote_pi-extension;
          };
          noctaliaPlugins =
            map
              (name: {
                inherit name;
                value = localPackages.mkNoctaliaPlugin {
                  pluginName = name;
                  src = "${noctalia-official-plugins}/${name}";
                };
              })
              [
                "lyrics"
                "wallhaven"
              ]
            |> builtins.listToAttrs;
        };
      nixosModules = mkModules ./nixos;
      homeModules = mkModules ./hm;
      nixosConfigurations =
        builtins.readDir ./hosts
        |> builtins.mapAttrs (
          host: _:
          lib.nixosSystem {
            modules = [
              home-manager.nixosModules.home-manager
              sops-nix.nixosModules.sops
              {
                nixpkgs.overlays = [
                  apple-fonts.overlays.default
                  millennium.overlays.default
                  rust-overlay.overlays.default
                  firefox-addons.overlays.default
                  self.overlays.default
                ];
                home-manager.sharedModules = [
                  zen-browser.homeModules.twilight
                  spicetify-nix.homeManagerModules.spicetify
                  sops-nix.homeManagerModules.sops
                ]
                ++ builtins.attrValues self.homeModules;
                networking.hostName = lib.mkDefault host;
              }
              ./hosts/${host}
            ]
            ++ builtins.attrValues self.nixosModules;
          }
        );
    };
}
