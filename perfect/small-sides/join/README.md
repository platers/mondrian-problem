# Only one possible square below 7,560

**It would have to be [5,040 with 42 tiles](../5040/README.md).** This is a computer-assisted exclusion of the other cases. The geometry and graph enumerations here are outside Lean. There is no claim of a tiling at 5,040 or 7,560.

The [previous exclusions](../gap/README.md) take us through 6,719 and cover two more cases at 6,720 and 6,840 and the 35-tile case at 6,930. A common prime factor of all dimensions would give a square below 5,040 by division. Thus the tests for reduced squares apply throughout. The [complete list](../gap.py) uses the earlier classifications through 26 tiles.

| Side | Tiles | Available shapes | How excluded here |
|---:|---:|---:|---|
| 6,720 | 32 | 49 | Match the groups at 7 and 2 |
| 6,930 | 33 | 50 | Match the groups at 7 and 11 |
| 6,960 | 29 | 34 | [Prime-count theorem](../../Prime.md) |
| 7,020 | 27 | 36 | Eight possible groups at 13 |
| 7,020 | 39 | 43 | Four omissions |
| 7,140 | 34 | 49 | Groups at 17 and 7 |
| 7,140 | 35 | 38 | Three omissions |
| 7,200 | 30 | 34 | Four omissions |
| 7,440 | 31 | 35 | [Prime-count theorem](../../Prime.md) |

## Why matching works

Label a shape by its two lengths, ignoring order. For each prime p, the widths indivisible by p form a group. The heights indivisible by p form another. When p divides the area these two groups are disjoint and a label in either group has a forced orientation. The sizes are multiples of p. Small groups must also pass the [seam graph test](../blocks/README.md), including all allowed unions. The larger groups can safely be left untested. All graph tables are necessary conditions only.

At 6,720 and 6,930 there are respectively 29 and 30 shapes with one dimension indivisible by seven. At most 20 of the other shapes can be used. After turning the whole square if necessary, the two sizes for seven must be one of

    0 + 14, 7 + 7, 0 + 21, 7 + 14, 0 + 28, 7 + 21, 14 + 14.

We use tables for 7 and 14, allowing every subset for 21 or 28. For equal sizes we take just one ordering. The [counting theorem](../../Bounds.md) specifies residues for the number of widths in each prime exponent class. The counts of two disjoint partial choices add, so one exact table lookup can find all compatible completions.

### Side 6,720

Here the common area is 1,411,200. Ten shapes have an odd dimension, seven of them already decided by the groups at seven. For all the odd widths, the corresponding heights must split into two sets with equal sum. This follows by coloring columns alternately and subtracting their areas. The analogous constraint holds for odd heights. There are 336 disjoint choices after these tests, including choices with one part empty. Match their seven shared labels exactly.

The [index](zip.cpp) gives each of the remaining 17 labels three possibilities, absent or in either orientation. It stores all 129,140,163 assignments once, by count and residues of the exact width exponents 1 through 6 at two, and 0 and 2 at three and five. The other residues follow from the odd groups, complementarity and the total. Test the groups at three up to size nine and at five up to size ten. A shared hash is only a preliminary filter. Membership is checked again for each prime. A [second pass](cut.cpp) uses the [15-edge table](fifteen.cpp) at five.

### Side 6,930

Here the area is 1,455,300. It contains exactly one factor of 11. Every shape belongs to a group at 11, and the smaller group is empty or has 11 tiles. The graph table has 28,292 possible groups of 11. The [second index](sixty.cpp) compares their restrictions to the 30 labels at seven, trying both orientations of the split at seven. Outside those 30 labels, the smaller group at 11 forces some labels. Every remaining label is absent or points the other way. Store the 2²⁰ subsets by count and the 2,700 possible combinations of residues at two, three and five. As before, check small groups at three and five.

| Side | Enter line tests | Pass line tests | Enter sweep | Recursive calls | Unresolved |
|---:|---:|---:|---:|---:|---:|
| 6,720 | 1,799,332 | 816,749 | 280,332 | 1,396,908,686 | 0 |
| 6,930 | 21,795 | 4,812 | 1,395 | 10,139,912 | 0 |

The [sweep](../gap/advance.hpp) tries a necessary ordering along one axis. An exhausted search on that axis suffices for exclusion. A possible drawing or a call limit counts as unresolved. The caps are one million and five million calls per input respectively.

## The rest of the interval

At 7,020 with 27 pieces, 19 shapes have a dimension indivisible by 13. We need exactly 13, all pointing the same way. The eight graph possibilities give 5,440 choices of shapes and just 47 pass the prime tests. With 39 tiles, each shape has exactly one side divisible by 13. Try the 11,375 groups of size 13 and the empty group against the 123,410 ways to leave out four shapes. This gives 2,544 matches.

At 7,140 with 34 pieces, the area is 1,499,400, with exactly one factor of 17. The [matching program](pair17.cpp) tries two cases. For 17 + 17 the graph calculation on 922,222 representatives gives 2,256,084 possible groups. Match disjoint pairs by the residues at two, three, five and seven. This gives 2,685 pairs up to transposition. For 0 + 34, all orientations are fixed. Among the 49 labels, seven have width indivisible by seven and 22 have height indivisible by seven in this orientation. Choose multiples of seven from each and match subsets of the other 20, obtaining 16,360,994 possibilities. None of either kind passes the smaller graph tests. At three we skip groups of 12, retaining all such groups.

The [direct search](../gap/outside.cpp) handles 7,140 with 35 tiles and 7,200 with 30. For a prime count p of 29 or 31 the bound 360p already exceeds both 6,960 and 7,440.

## Replay

The [first record](expected.txt) includes SHA-256 hashes of intermediate lists and the [second record](later.txt) contains the later exclusions. The quick check verifies the recorded counts. A full replay generates graphs with plantri, rebuilds the programs in C++17 and compares the results. Use the same plantri setup as in the [block search](../blocks/README.md). Use two empty scratch directories. From this folder run

```sh
python3 -B audit.py
P=/absolute/path/to/plantri
S=$(cd .. && pwd)
for run in rerun later
do
    tmp=$(mktemp -d)
    cp *.cpp *.py *.txt *.sh "$tmp/"
    (cd "$tmp" && bash "$run.sh" "$P" "$S")
done
```

The first replay uses five workers by default. Set JOBS to change it. The two replays are self-contained given the source tree, plantri, Python 3, a C++17 compiler and the ordinary shell utilities. They use the same algorithms as the recorded runs. A replay checks reproducibility, and does not independently verify the logic of those algorithms.
