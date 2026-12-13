# At the lower bound

**Side 5,040 remains open.** For a least solution at this side, the [arithmetic sieve](../size.py) and the [minimum-count classification](../../search/Minimum.md) leave eight tile counts. We have excluded 25, 27, 28, 30, 32, 35 and 36. **If a perfect tiling exists at 5,040, it has exactly 42 tiles.** Nothing in this folder raises the lower bound beyond [5,040](../blocks/README.md).

## Split by seven

Use the [balanced graphs](../blocks/README.md) for tiles with an edge length not divisible by 7. Record separately those with such a width and those with such a height. Every group has size divisible by seven. We may turn the board to put the smaller group first. The number zero is allowed on one axis. It cannot occur on both for a least side. Use the exact graph lists for groups of seven and the relaxed path lists for 14, including unions of two disjoint seven-element groups. Larger groups may be kept without testing their graph.

* **25 and 27** use the direct [choice and line tests](../blocks/lines.hpp) through [a short driver](boundary.cpp).
* **28** has one factor of 7 in the area. Every shape contributes to one of the two groups. For the 0 + 28 and 7 + 21 splits, choose the small group, then the shapes with a side avoiding 2 or 3. Check the orientations and combine with subsets of the remaining 25 shapes. For 14 + 14, join disjoint masks from the list of 38,537,785 pairs of groups or single blocks, using their valuation counts. See [joining.cpp](joining.cpp).
* **30 and 32** have two factors of 7 in the area. Select the groups totalling at most 21 shapes. Join their signatures with those of the other selected tiles whose sides are both divisible by 7. These others need both orientations unless square. See [qmid.cpp](qmid.cpp).
* **35** again has one factor of 7 in the area. For each of 5,653,761 choices of the smaller group, match the seven omitted shapes needed to get down to 35. This takes 72,621,809 candidates through the additional prime tests and 136,720 into the line checks. See [quick35.cpp](quick35.cpp).
* **36** has 29 shapes with exactly one side avoiding 7, and 19 other shapes. At least 17 of the first kind must appear, so the total of the two groups is 21 or 28. [core36.cpp](core36.cpp) uses modes 0 and 1 for 0 + 21 and 7 + 14. Modes 2 and 3 cover 0 + 28 or 7 + 21, and 14 + 14 respectively. In each 28-shape case the two groups omit exactly one of the 29 possibilities. All four cases are excluded. The [accelerated search](Draw.md) handles the two 21-shape cases.
* **42** has 50 available shapes. The area contains 7 exactly once. In mode 0 the smaller group has size 0 or 7, with 2,182 choices in total. [forty.cpp](forty.cpp) indexes those choices by signature and matches them with the 536,878,650 possible sets of eight omitted shapes. This rules out the 0 + 42 and 7 + 35 splits. Mode 1, the [14 + 28 split](split/README.md), is now excluded too. Only [21 + 21](split/Balanced.md) remains open. The index for 14 + 28 leaves 8,533,867 candidates. The first geometry pass and larger graph lists reduce this to 147,954 unfinished cases. [Sampling rows](split/Colors.md) reduces those to 57,062. A separate [three-color test followed by four and eight colors](split/Thirty.md) excludes 30 sides indivisible by five pointing in the same direction, for any split at seven. For 21 + 21, the [mixed case 5 + 25](split/Five.md) and [all 25 in one direction](split/Balanced.md) are also excluded. The [5 + 20 exclusion](split/Index.md) leaves just **10 + 15** at five. The [15 + 15 search](split/Index.md) rules out the last way to use 30 dimensions indivisible by five. The [10 + 20 search](split/Extra.md) finished with no survivors.

A signature counts the widths in each exact prime-exponent class modulo that prime. The top exponent follows from the total. The heights follow by complementary exponents in each tile. We require the [prime counts](../../Bounds.md) for the full drawing. The two lists used for a join supply complementary signatures. We also check the mod-3 and mod-5 graphs for small groups, and partial modular flows as in the earlier [endpoint test](../flow/README.md). A timed-out modular test keeps the candidate. In the final sweep a cap reports an open case.

## A faster geometric test

Read the drawing one row at a time, jumping to the next tile end. Store all ways to make a full row and index them by each included tile. A tile of height h must start no later than n − h. No further event can occur before an active end or the earliest possible end of a newly started tile. All unused tiles whose deadlines precede that event must start now. Use the shortest applicable list of rows.

[The faster sweep](rush.hpp) for 35, 36 and 42 adds three checks.

1. When one rectangle ends alone, its replacements have total width exactly equal to that rectangle's width. Use a lookup of the subsets that fill just this gap if it is shorter than the list of full rows. Allowing extra rows here is safe for an exclusion.
2. A tile at height t must have other tile heights adding to t above it and to n − t − h below it. Precompute both subset tests. Every tile that still has to start needs at least one remaining legal time.
3. For each active tile, take a vertical line across its interior. The section below it can use only unplaced tiles. If a subset sum for that section is impossible without a tile already active or retired, reject the row.

Apply the same reasoning on the perpendicular axis. Every chosen row and column must intersect in exactly one tile. These are necessary conditions. The search reports any possible survivor for separate verification.

## Reproduction

[The input list](inputs.txt) includes 24, already excluded here because its minimum side is 4,435,200. In [the records](records.txt), a mode label precedes the twelve fields described in the [earlier search](../blocks/README.md). The [audit](audit.py) checks recorded coverage and lists unresolved cases. For 42 mode 1 the separate [multi-stage record](split/settled14.txt) and [reproduction steps](split/README.md) take the place of a single row in records.txt. The [mask counts](groups.txt) count individual blocks before combining smaller ones.

Use a scratch copy of the full project, keeping the sibling blocks folder. With Python 3.10+, GNU tools, a C++17 compiler and plantri 5.8, run from this folder

    python3 -B audit.py
    bash run.sh ../../search/plantri

The second command regenerates the masks and repeats the recorded batches. It requires several GB of memory. The [summary](checked.txt) lists partial and complete entries separately.

### Regression test

[The geometry comparison](audit_sweep.cpp) creates 3,000 valid squares, half starting with a five-piece arrangement that has no full cut. It then turns individual pieces or subsets, preserving the total area and testing the resulting lists as well. The original and accelerated sweeps agreed on all 9,000 cases. They accepted 3,441 lists, including all 3,000 known tilings, and rejected 5,559. This checks the geometric stage in isolation. Individual tile areas may vary in the test.

Both sweeps are called with tile areas summing to the board area. This matters because a sweep that fills the board is allowed to stop. With excess input area a subset can fill the board while leaving pieces unused. Every Mondrian search here has exactly k tiles of area n²/k.

    g++ -O3 -std=c++17 audit_sweep.cpp -o audit_sweep
    ./audit_sweep

### Second machine

The first eleven rows of [records.txt](records.txt) were recomputed on a second machine with identical counts. The SHA-256 digest of those eleven lines including their newlines is `6cd8ad066fb8190f50adc98e4f15f21be802c952332436b2be5b6be57559cd87`. This comparison covers the six finished counts and modes 2 and 3 at 36. It uses the same algorithms.
