# A faster 36-tile exclusion at side 5,040

There are two groups of labels with a side indivisible by seven. Which axis gets that side determines the group. Here we consider the cases where the groups contain 21 tiles in total. The other 15 chosen tiles have both dimensions divisible by seven.

The [enumerator](new36.cpp) uses the same disjoint lists, valuation counts, and [modular tests](faster36.hpp) as [the earlier version](core36.cpp). Check first that a possible row and column go through each tile.

## Skip rows and track the colors

[Skipping rows](split/Colors.md) works at either tile count. The [implementation here](row36.hpp) uses the same 42 places in memory. We leave six empty, with width and height zero. This has no effect on any sum. Its 3,000-step cutoff keeps every unfinished case. The code receives the dimensions directly from the 36-piece search.

Use the [single-axis sweep](sweep36.hpp) on the direction with fewer possible lines. Every real picture has such a sweep. A conflict in this relaxed problem excludes a picture even without testing all perpendicular lines. The [changes of row](split/Balanced.md) include the same tests when one or several tiles end. The sweep needs two additional observations.

1. A piece as wide as the square can be moved to the top by sliding the portion above it down by the height of the piece. This preserves all dimensions. If such a piece exists, require it to start at the top.
2. Suppose at most twelve heights are indivisible by three. Color rows cyclically from zero to two. A height leaving remainder one contributes an extra row in its starting color. A height leaving remainder two has a deficit of one row in the color two steps after its start. As in the [sampling rule](../../lean/Rows.lean), all three signed totals must agree. Enumerate all assignments of starting colors to these pieces. When a tile begins, keep only assignments agreeing with its current start. An empty list rejects the branch. If 64 assignments are found, skip this condition.

The other shortcuts in the sweep are necessary tests described for the [14 + 28 search](split/README.md). The final call limit also applies here. Reaching it causes the program to report an open batch.

## Checks

In [paired trials](trial36.txt) on partition 0 of 1,500 the old and new methods agreed through the full line counts. This tested 8,582,274 matched pairs for 0 + 21 and 3,781,282 for 7 + 14. The last two columns are the number of sweeps and recursive calls, which need not agree. In the 7 + 14 trial the calls fell from 3,049,088 to 361,444. The two trials on both solvers ended in exclusion.

The [full results](checked.txt) for 0 + 21 cover **13,643,255,604** matched pairs. Of these, 656,962 passed both line tests and 68,446 entered the sweep. All were excluded.

The results for 7 + 14 cover **5,758,247,084** matched pairs. Of these, 695,462 passed the two line tests and 20,867 went into the sweep. No cases were left. The [replay script](run.sh) uses the faster implementation for modes 0 and 1 and the earlier one for modes 2 and 3. Lean checks the underlying row sampling rule. The enumerations and their completeness have separate mathematical and C++ arguments.

### Checking a longer prefix

At 0 + 21, we ran both programs on the same 60,000,003 choices of the 15 tiles having both dimensions divisible by seven and their orientations. They matched at every checkpoint through the two initial line tests. Across **10,657,144,616** pairs this reduced recursive calls from **43,313,234,153** to **6,833,119,791**, a factor of 6.34. This is a comparison of calls. Their costs need not be the same.

The [three rows](check60.txt) list partition, cursor, matched pairs, calls to the preliminary tests, passes at two, five, three and both lines, then sweeps and recursive calls for the original and accelerated solvers respectively. The cursors 60,000,001 through 60,000,003 reflect interleaving.
