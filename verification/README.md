# Reproduce the results

Run these commands from the repository root with Python 3.11 or newer. Leave assertions enabled throughout. The checkers use exact arithmetic for their verdicts. Some searches use floating point to choose candidates.

| Target | What it runs | Requirements |
| --- | --- | --- |
| `make one` | Both spread-one certificates, including the small-prime test on the first one | Python standard library |
| `make check` | The above plus the perfect examples, sharpness at 10 and 13, sides through 3,000, and two arithmetic checks | Python standard library |
| `make examples` | Larger drawings, both elliptic curve primality certificates, the interval proofs and further consistency checks | Python standard library |
| `make algebra` | Network enumerations at small tile counts | [SymPy 1.14](requirements.txt) |
| `make extended` | All 23 Python checkers | Python and SymPy |
| `make range` | Every side from 13,500 to 3,900,000 | C++20 |
| `make full` | `make extended` and `make range` | Python, SymPy and C++20 |
| `make lean` | [The infinite theorem](../lean/Theorem.lean) with its definitions and construction | Lean via elan and Lake |

For the full finite replay, set up an isolated environment.

```sh
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r verification/requirements.txt
make full
```

The [original run log](../docs/verification-log.txt) gives sample outputs. The [Lean log](../lean/checked.txt) is separate. The automatic GitHub check covers the short certificates, data hashes, diagram regeneration and a sample of the C++ interval. The full replay and Lean are separate commands.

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
