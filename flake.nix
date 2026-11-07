{
  description = "pluginSystems — a Qt 6 application built with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    async_nats.url = "github:med-ayssar/async_nats";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      async_nats,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        # overlays.default builds Boost 1.90 with Cobalt. nixpkgs ships the
        # headers and no libboost_cobalt.
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ async_nats.overlays.default ];
        };
        lib = pkgs.lib;
        qt = pkgs.qt6;
        # Qt in nixpkgs is built against the SDK version, which is newer than
        # the default deployment target. Match it so the link is consistent.
        isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

        qtDeps =
          [
            qt.qtbase
            qt.qtdeclarative
            qt.qtquick3d
            qt.qtsvg
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            qt.qtwayland
          ];

        natsDeps = [
          pkgs.boost190
          pkgs.spdlog
          pkgs.openssl
          pkgs.libnats-c
        ];

        # Keep generated and machine-local trees out of the Nix build sandbox.
        src = lib.cleanSourceWith {
          src = ./.;
          filter =
            path: type:
            let
              base = baseNameOf path;
            in
            lib.cleanSourceFilter path type
            && !(builtins.elem base [
              "build"
              ".cache"
              ".qtcreator"
              ".direnv"
              "compile_commands.json"
            ]);
        };

        package = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "pluginSystems";
          version = "0.1.0";
          inherit src;

          nativeBuildInputs = [
            pkgs.cmake
            pkgs.ninja
            qt.wrapQtAppsHook
          ]
          # Clang's module scanner does not see the wrapper's headers unless
          # it is the wrapped clang-scan-deps from clang-tools. Linux builds
          # use GCC, which scans modules itself.
          ++ lib.optionals pkgs.stdenv.cc.isClang [
            pkgs.clang-tools
          ];

          buildInputs = qtDeps ++ natsDeps;

          cmakeFlags = [
            "-DASYNC_NATS_SOURCE_DIR=${async_nats.outPath}"
            "-DASYNC_NATS_WITH_MAIN=OFF"
          ]
          ++ lib.optionals isDarwin [
            "-DCMAKE_OSX_DEPLOYMENT_TARGET=${pkgs.stdenv.hostPlatform.darwinSdkVersion}"
          ];

          # wrapQtAppsHook's bundle scan segfaults in bash while classifying
          # Mach-O files inside the .app. Wrap the one executable ourselves.
          # dontWrapQtApps is set below, and only on Darwin.
          postInstall = lib.optionalString isDarwin ''
            mkdir -p "$out/bin"
            makeQtWrapper \
              "$out/${finalAttrs.pname}.app/Contents/MacOS/${finalAttrs.pname}" \
              "$out/bin/${finalAttrs.pname}"
          '';

          meta = {
            description = "pluginSystems Qt 6 application";
            mainProgram = "pluginSystems";
            platforms = lib.platforms.linux ++ lib.platforms.darwin;
          };
        }
        // lib.optionalAttrs isDarwin { dontWrapQtApps = true; }
        );
      in
      {
        packages.default = package;

        checks.default = package;

        apps.default = {
          type = "app";
          program = "${package}/bin/pluginSystems";
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [ package ];
          packages = [
            pkgs.cmake
            pkgs.ninja
            pkgs.clang-tools
          ];

          shellHook = ''
            export CXX=${pkgs.stdenv.cc}/bin/${if pkgs.stdenv.cc.isClang then "clang++" else "g++"}
            export ASYNC_NATS_SOURCE_DIR=${async_nats.outPath}
            ${lib.optionalString isDarwin ''
              export MACOSX_DEPLOYMENT_TARGET=${pkgs.stdenv.hostPlatform.darwinSdkVersion}
            ''}
            # wrapQtAppsHook records plugin/QML paths in qtWrapperArgs for
            # installed apps. Unfold them into this shell so a locally built
            # binary can load Qt plugins and QML modules.
            if [[ -n ''${qtWrapperArgs+x} ]]; then
              set -- "''${qtWrapperArgs[@]}"
              while [[ $# -gt 0 ]]; do
                case "$1" in
                  --prefix)
                    _var="$2"
                    _sep="$3"
                    _val="$4"
                    if [[ -n ''${!_var-} ]]; then
                      export "$_var=''${_val}''${_sep}''${!_var}"
                    else
                      export "$_var=$_val"
                    fi
                    shift 4
                    ;;
                  --set)
                    export "$2=$3"
                    shift 3
                    ;;
                  *)
                    shift
                    ;;
                esac
              done
              unset _var _sep _val
            fi
            # Neovim reads CLANGD and CXX. Source after PATH is the Nix shell.
            source ${./env/main.sh}
          '';
        };
      }
    );
}
