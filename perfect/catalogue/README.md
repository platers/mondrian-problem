# Twenty-seven irreducible squares

Each line of [the JSON array](irreducible.json) between its brackets describes a square by its side, a reconstruction trace, and a list of integer quadruples (x, y, width, height). The origin is the top left. Use exact integers to read the file, since some values exceed JavaScript's safe integer range.

Run this from the catalogue directory with Python 3.10 or later and assertions enabled.

```sh
python3 -B check.py
```

[The verifier](check.py) uses the standard library. It checks positive dimensions, containment, equal area, total area, pairwise disjoint interiors, and distinct shapes up to rotation. It compares the 39, 40 and 41 cases with the Lean data. Every board is reduced to a primitive integer grid. No two have the same multiset of normalized unordered pairs of side lengths, so they remain distinct after scaling, reflection or rotation.

A rectangular union has a tile in its top-left corner and a tile in its bottom-right corner. For each ordered pair of tiles, form the corresponding bounding box. Count all tiles entirely inside it. Since we already have disjoint interiors, a union exists exactly when their total area equals the area of the box. None has such a box with between two and k−1 tiles. This test is independent of the search.

## Successful side lengths

Try each square, then up to twenty strip extensions starting in either orientation. For a k-tile square of side n, multiply horizontal coordinates by k, vertical coordinates by k+1, and append a strip of width n at the right. After the first step transpose before each further extension. If the previous board has a full-height rectangle in the current orientation, stop that branch. Cancel the gcd of all coordinates and dimensions at each step. Test for rotated duplicates at the step being recorded.

Here are the [81 resulting side lengths](bases.csv) after removing duplicates and multiples of smaller successes within this list. The example number is one-based in the JSON array. A 1 in the third column means transpose before the first step. The verifier rebuilds every listed square and checks the final geometry. An intermediate stage need not pass the rotation condition for the last stage to be valid.

The density calculation uses inclusion-exclusion. Keep a dictionary of moduli with signed coefficients describing the indicator of the union of multiples so far. Adding a base n adds its own indicator, then subtracts intersections with the existing union. Each intersection with multiples of m is precisely the multiples of lcm(m,n). Finally sum coefficient/modulus as exact fractions. A finite union is periodic, so this gives its natural density. [Verified output](verified.txt) includes the result.

## How to reproduce the constructions

The [earlier walkthrough](../Construction.md) explains the three exposed positions and their reciprocal balances. The new 39-piece trace is

    39 1:3:FrBCrErCGGGGB 1:4:HrBrFrGGG 2

The two pieces have 22 and 16 edges. Both expose the middle cut at 53/693 of the way across. In units of its reciprocal position their middle balances are 583/640 and −53/64. The last edge goes from the middle cut to the right endpoint, contributing −53/640 in these units. Their sum is zero. The [39-tile certificate](../lean/Smaller.lean) checks the final geometric realization independently of this explanation.

The [reconstruction code](rebuild.py) uses exact fractions and NetworkX to obtain a planar embedding. For a prefix p:q, start at 0 with neighbors −1/(p+q), 1/q and 1/p. Each letter A through L encodes a choice of terminal, then two bits saying which other terminals to join before replacing it. Lowercase r reflects the three points. The last integer gives the joining edges, with bit 0 for left to middle and bit 1 for middle to right.

To regenerate boards from the [27 traces](traces.txt) run the following with NetworkX installed, in a scratch copy of this folder. The planar embedding can change the picture by a reflection.

```sh
python3 -B rebuild.py traces.txt
```

To repeat the exploratory search, compile [explore.cpp](explore.cpp) with a C++17 compiler supporting 128-bit integers. Pass a denominator cap, maximum final count, seed limit and depth. For example, the following run finds the 39-tile trace.

```sh
c++ -O3 -std=c++17 explore.cpp -o explore
./explore 100000 80 70 22 > candidates
python3 -B rebuild.py candidates
```

Other runs used `1500000 65 280 24` and `5000000 42 150 22`. The search uses heuristic cutoffs and approximate comparisons to discard nearly equal lengths. Only the certificates are used for positive claims. No absence or minimality conclusion comes from this search.
