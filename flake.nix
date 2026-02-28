{
  description = "fetch2epub";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    custompkgs.url = "github:arekisannda/nixos-packages";
    custompkgs.inputs.nixpkgs.follows = "nixpkgs";

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      perSystem =
        {
          system,
          pkgs,
          inputs',
          ...
        }:
        let
          custompkgs = inputs'.custompkgs.packages;

          rust = (
            inputs.fenix.packages.${system}.fromToolchainName {
              name = "1.93.1";
              sha256 = "sha256-SBKjxhC6zHTu0SyJwxLlQHItzMzYZ71VCWQC2hOzpRY=";
            }
          );

          getPackages =
            pkgs: with pkgs; [
              custompkgs.action-languageserver
              custompkgs.rass
              act

              rust.defaultToolchain
              pkgs.rust-analyzer
              yaml-language-server
            ];
        in
        {
          _module.args.pkgs = import inputs.nixpkgs { inherit system; };

          devShells.default = pkgs.mkShell {
            name = "devshell";
            buildInputs = getPackages pkgs;

            DEV_SHELL = "epub";
            RUST_SRC_PATH = "${rust.rust-src}/lib/rustlib/src/rust/library";

            shellHook = "";
          };

          devShells.fhs =
            (pkgs.buildFHSEnv {
              name = "FHS";
              targetPkgs = pkgs: (getPackages pkgs);
            }).env;
        };

      imports = [ ];
    };
}
