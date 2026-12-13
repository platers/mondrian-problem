# How few straight lines can we draw?

**Every perfect square needs at least 11 internal horizontal strokes and at least 11 internal vertical strokes.** The [24-tile drawing](../../square24.svg) uses 11 horizontal and 12 vertical strokes. Turn it to attain the vertical bound.

Imagine tracing the tile boundaries with a ruler. Ignore the outside frame. Follow each straight line as far as possible, continuing through a T or a crossing. A gap always starts a new stroke. Two disconnected lines at the same height count separately. In the [aspect-ratio proof](../../Followups.md) we instead cut the strokes at crossings.

The argument also works for equal-area tilings of rational rectangles with distinct widths and at least two tiles, even allowing rotated matches. This is a computer-assisted result outside Lean.

## How to handle arbitrarily many tiles

Suppose there are at most **ten horizontal strokes**. Contract each stroke to a point, add the top and bottom as two more points, then draw one edge for each tile from its bottom to its top. Mark an extra edge joining the two boundaries. This gives a [reciprocal graph](../../layouts/Layouts.md) with at most 12 vertices.

Among **all** such reciprocal graphs on at most 12 vertices take one with as few ordinary edges as possible. Let that number be k. The reductions in the linked proof only remove vertices or edges, adding a new marked edge when needed. Thus the same minimality argument applies under the vertex cap. The graph is simple and 3-connected. In particular, parallel ordinary edges would mean equal heights. An ordinary edge parallel to the mark could be deleted.

The [24-tile lower bound](../Minimum.md) applies to this larger class of graphs. Planarity gives the upper bound.

    24 ≤ k,     k + 1 ≤ 3 × 12 − 6 = 30.

Only six tile counts need checking. A graph with 10 vertices has at most 24 edges including the mark. With 11 vertices it has at most 27. This leaves the following list, with **every edge tried as the mark**.

| Ordinary edges | 11 vertices | 12 vertices | Cases left |
|---|---:|---:|---:|
| [24](../run24.txt) | 36,528 | 1,556,952 | 0 |
| [25](../order25/ledger.txt) | 9,714 | 1,338,853 | 0 |
| [26](../order26/ledger.txt) | 1,249 | 789,749 | 0 |
| [27](ledger.txt) | — | 306,470 | 0 |
| [28](ledger.txt) | — | 70,454 | 0 |
| [29](ledger.txt) | — | 7,595 | 0 |

The sole survivor in the earlier 24-tile search has 13 vertices. The same short grid used in the earlier runs applies here, since a simple 3-connected plane graph also has simple dual. Neither graph can contain an ordinary edge joining its two marked vertices. All normalized ordinary differences in both graphs are strictly below one. No duality skips are needed at these vertex counts.

The table accounts for 4,117,564 graphs and 107,108,864 choices of marked edge. All are excluded. Turn the board to prove the other bound. This last step uses the fact that distinct widths imply distinct heights by equal area.

## An extra constraint on crossings

Let H and V be the numbers of horizontal and vertical strokes, C the number of crossings, and T the number of T junctions including those at the boundary. Counting stroke ends gives 2(H + V) = T. Counting tile corners gives 4k = 4 + 2T + 4C. Consequently

    H + V + C = k − 1,     C ≤ k − 23.

The [short check](walls.py) counts merged intervals and crossings directly from the two coordinate lists.

## A faster search

The [solver](edge.cpp) uses the [same lifting principle](../order26/README.md) with the full factorial F = k! on both axes. Each normalized difference is an integer divided by F. Its numerator is in [F/k, F] and divides F²/k by the reciprocal dual relation. Every edge difference is therefore a unit modulo any prime p greater than k. This includes the marked edge.

**Choose any convenient starting edge.** Give ordinary edges weight 1 and the marked edge weight −k. The reciprocal equation now holds at *every* vertex, including the two marked ones. To see why, sum each ordinary net current times its vertex potential. Each edge contributes one and the nonterminals contribute zero, so the current at the terminal of potential 1 is k. Including the marked edge cancels this exactly.

All equations survive shifting and scaling by a nonzero residue. Fix the endpoints of any edge at 0 and 1. A dynamic program picks a vertex order intended to leave few free variables. At an assigned vertex u with one unknown neighbor v, if the known terms sum to B then

    x(v) = x(u) + weight(uv) / B.

A zero B is impossible. If there is no forced step we try every value distinct from assigned neighbors. An equation is checked as soon as its last argument becomes known. The choice of order only affects the cost.

**Do the shared steps once.** Before an equation at either endpoint of the marked edge is used, its identity cannot affect any calculation. The solver branches over possible marks when their first endpoint equation is used, or by the last free choice. At p = 29 that last choice is tried in 29 parallel byte lanes. The other primes use scalar arithmetic. Every complete assignment is normalized back to 0 and 1 at the marked edge before lifting.

**Only lift as far as necessary to reject a case.** At a nonsingular solution, linearization gives the unique next digit modulo p. Repeat through p⁷. Test each resulting difference times F against every possible length modulo p⁷, up to sign. If no length fits, discard the assignment. If two differences would force the same unique length, discard it too. Buckets accelerate the lookup and full residues are compared. A singular matrix or a surviving assignment triggers a fresh search of that mark at the next prime. A case that survives all primes is reported as unresolved.

The lift caches inverses. To divide an exactly divisible signed numerator by an odd modulus q it multiplies the low 64 bits by the inverse of q modulo 2⁶⁴. Before a digit is lifted, q ≤ 61⁶. The quotient for an inverse update has magnitude at most q. Sums of at most 14 lifted inverses have magnitude below 14 × 61⁷. Both fit in a signed 64-bit word. We use two's-complement conversion. The replay enables direct 128-bit checks of these inverse updates and checks all lifted equations. The table builder factors F and F/k separately. It never forms their product.

## Reproduction

Use plantri 5.8 as in the [earlier checks](../README.md), Python 3.10+, and a C++17 compiler on AArch64 with NEON or x86-64 with AVX2. Leave assertions on. From this folder run

```sh
python3 -B walls.py
python3 -B compare.py ../plantri
python3 -B replay.py ../plantri
```

The first command checks totals and counts the actual strokes. The second compares all 54,623 normalized solutions modulo 29 on 6,000 sample graphs with a separately ordered scalar search pinned to the marked edge. The third regenerates the last three rows, checks input hashes, and tests the positive 24-piece control. Follow the links in the table to reproduce the earlier exclusions.

On that 6,000-graph sample, a scalar version pinned to the marked edge took 14.3 CPU seconds including lifting. Choosing the starting edge freely took 8.2. Vectorization, sharing and a cheaper ordering search brought it to 2.2. These are single-machine sample timings. The modular comparison separately disables lifting so both traversals report every solution before any early exit or retry.
