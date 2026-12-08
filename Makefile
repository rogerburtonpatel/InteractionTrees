.PHONY: clean all coq test tests examples tutorial hoare_example secure_example install uninstall depgraph for-dune

COQPATHFILE=$(wildcard _CoqPath)

build: coq

include common.mk

all:
	# Build the library before tests
	$(MAKE) coq
	$(MAKE) test
	$(MAKE) hoare_example
	$(MAKE) secure_example

install: Makefile.coq coq
	$(MAKE) -f $< $@

uninstall: Makefile.coq
	$(MAKE) -f $< $@

test: examples tests

tests:
	$(MAKE) -C tests
	$(MAKE) -C tutorial test

examples:
	$(MAKE) -C examples

tutorial:
	$(MAKE) -C tutorial

hoare_example:
	$(MAKE) -C hoare_example

secure_example:
	$(MAKE) -C secure_example

# _CoqProject is tracked (for editors) and regenerated from _CoqProject.{itree,extra},
# so it is not deleted here.
clean: clean-coq
	$(RM) .lia.cache .nia.cache .tmp*.aux .Makefile.d .Makefile.coq.d _CoqProject.tmp
	find theories extra \( -name '*.vo' -o -name '*.vos' -o -name '*.vok' \
	  -o -name '*.glob' -o -name '.*.aux' -o -name '*.timing' \) -delete
	$(MAKE) -C tests clean
	$(MAKE) -C examples clean
	$(MAKE) -C tutorial clean
	$(MAKE) -C hoare_example clean
	$(MAKE) -C secure_example clean

# A bit more magic: This value is alwasy recomputed (so that adding or removing
# the optional _CoqPath, e.g. "-Q ../coinduction/theories Coinduction", is
# picked up), but only rewritten when its contents change.
_CoqProject: FORCE
	@ { echo "# THIS IS AN AUTOMATICALLY GENERATED FILE" ; \
	    echo "# PLEASE EDIT _CoqProject.itree OR _CoqProject.extra INSTEAD" ; \
	    echo ; \
	    if [ -e _CoqPath ] ; then cat _CoqPath ; echo ; fi ; \
	    cat _CoqProject.itree _CoqProject.extra ; } > _CoqProject.tmp
	@ if cmp -s _CoqProject.tmp _CoqProject ; then rm -f _CoqProject.tmp ; \
	  else echo "# Generating _CoqProject" ; mv _CoqProject.tmp _CoqProject ; fi

COQDEP=coqdep
DEPS_DOT=deps.dot
DEPS_OUT=deps.jpg

depgraph:
	$(COQDEP) -dumpgraph $(DEPS_DOT) $(shell cat _CoqProject) > /dev/null 2>&1
	sed 's%\("theories/\([^"]*\)/\([^"/]*\)"\[label="\)%\1\2/\\n%' -i $(DEPS_DOT)
	dot $(DEPS_DOT) -Tjpg -o$(DEPS_OUT)
