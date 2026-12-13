# Indexing the last three splits at five

**15 + 15 is excluded.** With [the other exclusions](Extra.md), this means exactly 25 dimensions must be indivisible by five. The [5 + 20 exclusion](#twenty-five-dimensions-indivisible-by-five) leaves only **10 + 15**.

We are testing 42 rectangles of area 604,800 in a square of side 5,040, with 21 widths and 21 heights indivisible by seven. The [first count](Balanced.md) leaves 2,475,816 sets of shapes. We can save work by keeping the same subset of labels together through many different choices of orientation.

## Thirty dimensions indivisible by five

The final split in this family is **15 + 15**. Of the 31 shapes with a side indivisible by five we use 30. Pick the one to omit. Each of the two groups of 15 has to occur in the [graph table](larger.sh), allowing disjoint unions. Enumerate the smaller of the two bit masks numerically and look up its complement among the 30. Transposition exchanges these groups. The [count](pair15.cpp) is 11,413,873 pairs before choosing the other 12 shapes.

Index the choices and orientations of those 12 labels by the required counts of prime powers. After matching the two sides of the index, [the first line check](skip.hpp) only asks whether the required lines exist. It can skip computing shared starting residues. Those restrictions are applied in the actual sweep.

| Test | Remaining |
|---|---:|
| Matched pairs | 78,876,699,078 |
| Odd-side test | 7,618,763,911 |
| Graph tests at three | 281,577,423 |
| Prime powers | 148,190,891 |
| Full lines | 28,816,652 |
| Perpendicular support | 5,630,438 |
| Alternate rows first | 816,838 |
| Thirds first | 599,064 |

[All 31 records](expected15.txt) were checked with [the audit](audit15.py). The last number counts inputs to geometry, including timeouts at earlier filters. The [geometry record](completed15.txt) covers all 599,064 inputs. The first pass made 20,222,964,284 recursive calls. One input reached the limit. A [retry](last15.sh) made 4,818,120 more calls and left none. The [checker](final15.py) verifies that the retry input consists of exactly the unfinished cases and that no possible solution or timeout remains.

## Twenty-five dimensions indivisible by five

[Using column colors to rule out whole rows](Faster.md) saves 43% of first-pass CPU time on a matched 2,000-input trial. The remaining search is still open.

For **5 + 20** and **10 + 15**, fix 17 of the 19 shapes with both sides divisible by five. There are just 171 groups. The [index](quarter.cpp) can reuse all 131,072 orientations inside a group. With 10 + 15, look up both parts in the graph table. With 5 + 20, test only the five. This relaxes the requirement on the 20 and leaves extra cases for the sweep.

The [audit](audit25.py) has verified the [171 groups](expected5.txt) for 5 + 20. It checked the shape count, orientation at both primes, group membership and absence of duplicate inputs. The 25,688,755,423 initial matches became 250,146,590 at the graph test at three, 10,219,601 at the perpendicular line test and 3,292,343 inputs to geometry. The [complete geometry record](completed5.txt) has **zero unresolved cases**. Of 3,292,343 inputs, 203,218 went to the reverse pass, and 8,478 needed a final pass. The [audit](walkcheck.py) checked each input group and every list handed from one pass to the next.

For **10 + 15** the [171 input groups](expected10.txt) give 205,559,098,415 initial matches, 103,411,751 at the perpendicular line test and 19,069,119 inputs to geometry. Those are input counts. The geometry search for this split remains open. The [common cut test](Faster.md) is being used in this search.

### Finding rare lines with one byte per sum

For each direction form the polynomial ∏(1 + zʷ), using one factor for each tile width w. The coefficient of z⁵⁰⁴⁰ counts the ways to fill a line. For a marked tile of width d, remove its factor by taking the alternating sum of the coefficients at 5040 − d, 5040 − 2d and so on. We want to test the perpendicular lines for each tile occurring on at most 12 lines.

The [faster implementation](vec.hpp) stores every coefficient modulo 256. A zero residue triggers an exact check that some line really exists for every tile. A residue between 1 and 12 triggers enumeration up to the thirteenth match. If a thirteenth exists we skip that extra test, as in the original search. A residue above 12 already proves that the actual count exceeds 12. So no small positive count or zero is missed. Processing 64 adjacent sums at once is safe because the smallest tile width is 120.

The first 5 + 20 group had 1,272,826 inputs to this check. CPU time fell from 68.85 to 33.01 seconds on the same machine. Both methods left 45,144 cases, and the same 17,475 inputs to geometry after sampling. Across the first 13 groups, the original local calculation and the faster calculation on a second machine gave byte-for-byte identical lists of 255,056 inputs.

### Reversing the search direction

The [sweep](fast.hpp) follows one axis. When one tile ends alone, the next tiles must replace its whole width. Before descending a level, if the next end is a singleton and its list of replacements is short, insist that at least one replacement set is still unplaced and can start at that exact height. Multiple simultaneous ends use the direct subset-sum calculation. If the sweep reaches a limit or finds a potential solution, [try the other axis](walk.sh). An exclusion on either axis suffices. Anything left after both tests still needs investigation.

On the first 1,000 inputs of the first 5 + 20 group, the initial pass left 45 after 50,352,769 calls. The second pass cleared all 45 in 1,341,008 calls. Two machines matched the full intermediate list. The earlier solver also rejected all 1,000 after retries. This is a pilot only. The [retry script](retry25.sh) gives any remaining candidates to the earlier solver for 20 million calls each. The [audit](walkcheck.py) reports the number of unresolved cases. A nonzero number still needs work.

### Testing earlier end conditions

The [second pilot](checkahead.sh) takes the same first thousand cases from each of the two remaining families. An unfinished first pass is always tried on the other axis.

* When an outer strip spans the width, place it first by reflection. It must be at an edge since otherwise each remainder would need at least 24 pieces. All positions beneath it can be calculated in the remaining height, using only the other tiles. The [frame theorem](../../../extensions/frames/README.md) shows that this remainder would have to be irreducible at 5,040.
* Suppose a current tile ends at time t. It can end alone if a group of entirely new tiles can replace its width at t. Otherwise it needs a second tile ending then. If that tile has yet to start, draw a vertical line through it. From the current row to t this line passes through some current tile ending at e, followed by unused tiles with heights adding to t − e. The last tile in that sum must be allowed to end at t. In particular it needs a legal start at t minus its own height. All known common starting residues apply also to the ends of those group members, since their heights are multiples of the modulus.
* The [implementation](next.hpp) tries the stronger test only for small lists or near the next event. Skipping the check leaves extra possibilities in the search.

| Family | First-pass calls before | After | Timeouts before | After | CPU seconds including reverse, before → after |
|---|---:|---:|---:|---:|---:|
| 10 + 15 | 28,186,497 | 12,244,033 | 15 | 3 | 10.26 → 9.13 |
| 5 + 20 | 50,352,769 | 26,467,062 | 45 | 15 | 16.65 → 16.76 |

Both methods closed every one of these inputs on the reverse pass when needed. The [raw measurements](lookahead.txt) are from one run, and the new first-pass survivor lists matched on a second machine. The extra tests are expensive, especially in the second family. The main runs therefore still use the earlier sweep. Neither pilot timing establishes a general speedup.

## Reproduction

Use a scratch copy with the lists and binaries from [the earlier work](Balanced.md), including bothlist, bloom14, the graph tables through 12 and 15, and the screen and mods binaries. Use a C++17 compiler with GNU vector support and keep assertions on. Commands below cover the complete inputs, including the searches in progress. They can take many CPU hours. The scripts reuse completed groups.

```sh
for name in fifteengroups skip quarter pair15 vec fast cache cuttag screen mods
do
  g++ -std=c++17 -O3 -march=native "$name.cpp" -o "$name"
done
./pair15 >pairs-new
diff p15count pairs-new
bash allpairs.sh
python3 -B audit15.py >ledger15
diff expected15.txt ledger15
bash finish15.sh
bash last15.sh
diff completed15.txt last15
bash carry.sh 5 3 0 171
python3 -B audit25.py 5 >ledger5
diff expected5.txt ledger5
bash pilotrow.sh
bash updated.sh 5 12 0 171
bash retry25.sh 5
python3 -B walkcheck.py 5 >actual5
diff completed5.txt actual5
bash carry.sh 10 6 0 171
python3 -B audit25.py 10 >ledger10
diff expected10.txt ledger10
bash checkahead.sh
bash updated.sh 10 4 0 171
bash retry25.sh 10
python3 -B walkcheck.py 10
```

The [updated replay](updated.sh) uses fast for 162 groups of 5 + 20, and cache for groups 137, 139, 149, 151, 160, 161, 163, 164 and 170. The original run divided those nine first passes into chunks of 4,096 rows, summing counters and concatenating survivors in order. Each input has a separate call budget. For 10 + 15, the replay uses cuttag throughout. The live calculation reused finished passes from earlier versions, so intermediate retry counts there can differ. Always check the unresolved column.
