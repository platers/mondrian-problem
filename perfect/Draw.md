# Three ways to draw the 24 rectangles

[Perfect tilings](README.md) · [Numbered drawing](square24-numbered.svg) · [Coordinates](solution24.csv)

The two interactive drawings run locally in a browser. Open `Start.html` for the 3 × 8 construction or `Build.html` for the unit square. The steps use different orders and lead to exactly the same coordinates.

## One, two, three

Draw on a 3 by 8 board. Start with **1 × 1**, **1/2 × 2**, **1/3 × 3**. Each piece has area one. The rest follows by lining up existing edges and taking reciprocals. Stretch the whole board into a square. [Draw it](Start.html) or read [why it fits and why the dimensions are forced](Three.md). The order in this version starts at 1 in the bottom left.

## One third, then half

Start with a unit square and aim for area 1/24 per piece. Draw tile 23 along the bottom left, a third of the way across. Its height must be 1/8. Draw tile 19 over the right half of that base, so it has width 1/6 and height 1/4. Those are the only two widths to choose.

Follow the [drawing order](Build.html). At each step the pattern tells us which existing edges to align with. Three sides determine the fourth by equal area. At steps 15, 23 and 24, all four edges are already fixed, and the three gaps have exactly the areas we need.

| Tile | Width | Height | Area |
|---|---:|---:|---:|
| 24 | 5/9 | 3/40 | 1/24 |
| 12 | 275/2304 | 96/275 | 1/24 |
| 18 | 55/256 | 32/165 | 1/24 |

The [fraction checker](third.py) takes the pattern and the two initial marks as its only geometric input. The diagram labels refer to the coordinates, so the first tile placed is numbered 23.

## An alternative using 24 widths

Start with a 16,128 by 6,600 canvas. Each tile has area 4,435,200 in these temporary units. Read these widths in order.

    768  1280  14080  1408  12672  1584  11088  1848
    7700 1540   5775  1925   4200  1575   1920  6720
    1680 3465   2688  1792   2240  5040   5376  8960

Put the next tile's top left corner at the first empty cell, reading across and then down. Divide the area by its width to get its height. For example, the first tile is 768 by 5,775. Every tile starts on a flat stretch, and all columns end at depth 6,600. The [short checker](recipe.py) verifies these facts.

Multiply each horizontal length by 275 and each vertical length by 672. Both sides now measure 4,435,200. Every tile has area 819,624,960,000. All 48 lengths are different, even across the two directions. The score is zero.
