# The next two counts

**Every perfect 25-piece square is a stretched 24-piece square with a strip along one side.** Up to rotation, reflection and scale there are two. Their least integer side is 110,880,000. The proof uses a computer search outside Lean.

| Pieces | Patterns up to symmetry and scale | Least side |
|---|---:|---:|
| 24 | [1](../Minimum.md) | 4,435,200 |
| 25 | [2](variants.py) | 110,880,000 |
| 26 with a proper rectangular block | 4 | 2,402,400 |
| 26 with a proper rectangular block | 4 | 2,882,880,000 |

A block must contain at least two tiles. The [full graph search at 26](../order26/README.md) rules out all other possibilities. Every positive multiple of a least side works for the pattern in that row.

[Two tiles and five scales](../../Grid.md) derives the sizes from the original drawing.

## Why a strip is forced at 25

Temporarily allow rotated pairs. Keep widths distinct, which is equivalent to keeping heights distinct. This weaker condition survives when we stretch a subrectangle to a square. The [24-piece classification](../Minimum.md) already holds in this larger class. Its lower bound applies even to the [reciprocal graphs](../../layouts/Layouts.md) used there.

Suppose no tile spans the square. Add the distinguished boundary edge to the seam graph. Every ordinary difference is strictly between 1/25 and 1 because the two dimensions of the tile have product 1/25. This remains true on the dual since d becomes 1/(25d).

On either graph, ordinary parallel edges are impossible. The boundary edge has no parallel since that would give difference 1. Every vertex has degree at least three. An internal vertex of degree two would force equal differences, and a terminal with one ordinary edge would have to take all 25 units of current on that edge, forcing difference 1/25.

As in the earlier proof, every ordinary edge lies on an increasing terminal-to-terminal path. There is no cut vertex. If deleting two vertices disconnects the graph, choose a component with no surviving terminal. All edges touching this component, plus a new boundary edge between the two deleted vertices, form a smaller reciprocal graph after rescaling. It has at least two ordinary edges and so has at least 24. Another component contains a vertex of degree at least three, of which at most one edge is distinguished. That makes at least 26 ordinary edges, a contradiction.

Thus both graphs are simple and 3-connected. There are 26 edges. Euler gives 28 vertices in the two graphs together, and the planar edge bound requires at least 11 vertices in each. It suffices to test 11, 12, 13 and 14 vertices.

## The finite test

* Use plantri 5.8 to generate each graph once up to isomorphism. At 14 vertices its dual also occurs. Compare the two graphs by sorted degrees, degrees with sums of squared neighbor degrees, and endpoint degree pairs. Skip the larger signature only. Keep ties. Test all 26 choices of distinguished edge on each retained graph.
* Use the [short grid](../../Reductions.md) on both axes. For F = 25 × 23!, each edge length in grid units is one of the 2,179,589 divisors of F × (F/25) between F/25 and F. The endpoints of this range are harmless extra choices.
* The [solver](order25.cpp) fixes the two terminal potentials at 0 and 1 modulo 29. At each known vertex with only one neighbor missing, reciprocal balance determines that neighbor. Otherwise branch over every possible residue. Changing the order only affects the running time.
* Lift each assignment with nonsingular Jacobian one digit at a time, using integer coordinates scaled by F. At modulus p⁷ each difference up to sign must match a listed length. Two edges forced to use the same unique length are impossible. If even one assignment is singular or passes the test, repeat the entire marked graph with the next prime. All primes used, from 29 to 61, are coprime to F. The largest inverse-update product is below F × 61⁶, within signed 128-bit range.

The [ledger](ledger.txt) records 50,194,689 graphs, 872,363,440 marked cases and zero unresolved cases. Among the 14-vertex graphs each discarded signature has a retained dual, a count checked by [audit.py](audit.py). A [control run](sample31.txt) used the general solver starting at 31 with no duality shortcut on the first 100 graphs from each of the 791 batches. It also found zero unresolved cases. It shares the lifting code with the main run.

## Putting the strip back

A spanning tile in the interior would leave two rectangles. Each would have to contain either one tile or at least 24 by the weak lower bound. They cannot total 24. The strip therefore lies on the boundary, leaving the unique 24-piece pattern.

Put the strip on the right. The other tiles occupy 24/25 of the width. Of eight placements of the core, four give three rotated matches, between tile numbers 13 and 19, 16 and 17, and 21 and 22. The other four are perfect and pair off by reflection. The [first drawing](case25a.csv) agrees exactly with [Case25](../../lean/Minimum.lean). The [second](case25b.csv) changes which edge of the core touches the strip. Both have the same dimensions tile by tile. [Scale.lean](../../lean/Scale.lean) verifies the divisibility condition for those dimensions.

At 26 the [block theorem](../../extensions/README.md) forces any reducible drawing to have a spanning tile. It too lies on the boundary. A split into 1 and 24 would give a second congruent spanning tile. The remaining 25-piece rectangle obeys the weak classification above. Its strip runs perpendicular to the first one, since parallel strips would be congruent. With the first strip on the right and the next one on top, no symmetry remains. The [exact check](variants.py) tests all eight placements of the 24-piece core. All eight work. The four that briefly had rotated matches now give the **smaller** square.

## Reproduction

Use a fresh copy of this directory. Build plantri in the parent folder as in [the earlier search](../README.md). Use GNU tools, Python 3.10+ and a C++17 compiler with 128-bit integers. Leave assertions enabled. The first two commands just check the saved records and the final geometry.

```sh
python3 -B audit.py
python3 -B variants.py
g++ -O3 -march=native -std=c++17 order25.cpp -o order25
bash inputs.sh
python3 -B search25.py 13
python3 -B audit.py ledger
diff ledger.txt ledger
test ! -s survivors
bash crosscheck.sh > sample31.new
diff sample31.txt sample31.new
```

The full enumeration takes many CPU hours. The generator and solver totals are compared separately in each of 13 partitions. The audit of the saved ledger alone cannot establish that the search was exhaustive.
