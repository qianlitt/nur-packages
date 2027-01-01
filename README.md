# nur-packages

[![Build and populate cache](https://github.com/qianlitt/nur-packages/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/qianlitt/nur-packages/actions/workflows/build.yml)
[![Cachix](https://img.shields.io/badge/Cachix-qianlitt-blue)](https://qianlitt.cachix.org)

This is qianlitt's personal collection of Nix packages, available as a flake and through the [Nix User Repository (NUR)](https://github.com/nix-community/NUR).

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

### Command line

With flakes enabled, run `ww-manager` directly to see its help output, or build it and run the local binary.

```sh
nix run github:qianlitt/nur-packages#ww-manager -- --help

nix build github:qianlitt/nur-packages#ww-manager
./result/bin/ww --help
```

### NixOS and Home Manager

Add this input at the top level of your `flake.nix`.

```nix
inputs.nur-packages.url = "github:qianlitt/nur-packages";
```

If you pass `inputs` to NixOS modules via `specialArgs`, you can install `ww-manager` system-wide with this module.

```nix
{ inputs, pkgs, ... }:
let
  packages = inputs.nur-packages.packages.${pkgs.stdenv.hostPlatform.system};
in {
  environment.systemPackages = [ packages.ww-manager ];
}
```

For Home Manager, pass `inputs` via `extraSpecialArgs` and replace `environment.systemPackages` with `home.packages` in the example above.

### NUR

If you use the NUR overlay and your NUR revision includes `qianlitt`, you can refer to the package as `pkgs.nur.repos.qianlitt.ww-manager`.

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
