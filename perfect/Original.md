# The original 42-tile construction

**A score of zero is possible.** Cut a square of side 1,366,041,600 into 42 rectangles as shown. Each rectangle has area 44,430,229,831,680,000. All 84 side lengths, counting one width and one height per rectangle, are different. No pair of rectangles matches even after rotation.

![The numbered equal-area dissection](square.svg)

[Exact coordinates](solution.csv) · [Standalone Lean certificate](lean/Witness.lean) · [Coverage and score theorems](lean/Solution.lean) · [How the two pieces fit](Construction.md)

## A proof by construction

The first two columns after the tile number in `solution.csv` locate the upper left corner. Measure x from the left and y from the top. The last two columns give the width and height. Tile 1 is the first entry of the Lean list, indexed by 0. The diagram is drawn to scale, with outlines indicating cuts.

Let N = 1,366,041,600 and A = 44,430,229,831,680,000. For each row of the table check

- w and h are positive integers with x + w ≤ N and y + h ≤ N. All coordinates are nonnegative integers.
- w × h = A. For example, the long horizontal tile 21 measures 1,185,408,000 × 37,480,960. The upright tile 15 measures 62,092,800 × 715,545,600.

For each of the 861 pairs check that one ends before or exactly where the other begins in at least one direction. This gives disjoint interiors. Also check that neither side of either tile equals either side of the other. The checks all pass, as certified by `Mondrian.witness`.

The occupied area is

    42 × 44,430,229,831,680,000
       = 1,866,069,652,930,560,000
       = 1,366,041,600².

There is no room for a missing unit cell. The squares of the integer grid partition each rectangle, so every cell is occupied exactly once. Therefore the rectangles tile the square. The largest and smallest areas both equal A, which makes the score **zero**.

The original 42-piece witness settles existence on its own.

[Back to the 24-piece square](README.md) · [Formal proofs](lean/)
