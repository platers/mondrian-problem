PYTHON ?= python3
CXX ?= c++
V = verification
P = $(PYTHON) -B
QUICK = check sharp peg central typical
MORE = coordinates trees alternating recursive stages strip_constant prime_board primorial spiral_floor projection cube seams paths

.PHONY: help check one examples algebra extended range full lean papers figure
help:
	@echo "make check      Fast checks and both spread-one certificates (Python only)"
	@echo "make extended   All Python checks including SymPy and the two prime examples"
	@echo "make range      Full C++20 check for sides 13,500 through 3,900,000"
	@echo "make full       All Python and C++ checks"
	@echo "make lean       Replay the formal theorem using Lake"
	@echo "make papers     Rebuild all 22 PDFs using Tectonic"
	@echo "make figure     Rebuild the README figure from checked coordinates"

one:
	$(P) $(V)/one.py
	$(P) $(V)/one.py $(V)/data/one1283.txt

check: one
	@set -e; for t in $(QUICK); do echo "Running $$t.py"; $(P) $(V)/$$t.py; done

examples:
	@set -e; for t in $(MORE); do echo "Running $$t.py"; $(P) $(V)/$$t.py; done
	$(P) $(V)/spiral.py
	$(P) $(V)/spiral.py 1032

algebra:
	$(P) $(V)/small_layouts.py
	$(P) $(V)/nine_ten.py
	$(P) $(V)/primecheck.py

extended: check examples algebra

build/range: $(V)/range.cpp
	mkdir -p build
	$(CXX) -O3 -std=c++20 $< -o $@

range: build/range
	./build/range 13500 3900000

full: extended range

lean:
	cd lean && lake exe cache get $$(awk '/^import Mathlib/ {print $$2}' *.lean | sort -u) && lake build

papers:
	./tools/build-papers.sh

figure:
	$(P) tools/draw.py
