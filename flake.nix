{
  description = "Interaction Trees: representing recursive and impure programs in Rocq";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    let
      # Nixpkgs does not package coinduction for Rocq 9.3.
      # TODO: drop this when nixpkgs provides it
      overlay = final: prev: {
        rocqPackages_9_3 = prev.rocqPackages_9_3.overrideScope (rself: rsuper: {
          coinduction = rself.mkRocqDerivation {
            pname = "coinduction";
            owner = "damien-pous";
            defaultVersion = "1.22";
            release."1.22".hash = "sha256-ndGFgtFtqlfVpddyQDT9zSem218uJTqlLqI1wP38LSg=";
            releaseRev = v: "v${v}";
            mlPlugin = true;
            propagatedBuildInputs = with rself; [ stdlib rocq-elpi ];
            meta = {
              description = "Library for doing proofs by (enhanced) coinduction";
              license = final.lib.licenses.lgpl3Plus;
            };
          };
        });
      };
    in
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ overlay ];
        };
        rocqPkgs = pkgs.rocqPackages_9_3;
        rocq = rocqPkgs.rocq-core;
        version = "dev";

        release = pkgs.callPackage ./release.nix { inherit rocqPkgs version; };
      in {
        packages = {
          default = release.itree;
          # coinduction provided until this version is part of nixpkgs
          inherit (release) itree itree-extra coinduction;
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [ release.itree release.itree-extra ];
          packages = with rocq.ocamlPackages; [ dune_3 ocaml findlib ];
        };
      });
}
