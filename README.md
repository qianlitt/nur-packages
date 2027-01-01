# nur-packages

[![Build and populate cache](https://github.com/qianlitt/nur-packages/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/qianlitt/nur-packages/actions/workflows/build.yml)
[![Cachix](https://img.shields.io/badge/Cachix-qianlitt-blue)](https://qianlitt.cachix.org)

This is qianlitt's personal collection of Nix packages and overlays for use as a flake or with the [Nix User Repository (NUR)](https://github.com/nix-community/NUR).

## Packages

| Package                                                 | Description                                                                                  |
| ------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| [`aria-conf`](./pkgs/aria-conf/default.nix)             | Configuration files and scripts for aria2                                                    |
| [`creamlinux`](./pkgs/creamlinux/default.nix)           | Desktop installer for CreamLinux, available only on `x86_64-linux`                           |
| [`huma-rime`](./pkgs/huma-rime/default.nix)             | Huma (Tiger) Rime files. With NUR, allow `huma-rime` via `allowUnfreePredicate`.             |
| [`learnharness`](./pkgs/learnharness/default.nix)       | LearnHarness learning app, available only on `x86_64-linux`                                  |
| [`rime-data-tiger`](./pkgs/rime-data-tiger/default.nix) | Huma files in `share/rime-data`. With NUR, allow both `huma-rime` and `huma-rime-rime-data`. |
| [`ww-manager`](./pkgs/ww-manager/default.nix)           | Command-line manager for Wuthering Waves (`ww`)                                              |

## Overlays

| Overlay                                   | Description                                                                                                                                                                                                                        |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`fcitx5`](./overlays/fcitx5/default.nix) | Provides only the Rime Ice (雾凇拼音) and Huma (虎码) data for `fcitx5-rime`. Configure Rime’s `schema_list` yourself to enable the schemas you want. Allow both `huma-rime` and `huma-rime-rime-data` via `allowUnfreePredicate`. |

## Usage

Replace `<package>` and `<overlay>` with names from the [Packages](#packages) and [Overlays](#overlays) tables. When using packages through NUR or enabling overlays, allow any unfree packages listed in the tables above.

### Command line

With flakes enabled, build a package or run it if it provides an executable.

```sh
nix build 'github:qianlitt/nur-packages#<package>'
nix run 'github:qianlitt/nur-packages#<package>'
```

### NixOS and Home Manager

Choose one of the two inputs below and add it to your `flake.nix`. Pass `inputs` to NixOS modules via `specialArgs`. For standalone Home Manager, use `extraSpecialArgs` and replace `environment.systemPackages` with `home.packages`.

#### Option 1. Use this repository directly

```nix
inputs.nur-qianlitt = {
  url = "github:qianlitt/nur-packages";
  inputs.nixpkgs.follows = "nixpkgs"; # Optional. Reuse your flake's nixpkgs input.
};
```

##### Packages

```nix
{ inputs, pkgs, ... }:
let
  nurPackages = inputs.nur-qianlitt.packages.${pkgs.stdenv.hostPlatform.system};
in {
  environment.systemPackages = [ nurPackages."<package>" ];
}
```

##### Overlays

```nix
{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.nur-qianlitt.overlays."<overlay>" ];
}
```

#### Option 2. Use nix-community/NUR

> [!WARNING]
> This option will only work after [nix-community/NUR#1321](https://github.com/nix-community/NUR/pull/1321) is merged. Once it lands, make sure your flake pins a NUR revision that includes `qianlitt`.

```nix
inputs.nur = {
  url = "github:nix-community/NUR";
  inputs.nixpkgs.follows = "nixpkgs"; # Optional. Reuse your flake's nixpkgs input.
};
```

##### Packages

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.nur.overlays.default ];
  environment.systemPackages = [ pkgs.nur.repos.qianlitt."<package>" ];
}
```

##### Overlays

You can enable a named overlay without adding `inputs.nur.overlays.default`.

```nix
{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.nur.repos.qianlitt.overlays."<overlay>" ];
}
```

## Binary cache

GitHub Actions uploads eligible free software packages to [qianlitt Cachix](https://qianlitt.cachix.org). To enable the cache, run the following command with the Cachix CLI installed.

```sh
cachix use qianlitt
```

On NixOS, you can also enable the cache by adding its URL and public signing key to your system configuration.

```nix
{
  nix.settings = {
    extra-substituters = [ "https://qianlitt.cachix.org" ];
    extra-trusted-public-keys = [
      "qianlitt.cachix.org-1:G0h5yZ+9LSckjf4wRs2CsJx6uh/ERLghN4HYi8jIgxA="
    ];
  };
}
```

## License

The packaging code in this repository is licensed under the [MIT License](./LICENSE). For each package's license, see its `meta.license` attribute.
