# Reproduce the results

Run these commands from the repository root with Python 3.11 or newer. Leave assertions enabled throughout. The checkers use exact arithmetic for their verdicts. Some searches use floating point to choose candidates.

| Target | What it runs | Requirements |
| --- | --- | --- |
| `make witness` | Run the README code in an empty directory, compare all 24 coordinates and check the geometry and drawings | Python standard library |
| `make lean-witness` | Finite certificates for 24, 25, 26 and 42 pieces | Lean 4.24.0 and its standard library |
| `make perfect` | Drawings, exact geometry and final cases of the [perfect tiling search](../perfect/) | Python standard library |
| `make perfect-audit` | Further checks of the catalogue, extension proofs, stored exclusions and density calculation | Python standard library |
| `make replay-search` | [Two search methods on seven graphs](../perfect/search/replay.py) followed by exact lifting | C++17 with signed 128-bit integers and Python |
| `make one` | Both spread-one certificates, including the small-prime test on the first one | Python standard library |
| `make check` | `make witness` | Run the README code in an empty directory, compare all 24 coordinates and check the geometry and drawings | Python standard library |
| `make lean-witness` | Finite certificates for 24, 25, 26 and 42 pieces | Lean 4.24.0 and its standard library |
| `make perfect`, `make one`, the six shared drawings, sharpness at 10 and 13, sides through 3,000, [selected upper bounds](../docs/sequence.md) and two arithmetic checks | Python standard library |
| `make examples` | Larger drawings, both elliptic curve primality certificates, the interval proofs and further consistency checks | Python standard library |
| `make algebra` | Network enumerations at small tile counts | [SymPy 1.14](requirements.txt) |
| `make extended` | Quick checks, examples, algebra and `make perfect-audit` | Python and SymPy |
| `make range` | Every side from 13,500 to 3,900,000 | C++20 |
| `make full` | `make extended`, `make replay-search` and `make range` | Python, SymPy and C++20 |
| `make lean-perfect` | [Perfect tilings](../perfect/lean/), including existence for every count from 24 onward | Lean via elan and Lake |
| `make lean-one` | [Odd squares of optimum one](../lean/Theorem.lean) | Lean via elan and Lake |
| `make lean` | Both independent Lean projects | Lean via elan and Lake |

For the Python and C++ checks, set up an isolated environment.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r verification/requirements.txt
make full
```

The [original run log](../docs/verification-log.txt) gives sample outputs. The two Lean projects have separate logs for [perfect tilings](../perfect/lean/lean-check.txt) and [spread one](../lean/checked.txt). GitHub Actions runs the short Python checks, input hashes, diagram regeneration, the seven-graph replay and a sample of the C++ side interval.

## Perfect tilings

Run `python3 -B perfect/check.py` to check the 24-piece drawing. For a short proof independent of the CSV, read [the 24-width recipe](../perfect/recipe.py). The two fraction constructions use different starting boards. The checker compares both with the published coordinates, verifies the area and all 48 lengths and separates every pair. Exact area then guarantees coverage.

The [Lean proof](../perfect/lean/Counts.lean) covers every count of 24 or more. The lower bound and uniqueness depend on the [full graph enumeration](../perfect/#reproduce-the-evidence). The automated checks, including `make full`, replay the seven retained cases and audit records. To regenerate every graph, follow the linked search instructions separately. The numerical [density upper bound](../perfect/density/) likewise has a separate C++ prefix computation.

To check the graph inputs separately, compile [plantri 5.8](https://users.cecs.anu.edu.au/~bdm/plantri/plantri58.tar.gz) and pass the executable to the following command. Run it from the repository root.

```sh
python3 perfect/search/inputs.py /path/to/plantri
```

This streams the generator output without storing the batches. It compares graph and boundary counts through 24 tiles and SHA-256 digests for 20–24. A match checks the inputs to the search. To check which assignments survive, run the [arithmetic filters](../perfect/#reproduce-the-evidence) as well.

## Spread one

```sh
python3 -B verification/one.py
python3 -B verification/one.py verification/data/one1283.txt
```

Each text certificate specifies a Pell unit, an exponent, two scale factors, a 24-piece seed and a list of joins. The checker reconstructs the four arms using exact fractions. It verifies the grid, area, nonoverlap and distinct widths, then checks the congruences by binary powering. The first example also tests all 78,498 primes through a million. The [paper](../papers/12-spread-one.pdf) explains the infinite family. The [Lean development](../lean/) proves the 5,525-piece theorem independently of these Python runs.

## Pegg’s bound

[Paper 7](../papers/07-pegg.pdf) combines several methods. Each range is inclusive. The overlaps are intentional.

| Sides | Method | Command |
| --- | --- | --- |
| 10 and 13 | Exhaustion rules out spread at most seven | `python3 -B verification/sharp.py` |
| 3–3,000 | All pairs of rectangles tested | `python3 -B verification/peg.py` |
| 3,001–13,499 | Vertical sweep for overlaps | `python3 -B verification/coordinates.py` |
| 13,500–3,900,000 | Construct a cutting tree and verify every tile | `make range` |
| 3,900,000–177,978,515,625 | Seven interval proofs using exact bounds | `python3 -B verification/trees.py` |
| 177,978,515,625 onward | Elementary construction | [Final section of Paper 7](../papers/07-pegg.pdf) |

The C++ interval takes several minutes or longer. For a short test run `make build/range` and then `./build/range 13500 13999`. The two arguments may specify any subinterval of the stated range. Require zero misses and a successful exit for every subinterval. A search that misses a side proves nothing about the optimum.

## Other entry points

* [check.py](check.py) verifies the six perfect examples, as well as seven- and eight-tile families. It also supplies the pairwise checker used by other scripts.
* [small_layouts.py](small_layouts.py), [nine_ten.py](nine_ten.py), [primecheck.py](primecheck.py) and [prime_board.py](prime_board.py) cover the algebraic classification and examples at fixed counts.
* [alternating.py](alternating.py), [recursive.py](recursive.py), [stages.py](stages.py) and [primorial.py](primorial.py) construct examples. [strip_constant.py](strip_constant.py) and [typical.py](typical.py) check numerical and parameter claims for stage counts.
* [spiral.py](spiral.py) and [spiral_floor.py](spiral_floor.py) verify the large prime examples and the finite restrictions for the specified four arms. Run `python3 -B verification/spiral.py 1032` for the longer prime certificate.
* [projection.py](projection.py) and [cube.py](cube.py) test small moduli and the finite incidences in the three-exception proofs. [central.py](central.py) verifies the numerical inequalities and small congruence tests in Paper 18.
* [seams.py](seams.py) and [paths.py](paths.py) test wall counts, rational ranks and cut systems on finite examples.

The [certificate inventory](data/README.md) describes the inputs. To explore small boards independently, compile the [optional search](../tools/search.cpp) with `c++ -O3 -std=c++20 tools/search.cpp -o tools/search` and pipe a list of sides between 3 and 3,000 to the executable. The output gives a side followed by groups of four integers for position and size. Its incomplete cache ignores previously used shapes. The published upper bounds use independently checked witnesses.
