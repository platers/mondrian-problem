# Every tile count from 24 onward works

[Counts.lean](lean/Counts.lean) proves `Mondrian.all_scores_zero`. For every integer k ≥ 24 some integer square has a tiling by k pairwise noncongruent rectangles, with each cell covered exactly once and score zero.

## The move

Take a k-piece square of side n. Reflect it across the diagonal and multiply horizontal distances by k and vertical distances by k+1. Fill the remaining space in a square of side (k+1)n with a single vertical strip of width n.

    Old tile (w, h)  →  (kh, (k+1)w)
    New strip        →  (n, (k+1)n)

All areas are (k+1)n². Assume all widths were distinct and smaller than n. The old heights were distinct too. Since kh = n²/w > n, every inherited width exceeds the strip width. All new widths are strictly less than the new side, so we can repeat the move.

We still need to prevent a match after rotation.

## The starting point

The [24-piece drawing](square24.svg) supplies the first count. Apply the move once to obtain 25 pieces on a square of side 110,880,000. [Minimum.lean](lean/Minimum.lean) checks both directly.

At 25 pieces every width is divisible by 256, the largest power of two dividing the side. Call that power D(n). This fact suffices for the rest of the proof.

## Why the move keeps working

- **Odd to even.** Suppose k is odd and D(n) divides every width. Every new height is divisible by D((k+1)n). No new width can be divisible by it too, because the tile area is the new side squared divided by the even number k+1. Hence no rotated match is possible.
- **Even to odd.** Now all heights and no widths are divisible by D(n). Since k+1 is odd, the largest power of two dividing the new side stays the same. It divides all the new widths and none of the inherited heights. The strip's height is the new side, which exceeds every width. This again rules out rotated matches and restores the odd-count condition.

These two steps alternate forever. No primality condition or upper cutoff is needed.
