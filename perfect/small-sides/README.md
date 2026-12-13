# No perfect square of side below 3,360

This computer-assisted bound uses the [23-tile lower bound](../search/README.md) and the [prime-power counting rule](../Bounds.md). Its completeness relies on the mathematical reductions, the programs and their execution. The search itself has no Lean certificate. The [26-tile square](../square26.svg) gives an upper bound of 2,402,400.

## How the search narrows down the possibilities

Work with a smallest successful side n, so no prime can divide every dimension. Otherwise all coordinates would share that prime by summing integer lengths along lines, allowing the entire picture to shrink.

1. **Find possible shapes.** For every n from 2 to 3,359 try every k ≥ 23 dividing n² up to the number of unordered factor pairs of n². This is safe since the tile area A divides n². Form all unordered pairs of factors of A with both dimensions ≤ n. At least k are needed. No transposed duplicate is allowed.
2. **Count prime factors.** For p dividing n let b and e be its exponents in n and A. In each direction the count of sides with exponent exactly j is 0 modulo p except when j = b, when it is k modulo p. This follows by taking consecutive differences in the prime-power rule, with k sides at exponent at least zero. In particular some axis has at least p sides avoiding p. Test the available counts combining both axes. The maximum allowed number in each bin is the largest integer up to its capacity with the required residue. Their sum must reach 2k. Only the eleven cases below survive.
3. **Choose shapes and directions.** Each shape contributes exponents j and e−j. For each complementary pair of bins use the necessary total number of shapes modulo p, even while choosing the k shapes. When j = e−j each chosen shape in that bin contributes one on each axis. At the orientation stage count how many in each group must put the smaller exponent on the horizontal axis modulo p. Branch on both directions unless the remaining count forces an orientation. We can always transpose the whole square to orient its first nonsquare shape with the short side horizontal.
4. **Rule out bridges.** For p dividing both n and A, take the tiles with width avoiding p. Join the top to the bottom y coordinate of each by an edge weighted by its width. At each vertex the signed weight sum is zero modulo p. This follows by comparing the total width just above and just below, including n at the outer boundaries. A bridge is impossible by summing over one side of its cut. Thus each edge is on a cycle, so its height equals a signed sum of other heights in this group. One or two distinct heights cannot work. For small groups test signed subset sums after dividing by the common gcd. Large groups skip this test. Apply it on both axes.
5. **Find rows and columns.** A possible row is a subset of the oriented tiles whose widths sum to n. For columns use heights. Each tile needs at least one line in each direction. For a row R consider all columns meeting R in exactly one tile. They must cover the entire tile list, since every tile lies on some actual column. Remove failed rows and failed columns until the families stabilize. A compulsory companion of a tile on every row containing it has to be at least as tall. And the total number of rows available to a tile is at most the sum over its patterns of the shortest height in each. Apply these last two tests to columns too.
6. **Sweep both axes.** Pick a possible first row. This fixes when each of its tiles ends. Jump to the first ending time, retire the tiles that end, and try each pattern retaining all unfinished tiles and no retired ones. Only simultaneous starts and ends can change a full row. Recurse to n, then try the column sweep with every column required to meet each actual row in one label. Each genuine tiling has one such history. An exhausted budget or a completed pair of sweeps would give the flag `open`. Neither occurred in the reported runs.

| Side | Tiles | Oriented sets entering line tests | Sets reaching the sweep |
|---:|---:|---:|---:|
| 1,680 | 24 | 934 | 0 |
| 1,680 | 28 | 665,536 | 570 |
| 2,100 | 25 | 408,788 | 261 |
| 2,340 | 26 | 29 | 0 |
| 2,520 | 24 | 850,834 | 414 |
| 2,520 | 28 | 8,234,602 | 30,925 |
| 2,520 | 30 | 338,996 | 120 |
| 2,760 | 23 | 0 | 0 |
| 3,120 | 26 | 2,205,704 | 28 |
| 3,150 | 25 | 114,143 | 1 |
| 3,300 | 25 | 64 | 0 |

## Reproduction

Use Python 3.10 or later, a C++17 compiler and GNU command-line tools. Leave assertions enabled. In this folder run

```sh
python3 -B audit.py
bash run.sh 8
```

The first command checks the arithmetic candidate list and the coverage and flags of the recorded jobs. Only the second command reruns the enumeration. The optional argument sets CPU concurrency. The part number is the index of a selected shape set modulo the part count, before testing orientations. Every part repeats the initial selection traversal. Fields in [results.txt](results.txt) give n, k, zero-based part, part count, selection nodes, orientation nodes, oriented sets, sets passing basic line tests, sets entering sweeps, recursive sweep calls and final status. Some original jobs had smaller node limits than the reproduction script. All returned before those limits. The program is sized for this range, including bitsets of length 3,400 and at most 62 shapes.

For context, [García-Colín, Leemans, Müßig and Roldán](https://www.sciencedirect.com/science/article/abs/pii/S0166218X24004116) published a computational exclusion through side 1,000. We make no priority claim.
