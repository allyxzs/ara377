# Makefile do ARA 377 — Teoria dos politopos em Lean 4.
# Usa ~/lean-ara377/bin/lake (elan local) se existir; senão, lake do PATH.

LAKE_LOCAL := $(HOME)/lean-ara377/bin/lake
ifneq ($(wildcard $(LAKE_LOCAL)),)
LAKE := $(LAKE_LOCAL)
export ELAN_HOME := $(HOME)/lean-ara377
else
LAKE ?= lake
endif
export LC_ALL := C.UTF-8

.PHONY: build test demo grafico serve clean

build: .lake/build/bin/ara377

.lake/build/bin/ara377: src/Main.lean src/Politopos.lean lakefile.lean lean-toolchain
	$(LAKE) build

test: build
	sh tests/testes.sh

demo: build
	./bin/ara377 demo

grafico: build
	./bin/ara377 grafico > assets/grafico.svg

serve: build
	python3 src/servidor.py 3770

clean:
	rm -rf .lake
