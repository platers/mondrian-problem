# Beyond the first gap

The only remaining possibility below **6,720** is side 5,040 with 42 tiles. For sides below 5,460 see the [short proof at 5,220](../../Gap.md). Here we check the interval from 5,460 through 6,719 inclusive. As in that proof, every possible square is already reduced since half its side is below the established lower bound.

The [sieve](../size.py) leaves the following cases after the [minimum of 24 tiles](../../search/Minimum.md) and the exact minima for 24 and [25](../../search/order25/README.md). The checks use the [existing modular graph reduction](../blocks/README.md). In the table, p denotes the prime used to separate tile orientations. A group counts the sides indivisible by p in one direction.

| Side | Pieces | p | Test | Unresolved |
|---|---:|---:|---|---:|
| 5,460 | 26 | 13 | Two groups totalling 26 | 0 |
| 5,460 | 28 | 13 | One group of 13 | 0 |
| 5,460 | 39 | 13 | Two groups totalling 39 | 0 |
| 5,544 | 33 | 11 | Two groups totalling 33 | 0 |
| 5,670 | 27 | | Direct orientation search | 0 |
| 5,880 | 28 | 7 | One group of 7 | 0 |
| 5,940 | 27 | 11 | One group of 11 | 0 |
| 5,940 | 33 | 11 | Two groups totalling 33 | 0 |
| 6,090 | 29 | 29 | Short count below | 0 |
| 6,120 | 34 | 3 and 5 | Index small groups on both axes | 0 |
| 6,240 | 26 | 13 | Two groups totalling 26 | 0 |
| 6,300 | 30 | 3, 5 and 7 | Index small groups on both axes | 0 |
| 6,300 | 35 | 3, 5 and 7 | Same index, three partitions | 0 |
| 6,480 | 27 | | Direct orientation search | 0 |
| 6,510 | 31 | | Prime bound | 0 |
| 6,552 | 26 | | Exact classification at 26 | 0 |

## Two groups

The area contains p exactly once. Every shape contributes one side indivisible by p. Each group has size a multiple of p, so the smaller group has size zero or p. The [block generator](../blocks/block.cpp) produces every possible group of p. The [two-half index](../blocks/halves.cpp) handles 26 tiles. At 33 use the [complement calculation](../blocks/complement.cpp) with the array capacity raised for [5,940](more.cpp). At 39 use the same [complement index](faster.cpp) with the [accelerated sweep](../5040/split/phase.hpp). The latter tests only one axis in full and skips the other if it already has a contradiction. The two main additional rules are [described here](../5040/Draw.md).

## One group

Here p divides the area at least twice. Each shape either has one side indivisible by p or neither. Fewer than 2p available shapes have such a side. There are too few other shapes to fill the square, so the two groups contain exactly p shapes altogether. Turn the board to put them all in one direction. Choose one of the p-edge blocks and then enough additional shapes from those with both sides divisible by p.

For each prime power dividing the area, add the two [directional counts](../../lean/Perfect.lean). This tests the whole set without choosing any further orientations. At 5,460 with 28 tiles there are only four possible groups of 13. Each requires 15 of the 16 other shapes. All 64 choices fail this count. At 5,880 and 5,940 the [shape test](forced.py) retains 275 of 50,600 and 13 of 1,292 respectively. The [remaining orientations](left.cpp) use the [earlier solver with larger bitsets](wide.hpp). We also use that solver directly for 5,670 with 27 tiles.

## Two incompatible counts at 6,090

Here 6,090 = 29 × 210. The area is 29 × 210², so turn the square to put every factor of 29 in a width. As in the [5,220 proof](../../Gap.md), the heights are different divisors of 210² from 210 to 6,090. There are 34 available. Just four avoid seven, so none of those four may be used. Exactly 17 are multiples of 49. The number used from this group must be divisible by seven because 49 does not divide 6,090. This requires omitting at least three from this second group. That is at least seven omissions when only five are available.

## Reusing the same small groups

At 6,120 we can test divisibility by three and five before laying out a single tile. List the possible groups using the [graph generator](../blocks/collapsed.cpp). A group may come from several components, so include every disjoint union within the size limit. At three we use groups through 12 and at five through 10. The [solver](advance.hpp) leaves larger groups alone. It applies these tests independently to the widths and heights along with the prime-power counts. Of 83,485 sets, the orientation search gives 37,222 candidate orientations. Requiring full lines in both directions leaves 26,434. The remaining checks include 7,497 sweeps and leave no cases. A [second calculation](second6120.txt) with the [earlier geometry checks](ordinary.hpp) agrees through the line tests and also leaves no cases. Compile flex.cpp with -DFULL to use it.

At 6,240 we can reuse the [two-half index](hmore.cpp) with more space for coordinates. The 394 possible groups of 13 give 5,945 matches, 132 pass the arithmetic checks and 27 pass the first line checks. All fail before a sweep is needed.

## Closing the interval to 6,719

At 6,300 use the same index as for 6,120, adding the possible groups of 7 and 14 at seven. At 30 pieces this takes 14,893,634 sets of shapes down to 774 orientations, then 98 lists passing both line tests and 28 sweeps.

At 35 pieces each worker enumerates the same 77,763,214 sets. The index of the set modulo three determines which worker examines its orientations, so the set count is counted only once. Together the workers make 27,397,896,246 orientation calls, keep 3,302,228 orientations and pass 1,461,187 of them through both line tests. The 513,808 sweeps take 24,872,903,549 recursive calls. No limit was reached in a reported exclusion.

At 6,480 the [direct solver](outside.cpp) considers 3,776 sets, 6,912 orientations and 174 lists passing both line tests. All fail before a sweep. At 6,510 the [prime bound](../../Prime.md) gives 360 × 31 = 11,160. Finally 6,552 and every other 26-piece case here follow from the [exact minimum of 2,402,400](../../search/order26/README.md). We have left the earlier direct checks for 26 pieces in the table as controls.

## Verification

Run `python3 -B ../gap.py` here to reproduce the sieve and the divisor counts. In a scratch copy with plantri 5.8 installed as for the previous searches, run `bash gap-run.sh ../../search/plantri`. The [script](gap-run.sh) rebuilds all graph lists and [repeats the tests](run-cases.sh). A clean replay matched both files on the original machine.

The [shape record](shapes.txt) lists side, tile count, available shapes, shapes having a side indivisible by p, the other shapes, choices before and after counting. In the [search record](results.txt) the first four lines follow the [earlier format](../blocks/README.md). The last three give side, tile count, selected lists, orientation calls, completed orientations, sets passing line tests, sweeps, recursive calls and status. No search limit is counted as an exclusion. These are computer-assisted proofs outside Lean.

Run `bash wide-run.sh ../../search/plantri` for the [two new cases](through6240.txt). A clean replay of [this script](wide-run.sh) also matched. In the first row the entries are side, count, partition number, partition count, sets of shapes, recursion nodes for orientation, oriented lists, lists passing line tests, sweeps, sweep calls and status. The second row uses the two-half format of the earlier search.

Run `bash extend-run.sh ../../search/plantri` after wide-run.sh to reproduce the [last cases](through6719.txt). The [script](extend-run.sh) uses the same formats as 6,120 and 5,670.

## The next two sides

**Below 6,930 only (5,040, 42) and (6,720, 32) remain.** The [audit](../gap.py) regenerates the complete list from 6,720 through 6,929 after the [classification through 26](../../Followups.md). A common factor of all dimensions could be divided out to give a side below 5,040, so the same reduced-board tests apply.

At 6,720 and 28 tiles only three shapes have an odd dimension. They are 315 × 5,120, 525 × 3,072 and 1,024 × 1,575. At least four are necessary by [coloring the rows](../../factors/README.md). The case with 32 tiles at the same side stays open.

At 6,840 and 38 tiles the [same modular group test](advance.hpp) as at 6,120 uses groups at 3 and 5. Of 42 available shapes there are 126 sets passing the unoriented test, 4,228 orientations reaching the line test, 1,605 passing it and 809 entering the sweep. The [record](6840.txt) shows 11,850,188 sweep calls and no survivors. [The replay script](next.sh) expands the array bounds and runs the two graph lists through the existing solver. From this directory run `bash next.sh /path/to/plantri` with plantri 5.8.

At 6,930 the candidate counts are 33 and 35. The [35-piece calculation](6930.txt) excludes that count with 702 sets, 963,745 orientations tried, 47,452 sweeps and 127,490,509 recursive calls. [Its replay](more35.sh) uses the group index only at 3, falling back on the ordinary modular test for other primes. Run `bash more35.sh /path/to/plantri`. The 33-piece case is open.
