# Adapted from the upstream Nix expression, distributed under the MIT license.
{
  lib,
  rustPackages,
  rustPackages_1_100 ? rustPackages,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  fontconfig,
  freetype,
  expat,
  zlib,
  libxkbcommon,
  libx11,
  libxcb,
  wayland,
  vulkan-loader,
  libGL,
}: let
  # GPUI uses std::mem::DropGuard, stabilized in Rust 1.100.
  rustPlatform =
    (
      if lib.versionAtLeast rustPackages.rustc.version "1.100"
      then rustPackages
      else rustPackages_1_100
    ).rustPlatform;

  # Keep this revision in sync with packaging/piece-native.rev.
  pieceNative = fetchFromGitHub {
    owner = "smol-org";
    repo = "piece-native";
    rev = "37809d8fdc976a0067aa3eac77961e5b3db86eb0";
    hash = "sha256-cfmkkbo4uZCR2C2tcNPQ4dWWeawE/xdVcV80rD58rLU=";
  };

  # GPUI loads these libraries at runtime.
  runtimeLibs = [
    vulkan-loader
    wayland
    libGL
    libxkbcommon
    libx11
    libxcb
  ];
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "creamlinux-installer";
    version = "2.0.0";

    src = fetchFromGitHub {
      owner = "Novattz";
      repo = "creamlinux-installer";
      tag = "v${finalAttrs.version}";
      hash = "sha256-dtp+APQrzWVfUW6FbcCjWGR5kcDpKsNiPTf+7klW1B4=";
    };

    cargoLock = {
      lockFile = ./Cargo.lock;
      outputHashes."gpui-0.3.0" = "sha256-4+J+AABVsrHPnFLHQGAZnw3zf0Nl33dleg3TVSKQMxc=";
    };

    # Use the public icon set and the sibling path expected by Cargo.
    postPatch = ''
      mkdir -p ../placeholder
      cp -r ${pieceNative} ../placeholder/piece-native
      substituteInPlace Cargo.toml --replace-fail ', features = ["pro-icons"]' ""
    '';

    nativeBuildInputs = [pkg-config];
    buildInputs =
      [
        aws-lc
        fontconfig
        freetype
        expat
        zlib
      ]
      ++ runtimeLibs;

    postInstall = ''
      install -Dm644 packaging/dev.tickbase.creamlinux.desktop -t "$out/share/applications"
      install -Dm644 packaging/creamlinux.png "$out/share/icons/hicolor/256x256/apps/creamlinux.png"
    '';

    postFixup = ''
      patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} "$out/bin/creamlinux"
    '';

    meta = {
      description = "Linux desktop installer for creamlinux";
      homepage = "https://github.com/Novattz/creamlinux-installer";
      changelog = "https://github.com/Novattz/creamlinux-installer/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.mit;
      mainProgram = "creamlinux";
      platforms = ["x86_64-linux"];
    };
  })
