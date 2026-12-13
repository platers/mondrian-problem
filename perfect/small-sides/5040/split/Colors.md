# Shrinking a tiling by skipping rows

Take every other row of a tiled square and close up the gaps. The picture is still tiled. A rectangle of height 10 becomes two rectangles of height 5, one in each picture. A height of 11 becomes 5 in one and 6 in the other. **Only odd heights require a choice.** Widths never change.

The two new pictures have the same area, so we must split the widths of the odd-height tiles into equal sums. Now every possible split gives two smaller problems of exactly the same kind. The tiles no longer have equal area, but we never used equal areas in this argument. Tiles shrinking to zero contribute nothing.


## Three pictures

When we keep every third row there are three pictures. Write the height as 3a, 3a + 1 or 3a + 2.

* In the first case all pictures receive a rows.
* In the second, add one row to a single picture. Record the width as a positive number.
* In the third, start with a + 1 rows in each picture and subtract one from a single picture. Record the width as a negative number.

The signed numbers must separate into **three equal sums**. This works for columns too. Every tiling gives a valid choice at every step. We can ignore consistency between different tests, since this only allows extra cases through.

The [Lean proof](../../../lean/Rows.lean) checks that every sampled picture still has complete rows, its area is correct, and the lengths obey the two splitting rules. In the formula for a cut at coordinate t, replace t by ⌊(t + a)/d⌋ for each offset a from 0 to d − 1. The difference of the transformed endpoints is the new height.

## Implementation

5,040 is divisible by 144. That lets us halve four times and take thirds twice in any order. The [solver](screen.hpp) runs two tests, independently on each axis.

1. Repeatedly halve up to four times. At the input and before every halving, also check that a split into thirds exists. We may exchange left and right, so the last odd piece can always get its extra unit in the second picture.
2. Enumerate first splits into thirds. Each of the three resulting pictures has to pass the first test. We may rename the pictures in the order they receive their first exceptional row. We cannot exchange two pictures just because their current sums match, since they may already contain different tiles.

For either split, keep a bitset of the sums attainable by the remaining pieces. Negative weights can be treated as positive by shifting the origin by their total magnitude. The simple three-sum feasibility test is allowed to exchange any two equal partial sums. It has no later tests on those three children. We skip expensive tests and keep cases whenever a budget expires.

| At 5,040 with 42 tiles | Before | Halve first | Then check thirds first |
|---|---:|---:|---:|
| [14 and 28](README.md) at seven | 147,954 | 63,235 | 57,062 |
| [21 and 21](Balanced.md) at seven with all exceptional sides at five vertical | 115,182 | 65,939 | 51,863 |

These are counts **before** intersecting with the longer geometry sweeps. The first row includes two cases at the limit on the first test and 13 on the second, counted at the stage in question. Neither row is an exclusion of that family. The 21 and 21 split has other families too.

On the inputs from the [larger graph lists](larger.sh) and [orientation index](balanced.sh), run `bash screen.sh` with assertions enabled. The [shell script](screen.sh) compares the [driver](screen.cpp) output with the [first](expected-still42.txt) and [second](expected-z5todo) row totals. A [positive control](screentest.cpp) retained all 4,000 actual tilings of side 144 built by straight cuts and five-piece subdivisions. The [run](screen-check.txt) hit a limit in 1,156 of 8,000 calls, which is allowed. Random test counts can vary with the standard library. The search is C++, outside Lean. The [shorter coloring proof](Thirty.md) is a separate check of one subcase.
