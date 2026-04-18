{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    zmk-nix = {
      url = "github:lilyinstarlight/zmk-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zmk-nix }: let
    forAllSystems = nixpkgs.lib.genAttrs (nixpkgs.lib.attrNames zmk-nix.packages);
  in {
    packages = forAllSystems (system: rec {
      default = firmware;

      firmware = zmk-nix.legacyPackages.${system}.buildSplitKeyboard {
        name = "firmware";

        src = nixpkgs.lib.sourceFilesBySuffices self [ ".conf" ".keymap" ".dtsi" ".yml" ".shield" ".overlay" ".defconfig" ];

        board = "nice_nano@2.0.0";
        shield = "sofle_%PART%";
        zephyrDepsHash = "sha256-weyZK5WWoqbG59n5jTVBb8u4+RUsKxf0Rnl5H3g53EQ=";

        meta = {
          description = "sofle58-rgb-cirque-spi";
          license = nixpkgs.lib.licenses.mit;
          platforms = nixpkgs.lib.platforms.all;
        };
      };

      flash = zmk-nix.packages.${system}.flash.override { inherit firmware; };
      inherit (zmk-nix.packages.${system}) update;
    });

    devShells = forAllSystems (system: {
      inherit (zmk-nix.devShells.${system}) default;
    });
  };
}
