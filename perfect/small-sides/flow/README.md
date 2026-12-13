# Excluding short sides by matching endpoints

**All sides below 3,960 are excluded.**

The [earlier check](../README.md) excludes every side below 3,360. We start at 3,360 and apply the same shape and valuation filters to the smallest possible successful side. This side is even, by the [seam argument](../../Followups.md). We can skip k ≤ 24, by the [classification](../../search/Minimum.md).

## An extra constraint on small groups

For a divisor q of n, keep just the tiles with height nonzero modulo q. Project each tile onto a horizontal interval, weighted by its height modulo q. At every x coordinate the total weight of intervals starting there must equal the weight of intervals ending there modulo q. Compare the two neighboring columns. Each carries height n, and the exterior carries zero. The same test works with the axes exchanged.

This means we can reject groups of tiles without making a drawing. A single interval cannot balance. Two would have to coincide, which would repeat a width. With q = 2 the endpoint graph has all degrees even. Walking its edges in closed tours gives a choice of signs making the lengths sum to zero. Thus the number of odd heights, if positive, is at least four. The code tests the signed sum by trying subsets, or with a bitset when the scaled sum is small enough.

For the other moduli we check small groups with a recursive search.

1. Put one interval at the origin, from zero to its length. Other endpoints may have negative coordinates. Track the total span and require it to be at most n.
2. Pick a position with an unmatched weight. In a valid completion some unused intervals meet this position and together balance it. Try every such subset with each interval starting or ending there. Their opposite endpoints are forced by their lengths. Merge weights at coincident coordinates.
3. If more than twice as many positions are unmatched as there are unused intervals, reject. If everything balances but some intervals remain, the remaining intervals must balance independently. They may be translated as a group to start a new check.
4. Accept an inconclusive branch if the check reaches its work limit. This weakens the filter and cannot remove a genuine tiling.

The procedure allows intervals to begin at different times and meet later. For example, two independent groups may start at different x coordinates before the first ending event. A sweep that allowed new starts only at ends would be unsafe for this modular test. The final full-coverage sweep in the [earlier algorithm](../README.md) has a different justification. There every interval has positive weight and the sum is exactly n. An additional start without any end would exceed n.

## Computation

[flow2.cpp](flow2.cpp) checks both directions modulo the primes of n. For up to eight relevant intervals, the endpoint test runs as above. Bigger groups can skip the test. For small groups of shapes, cache every feasible split between horizontal and vertical orientations. This can rule out a whole set before any other tile is oriented.

[flow3.cpp](flow3.cpp) specializes the 3,360 by 3,360 case with 28 tiles. Here the common area 403,200 has 2-adic valuation 8, and 32 divides the side. For q in 2, 4, 8, 16, at most one side of a given tile can be nonzero modulo q. This makes the subset of shapes with nonzero weights sufficient to identify both the weights and the interval lengths. Split the shapes with a side not divisible by 4 first, checking both parity and the separate even count of sides divisible by 2 but not 4. Continue with the filters modulo 8 and 16 when the relevant orientations are fixed.

[rare.cpp](rare.cpp) uses a further shortcut at side 3,780 with 27 pieces. Exactly 25 available shapes have one side avoiding 7. A minimal successful side needs at least one direction with a positive count of such sides. On each axis that count is a multiple of 7. Thus the total across the two axes is 7, 14 or 21. By transposing, we can take the smaller group to have size 0 or 7. Of the 480,700 seven-element subsets, only 262 pass the endpoint test. Try the empty group or a surviving subset, checking the complement too when it has seven elements. The two directions in a 7 plus 7 split are interchangeable. The other orientations are then determined on those shapes.

There is an additional necessary test before fixing any orientations. Combine both projection groups for a prime on the same interval of length n. Since each projection balances separately, the combined group must balance too. Apply this to odd weights and to small groups for the prime 3. The orientation search at side 3,780 covered 125,596,764 selected shape sets. The first of 15 batches was also repeated locally with the same counters.

The final stages test full row and column patterns and run the [two-axis sweep](../README.md). The file [records.txt](records.txt) reports n, k, part index, number of parts, selection nodes, total shape sets, orientation nodes, oriented sets, sets passing initial line checks, sets reaching the final sweep, calls to that sweep and outcome. Each part repeats the selection traversal. No stopped branch counts as excluded in the full search.

[exercise.cpp](exercise.cpp) checks the modular filter against direct placements of distinct intervals on boards of lengths 3 through 6, for moduli 2 through 6 and arbitrary nonzero weights. Of 25,235,368 trials, 5,070 nonempty configurations balance. All pass the filter. This regression test supplements the reasoning above. The exclusions are computer-assisted and outside Lean.

The [audit summary](checked.txt) combines the batches at each size.

## Reproduce

Use a scratch copy with Python 3.10 or later, GNU command-line tools and a C++17 compiler. The audit independently checks that the arithmetic case list is covered and that every part reports exclusion. The last two commands repeat the full enumeration with up to 15 CPU workers.

```sh
python3 -B audit.py 3960
c++ -O3 -std=c++17 exercise.cpp -o exercise
./exercise
bash run.sh
bash solve27.sh
```
