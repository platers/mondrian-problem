# Using column colors to rule out entire rows

A horizontal row must use each column once. If the column colors repeat red, white, blue, the **end** color of one tile must be the **start** color of the next. Whenever the two ends of the board have the same color, every color starts and ends equally often. This remains true even if we forget which order the tiles appear in.

The useful case is when the dimensions already force each tile's column colors, up to shifting or reversing the whole pattern. Then we can remove bad rows before trying to stack any of them.

## How to find the forced colors

First divide the widths and the board width by their greatest common divisor. All horizontal coordinates divide too. Let m divide the resulting board width. Try m = 2, 3, 4, 5, 7, 8. Every tile whose width is a multiple of m can be ignored for that test. For each of the others, try a left edge color r. Its right edge color is r plus its width modulo m.

For each color, the total heights of the tiles starting there must equal the total heights of those ending there. This follows by adding the preceding row rule over all rows. It is also the column form of the [potential identity](../../../lean/Perfect.lean).

Shift the first remaining start to zero. If the total absolute imbalance over the colors exceeds twice the sum of heights left to assign, abandon that choice. Each new tile can change the total by at most twice its height. Restore all shifts of each assignment. Large searches and lists reaching 64 assignments are ignored. Otherwise keep a color test if every assignment is a translate or reflection of the first. Reflection exchanges the roles of starts and ends and permutes the colors, preserving balance on each row.

## How the solver uses the colors

For any function f of the column color, give each tile the number f(left) − f(right). On a row the sum telescopes to zero. When a set of tiles ends, its replacements must have exactly the same sum. [Lean verifies the identity for actual rows and row changes](../../../lean/RowColors.lean). The tests for finding the allowed colors, the code and the enumeration are outside Lean.

[The implementation](cache.hpp) adds these numbers for the retained color tests, using unsigned arithmetic modulo 2⁶⁴. A collision can keep an extra row. It cannot discard a genuine row because every genuine row sums to zero for every f.

The solver also saves subsets of the 28 widest tiles with total width at most 5,040, grouped by total width. A choice from the other 14 tiles needs just one lookup and a test of the color sums. This covers all subsets in the same order as the earlier recursion. With a strip running from top to bottom every horizontal row must contain that strip, so only count those rows when selecting which direction to try.

## Matched trial

The two solvers took exactly the same first 500 inputs of groups 0 and 17 in each remaining split at five. All 2,000 cases were closed after retries. The table reports only the first pass at 250,000 calls per input on the same machine.

| First pass | Earlier | Column colors and lookup |
|---|---:|---:|
| Recursive calls | 87,387,662 | 49,977,729 |
| Inputs needing another pass | 71 | 27 |
| CPU seconds | 27.56 | 15.67 |

This saves **43% of CPU time** on these samples. It does not predict the completion time of the whole search. A separate [positive control](cachetest.cpp) checked 20,000 random tilings, in both orientations. All 417,332 tested rows passed. Those counts can vary across standard libraries.

[Trial log](cachelog.txt) · [Benchmark](cachebench.sh) · [Search instructions](Index.md)

The [additional workers](assist.py) take groups at the upper end of the queue while the earlier workers process the low end. They use the new solver in both orientations and the earlier solver for the 20-million-call retry. A completion marker records that a group was processed. Any remaining cases are kept in the retry file. [The same audit](walkcheck.py) checks all groups. A timeout is always an open case.

To reproduce the benchmark in a scratch copy after generating the input lists and the earlier solver, run `bash cachebench.sh`. The script compares first passes and runs the reverse checks and final retries. For an equivalent full exclusion check the original ascending queue can still run on its own.

## Checking the lookup table

After the benchmark, run `bash checktable.sh`. [This test](checktable.cpp) uses the first 100 inputs of each sample, in both orientations. It asks for every full row and every single-tile replacement. It separately lists all subsets using the original recursion, applies the same strip and color conditions, and compares the resulting ordered list with the lookup result. [All 34,400 lists matched](checktable.txt). There were 171,762,164 subsets before the filters, of which 78,518,573 remained. This checks the lookup implementation. The mathematical justification for the filters is separate.

## A cut that works in every coloring

The [new solver](cuttag.hpp) can also use assignments that disagree about the exact colors. Draw an arrow for each tile from its left edge color to its right edge color. Divide the colors into two sets. On every row, the number of arrows passing from the first set to the second must equal the number passing back. This is the [row identity](../../../lean/RowColors.lean) for a function taking values zero and one.

For the first assignment, enumerate each division up to exchange of the two sets. Write down the two lists of crossing tiles. Keep a pair of lists only if **every** possible assignment admits a division producing those same two lists. The actual division may vary with the assignment. To test one, force both ends of every crossing arrow. All other arrows must connect equal values. Propagate these equalities and reject any contradiction. Translations only relabel the vertices. If the assignment list reaches 64 entries the solver skips that modulus.

The row equality also applies when one group of tiles replaces another. Each retained equality contributes a number to a sum modulo 2⁶⁴. A collision can admit an extra case. An actual tiling always satisfies every retained equality.

On the same first 500 inputs from groups 0 and 17 of **10 + 15**, with 250,000 calls allowed per input, the two versions gave the following results on the same CPU.

| Method | Calls | Retries | CPU seconds |
|---|---:|---:|---:|
| Previous column test | 20,641,408 | 13 | 7.07 |
| Common cuts | 12,060,830 | 9 | 4.79 |

A reverse pass with 20 million calls cleared both lists. The [regression test](color-verify.cpp) also checked 417,332 rows on 20,000 randomly split rectangular tilings in both orientations on the test host. It includes repeated shapes and unequal areas. The shuffle algorithm may differ between standard libraries. This trial is a check on the implementation, with no extrapolation to all sizes.

After generating the inputs in [the index replay](Index.md), repeat the timing trial in a scratch directory with the required graph tables.

```sh
c++ -O3 -std=c++17 color-verify.cpp -o check-colors
./check-colors
(head -500 small-10/list-0 && head -500 small-10/list-17) >standard
for f in cache cuttag
do
    ./"$f" 250000 0 1 <standard >"$f.early"
    REVERSE=1 ./"$f" 20000000 0 1 <"$f.early" >"$f.again"
    test ! -s "$f.again"
done
```
