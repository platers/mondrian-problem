# Finding the 42 rectangles

The search joined two partial layouts at a cut exactly **105/121** of the way across the square. The long horizontal rectangle numbered 21 completes the join. The instructions below reconstruct the result with [a short Python program](construct.py). For a direct check of the answer, only the [coordinates](solution.csv) are needed.

## From widths to heights

Use a square of side 1. Once a tile has width w, it needs height 1/(42w). So a vertical cut works if the tiles ending there have the same sum of reciprocal widths as the tiles starting there.

Represent the positions of vertical cuts as points on a line. An edge between positions x and y stands for a tile of width |x−y|. At position x add up the signed numbers 1/(x−y) for all neighboring positions y. Call the result the balance at x. Positive terms come from the left and negative terms from the right. Interior cuts should have balance zero.

The search kept three positions exposed at a time, leaving all other positions balanced. It started with edges from 0 to −1/4, 1/3 and 1. At 0 the contributions are 4, −3 and −1, so this point is already balanced.

## One step

Order the three exposed positions as left, middle and right. Choose one, x, and add any specified edges to the other two. If the resulting balance at x is B, introduce a new point at x+1/B. The edge from x to this point contributes exactly −B at x. Replace x by the new point and sort the three exposed positions again.

This rule uses exact fractions. The search tried different starting triples, choices of exposed positions and extra edges, discarding repeated widths. It stored partial layouts by their normalized middle position and balance to find a compatible partner.

## The two matching layouts

Both layouts use the same first eight steps. At each of these steps replace the middle point. Before replacing it, add an edge to the indicated position.

| Step | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Extra edge to | Left | Right | Left | None | Left | Left | Left | Left |

The ninth step is different.

- For the 20-tile layout, join the right point to the left and replace the right point.
- For the 21-tile layout, join the middle point to both ends and replace the middle point.

Rescale each layout separately so the outer positions are 0 and 1. The middle position in each is now t = 105/121. Their balances there are **9/t** and **−10/t**. The extra edge from 0 to t contributes **1/t**, making the sum zero. This edge is tile 21. The first layout gives tiles 23–42. The second gives tiles 1–20 and 22.

## Recovering actual positions

Balancing the cuts is a useful search condition. To certify the geometry, we also need an ordering in which the rectangles fit. The search found this ordering from a planar embedding. The reconstruction gives it explicitly in the `order` list.

Start with all columns empty and place each rectangle at the current filled height of its columns. Every column it spans must have exactly the same filled height at that step. The script checks this and verifies that all columns finish at height 1. It only needs 22 intervals between successive x coordinates.

The widths have common denominator 381,150 and the heights have common denominator 2,257,920. Their least common multiple is 1,366,041,600. Multiplying all coordinates and dimensions by it gives the [integer square](Original.md). Lean checks the resulting coordinates directly, independently of the search and reconstruction.
