# Matching starts to colors in the sweep

A row coloring can constrain placements even after a list of dimensions has passed the [area tests](Colors.md). Start with the [three-color sweep](../Draw.md). Also try eight, four or two colors and, separately, five. This uses the [arrow identity](Thirty.md) on the horizontal grid lines.

First divide all heights and the vertical extent by their gcd. Every horizontal boundary really is on this coarser grid. Follow a vertical line through a tile from the bottom of the square and sum the heights before it. This scaling needs no change in the widths.

For a period dividing the new height, ignore pieces with height divisible by the period. Assign a starting color to the others. Each sends its width from that color to its ending color. During this enumeration, the sum of the absolute imbalances cannot exceed twice the sum of the widths still to assign. One more piece can repair at most its width at two colors. Pin one start to zero and restore every cyclic translation. Each complete assignment now has a bit. An actual start eliminates every bit with the wrong color. When none remain, that partial placement fails.

The [solver](mods.hpp) skips tests on large sets. If it finds 64 assignments it drops that condition. Among 8, 4 and 2 it keeps only one test. This approach is a filter. Any survivor, including a timeout, still needs checking.

## Controls

The [positive test](cyclecheck.cpp) constructs 20,000 valid tilings by straight cuts and checks actual starts in both directions. Areas are allowed to differ. Every tested start passed. The [counts](cycle-check.txt) vary with the standard library. On a [fixed trial](trial75.txt) of 75 hard cases, the three-color version left 51 and the extra tests left 43 at 600,000 calls each. The [record](trial75-counts.txt) has the extra tests first. This sample was selected for difficulty.

Run `bash trial75.sh` after generating the earlier mask files and bloom14. The [driver](trial75.sh) builds both solvers. After [the second sweep](smallset.sh) and [sampling](screen.sh), the [intersection](intersect.py) checks the partition counts, surviving masks and call limits for 14 + 28. The [next pass](finalpass.sh) retries the intersection at 20 million calls per case. The [final retry](last14.sh) cleared every remaining case. The [coverage check](verify14.py) accounts for the earlier limits.

## The 10 + 20 split at five

For the 21 + 21 split at seven and 30 exceptional dimensions at five, we can group by the **one missing shape** among the 31 with one side indivisible by five. The [index](groups30.cpp) places all orientations of the other 12 shapes into buckets by the same counts as the [5 + 25 calculation](Five.md). Subdivide each bucket by exactly which shapes have odd width and which have odd height. That lets the odd-side test reject a whole sublist before touching any individual entries. On the 30 fixed labels we can choose all ten widths indivisible by five from the list of 74,210 possible ten-element masks.

Use `bash prep-mix.sh` and then `bash ten.sh` in a scratch copy with the earlier lists available. The [script](ten.sh) runs the index, first line tests and row sampling. The first of 31 groups starts with 345,533,860 matched pairs, then 46,066,281 with valid odd-side tests and 881,531 with valid graph masks at three. Line and prime-power checks leave 16,927. Row sampling leaves 2,509. Those 2,509 candidates were identical on two machines.

All [31 groups](ten-expected.txt) together gave 10,854,752,154 pairs and 43,564,938 after the graph tests at two and three. The first line and prime-power tests left 914,747. Row sampling reduced that to 153,835 for the [geometry sweep](ten-geometry.sh). Exactly 19 reached the limit of three million calls. The [retry](last10.sh) cleared all 19 in 65,607,449 calls combined. **This excludes 10 + 20.** The [audit](audit-ten.py) checks each row of counts and the masks retained by each group. It uses the output of ten.sh. Build quickmod.cpp as in [the other search](resume-zero.sh) before running the geometry sweep.


Run `bash ten-geometry.sh` followed by `bash last10.sh` with both quickmod.cpp and mods.cpp compiled as in resume-zero.sh. Those programs differ only in logging frequency. The [check](check10.py) verifies the concatenation and partition sizes, that the retained cases were exactly at the limit and the final output was empty. The [record](ten-proof.txt) lists each first pass followed by the retry.

The [15 + 15 exclusion](Index.md) finishes the family with 30 dimensions indivisible by five.
