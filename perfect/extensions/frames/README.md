# The first hidden rectangle

Take a perfect Mondrian square and look for a rectangle made of at least two but fewer than all of its tiles. Can it be there even though **no single tile reaches from one edge of the square to the opposite edge**?

**Yes. The first time this can happen is at 42 tiles.** There are two ways to build an example. The openings have different shapes and the resulting integer scales are very different.

| Outside tiles | Inside the opening | Least side for the outside alone | Least side with the 24-piece design inside |
|---:|---|---:|---:|
| 17 | One strip and 24 tiles | 1,823,270,400 | **20,055,974,400** |
| 15 | Three strips and 24 tiles | 7,502,880 | 26,335,108,800 |

[First drawing](../../inset25.csv) · [Second drawing](../../inset27.csv) · [Lean certificates](../../lean/Inset.lean) · [Check both with fractions](verify.py)

The last column concerns a **24-tile rectangle inside a 42-tile square**. This extra condition matters. A different 27-piece drawing might fill the larger opening on a finer or coarser grid. The minimum without a restriction on tile count or internal rectangles remains open.

## A construction starting with two easy cuts

For the second drawing use a board 12 wide and 7/2 high. Its area is 42. Start at the top left with a unit square, then a rectangle 1/2 wide and 2 high. Below the unit square put two rectangles of widths 2/5 and 3/5. Their heights are 5/2 and 5/3. All four areas are one.

Here are the remaining eleven pieces. Coordinates start from the upper left. The height is always the reciprocal of the width.

| Left | Top | Width |
|---:|---:|---:|
| 3/2 | 0 | 15/22 |
| 24/11 | 0 | 35/22 |
| 83/22 | 0 | 7/22 |
| 24/11 | 22/35 | 105/88 |
| 27/8 | 22/35 | 35/88 |
| 3/2 | 22/15 | 15/8 |
| 1 | 2 | 3/2 |
| 5/2 | 2 | 7/8 |
| 2/5 | 8/3 | 21/10 |
| 2/5 | 22/7 | 203/55 |
| 2/5 | 99/29 | 58/5 |

The empty rectangle begins at x = 45/11, y = 0. Its width is 87/11 and its height is 99/29. Their product is exactly 27. Take the [24-piece design](../../Three.md), add three alternating strips, and stretch to fit. Finally stretch the entire board to a square. The coordinate file specifies the orientation. Stretching preserves equal areas, and the last check rules out matches after a quarter turn.

## Why 42 is first

Call the smaller rectangle a block. Scaling its axes independently to make a square preserves distinct widths. The [weak lower bound](../../search/Minimum.md) therefore puts at least 24 tiles inside. Replace the block by one heavy tile of weight B. The remaining r tiles have weight 1 and k = B + r. Through k = 42 we need at most **18** ordinary tiles outside.

The [earlier reduction](../README.md) already handles k through 40. Repeat it for k = 41 and 42. Here is the short argument for the two extra cases.

1. Draw the horizontal seam graph, with a marked boundary edge. An ordinary edge of weight w and potential difference d represents a rectangle of height |d| and width w/(k|d|). At every internal vertex the signed widths balance. Unit differences are distinct and cannot be 1 or 1/k in a drawing with no spanning tile.
2. Merge any unit edge parallel to the heavy edge into that edge. For a separating vertex pair take a component away from the terminals. The edges incident to the component form a two-terminal network. A component without the heavy edge would give a weak solution on 2 to 18 tiles, which is impossible. Otherwise replace the entire network by a heavier edge. Its width is forced by its total weight and its potential drop, as follows by summing potential times net current. This preserves every remaining unit dimension. The boundary and path arguments in the earlier reduction ensure some unit remains.
3. At termination the augmented graph is simple and 3-connected. Passing to the dual exchanges the two axes. For m = r + 2 edges the two vertex counts sum to m + 2, so it suffices to enumerate from ⌈(m+6)/3⌉ to ⌊(m+2)/2⌋ vertices.

The [calculation](ledger.txt) finds **no surviving graph at 41** and exactly [two at 42](hits.txt), with B = 25 and B = 27. The worked examples supply the other half of the proof. The weak lower bound, weighted graph enumeration and reduction use mathematics and computer checks outside Lean. Lean proves that both finished squares are perfect, that no tile spans either one, and that the marked inner rectangles have the stated areas and tile containment.

## How the search rules out small squares

The two surviving graphs each have just one exact assignment in the independently repeated [Python lift](../lift.py). The [verification](verify.py) obtains the widths from signed face differences. Rotation, reflection and reversing the marked edge leave the denominator requirements unchanged.

* In the 15-tile outside, two tiles already force the grid. One is 203/660 by 110/1421 of the square. Another has width 35/1056. The three denominators have least common multiple **7,502,880**.
* In the 17-tile outside, the lengths 224/8075 and 8075/225792 force **1,823,270,400**.

All the other outside lengths fit the respective grids. The divisibilities are [checked in Lean](../../lean/Inset.lean) as `outerDimensions`. The reduction preserved all these unit dimensions. **Every 42-piece square with a block and no spanning tile needs side at least 7,502,880.** Thus it cannot improve the [26-piece square](../../Grid.md).

At side 5,040 a 42-piece solution must therefore either have no block at all, or consist of one strip and a 41-piece rectangle with no further block. Indeed a spanning tile must lie at an edge. Otherwise the two leftover rectangles would each need 24 pieces, since a single tile would match the spanning one. The strip is 120 thick. The leftover rectangle measures 5,040 by 4,920. A second strip would repeat a length or require 4,920 to divide 604,800, which it does not. The 41-piece result applies after stretching because it only requires distinct widths and distinct heights.

## Why the last column gives exact minima

Begin the reduction at the specified block of 24. If there is a spanning tile, it must lie outside the block, since no tile spans the 24-piece design. Remove it and repeat. Through 41 pieces every further proper block requires a spanning tile, so this route gives exactly 18 strips.

Otherwise the reduction ends with a heavy edge of weight 25 or 27. Expand the absorbed part, keeping the original 24 as a single edge. It is a two-terminal network with at most four ordinary edges including the original heavy one. Such a network is built by series and parallel joins. To see this, reduce parallel pairs and suppress degree-two internal vertices. If anything except a single edge remains, the simple augmented graph with both terminals adjacent has minimum degree at least three. A direct terminal edge is itself a parallel join. Without one, either terminal of ordinary degree one gives a series join. Thus an unreduced graph would need at least six augmented edges, but we have at most five. The same argument applies to each subnetwork, since every edge lies on a directed path between its terminals.

A branch made of two or more unit edges alone is impossible by the weak lower bound. Consequently each join adds just one tile to the heavy branch. A series join gives equal widths and a parallel join equal heights across the two children. Two successive joins in the same direction would repeat a unit length. This forces alternating strips, even if the graph had several different possible reductions.

Normalize at every step. To add a strip on the right at count j, multiply the old widths by j/(j+1) and add the tile of width 1/(j+1) and height one. Turn to change the axis. Test both starting orientations and both ways to fit the opening. The [fraction calculation](verify.py) checks the final shapes after stretching, so it allows rotated matches at intermediate steps. The least multiple of all reduced denominators is enough because edge coordinates are sums along rows or columns.

The pure strip case needs at least 62,418,819,977,277,603,840. With the two other minima in the table, this proves **20,055,974,400 is the exact minimum with 42 pieces and a 24-piece block**. Combining this with the [strip bound](../Five.md), the exact minimum with a 24-piece block and **at most** 42 pieces is 2,402,400.

The [side classification](../Spectrum.md) reduces the union of all these possibilities through 42 pieces to multiples of just four integers.

## Reproduction and checks

The search counts ordered choices of boundary edge and heavy edge, each undirected, and allowed weights. The three jobs below cover disjoint cases. The 17-edge graph list appears twice with different weights.

| Job | Edges | Weight | Graph inputs | Marked choices | Sent to lifting | Hits |
|---|---|---|---:|---:|---:|---:|
| A | 6–17 | ≥27 | 1,200 | 419,640 | 16,820 | 1 |
| B | 17–19 | 24–26 | 10,780 | 6,851,044 | 229,126 | 1 |
| C | 20 | 24 | 34,667 | 13,173,460 | 390,795 | 0 |

The [first pass](weighted.cpp) uses primes 43, 47, 53, 59, 61. The [exact pass](exact.cpp) uses arbitrary-precision integer arithmetic on the k! grid. It lifts the internal equations one prime digit at a time. A singular derivative restarts the graph at a new prime. All 20,512 retries were resolved. The faster pass may stop at a hit, so both positive graphs are re-enumerated completely with the independent Python implementation. Job A was also lifted entirely with that implementation. It produced the same one surviving graph.

Run the quick checks from this directory.

```sh
python3 -B ledger.py
python3 -B verify.py
```

The first checks the archived batch totals. The second constructs and verifies the two drawings and computes each minimum. To repeat the entire enumeration in a fresh scratch copy of the project, install GMP including its C++ headers, build plantri 5.8 as in the [search instructions](../../search/README.md), and run `bash replay.sh` here. The script compares the regenerated ledger including graph and survivor hashes. It accepts PLANTRI, JOBS, CXX, CPPFLAGS and LDFLAGS. On macOS with Homebrew GMP, set CPPFLAGS to `-I$(brew --prefix gmp)/include` and LDFLAGS to `-L$(brew --prefix gmp)/lib` using shell command substitution. For the formal checks run `lake build Inset` in [lean/](../../lean/).
