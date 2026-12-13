# The unique minimum

A perfect Mondrian square needs **at least 24 rectangles**. At 24 there is one pattern, up to symmetry and scale, and its integer sides are **exactly the positive multiples of 4,435,200**.

For existence see the [24 widths](../recipe.py) or [Lean proof](../lean/Minimum.lean). Exclusion and uniqueness rely on plantri and exact arithmetic outside Lean.

## Why the search is finite

Use the [graph reduction](../layouts/Layouts.md). We actually allow a width to match another tile's height. Only repeated widths are forbidden in the graph search. Work with a smallest reciprocal graph in that class. Its ordinary edges are tiles. An additional edge marks the two boundaries. Both the graph and its planar dual are simple and 3-connected by minimality. For k tiles one of them has at most floor((k+3)/2) vertices. All ordinary differences on both graphs are strictly below 1. Apply the [shorter grid bound](../Reductions.md) on both axes.

Try every boundary edge with endpoint potentials 0 and 1. Interchanging endpoints reverses the potentials. A failed test at even one usable prime excludes a rational solution on the grid. When a singular matrix prevents unique lifting, retry the entire boundary choice at another prime.

| Tiles | Graphs | Boundary choices | Choices remaining |
|---|---:|---:|---:|
| [Through 19](../layouts/Layouts.md) | 45,976 | 901,566 | 0 |
| [20](README.md) | 72,405 | 1,520,505 | 0 |
| [21](README.md) | 377,049 | 8,295,078 | 0 |
| [22](README.md) | 822,788 | 18,924,124 | 0 |
| [23](twentythree.md) | 4,280,533 | 102,732,792 | 0 |
| [24](run24.txt) | 9,679,205 | 241,980,125 | 1 |

Thus 24 is the first possible count even in this larger class. The minimal graph reduction applies at 24 as well.

## The 24-piece run

The [solver](layout24.cpp) uses the [23-piece divisor test](twentythree.md) with F = 24 × 22! and 662,328 eligible lengths. The first prime can be 23 since 23 does not divide F. Every possible ordinary difference on the integer grid divides F²/24 and is invertible modulo 23. The inverse updates multiply a number of magnitude at most F by one below 61⁶, within signed 128-bit range.

A dynamic program chooses which vertex to assign next and shares the plan across boundary choices. When an assigned vertex has just one unknown neighbor, balance forces its value. Otherwise we try every allowed residue of a selected vertex. The cost estimate only changes the assignment order.

## Finishing the single survivor

The [remaining case](run24.txt) has 13 vertices. The [short checker](survivor.py) handles this case without the graph generator or C++ solver. It finds exactly one simultaneous solution modulo 23, in vertex order a through m.

    9  3  0  11  16  1  5  18  8  22  17  13  9

The negative interior Jacobian has determinant 15 modulo 23. Two rational solutions could never first disagree at a later digit. Indeed, subtract the equations for two solutions agreeing modulo 23ʲ and divide by 23ʲ. Modulo 23 the difference vector after division lies in the kernel of this invertible matrix. The solutions therefore agree modulo 23ʲ⁺¹. Rational numbers with denominators prime to 23 agreeing to all powers are equal.

The checker exhibits an exact solution by using these potentials divided by 6,600.

    2475  825  0  495  3135  6600  1375  4191  5535  5935  6285  2655  4959

## Why one graph determines the actual drawing

Take maximal horizontal and vertical seams, continuing straight through crossings. Let T count T junctions including those on the outer boundary, and C count crossings. Counting tile corners gives 4k = 4 + 2T + 4C. Each internal seam has two ends and each T gives one end. The two actual seam graphs have T/2 + 4 = k + 3 − C vertices in total, including two boundaries in each direction. One has at most 13 vertices for k = 24. Turn the board to make that one the horizontal seam graph.

Each ordinary edge fixes both vertical endpoints of its tile. Area fixes the width. Keep a horizontal fill distance for each strip between successive heights. Choose the first strip with least fill. The tile covering the leftmost gap there must start at that horizontal position, with its top at the top of the strip. Otherwise it would overlap an already filled strip above or to the left. Try every unused tile that starts there and fits, updating its strips. The checker finds precisely two placements, horizontal reflections of each other. No embedding uniqueness theorem is needed.

Just two tiles force the side length. Tile 1 has width 1/21. Tile 12 has width 275/2304 and height 96/275. The three fractions are reduced, and lcm(21, 2304, 275) = 4,435,200. Every integer realization must have side divisible by it. [Scale.lean](../lean/Scale.lean) proves this directly from the data using a gcd. The [coordinate list](../solution24.csv) attains it.

## Repeating the checks

To check just the input counts and digests, see the [graph input check](../../verification/#perfect-tilings). For the full computation run the previous stages using the linked instructions. Then, from this folder with plantri 5.8 built as in [the earlier stage](README.md), run

```sh
c++ -O3 -std=c++17 layout24.cpp -o layout24
bash run24.sh 24 15 23
cat k24-p23/b???? | sha256sum
cat k24-p23/output
python3 -B survivor.py
```

Compare the input digest and survivor with [run24.txt](run24.txt). The source digest is for the file originally named dyn.cpp, now layout24.cpp. The final line of the record covers one batch of 16,000 graphs. The short checker verifies the remaining case only. Repeating the exclusions takes the full enumeration.

## Cross-check

A [second arithmetic test](Triples.md) repeated the full 23- and 24-piece enumeration using ratios on triangles and at junctions, with different starting primes. After exact lifting it left the same single pattern.

[The next stage](order25/README.md) classifies every 25-piece square and every reducible 26-piece square.
