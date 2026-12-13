PYTHON ?= python3
CXX ?= c++
V = verification
P = $(PYTHON) -B
QUICK = check sharp peg selected central typical
MORE = coordinates trees alternating recursive stages strip_constant prime_board primorial spiral_floor projection cube seams paths

.PHONY: help witness lean-witness check one examples algebra extended range full lean lean-perfect lean-one perfect perfect-audit replay-search papers figure
help:
	@echo "make witness       Test the README and the 24-piece tiling with Python"
	@echo "make lean-witness  Verify the finite certificates with Lean alone"
	@echo "make check         Quick checks for perfect tilings, spread one and small sides"
	@echo "make perfect       Verify 24 pieces and the last cases of the graph search"
	@echo "make perfect-audit Check the broader perfect tiling evidence with Python"
	@echo "make replay-search Run both C++17 methods on the last seven graphs"
	@echo "make extended      Extended checks including SymPy and both prime examples"
	@echo "make range         Full C++20 check for sides 13,500 through 3,900,000"
	@echo "make full          Extended checks, search sample and full side interval"
	@echo "make lean-perfect  Check perfect tilings and the theorem for every count >= 24"
	@echo "make lean-one      Check the infinite family of odd squares with score one"
	@echo "make lean          Build both independent Lean projects"
	@echo "make papers        Rebuild all 22 PDFs using Tectonic"
	@echo "make figure        Rebuild the figure in RESULTS.md from checked coordinates"

one:
	$(P) $(V)/one.py
	$(P) $(V)/one.py $(V)/data/one1283.txt

check: perfect one
	@set -e; for t in $(QUICK); do echo "Running $$t.py"; $(P) $(V)/$$t.py; done

witness:
	$(P) tools/check_readme.py
	$(P) perfect/check.py

lean-witness:
	mkdir -p build/witness
	cd perfect/lean && lean -o ../../build/witness/Witness.olean Witness.lean
	cd perfect/lean && LEAN_PATH=../../build/witness lean Minimum.lean

perfect: witness
	$(P) perfect/recipe.py
	$(P) perfect/assembly/audit_boards.py
	$(P) perfect/search/replay.py
	$(P) perfect/search/survivor.py
	$(P) perfect/search/order25/variants.py
	$(P) perfect/search/order25/audit.py
	$(P) perfect/search/order26/audit.py

perfect-audit: perfect
	cd perfect && $(P) audit_results.py

build/%: perfect/search/%.cpp
	mkdir -p build
	$(CXX) -O3 -std=c++17 $< -o $@

replay-search: build/layout23 build/layout24 build/triple_test
	$(P) perfect/search/replay.py build

examples:
	@set -e; for t in $(MORE); do echo "Running $$t.py"; $(P) $(V)/$$t.py; done
	$(P) $(V)/spiral.py
	$(P) $(V)/spiral.py 1032

algebra:
	$(P) $(V)/small_layouts.py
	$(P) $(V)/nine_ten.py
	$(P) $(V)/primecheck.py

extended: check perfect-audit examples algebra

build/range: $(V)/range.cpp
	mkdir -p build
	$(CXX) -O3 -std=c++20 $< -o $@

range: build/range
	./build/range 13500 3900000

full: extended replay-search range

lean: lean-perfect lean-one

lean-perfect:
	cd perfect/lean && lake exe cache get $$(awk '/^import Mathlib/ {print $$2}' *.lean | sort -u) && lake build Perfect

lean-one:
	cd lean && lake exe cache get $$(awk '/^import Mathlib/ {print $$2}' *.lean | sort -u) && lake build

papers:
	./tools/build-papers.sh

figure:
	$(P) tools/draw.py
