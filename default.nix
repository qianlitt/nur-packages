# This file describes your repository contents.
# It should return a set of nix derivations
# and optionally the special attributes `lib`, `overlays`,
# `nixosModules`, `homeModules`, `darwinModules` and `flakeModules`.
# It should NOT import <nixpkgs>. Instead, you should take pkgs as an argument.
# Having pkgs default to <nixpkgs> is fine though, and it lets you use short
# commands such as:
#     nix-build -A mypackage
{pkgs ? import <nixpkgs> {}}: let
  huma-rime = pkgs.callPackage ./pkgs/huma-rime {};
in {
  # The `lib`, `overlays`, `nixosModules`, `homeModules`,
  # `darwinModules` and `flakeModules` names are special
  lib = import ./lib {inherit pkgs;}; # functions
  nixosModules = import ./nixos-modules; # NixOS modules
  # homeModules = { }; # Home Manager modules
  # darwinModules = { }; # nix-darwin modules
  # flakeModules = { }; # flake-parts modules
  overlays = import ./overlays; # nixpkgs overlays

  aria-conf = pkgs.callPackage ./pkgs/aria-conf {};
  creamlinux = pkgs.callPackage ./pkgs/creamlinux {};
  example-package = pkgs.callPackage ./pkgs/example-package {};
  inherit huma-rime;
  learnharness = pkgs.callPackage ./pkgs/learnharness {};
  rime-data-tiger = pkgs.callPackage ./pkgs/rime-data-tiger {inherit huma-rime;};
  rose-pine-cursor = pkgs.callPackage ./pkgs/rose-pine-cursor {};
  ww-manager = pkgs.callPackage ./pkgs/ww-manager {};
  # some-qt5-package = pkgs.libsForQt5.callPackage ./pkgs/some-qt5-package { };
  # ...
}
