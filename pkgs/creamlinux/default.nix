# Adapted from the upstream Nix expression, distributed under the MIT license.
{
  cargo-tauri,
  writeShellScriptBin,
  stdenv,
  patchelf,
  rustPlatform,
  fetchNpmDeps,
  fetchFromGitHub,
  nodejs,
  npmHooks,
  pkg-config,
  lib,
  wrapGAppsHook4,
  glib-networking,
  openssl,
  webkitgtk_4_1,
}: let
  cargoRoot = "src-tauri";
  src = fetchFromGitHub {
    owner = "Novattz";
    repo = "creamlinux-installer";
    tag = "v1.8.0";
    hash = "sha256-78NexMKBlJltCGb1qDK4B2kYNMdVAWNxgSUDnNjOJhM=";
  };

  patchSassEmbedded = writeShellScriptBin "patch-sass-embedded" ''
    NIX_LD="$(cat ${stdenv.cc}/nix-support/dynamic-linker)"
    for dart_bin in node_modules/sass-embedded-linux-*/dart-sass/src/dart; do
      if [ -f "$dart_bin" ]; then
        ${patchelf}/bin/patchelf --set-interpreter "$NIX_LD" "$dart_bin"
      fi
    done
  '';
in
  rustPlatform.buildRustPackage {
    pname = "creamlinux-installer";
    version = "1.8.0-unstable-2026-10-30";
    inherit src;

    # Keep this in sync with src-tauri/Cargo.lock from the pinned release.
    cargoLock.lockFile = ./Cargo.lock;

    npmDeps = fetchNpmDeps {
      inherit src;
      hash = "sha256-enRmKLvesMUvkhWis6igskpZtu3Xp6b26xNH2DAmXVw=";
    };

    nativeBuildInputs =
      [
        cargo-tauri.hook
        nodejs
        npmHooks.npmConfigHook
        pkg-config
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        wrapGAppsHook4
      ];

    buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
      glib-networking
      openssl
      webkitgtk_4_1
    ];

    inherit cargoRoot;

    buildAndTestSubdir = cargoRoot;

    postPatch = ''
      substituteInPlace src-tauri/tauri.conf.json \
        --replace-fail '"createUpdaterArtifacts": true' '"createUpdaterArtifacts": false'
    '';

    preBuild = ''
      ${patchSassEmbedded}/bin/patch-sass-embedded
    '';

    env.NO_STRIP = true;

    meta = {
      description = "Linux desktop installer for creamlinux";
      homepage = "https://github.com/Novattz/creamlinux-installer";
      license = lib.licenses.mit;
      mainProgram = "creamlinux";
      platforms = ["x86_64-linux"];
    };
  }
