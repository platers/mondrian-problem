# What can surround the 24-piece drawing?

**The initial search through 40 pieces forces strips.** A [further calculation](frames/README.md) proves the same at 41, and gives the first two exceptions at 42. Suppose a perfect square contains a rectangle formed by exactly 24 whole tiles. If the whole square has at most 40 tiles, its side is at least **2,402,400**. Equality is attained at 26. This is a minimum under the 24-tile rectangle condition. A different irreducible pattern, a different starting block or a larger number of pieces could evade it.

There is also a structural statement. **Every reducible perfect Mondrian square with at most 40 tiles has a spanning tile.** Removing it leaves a rectangle. Keep peeling until the remaining pattern is irreducible. The strips alternate between horizontal and vertical, since two consecutive ones in the same direction would be congruent in the final drawing.

The [five-strip argument](Five.md) removes the count limit for extensions of the 24-piece drawing made entirely of strips. It also excludes any square with five removable outer strips from the search for smaller sides.

## Replace a rectangle by one heavy tile

Keep only the boundaries of a rectangular block of B tiles, treating it as one tile of relative area B. Call the remaining r tiles unit tiles. The block, stretched horizontally and vertically to a square and cleared of denominators, is a weak tiling. Its widths are all different. Some rotations might now match. The [weak lower bound](../search/Minimum.md) gives B ≥ 24. Thus for total area k ≤ 40 we have r ≤ 16.

Use the [seam graph](../layouts/Layouts.md) with one change. Give the heavy edge weight B and each other ordinary edge weight 1. The interior equations and the two terminal sums at potentials 0 and 1 become

    sum over neighbors j of weight(i,j) / (x(i) − x(j)) = 0, −k or k.

As before omit the distinguished boundary edge from these sums. The absolute differences d on unit edges are distinct. A spanning unit tile is detected by d = 1 or d = 1/k, because the other dimension is 1/(kd). The heavy edge has other dimension B/(kd). We work in the larger class of rational weighted graphs satisfying the equations, with connected ordinary network, nonzero differences and distinct unit differences. We only need to show that one unit difference has one of those two special values.

## Reducing the search to 3-connected graphs

Suppose there is a counterexample with B ≥ 24, r ≥ 1 and B+r ≤ 40. Choose one with fewest unit edges. In particular, any reduction below must keep at least one unit edge. Direct edges from lower to higher potential. As in the unweighted argument all ordinary edges lie on directed paths from one terminal to the other.

- A unit edge directly joining the terminals would span. A heavy edge there would leave a weak ordinary network of r edges. If r ≥ 2 this contradicts the weak lower bound, and if r = 1 the unit edge itself spans.
- Two parallel unit edges repeat a difference. A unit edge parallel to the heavy edge can be absorbed into it, raising B by 1 and preserving k and all other differences. If it were the sole unit edge both would already join the terminals.
- The augmented graph has no cut vertex by the directed path property and the boundary edge. A simple graph with only three vertices would have an ordinary path of length two with both tiles spanning in the other direction. More explicitly, the unit current on that path is k, giving d = 1/k.
- If removing two vertices disconnects the graph, choose a component containing no surviving terminal. Keep the edges incident to that component. All paths through it must enter at one removed vertex and exit at the other, so their potentials differ. If this part contains no heavy edge, rescale it between those two vertices. It is a weak ordinary network of at least two and at most 16 edges. Its extra boundary edge can be drawn along a path through the complement. This contradicts the lower bound.
- If this part contains the heavy edge and j unit edges, replace it by a single edge of weight B+j. Indeed its current times the potential drop is its total weight, by summing potential times net current. The new edge can follow a path through the deleted part. At least one unit was absorbed since the component attaches at both ends. At least one remains since another nonempty component exists. This contradicts minimality.

The same reasoning applies to the dual, in which each height difference d becomes weight/(kd) in absolute value. This follows by the same face potentials as in the unweighted case. In particular the two forbidden values for unit edges are exchanged. We may search simple 3-connected graphs with m = r+2 edges and at most floor((m+2)/2) vertices.

## Checking the finite cases

The denominator grid F = k! still works. In the cut argument replace the heavy edge by B parallel unit edges to apply the row theorem. Do this independently on the dual graph, where the heavy edge again has weight B. Repeated lengths are allowed in that theorem. Hence Fd and F × weight/(kd) are integers and no difference can be zero modulo a prime P > k.

The [first pass](shell.cpp) tries every choice of boundary edge, heavy edge and weight. It tests the necessary equations modulo primes above k through 61. If a vertex has a single unknown neighbor and the sum so far is z, that neighbor has potential x + weight/z. If z is zero, no nonzero weight can balance it. Otherwise the rule forces just one value.

The [second pass](lift.py) re-enumerates assignments in Python, tries another prime for a singular matrix, and lifts with arbitrary-precision integers until the modulus exceeds F. It requires all ordinary lengths and complementary lengths to be integral on the grid and checks the exact interior equations. The tests need only necessary conditions.

The [run record](records.txt) covers 4,617 graphs and 1,814,968 choices of boundary, heavy edge and weight. The modular test retained 31,946 cases. Exact lifting eliminated all of them with no singular cases left open. The work was split into 32 batches, concatenated in the same order as the first pass.

## Which sides can occur with a 24-tile block?

Normalize the block to a square. By the weak classification its shape is fixed. In normalized coordinates, after transposing, the strip move takes (w,h) to (kh/(k+1),w) and adds a tile with dimensions (1/(k+1),1). There are two initial orientations. Either end of an axis gives the same list of lengths. Test for rotated copies on the final board only, since an intermediate match might disappear after the next stretch.

The [calculation](chains.py) lists the [possible scales](scales.txt). Each line starts with the tile count, followed by base sides. Every positive multiple of any listed side works, and these are all possibilities under the block assumption. In particular 25 requires a multiple of 110,880,000 but 26 allows exactly the multiples of 2,402,400.

## Reproduce

Build plantri as in [the earlier search](../search/README.md), then run this in the current folder with Python 3.10 or later.

```sh
c++ -O3 -std=c++17 shell.cpp -o shell
bash shell.sh 40 > candidates 2> counts
python3 -B lift.py candidates
python3 -B chains.py
```

The computation uses plantri 5.8 and exact arithmetic outside Lean. It does not rely on the heuristic search that discovered the 24-piece pattern.
