# Shared make commands

.PHONY: coq clean-coq html FORCE

# Rocq >= 9.0 ships `rocq makefile`; fall back to `coq_makefile` otherwise.
ROCQ ?= rocq
ifneq ($(shell command -v $(ROCQ) 2>/dev/null),)
COQMAKEFILE ?= $(ROCQ) makefile
ROCQ_VERSION := $(shell $(ROCQ) --print-version 2>/dev/null)
else
COQMAKEFILE ?= coq_makefile
ROCQ_VERSION := $(shell coqc --print-version 2>/dev/null)
endif

coq: Makefile.coq
	$(MAKE) -f Makefile.coq

clean-coq: Makefile.coq
	$(MAKE) -f Makefile.coq cleanall
	$(RM) Makefile.coq Makefile.coq.conf .rocq-version
# Some versioning magic to get the right makefile every time
.rocq-version: FORCE
	@ if ! echo '$(ROCQ_VERSION)' | cmp -s - $@ ; then \
	    if [ -e Makefile.coq ] ; then \
	      echo "# Rocq version changed to $(ROCQ_VERSION): cleaning old build" ; \
	      $(MAKE) -f Makefile.coq cleanall ; \
	    fi ; \
	    echo '$(ROCQ_VERSION)' > $@ ; \
	  fi

Makefile.coq: _CoqProject .rocq-version
	$(COQMAKEFILE) -f $< -o $@

## coqdoc -------------------------------------------------
COQDOCEXTRAFLAGS:= \
  -t "Interaction Trees" \
  --toc --toc-depth 2 \
  --index indexpage --no-lib-name --parse-comments \

COQDOCJS_DIR:=$(wildcard coqdocjs)

ifneq ($(COQDOCJS_DIR),)
COQDOCEXTRAFLAGS+=--with-header $(COQDOCJS_DIR)/extra/header.html --with-footer $(COQDOCJS_DIR)/extra/footer.html

export COQDOCEXTRAFLAGS

html: Makefile.coq coq
	rm -rf html
	$(MAKE) -f Makefile.coq html
	cp $(COQDOCJS_DIR)/extra/resources/* html
else

export COQDOCEXTRAFLAGS

html: Makefile.coq coq
	rm -rf html
	$(MAKE) -f Makefile.coq html
endif

## -------------------------------------------------------
