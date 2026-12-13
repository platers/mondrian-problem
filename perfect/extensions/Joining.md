# Can we do better by joining several copies?

**The shortest square made from our 30 starting patterns and single tiles by any sequence of straight cuts has side 2,402,400.** Each cut must run all the way across the rectangle being cut. We can use any number of copies, turn or reflect them, and stretch their horizontal and vertical dimensions independently. All the finished tiles must still have equal area, integer dimensions and distinct shapes up to rotation.

The only winning recipe is [the 24-piece drawing with two extra strips](Five.md), with four choices up to symmetry. The argument leaves open what a new pattern or a construction with interlocking pieces could do.

## A stronger local rule

Suppose we find a rectangle made in this way **anywhere inside** a smaller perfect square. We make no assumptions about the pieces outside it. **It cannot contain two or more copies of the starting patterns.**

For each pattern divide all widths by their greatest common divisor and do the same with the heights. Write X and Y for the resulting outer dimensions, α for the resulting tile area. In an integer drawing of this pattern the horizontal and vertical multipliers u and v must be integers. Indeed a reduced fraction scaling every width to an integer would have denominator dividing their gcd, which is one. The same goes for heights.

In particular α divides the final area per tile A, which divides the square's area n². Write d(α) for the least positive integer whose square is divisible by α. Round up half of each prime exponent of α to get those of d(α). Then **d(α) divides n**.

Among the [30 starting patterns](../assembly/audit_boards.py), 28 have a reduced dimension larger than 2,402,400. One other has Y = 2,257,920 and d(α) = 554,400. No multiple of 554,400 lies between 2,257,920 and 2,402,400. This leaves only the 24-piece pattern.

### Look at the first join

Build the rectangle from its pieces. Two single tiles cannot be joined because the common length and equal areas would make them identical. Look at the first join of **two rectangles each containing a copy**. Up to this point, each of them consists of one copy with some outside strips. Two successive strips on the same axis are forbidden for the same reason.

Turn the drawing so these two rectangles have a common height H. Remove a last full-height strip from either rectangle if present. This keeps H unchanged. Even if the rectangles are now separated, all their tile heights must still differ. We are left with a bare pattern or one ending in a horizontal strip.

Below the proposed bound there are only nine possibilities.

| Index | Pieces | X | Y | α |
|---:|---:|---:|---:|---:|
| 0 | 24 | 16,128 | 6,600 | 4,435,200 |
| 1 | 24 | 6,600 | 16,128 | 4,435,200 |
| 2 | 25 | 6,600 | 16,800 | 4,435,200 |
| 3 | 26 | 16,800 | 6,864 | 4,435,200 |
| 4 | 27 | 6,864 | 226,800 | 57,657,600 |
| 5 | 28 | 226,800 | 64,064 | 518,918,400 |
| 6 | 29 | 64,064 | 234,900 | 518,918,400 |
| 7 | 25 | 16,128 | 6,875 | 4,435,200 |
| 8 | 26 | 6,875 | 419,328 | 110,880,000 |

To generate rows 2 through 6, start from row 1 and add a strip of height α/X across its top. Clear denominators and divide out common factors. Turn the result before each further addition. For rows 7 and 8 start from row 0 instead. The next steps require d(α) equal to 20,900,880 and 2,402,400 respectively. Every longer chain contains the same forbidden subrectangle.

### Nine pairs survive the height test

Identical rows repeat heights because H is shared. For two different rows let L be the least common multiple of their Y values. Since L divides H, it must be smaller than 2,402,400. This leaves nine of the 36 pairs.

* Rows (0,2), (0,7) and (1,2) repeat heights H/10, 96H/275 and 11H/96 respectively.
* For either row i we have A = αᵢ uᵢ (H/Yᵢ). Thus A is a multiple of both αᵢ (L/Yᵢ). Write D for their least common multiple. Then d(D) divides n.

| Pair | L | D | d(D) |
|---|---:|---:|---:|
| 0, 3 | 171,600 | 2,882,880,000 | 2,402,400 |
| 1, 3 | 2,306,304 | 213,102,489,600 | 2,882,880 |
| 1, 5 | 2,306,304 | 205,491,686,400 | 4,324,320 |
| 1, 8 | 419,328 | 2,882,880,000 | 2,402,400 |
| 2, 4 | 453,600 | 3,113,510,400 | 4,324,320 |
| 3, 5 | 192,192 | 43,589,145,600 | 4,324,320 |

Every possibility is too large. This proves the local rule. A whole square made from these patterns below the bound would now have to be a single 24-piece drawing surrounded by strips. The [strip theorem](Five.md) excludes that case.

## How to check this

[The short arithmetic check](join.py) generates the rows and the three repeated heights directly from the certificate. [Lean](../lean/Joining.lean) proves the common height and area divisibility and the resulting lower bound, given the row indices and exclusion of the three repeated heights. The reduction from a drawing to the table is on paper.

Two additional exact searches check the full class **including equality**. For every starting pattern α, try all multiples n of d(α) through the bound that are large enough to contain its reduced dimensions. The tile count k must divide n²/α and be at least the pattern's tile count. This gives 5,098 distinct pairs (n,k). The number of possible dimension pairs fitting the board leaves 1,614 pairs, with k at most 451. A square tile may occur once.

* [Build from smaller rectangles](cuts.py). For each pair, insert every legal single tile and every integral stretch of each starting pattern with the required tile area. Whenever two rectangles share a side length, join them if their sets of shorter tile sides are disjoint and the result fits. The dimensions and set of shorter sides determine all further possibilities, since tile area is fixed. Keeping one example of each state suffices.
* [Cut down from the square](joins.py). For a rectangle of c tiles, try every cut that gives an integer dimension and splits off r/c of its area, with r at most c/2. Test both directions. Every nonsingleton must have room for a starting pattern. Try a starting pattern directly too. Reject repeated shapes throughout.

Both searches return only k = 26 at n = 2,402,400. The cut order agrees up to turning, flipping and exchanging the two sides of a cut. [The four variants](four.py) classify the remaining flips.

From this folder run the following commands with Python 3.10 or later.

    python3 -B join.py
    python3 -B cuts.py
    python3 -B joins.py

The first two finish quickly. The third independently visits 19,692,794 subproblems. The [recorded results](join-results.txt) give the counts.
