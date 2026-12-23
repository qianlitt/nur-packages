{
  lib,
  stdenv,
  fetchurl,
  fetchNpmDeps,
  buildNpmPackage,
  nodejs_24,
  electron_44,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  zlib,
  jetbrains-mono,
  source-sans,
}: let
  pname = "learnharness";
  version = "0.9.3";

  sourceRoot = "${pname}-${version}";

  # Source archive.
  src = fetchurl {
    url = "https://github.com/amosblomqvist/learnharness/archive/refs/tags/v${version}.tar.gz";
    hash = "sha256-pW7en5Ct5zrZwHB8N0JnWWr/OOdOhTV1ndsRsgxosPc=";
  };

  # Each Core Plugin has an independent package-lock.json.
  # Therefore, each plugin requires its own npm dependency cache.
  pluginDeps = lib.mapAttrs (name: hash:
    fetchNpmDeps {
      name = "${pname}-${name}-npm-deps";
      inherit src hash;
      sourceRoot = "${sourceRoot}/plugins/${name}";
    }) {
    flashcards = "sha256-AGjSn0TFK8jx3VpgAROg9fjhZ7gT6CKBD6vr+FbZJKE=";
    coding-questions = "sha256-95Q9fjKMj4Whb2c17xOyFXgJc4rd/eYbA0ALEMHvr0E=";
    drawing-pad = "sha256-q0w82niZmMYY21blDGJNpov0Lq+SNAwBQbbzlGIvMuM=";
    rich-code-blocks = "sha256-gEwEhb25vbkUqsSOJKcgb5479wFNywDYa/gGDCtdCX8=";
    session-notes = "sha256-W4oppYORePRse7WtIrqWjE17CpvBDW0CyoluqXjavso=";
    ui-showcase = "sha256-5XamB3opQHjtcs5s52dYw2DDuxxugClZyJxrAQDCKnk=";
  };
in
  buildNpmPackage {
    inherit pname version src sourceRoot;

    # Root package-lock.json.
    npmDepsHash = "sha256-v5aAqfHuXEJKQApZJtFP59Z+5puOs1amR8IfL8pWGGQ=";

    nodejs = nodejs_24;

    nativeBuildInputs = [
      autoPatchelfHook
      makeWrapper
      copyDesktopItems
    ];

    buildInputs = [
      electron_44
      stdenv.cc.cc.lib
      zlib
    ];

    env = {
      NEXT_TELEMETRY_DISABLED = "1";

      # Electron is provided by nixpkgs.
      ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

      npm_config_audit = "false";
      npm_config_fund = "false";
    };

    # Replace next/font/google with next/font/local.
    postPatch = ''
      mkdir -p app/fonts

      # Install JetBrains Mono under the filename expected by Next.js.
      jetbrainsMonoFont="$(
        find ${jetbrains-mono}/share/fonts \
          -type f -iname '*.ttf' -print -quit
      )"

      if [ -z "$jetbrainsMonoFont" ]; then
        echo "JetBrains Mono TTF font not found" >&2
        exit 1
      fi

      install -Dm644 \
        "$jetbrainsMonoFont" \
        app/fonts/jetbrains-mono.ttf

      # Install Source Sans 3 under the filename expected by Next.js.
      sourceSansFont="$(
        find ${source-sans}/share/fonts \
          -type f -iname '*.ttf' -print -quit
      )"

      if [ -z "$sourceSansFont" ]; then
        echo "Source Sans 3 TTF font not found" >&2
        exit 1
      fi

      install -Dm644 \
        "$sourceSansFont" \
        app/fonts/source-sans-3.ttf

      # Replace next/font/google with next/font/local.
      substituteInPlace app/layout.tsx \
        --replace-fail \
          'import { JetBrains_Mono, Source_Sans_3 } from "next/font/google";' \
          'import localFont from "next/font/local";' \
        --replace-fail \
          'const ui = JetBrains_Mono({ subsets: ["latin"], variable: "--font-jetbrains" });' \
          'const ui = localFont({ src: "./fonts/jetbrains-mono.ttf", variable: "--font-jetbrains", weight: "100 800", style: "normal" });' \
        --replace-fail \
          'const prose = Source_Sans_3({ subsets: ["latin"], variable: "--font-sans3" });' \
          'const prose = localFont({ src: "./fonts/source-sans-3.ttf", variable: "--font-sans3", weight: "200 900", style: "normal" });'
    '';

    # Prepare independent Core Plugin dependencies.
    preBuild = ''
      (
        set -euo pipefail

        preparePlugin() {
          local name="$1"
          local cache="$TMPDIR/npm-cache-$name"
          local project="$PWD/plugins/$name"

          echo "Preparing plugin: $name"

          cp -a "$2" "$cache"

          # npm may update cache metadata during installation.
          chmod -R u+w "$cache"

          # Generate the local LearnHarness Plugin SDK.
          #
          # TypeScript plugins use:
          #   "learnharness-plugin-api": "file:.sdk"
          #
          # The SDK must exist before npm ci.
          #
          # The upstream sdk script invokes:
          #   node ../../scripts/build-plugin-types.mjs .sdk
          #
          # It generates the SDK directly into the plugin's .sdk directory.
          if node -e '
            const pkg = require(process.argv[1]);
            process.exit(pkg.scripts?.sdk ? 0 : 1);
          ' "$project/package.json"; then
            npm --prefix "$project" run sdk
          fi

          # Install from the prefetched npm cache.
          # No network access is required.
          npm --prefix "$project" ci \
            --offline \
            --cache "$cache" \
            --no-audit \
            --no-fund
        }

        ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: deps: "preparePlugin ${name} ${deps}") pluginDeps)}
      )
    '';

    postBuild = ''
      (
        set -euo pipefail

        node scripts/smoke-provider-runtime.mjs
        node scripts/build-server.mjs
        node scripts/smoke-server.mjs --isolated
      )
    '';

    installPhase = ''
      runHook preInstall

      app="$out/share/learnharness"
      server="$app/server/standalone"

      mkdir -p "$app/electron" "$app/server" "$out/bin"

      # Electron shell only.
      cp -a electron/. "$app/electron/"
      install -Dm644 package.json "$app/package.json"

      # Next.js standalone payload.
      # build-server.mjs has already curated this directory.
      cp -a .next/standalone "$server"

      # Preserve upstream Electron resource layout.
      substituteInPlace "$app/electron/main.cjs" \
        --replace-fail \
          'return path.join(process.resourcesPath, "server", "standalone", "server.js");' \
          'return process.env.LH_SERVER_ENTRY || path.join(process.resourcesPath, "server", "standalone", "server.js");'

      # Disable electron-updater in Nix-managed installations.
      substituteInPlace "$app/electron/main.cjs" \
        --replace-fail \
          'function setupAutoUpdater() {' \
          'function setupAutoUpdater() {
            if (process.env.LH_DISABLE_UPDATES === "1") {
              log("auto-update: disabled by Nix package");
              reportUpdateStatus("disabled");
              return;
            }'

      # Application icon.
      install -Dm644 \
        build/icon.png \
        "$out/share/icons/hicolor/512x512/apps/learnharness.png"

      # Desktop launcher.
      makeWrapper ${lib.getExe electron_44} \
        "$out/bin/learnharness" \
        --add-flags "$app" \
        --set LH_SERVER_ENTRY "$server/server.js" \
        --set LH_DISABLE_UPDATES "1"

      runHook postInstall
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "learnharness";
        desktopName = "LearnHarness";
        comment = "An agent harness for learning";
        exec = "learnharness";
        icon = "learnharness";
        categories = [
          "Education"
        ];
        terminal = false;
      })
    ];

    dontStrip = true;

    meta = {
      description = "An agent harness for learning";
      homepage = "https://github.com/amosblomqvist/learnharness";
      changelog = "https://github.com/amosblomqvist/learnharness/releases/tag/v${version}";

      license = lib.licenses.agpl3Only;

      platforms = [
        "x86_64-linux"
      ];

      mainProgram = "learnharness";
    };
  }
