# Can a 26-piece square avoid the two strips?

**No. Exactly eight patterns work with 26 pieces, up to symmetry and scale. The smallest side is 2,402,400.** The [classification with a block](../order25/README.md) gives four drawings at that side and four with least side 2,882,880,000. All have a 24-piece core and two strips. The [finished search](ledger.txt) rules out every drawing without a spanning tile. This is a computer-assisted proof outside Lean.

The entire 26-piece side spectrum consists of multiples of 2,402,400, since the other least side is 1,200 times that. See [the drawing](../../square26.svg), [the two dimensions that force the scale](../../Grid.md), [the eight variants](../order25/variants.py) and [the Lean construction](../../lean/Minimum.lean).

## Why the list is short enough to try

Allow rotated matches throughout the graph exclusion and require only distinct widths, equal areas and integer coordinates. An irreducible drawing at 26 has no spanning tile. Indeed the remaining 25 tiles would make one or two rectangles, at least one with two or more tiles. The same graph argument as for 25 now gives 3-connectivity with one extra observation. After deleting two separating vertices, the component without terminals requires at least 24 ordinary edges. Any other component contains at least two vertices, since a singleton would have degree at most two. Their incident edges number at least five, since each vertex has degree at least three and they share at most one edge. At most one edge is distinguished, leaving four ordinary edges. The total would be at least 28.

There are 27 edges including the boundary. The two orders add to 29. We therefore need only the smaller order from each pair, between 11 and 14. The [generator counts](counts.txt) total 116,900,081 graphs, giving 3,156,302,187 marked cases. With 11 vertices the graphs are triangulations. The [driver](search26.py) accepts that count label as well.

## Test the last choice all at once

Use F = 26 × 24! in the [earlier test](../order25/README.md). There are 2,886,912 grid lengths. At the first prime, 29, find the last vertex whose value is free. Every subsequent vertex is forced by a balance equation or the case is impossible. A 256-bit register contains 32 bytes, enough for one copy of this last stretch of the calculation for each of the 29 possible values. The remaining three lanes do not count. Restrict all arithmetic to residues 0 through 28 and look up the reciprocals with two byte shuffles. Retain a lane only if every required denominator is nonzero and each completed balance holds. Recheck surviving assignments in ordinary arithmetic. The lifts and retries are scalar.

The [ordinary](order26.cpp) and [vectorized](vec26.cpp) solvers gave [identical counts](control.txt) on four graphs from each of 1,838 batches. The vectorized version used 5.26 seconds of CPU time for this sample, versus 11.54. Both times concern 7,352 graphs on the same machine. As a positive control, switching the tile count back to 24 recovered the known marked edge. These controls are separate from the full run.

## Full run

The [ledger](ledger.txt) covers 24 generator partitions and 1,838 batches. The driver checked the number of input graphs against the generator's count in each partition. It recorded a SHA-256 digest of each input stream in batch order. The [audit](audit.py) checks the ledger against the generator counts and the number of marked edges.

| Quantity | Total |
|---|---:|
| Graphs | 116,900,081 |
| Choices of distinguished edge | 3,156,302,187 |
| Prime tests including retries | 3,197,154,623 |
| Singular cases retried | 40,852,436 |
| Lifts | 1,157,706,847 |
| Unresolved | 0 |

In particular, the count of prime tests equals the number of marked edges plus the number of singular cases. No singularity is treated as an exclusion. This accounts for the search under the same graph and arithmetic reduction as at 25. A ledger by itself cannot check that reduction or replace running the solver.

## A consequence at 27

**Every reducible 27-piece square consists of three strips around the 24-piece core.** A proper rectangular block needs at least 24 tiles by the [weak minimum](../Minimum.md), even after stretching it to a square. With at most three outside tiles, [the strip argument](../../extensions/README.md) forces a spanning tile. There cannot be nonempty regions on both sides of it since at least one would have fewer than 24 tiles and a one-tile region would repeat the spanning shape.

Removing this strip leaves a 26-piece rectangle with all widths different. Stretching to a square may introduce rotated matches. Our exclusion at 26 permits these matches, so another strip is forced. The same argument at 25 leaves the unique 24-piece pattern.

Turn and reflect so the outermost strip is on the right and the next on top. Then the innermost strip can be left or right and the core has eight orientations. The [exact check](thirdstrip.py) verifies all 16 placements and their inequivalence. Eight have least side 32,432,400 and eight have least side 8,648,640,000. Consequently a 27-piece square improving on 2,402,400 must be irreducible. We have not classified irreducible drawings at 27.

## Reproduce

Use a fresh copy with plantri 5.8 in the parent folder, GNU utilities, Python 3.10+, and a C++17 compiler on a CPU with AVX2. Keep assertions enabled.

```sh
bash inputs.sh
bash control.sh >control.new 2>&1
diff control.txt control.new
g++ -march=native -O3 -std=c++17 vec26.cpp -o vec26
python3 -B search26.py 14
python3 -B audit.py ledger
diff ledger.txt ledger
test ! -s survivors
python3 -B ../order25/variants.py
python3 -B thirdstrip.py
```

The full search requires about 8 GB of graph inputs. For a quick check of the saved results, run `python3 -B audit.py` with no arguments.
