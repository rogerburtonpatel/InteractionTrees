.PHONY: tutorial test clean

tutorial: coq test

coq: _CoqProject

test: coq
	ocamlopt -w -33-20-3 imp_test.mli imp_test.ml -o imp_test.native
	./imp_test.native

include ../common.mk

_CoqProject:
	cp _CoqProject.make _CoqProject

clean: clean-coq
	rm -f _CoqProject
	rm -f imp_test.ml imp_test.mli imp_test.cmi imp_test.cmx imp_test.o imp_test.native
