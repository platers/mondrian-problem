# How one more cut can shrink the square

Adding one strip gives a 25-piece drawing that fits on side 184,800, but three pairs of tiles match after rotation. Add a second strip at right angles. All three matches disappear, and the side can be smaller than it was at 24.

## Three answers in one unit

Let one unit stand for 184,800 grid steps. For the first three possible counts, [the classification](search/order26/README.md) and the grid calculation below give this complete list.

| Tiles | Smallest side in units | Patterns at the minimum | Other patterns |
|---:|---:|---:|---|
| 24 | 24 | 1 | None |
| 25 | 600 | 2 | None |
| 26 | 13 | 4 | 4 at 15,600 units |

So the two extra pieces cut the required side to **13/24** of its original length. For the four shortest 26-piece patterns, keep the two outside strips fixed. Flip the 24 inner pieces left to right, top to bottom, both ways or neither.

## Just two tiles set the grid

Keep the numbering of the [24-piece drawing](square24-numbered.svg). Stretch it to any rectangle of width X and height Y. The dimensions below are fractions of that rectangle.

| Tile | Fraction of X | Fraction of Y |
|---|---:|---:|
| 3 | 55/63 | 21/440 |
| 14 | 25/256 | 32/75 |

Every fraction is reduced. The widths force X to be a multiple of lcm(63, 256) = **16,128**. The heights force Y to be a multiple of lcm(440, 75) = **6,600**. All other dimensions already fit that grid, as one can check from the [coordinates](solution24.csv). Any corner coordinate is a sum of widths or of heights along a line through the tiles. The whole drawing therefore fits.

For the original square set X = Y. The first common multiple is **4,435,200**.

## Which axis gets the squeeze?

Adding a strip to 24 equal pieces leaves the original drawing 24/25 of the area. That shrinks just one dimension. A second strip shrinks the other dimension by 25/26. We keep the original axes attached to the drawing, even when the outer strip is on a different side.

| Pieces | X as a fraction of side | Y as a fraction of side | Width requires a multiple of | Height requires a multiple of | First common multiple | Perfect? |
|---|---:|---:|---:|---:|---:|---|
| 24 | 1 | 1 | 16,128 | 6,600 | 4,435,200 | Yes |
| 25 | 24/25 | 1 | 16,800 | 6,600 | 184,800 | No |
| 25 | 1 | 24/25 | 16,128 | 6,875 | 110,880,000 | Yes |
| 26 | 24/25 | 25/26 | 16,800 | 6,864 | **2,402,400** | Yes |
| 26 | 25/26 | 24/25 | 419,328 | 6,875 | 2,882,880,000 | Yes |

Here is the whole calculation for the winning row. If the square has side n, then 24n/25 must be a multiple of 16,128, so n must be a multiple of 16,800. Likewise 25n/26 must be a multiple of 6,600, so n must be a multiple of 6,864. Their least common multiple is 2,402,400. Since the outer dimensions and the inner rectangle are integral, the extra strips are integral too.

The [Lean proof](lean/CoreScales.lean) checks the two-tile argument and all five divisibility equivalences in one theorem. [Scale.lean](lean/Scale.lean) independently uses tiles 1 and 12 on the three integer certificates. The [exact drawing check](search/order25/variants.py) tests which rows avoid congruent pairs and counts the different placements. The [classification](search/order25/README.md) explains why this table accounts for all possibilities at 24 and 25 and all reducible drawings at 26. The [classification at 26](search/order26/README.md) proves this covers every 26-piece drawing. A smaller square requires at least 27 pieces.

## Exactly which sides work with at most 26 pieces?

The only requirement is that the side be a multiple of **13 units or 24 units**. Indeed, 600 is a multiple of 24 and 15,600 is a multiple of 13. Enlarging a successful drawing by any positive integer gives another one.

In each run of 312 consecutive integers, 24 are divisible by 13 and 13 are divisible by 24. One is counted twice. Therefore 36 of every 312 unit counts work. Only multiples of 184,800 qualify as whole units. The density among all integer sides is exactly **1 in 1,601,600**.

If we also allow [reducible 27-piece drawings](search/order26/README.md), the only new base side is 32,432,400. The other side, 8,648,640,000, is a multiple of 2,402,400. Write 32,432,400 as 175½ units. Its even multiples were already counted, and its odd multiples are half a unit away from every whole unit. The density increases by 1 / 64,864,800 to **83 / 129,729,600**. The unrestricted density has [separate bounds](density/README.md).
