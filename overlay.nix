{
  self,
  nixpkgs,
  home-manager,
  spicetify-nix,
  wl-send-key,
  noctalia-official-plugins,
  snowflake-plymouth,
  ...
}:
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
  drift-player = localPackages.drift;
  inherit (localPackages)
    qogir-cursors
    millennium-material-theme
    papervim
    buildNoctaliaPlugin
    ob-freie
    ;
  vimPlugins = nixpkgs.lib.recursiveUpdate final.vimPlugins {
    blink-cmp = (final.vimPlugins.blink-cmp.override { inherit rustPlatform; }).overrideAttrs (attrs: {
      passthru = attrs.passthru // {
        blink-fuzzy-lib = attrs.passthru.blink-fuzzy-lib.overrideAttrs rustAttrs;
      };
    });
    nvim-treesitter.parsers = with localPackages; {
      nisba = final.neovimUtils.grammarToPlugin tree-sitter-nisba;
      wgsl = final.neovimUtils.grammarToPlugin tree-sitter-wgsl;
    };
    inherit (localPackages)
      indentify-nvim
      papervim-session
      papervim-ui
      papervim-picker
      papervim-theme
      ;
  };
  piPlugins = {
    inherit (localPackages)
      pi-web-access
      pi-apply-patch
      pi-formula
      pi-math
      pi-subagents
      ;
  };
  noctaliaPlugins =
    nixpkgs.lib.genAttrs
      [
        "lyrics"
        "wallhaven"
      ]
      (
        name:
        localPackages.buildNoctaliaPlugin {
          pname = name;
          src = "${noctalia-official-plugins}/${name}";
        }
      )
    // {
      steam-launcher = localPackages.noctalia-steam-launcher;
    };
}
