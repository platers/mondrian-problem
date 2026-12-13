# When seven divides exactly half the widths

At side 5,040 with 42 tiles, the common area is 604,800. Each possible shape has precisely one side divisible by seven. This page concerns the split with **21 such widths and 21 such heights**. It remains open.

## A test before we turn any tiles

In each shape, look at the side indivisible by 7. Count how often that side is also indivisible by 16. **The answer must be odd** for this split and even for the [14 + 28 split](README.md).

The area has exactly seven factors of two, so precisely one dimension of every tile is divisible by 16. By the [prime-power count](../../../lean/Perfect.lean), an even number of the actual widths avoid 16. Imagine placing every tile with its side indivisible by 7 horizontal. Getting to the actual orientation requires 21 turns in our case. Each turn changes the count by one in either direction. Hence the count at the start is odd. The [Lean proof](../../../lean/Parity.lean) uses just the area and the line sums. The same rule applies to any choice of preferred dimension, at any odd exponent of two with the corresponding side and count conditions.

There are 50 shapes. Choosing eight to omit gives 536,878,650 lists. The [first index](omit.cpp) separates an omission list into the four smallest labels and the four largest. It joins groups of four with complementary counts for each prime-exponent class, counting both dimensions. This generates each qualifying list exactly once.

| Filter | Lists left |
|---|---:|
| Total counts at 2, 3 and 5 | 5,148,655 |
| Correct parity for 21 + 21 | 2,574,303 |
| Some possible split of the odd dimensions | 2,475,816 |

The [counts by class](both.txt) give the number of shapes with a side avoiding 2, 3 and 5, respectively, followed by the number of lists.

## First subcase at five

There are 31 shapes with a side indivisible by 5. At least 23 must be used. Their number is a multiple of 5, so it is 25 or 30. Here we handle the orientation in which all these sides point in the same direction. Turn the board to make all widths divisible by 5. This fixes the orientation of those 25 or 30 shapes. The remaining 17 or 12 have two sides divisible by 5.

Group lists with the same remaining shapes. For each group the [second index](p5zero.cpp) tabulates the orientations of those shapes just once, by the counts of exact valuations at 2 and 3 and the number of widths indivisible by 7. The counts for the opposite exponents follow from the fixed totals. The already oriented pieces now need one lookup. They determine the missing counts and the number of turns.

| Step | Count |
|---|---:|
| Distinct groups of remaining shapes | 15,365 |
| [Orientations indexed](orientations.txt) | 84,647,936 |
| Matching pairs of partial orientations | 373,846,207 |
| Odd-side graph test | 56,020,454 |
| Graph test at 3 through 12 edges | 4,367,575 |
| [Smaller prime-power tests](frontlib.hpp) | 794,586 |
| A row and column through every tile | 281,545 |
| [Perpendicular lines through rare labels](front.hpp) | 115,182 |

All 115,182 deferred cases in the [last record](lines.txt) have exactly 25 sides indivisible by five. The [short coloring proof](Thirty.md) independently rules out 30 in a single direction, for every split at seven. The [row sampling test](Colors.md) reduces these to **51,863** independently of the geometry sweep. A separate [5 + 25 calculation](Five.md) excludes that mixed case. The [10 + 20 calculation](Extra.md) also leaves no survivors. The [15 + 15 and 5 + 20 exclusions](Index.md) leave just 10 + 15.

## Accelerating the sweep

The [new sweep](multi.hpp) follows the same line tests as the [earlier passes](README.md). When a single tile ends, its replacements must have smaller widths. Equal area and distinct widths make each new height strictly larger than the old height. This bounds the earliest next event.

A tile ending alone needs enough new tiles to fill its width. If it could instead end with another tile, follow a perpendicular line through that other tile back to the current line. The time difference from an earlier end to the tie must be a sum of unplaced heights. Reject that explanation if the sum requires any placed tile, or if no unplaced label can participate.

At a tie, the total width of the ending tiles must be replaced. Subtract any forced new widths. For long lists the solver constructs the remaining combinations directly. Divide by their gcd, record possible sums in a bitset as each candidate is added, and walk those bitsets backwards to list just the matching subsets. A [direct test](checkmulti.cpp) verified this step on 3,000 inputs. A [separate check](checkzero.cpp) recomputed the orientations for 155 selected lists without the second index. Both [comparisons](controls.txt) matched.

A group of 21 edges at 7 could separate into components only if it can split as 7 and 14, possibly with the 14 itself split. The [component test](multilib.hpp) tries every possible seven and checks the complement in a [Bloom filter](bloom.cpp) containing all listed fourteens and all disjoint pairs of sevens. A false positive only forgoes a coordinate restriction. We require a shared residue only when every feasible partition keeps the relevant tiles together.

## Reproduction

Use a scratch copy with the mask files generated as in [the earlier pass](README.md), including the lists through 12 and 15. Run the [script](balanced.sh) from here with GNU tools, little-endian 64-bit arithmetic, Python 3.10+ and a C++17 compiler. Keep assertions on.

    bash balanced.sh

The script checks the selection totals and both comparisons, then runs three partitions of the remaining geometry test with a limit of 1,100,000 recursive calls per case. Any timeout or candidate requires further checking.

## Reusing the completed part of a sweep

The [checkpoint](prefix-check.txt) covers the first 60,000 out of 115,182. The three workers each read 20,000 cases. They excluded 46,362 in total and left 4,522, 4,534 and 4,582 at the call limit. The rest of this pass was superseded.

The [join](recoverzero.py) checks all retained masks against their exact partition. It removes only definitive exclusions from the [51,863 passing row sampling](Colors.md). This leaves **32,870** with the rest of the original list fully accounted for. The [accelerated sweep](quickmod.cpp) uses [additional colors](Extra.md) and a limit of five million calls per case. Only 238 cases reached the limit. A [longer pass](deepest.sh) resolved all 238. This **excludes every case** with 21 + 21 at seven and all the sides avoiding five in the same direction. The [replay](resume-zero.sh) runs just the prefix, then repeats the join and accelerated sweep. Finish by running `bash deepest.sh`, then `python3 -B verify-zero.py` to reproduce [the record](zero-final.txt).
