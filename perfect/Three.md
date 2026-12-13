# One, two, three

[Draw it one piece at a time](Start.html) · [Check the fractions](three.py) · [See the square](square24.svg)

The simplest way I know to draw the smallest perfect Mondrian starts with a **3 by 8 rectangle**. Make every piece have area one. Whenever the width is known, flip the fraction to get the height.

Numbers here are steps in the drawing. The coordinate file uses a different numbering.

## The first eight

1. Put a unit square at the bottom left.
2. Cover the right half of its top with a rectangle **1/2 by 2**.
3. Just to the right of the square, come up from the floor to the same height. This gives **1/3 by 3**.
4. Fill the rest of the floor. The width is 3 − 1 − 1/3 = 5/3, so the height is 3/5.
5. Above the left end of piece 4, climb to the same line as pieces 2 and 3. That takes a height of 12/5 and a width of 5/12.
6. Climb the left wall from the little square to the ceiling. This takes 1/7 by 7.
7. Fill the width between pieces 6 and 2 above the square. The width is 1/2 − 1/7 = 5/14, so the height is 14/5.
8. Look at the gap over 2, 3 and 5, up to the top of 7. **All four sides have been fixed.** Its width is 1/2 + 1/3 + 5/12 = 5/4. Its height is 14/5 − 2 = 4/5. It fits exactly one piece.

## Eleven becomes five

From the top left of piece 7, go up to the ceiling for piece 9. The empty rectangle to the right of this new piece, down to the top of piece 8, has width 55/21 and height 21/5. Its area is **11**.

Take one unit off the top and one off the left. Do that three times.

    11 → 9 → 7 → 5

This leaves a rectangle of area 5 sitting over a rectangle of area 4. They share their right edge, and the top one sticks out to the left.

## The last nine

Every instruction refers to an already drawn line. The [drawing](Start.html) let you check the alignments.

| Step | What to draw |
|---|---|
| 16 | Take a full-height slice off the left of the lower rectangle. |
| 17 | Take a full-width slice off the bottom of what remains of the lower rectangle. |
| 18 | Starting at the lower left of the upper rectangle, extend to the vertical line through the right edge of 16. |
| 19 | Rise from the upper left corner of 17 to the top of 18. |
| 20 | Cover the combined tops of 18 and 19. |
| 21 | Go from the upper left corner of 20 to the ceiling of the upper rectangle. |
| 22 | Fill the width between 21 and the right wall, starting against the same ceiling. |
| 23 | Fill the opening between 19 and 22. |
| 24 | Fill the remaining rectangle. |

The other surprise comes at step 23. Its width is 275/768, exactly one third the width of piece 20. Its height is 768/275, exactly three times the height of 20. The last gap must have area one by subtraction.

Multiply all horizontal lengths by **1,478,400** and all vertical lengths by **554,400**. We now have a square of side **4,435,200**. The same two multipliers apply to every tile. All areas become 819,624,960,000. The [fraction checker](three.py) verifies the fit, all three closed gaps and the 48 distinct final lengths. The [Lean certificate](lean/Minimum.lean) checks the integer square independently. The [minimum proof](search/Minimum.md) explains the separate search needed to rule out fewer pieces.

## Why 3 by 8?

Once we have chosen the pattern and the half in step 2, the first gap forces the board. Suppose it has height Y and hence width 24/Y. Its first square still has side one. The widths of pieces 6 and 7 become 1/(Y−1) and 1/2 − 1/(Y−1). Thus piece 8 must have height 4/(Y−3) and width (Y−3)/4. Comparing its width with pieces 2, 3 and 5 below gives width (3Y−19)/12 for piece 5.

Pieces 4 and 5 stack to height three. Thus

    12/(3Y−19) + 3Y/(72−4Y) = 3
    (Y−8)(5Y−69) = 0.

At Y = 69/5, piece 8 alone would have width 27/10, wider than the entire board of width 40/23. So Y = 8 and the width is 3.

## Why the dimensions cannot slide

Imagine two drawings of the same size with the same directed vertical seams. In other words, each tile still starts and ends on the same named lines. Write w, h for each tile’s dimensions in the first drawing and W, H in the second. Both areas are one.

**Mix the widths of the first drawing with the heights of the second.** The sum of wH over all tiles is the board area. To see this, write each w as the right coordinate minus the left coordinate. At an internal seam the heights arriving from the left equal those departing to the right, so its contributions cancel. Only the outer edges remain. The same argument works for Wh.

A wider tile must be shorter. So for every piece

    wH + Wh − wh − WH = (w − W)(H − h) ≥ 0,

with strict inequality whenever the widths differ. All four area sums are equal. The only possibility is equality on every piece. This proves rigidity even for real dimensions, without solving a system of equations.

[Lean proves the two steps](lean/Rigid.lean) for positive integer areas given the seam data. Applying this to the square after scaling shows that even the initial half is forced by the complete pattern. This is uniqueness within one directed seam graph. Ruling out other graphs at 24 is the more expensive part of the [minimum proof](search/Minimum.md).
