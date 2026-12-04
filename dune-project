(lang dune 3.21)
(using rocq 0.11)
(name rocq-itree)
(version dev)
(maintainers "Li-yao Xia <lysxia@gmail.com>")
(source (github DeepSpec/InteractionTrees))
(license MIT)

(package
  (name rocq-itree)
  (synopsis "Library for representing recursive and impure programs with equational reasoning")
  (depends
    (rocq-core (>= 9.1))
    (rocq-stdlib (>= 9.1))
    (coq-ext-lib (>= 0.11.1))
    (rocq-coinduction (>= 1.22)))
  (tags ("org:deepspec"))
  (authors
    "Li-yao Xia"
    "Yannick Zakowski"
    "Paul He"
    "Chung-Kil Hur"
    "Gregory Malecha"
    "Steve Zdancewic"
    "Benjamin Pierce")
)

(package
  (name rocq-itree-extra)
  (synopsis "Extensions to rocq-itree")
  (depends
    (rocq-core (>= 9.1))
    (rocq-stdlib (>= 9.1))
    coq-ext-lib
    (rocq-coinduction (>= 1.22))
    (rocq-itree (= :version)))
  (tags ("org:deepspec"))
  (authors
    "Lucas Silver"
    "Irene Yoon"
    "Paul He"
    "Yannick Zakowski"
    "Steve Zdancewic")
)

(generate_opam_files true)
