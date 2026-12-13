# Finding smaller solutions by joining partial drawings

The [24-piece example](../lean/Minimum.lean) and [30- and 37-piece examples](../lean/Thirty.lean) are certified in Lean. The search described here is for finding examples. It is not used for lower bounds.

## Three exposed positions

Interpret each tile as an edge joining the vertical cuts at its two ends. For area 1 a tile of width d has height 1/d. At each internal cut, heights must balance. The signed contribution at position x from an edge to y is 1/(x−y).

A partial drawing leaves three positions exposed. For speed we keep a reduced integer grid on each axis. Let the three x coordinates be 0, a, a+b. If the tile area on this grid is A, write the three signed height balances as −p, p−q, q. The tile count m satisfies ap+bq = mA. In fact, each edge contributes its width times its height to the sum of positions times balances.

Three operations generate the search.

1. Join two exposed positions, or balance one by adding a new edge to a new point. If the current signed height balance is J, the new endpoint is at x+A/J. Scale the axes to clear denominators when necessary.
2. **Join two partial drawings.** Choose an ordered pair of exposed points x and y on each. Normalize x to 0 and y to 1. The normalized balance at x is J(x)(y−x)/A. Look up drawings with the opposite value. Identify the two pairs of points. Now x is balanced, and exactly three positions remain exposed. This lets the search combine two complicated drawings in one step.
3. Finish by matching all three positions so the middle balances cancel, or by finding a drawing whose middle is already balanced. Test the plane embedding and the exact rectangles separately.

Partial widths must all be different. The least common multiple of widths after dividing them by their gcd must divide the corresponding value in every completion. This follows by clearing a common scale in the ratios. By the [reduced-area theorem](../Reductions.md) this integer must divide (k−1)! for k final tiles. A smaller partial drawing can thus rule out a whole family of continuations. The code also checks that a prospective completion has room for the current span and the largest height.

## A three-way join finds 24

The key move is to put three partial drawings around one point. Give each a central position and two outer positions. Normalize the center to zero and the first outer position to one. Call the other outer position r and the signed height imbalance at the center h, taking tile area one. Let the other two drawings give pairs (s,g) and (t,d).

Stretch the horizontal axes by factors 1, r and rs, with reciprocal vertical factors. Negative factors reverse orientations. For the three outer positions to match cyclically, and for the central imbalance to vanish, we need just two equalities.

    rst = 1
    h + g/r + d/(rs) = 0

The first two drawings determine both numbers for the third. Index the drawings by this pair modulo a large prime, then test hits exactly. This avoids looping over every third drawing. Now we have three exposed positions again.

The winning trace uses two bare three-edge stars and a 16-edge drawing. Two last edges complete the square. Brackets give the three drawings in cyclic order with the index of the center and first outer point for each.

    24 [1:4:,12,2:5:r,01,1:4:ABErABDrCErDCDrCF,12]DA -

This small replay rediscovers the pattern. The parameters are deliberately restricted after discovery. It tests 2,916 pairs of ordered starters and visits 3,130 distinct partial states. The initial search was wider. These cutoffs play no role in the proof of minimality.

```sh
c++ -std=c++17 -O3 search24.cpp -o search24
./search24 4435200 24 5 0 100000 16 3 16 6 > candidates24
python3 -B checkasm.py candidates24 > survivors24
python3 -B witness.py survivors24
```

Use the same dependencies as below. The three extra arguments limit the sizes of the first two pieces individually, the third piece, and the first two pieces combined. The [24-width proof](../recipe.py) has no dependency on the search.

## Traces and verification

A trace starts with i:j and the three edges joining 0 to −1/(i+j), 1/j, 1/i. Uppercase A, B, C add the left, right or full edge between the exposed positions. D, E, F balance the left, middle or right point by introducing an endpoint. Before E reflect if the middle balance is negative. A lowercase r reflects the drawing. A parenthesized pair gives two drawings and their ordered gluing positions, numbered 0, 1, 2 from the left. A final pair of traces is joined at all three terminals.

The 30-piece solution has this trace.

    30 ((1:4:C,21,2:3:rCD,10)rC,01,1:3:CDrBC,10)EF 1:4:BCFBErABEr

For a short independent proof using only thirty widths see [recipe30.py](../recipe30.py). The [audit](audit_boards.py) checks the new boards and the data used for the all-counts proof with exact integers and no extra packages. It also recomputes [20 sufficient side lengths](bases.csv), using the same method as the [earlier catalogue](../catalogue/README.md). The first three starting examples are the 24-, 30- and 37-piece boards. Indices 4 onward refer to the original catalogue in order. Some earlier bases are multiples of new ones. The exact [density check](verified.txt) accounts for intersections.

## Repeat the search

Use a scratch copy. From this folder run the following with Python 3.10 or later, NetworkX and a C++17 compiler supporting 128-bit integers.

```sh
c++ -std=c++17 -O3 assembly.cpp -o assembly
./assembly 100000000000000000 30 1500 0 4000000 27 > search30
./assembly 10000000000000000 39 100 0 1000000 24 > search39
python3 -B checkasm.py search39 > survivors
python3 -B witness.py survivors
python3 -B audit_boards.py
```

The six arguments limit the reduced area, tile count, starter parameters, dual operation (leave at zero for the supplied decoder), total states and partial drawing size for joins. The state limit, seed bound, restricted gluing operations and hashed deduplication make this a discovery procedure. An empty run would prove no exclusion. The [saved candidates](candidates.txt) include arithmetic matches that fail planarity. Only exact geometric certificates are used for existence.
