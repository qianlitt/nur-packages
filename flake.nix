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
        nurPackages = import ./default.nix {
          pkgs = import nixpkgs {inherit system;};
        };
      in {
        legacyPackages = nurPackages;
        packages = nixpkgs.lib.filterAttrs (_: nixpkgs.lib.isDerivation) nurPackages;
      };

      flake = {
        nixosModules = import ./nixos-modules;
        # homeModules = import ./home-modules;
        # darwinModules = import ./darwin-modules;
        # flakeModules = import ./flake-modules;
      };
    };
}
