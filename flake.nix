{
  description = "A Qt 6 C++ Application (MyApp)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            cmake
            ninja
            gcc
            clang
            qt6.qtbase
            qt6.qtdeclarative
          ];

          shellHook = ''
            export QT_PREFIX_PATH=${pkgs.qt6.qtbase}
          '';
        };

        packages.default = pkgs.stdenv.mkDerivation {
          pname = "myapp";
          version = "0.1";

          src = ./.;

          nativeBuildInputs = with pkgs; [
            cmake
            ninja
            qt6.wrapQtAppsHook
          ];

          buildInputs = with pkgs; [
            qt6.qtbase
            qt6.qtdeclarative
          ];
        };
      }
    );
}
