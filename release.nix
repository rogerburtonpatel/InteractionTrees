{ lib,
  version ? null,
  rocqPkgs,
  ... }:

let
  # rocqPkgs.coinduction is provided by the overlay in flake.nix.
  inherit (rocqPkgs) coinduction;

  itree = rocqPkgs.mkRocqDerivation {
    pname = "itree";
    owner = "DeepSpec";
    inherit version;

    useDune = true;
    opam-name = "rocq-itree";

    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [ ./dune-project ./rocq-itree.opam ./theories ];
    };

    propagatedBuildInputs = with rocqPkgs; [ stdlib ExtLib coinduction ];

    meta = {
      description = "Library for representing recursive and impure programs with equational reasoning";
      license = lib.licenses.mit;
    };
  };

  itree-extra = rocqPkgs.mkRocqDerivation {
    pname = "itree-extra";
    owner = "DeepSpec";
    inherit version;

    useDune = true;
    opam-name = "rocq-itree-extra";

    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [ ./dune-project ./rocq-itree-extra.opam ./extra ];
    };

    propagatedBuildInputs = with rocqPkgs; [ stdlib ExtLib coinduction itree ];

    meta = {
      description = "Extensions to rocq-itree";
      license = lib.licenses.mit;
    };
  };
in
{
  inherit coinduction itree itree-extra;
}
