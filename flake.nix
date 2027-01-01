{
  description = "My personal NUR repository";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs @ {
    flake-parts,
    nixpkgs,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = nixpkgs.lib.systems.flakeExposed;

      perSystem = {system, ...}: let
        pkgs = import nixpkgs {
          inherit system;
          # Keep direct builds available for the Rime data with unconfirmed redistribution terms.
          config.allowUnfreePredicate = package:
            builtins.elem (nixpkgs.lib.getName package) ["huma-rime" "huma-rime-rime-data"];
        };
        nurPackages = import ./default.nix {inherit pkgs;};
      in {
        legacyPackages = nurPackages;
        packages = nixpkgs.lib.filterAttrs (_: package:
          nixpkgs.lib.isDerivation package
          && nixpkgs.lib.meta.availableOn pkgs.stdenv.hostPlatform package)
        nurPackages;
      };

      flake = {
        nixosModules = import ./nixos-modules;
        overlays = import ./overlays;
        # homeModules = import ./home-modules;
        # darwinModules = import ./darwin-modules;
        # flakeModules = import ./flake-modules;
      };
    };
}
