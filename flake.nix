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
      zen-browser,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      overlays = [
        apple-fonts.overlays.default
        millennium.overlays.default
        rust-overlay.overlays.default
        firefox-addons.overlays.default
        self.overlays.default
      ];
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
          packages = pkgs.lib.packagesFromDirectoryRecursive {
            callPackage = pkgs.lib.callPackageWith (pkgs // packages);
            directory = ./pkgs;
          };
        in
        builtins.mapAttrs (
          name: pkg: if builtins.hasAttr name inputs then pkg.override { src = inputs."${name}"; } else pkg
        ) packages;
      luarc.x86_64-linux =
        let
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            inherit overlays;
          };
        in
        pkgs.callPackage ./luarc.nix { };
      overlays.default = import ./overlay.nix inputs;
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
                nixpkgs = { inherit overlays; };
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
