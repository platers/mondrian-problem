# Testing side 5,040 with 42 tiles

A [short coloring proof](Thirty.md) rules out the case of 30 sides indivisible by five all pointing in one direction. It applies to **every** split at seven.

**The 14 + 28 split is excluded.** Here 14 tiles have height indivisible by 7 and 28 have width indivisible by 7. Turning the square exchanges these roles. The [split with 21 of each](Balanced.md) uses a separate parity test and orientation index.

## Matching the right sets

There are 50 possible shapes of area 604,800. Each has exactly one dimension divisible by 7. Remove eight shapes. Choose 14 of the original 50 from the [modular graph lists](../../blocks/README.md), accounting for a possible pair of disjoint groups of seven. These choices specify all orientations as soon as the chosen sets are disjoint.

The [index](pack.cpp) sorts choices by the counts modulo 2, 3 and 5 of each exact prime exponent in their widths. A group of 14 tells us precisely which counts the omitted set must have. Within each count class the ten shapes with an odd side let us discard many combinations at once. Only a group with complementary counts and a possible split of the odd lengths needs an actual disjointness test. Then apply the small modular graph lists at 3 and 5.

| Test | Result |
|---|---:|
| Individual 14-edge blocks, allowing relaxed paths | 74,828,437 |
| Add unions of two disjoint 7-edge blocks | 74,828,584 |
| Different required signatures | 360 |
| Omission sets with one of those signatures | 2,574,352 of 536,878,650 |
| Pairs consistent through the odd-side check | 29,077,460,899 |
| Pairs also disjoint | 2,886,484,521 |
| Pairs sent for further tests | 8,533,867 |

The original product was about 40 quadrillion pairs. The final list is two 64-bit masks per candidate. This stage is a filter. Some retained groups need not have a geometric realization.

## Geometry without trying all pairs of lines

For the [first pass](project.hpp), count possible horizontal and vertical lines using the coefficients of the product of (1 + zʷ) over the widths or heights. Dividing out one factor counts lines through a specified tile. When there are at most twelve through a tile, try each one. To meet it exactly once, a perpendicular line needs one tile from the chosen line and a subset from outside it. Use prefix and suffix subset sums to check that **every** label can occur on some such perpendicular line.

Choose the axis with fewer lines. Sweep from one boundary to the other as in the [earlier test](../README.md). If an active tile ends alone, it needs a replacement set of the same width. A future tie at its end time requires another active tile to end then or earlier, with a difference that is a subset sum of heights. Check these alternatives before advancing. Every unplaced tile must fit below some active tile along at least one column. A first pass exceeding 60,000 recursive calls retains the case.

The [first pass](first.txt) has finished. Of the 8,533,867 candidates, 4,928,025 reached the line test, 2,240,101 had support on both axes, and 557,913 entered the sweep. Exactly **475,817** hit the limit and went on to the second pass. The others all failed. Hitting the limit says nothing about whether a placement exists.

To [check the partition totals](inspect.py), run `python3 -B inspect.py`. The six logs contain the full input count and the number processed in each partition. The replay script regenerates the larger mask files. With those present the checker verifies their sizes, tile counts and stop conditions as well.

## Testing bigger groups first

The [larger graph lists](larger.sh) now include 12 edges at the prime 3 and 15 at the prime 5. Generate all the corresponding 2-connected graph types by the [earlier procedure](../../blocks/README.md). For each balanced labeling modulo the prime, collapse every path of degree-two vertices. The steps along that path have equal signed residue. List all ways to obtain its endpoint difference using that many distinct lengths, ignoring any overshoot between the endpoints. This is a relaxation. When the entire graph is a cycle, the signed sum must be zero.

The [12-edge solver](twelve.cpp) enumerates subsets recursively, and the [15-edge solver](fifteen.cpp) records one bit per mask. The [last line of each log](mask-counts.txt) shows 513,577 and 23,698,868 masks respectively. To cover disconnected groups or articulations, the [union test](larger.hpp) also includes every disjoint 3 + 9 and 6 + 6 at the first prime and 5 + 10 at the second. The smaller lists already include their own unions. This gave the same totals after deduplication.

Of the 475,817 unfinished cases, the larger test at 3 ruled out 97,655, the test at 5 ruled out 298,789, and both ruled out 68,581. That leaves **147,954** cases for the second sweep. An independent [row sampling test](Colors.md) reduces this list to **57,062** before checking any sweep results. The [next pass](Extra.md) intersects these lists and checks additional colors.

## Closing every remaining case

The [record](settled14.txt) shows all six partitions. The 3-million-call sweep on 147,954 left 7,021 cases. Intersect those with the 57,062 that passed row sampling, matching both masks. That gives 3,161 cases. At 20 million calls per case, the sweep with additional colors left just ten. Retrying those with a billion-call ceiling resolved all ten. No tilings or timeouts remain. A larger ceiling only affects when we stop looking. None of the ten needed anything close to a billion calls.

The [audit](verify14.py) checks all three stages and reconstructs the intersections from the saved masks. It does not regenerate the earlier graph lists. The [record](larger.txt) groups these by the sizes of the smaller groups for 3 and 5. Its last two columns give the counts before and after this test.

## Which tile starts must agree?

Let q be the full power of p in the area. For tiles whose widths avoid p, all heights are multiples of q. In the horizontal seam graph restricted to these tiles, each connected component has all its endpoints at the same residue modulo q. Components have size divisible by p. The [first pass](projectlib.hpp) uses this for groups of p and 2p where separate components are impossible.

The [second pass](tightlib.hpp) considers **every bipartition** into two possible unions of components for selected small groups. If no feasible split separates two labels, their starts must have the same residue. This includes subgroups even when the entire group can split. At p = 2 we check possible signed sums of the lengths. At 3, 5 and 7 we use the earlier block lists including unions where needed. These are necessary conditions only. Failing to prove a coincidence merely leaves more starts to try.

## Checks and reproduction

The [comparison set](hard.txt) contains 48 cases that exceeded the initial limit in a pilot sample. With a limit of 175,000 calls the first version closed 15, the second closed 29. At 4,000,000 the first closed 46 and the second all 48. The [control test](control42.cpp) retained 3,000 known geometric tilings with distinct widths and distinct heights, including nested windmills. It tests the sweep with varying tile areas and no residue constraints. The [sample log](comparison.txt) includes CPU times, which will vary by machine. Neither check certifies all branches.

In a scratch copy of this directory with its parent folders, plantri 5.8 at the indicated path, GNU tools and an x86-64 CPU with BMI2, run

    bash fourteens.sh ../../../search/plantri

The [script](fourteens.sh) generates the masks, builds the index and runs the two passes. The second pass retains candidates that exceed 3,000,000 calls and any that pass the sweep. An empty list in all six partitions is required for an exclusion by these tests alone. The first two passes alone left the 7,021 cases above.

To finish in the same scratch directory with the lists from [the earlier scripts](Balanced.md), use the following. The final verification needs the regenerated lists and logs.

    bash screen.sh
    bash trial75.sh
    bash finalpass.sh
    bash last14.sh
    python3 -B verify14.py > fourteen-check
    diff -u settled14.txt fourteen-check
