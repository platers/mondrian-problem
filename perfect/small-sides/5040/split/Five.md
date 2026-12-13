# When exactly five widths avoid five

**At side 5,040 with 42 tiles, the split 21 + 21 for seven rules out 5 + 25 for five.** Here a split at a prime counts the widths and heights indivisible by that prime, in either order. Each rectangle has area 604,800. The [all-vertical case](Thirty.md) has a separate shorter proof. With 30 exceptional dimensions, [10 + 20](Extra.md) has also been excluded. The [15 + 15 calculation](Index.md) finishes that family.

## Fix which five turn

Transpose the square so that the smaller group is horizontal. The [enumerator](thirtymix.cpp) uses the 2,475,816 shape lists from the [parity and odd-side tests](Balanced.md). Only lists with 30 shapes having a side indivisible by five apply. The other 12 pieces have both dimensions divisible by five.

* Select the 12 and index their orientations by the counts of prime exponents at two and three and by the number of widths indivisible by seven. The 15,194 distinct choices each have 4,096 orientations.
* On the 30, start with every dimension indivisible by five pointing vertically. Turn a group of five. The [modular graph proof](../../blocks/README.md) gives 155 possible groups of five among the 31 shapes. Keep only groups entirely contained in the chosen 30. The other group has 25, so we have fixed all 30 orientations.
* The resulting prime counts tell us exactly which bucket of the index to use. As a cross-check the program asserts all the required congruences on every emitted pair.

## Finish

| Step | Left |
|---|---:|
| Matched pairs | 25,301,004 |
| Odd-side test | 4,674,747 |
| Graph lists at three | 186,562 |
| Smaller prime powers | 41,621 |
| Lines on both axes | 6,138 |
| Perpendicular support for rare labels | 2,679 |
| [Halve first](Colors.md) | 1,231 |
| [Thirds first](Colors.md) | 949 |
| One million sweep calls per case | 34 |
| Fifty million sweep calls per remaining case | **0** |

The [sweep](phase.hpp) uses the [three-color and strip rules](../Draw.md) and the [component restrictions](Balanced.md). The first sweep examined 165,035,193 states. Retrying the 34 timeouts took 59,578,721 in total. Every branch failed within the second limit. None produced a candidate tiling.

Use `bash five.sh` after preparing the inputs from [the earlier search](balanced.sh). The [script](five.sh) compares the [record](five.txt) and requires that the final list be empty. This is a computer-assisted exclusion. The sampling lemmas are in Lean and the exhaustive checks are in C++.

## Rechecking the last 949 with fewer assumptions

The [comparison](crossfive.sh) repeats the final 949 cases without any restrictions from how the modular graphs break into connected components. The [basic sweep](loose.cpp) left 28 at a 20-million-call limit. The [second run](direct.cpp) retained the same relaxation, added [cyclic row tests](Extra.md) and resolved all 28 within its 30-million limit. The [call totals](cross-five.txt) were 3,235,667,425 and 210,676,989 respectively. This checks the last stage with different pruning. It shares the initial candidate list and the sweep implementation. To reproduce, run `bash crossfive.sh` after `bash five.sh`.
