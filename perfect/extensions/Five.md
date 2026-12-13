# Five strips cost too much

**Any perfect Mondrian square with five successive removable outer strips has side greater than 2,402,400.** The statement holds for every tile count and for every pattern inside the five strips. An outer strip is one tile whose removal leaves a rectangle. Consecutive strips must run in opposite directions. Otherwise they would have the same length and, by equal area, the same thickness.

This gives a short route to an exact minimum. Among all patterns built from the 24-piece solution by adding any number of outer strips and stretching the result to a square, **the smallest side is 2,402,400**, attained with two strips. The proof does not require enumerating graphs of the surrounding tiles. The [weighted graph result](README.md) additionally rules out other kinds of surroundings through 40 pieces. The [next two cases](frames/README.md) show the first exceptions at 42. A [divisibility argument](Spectrum.md) gives all successful sides in the strip family.

## Just two thicknesses

Suppose the square has side n and k tiles. A strip removed from a rectangle with j tiles takes exactly one j-th of the dimension it shortens. Because we alternate directions, the first five thicknesses are

    n/k
    n/(k−1)
    n(k−1) / [k(k−2)]
    n(k−2) / [(k−1)(k−3)]
    n(k−1)(k−3) / [k(k−2)(k−4)].

The remaining rectangle has at least 24 tiles. Indeed k ≥ 24 already, and normalizing the remainder to a square preserves distinct widths. Apply the [lower bound allowing rotated pairs](../search/Minimum.md). So k ≥ 29.

Put x = k−2, B = (x−1)(x+1) and D = (x−2)x(x+2). The fourth thickness is nx/B. Since x and B are coprime, write n = Bq with q an integer. The fifth thickness is nB/D, so D divides qB². Now use

    B(B−2) − xD = 3.

Squaring shows that D divides 9q. Therefore the product of five consecutive numbers **k(k−1)(k−2)(k−3)(k−4) divides 9n**. For k ≥ 32 the product is at least 24,165,120, greater than 9 × 2,402,400.

For the last three counts we use the exact divisor BD/gcd(D,B²) of n.

| k | B | D | gcd(D,B²) | Required multiple |
|---:|---:|---:|---:|---:|
| 29 | 728 | 19,575 | 1 | 14,250,600 |
| 30 | 783 | 21,840 | 3 | 5,700,240 |
| 31 | 840 | 24,273 | 9 | 2,265,480 |

## The one exception disappears

At or below our target, only k = 31 and n = 2,265,480 remain. Peel off the five strips, which have thicknesses 73,080, 75,516, 75,600, 78,213 and 78,400. The 26-tile remainder has dimensions

    W = 2,111,751 = 81 × 26,071
    H = 2,038,400.

Scale the width by H and the height by W to get a square of side WH. Every new width is divisible by H. By the [denominator bound](../Reductions.md) every new width multiplied by 26! is divisible by WH. Since 26,071 = 29² × 31 is coprime to 26!, every new width is divisible by 26,071 as well.

By the [power counting rule](../Bounds.md), the number of widths divisible by 81 is congruent to 26 modulo 3. There must be at least two. Each such width is divisible by H, 26,071 and 81, which are pairwise coprime. It must therefore equal the entire side WH. Two such tiles have identical dimensions, a contradiction.

[Strips.lean](../lean/Strips.lean) proves the divisibility, the single numerical exception and the impossibility of its scaled remainder. The geometric input to the Lean theorem consists of the two integral thicknesses, the count bound and, in that one case, projected rows of the scaled remainder with distinct lengths divisible by H. The geometry yielding these inputs is the argument above.

## Finishing the 24-piece family

Only zero through four strips can still matter. Normalize each rectangle to a square as we go. Adding a strip after transposing changes each pair (w,h) to (jh/(j+1),w) for a previous count j. The added tile is (1/(j+1),1). Transposing simply keeps the new strip on the right. Either of the two initial axis choices is possible. The integer side must be a multiple of the least common multiple of the reduced denominators of all lengths. Edge coordinates are then integral too, by summation along rows and columns.

The [exact fraction calculation](chains.py) gives the following minimum sides for each initial axis choice. A rotated match in an intermediate rectangle can disappear after stretching, so the shape test is applied to the final square only.

| Pieces | Initial axes as drawn | Initial axes exchanged |
|---:|---:|---:|
| 24 | 4,435,200 | 4,435,200 |
| 25 | 110,880,000 | Rotated matches |
| 26 | 2,882,880,000 | **2,402,400** |
| 27 | 8,648,640,000 | 32,432,400 |
| 28 | 242,161,920,000 | 129,729,600 |

There are **four** ways to attain the minimum within this family, up to symmetry. Fix the only full-length strip on the right and the next strip at the bottom of the remaining rectangle. This fixes the orientation of the whole board. Only the second column of numerical choices at 26 fits. The 24-piece block may be flipped horizontally, vertically, both ways or neither. These four placements differ because the block has distinct widths and heights, so no flip preserves its layout. The [exact checker](four.py) compares each variant under all eight symmetries. See [one drawing](../square26.svg) and its [exact coordinates](../solution26.csv).
