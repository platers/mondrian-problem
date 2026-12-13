# Infinitely many irreducible perfect squares

**Theorem.** For every sufficiently large power of two H there is a perfect integer Mondrian square with **116H tiles** in which no proper union of two or more whole tiles is a rectangle. In particular there are infinitely many such tilings, even up to similarity.

The main idea is to grow three stepped regions at different speeds. Each region has two arms. One step adds an L made of two rectangles to each arm. One region fills exactly the gap between the other two. No smaller rectangle remains trapped inside the construction.

This is a paper proof with a small finite certificate. [The three starting tilings](seeds.json) are rational coordinates. [The checker](infinite.py) uses only the Python standard library. It verifies the finite inputs to the argument below. Lean has not checked this theorem.

## 1. Why these three regions fit

Use unit-area tiles on a board of width 29 and height 4H. Take the origin at bottom left and y upwards. Mark two vertical lines at 13 and 14. The regions look like this, with the narrow middle column exaggerated.

```
        0                 13       14                 29
 4H     ┌─────────────────────────────────────────────┐
        │                 B                           │
        │                 ┌───────────────────────────┤
        │                 │             A             │
 3H     ├─────────────────┴────────┐                  │
        │                          └──────────────────┤
        │                                             │
        │                 C                           │
 0      └─────────────────────────────────────────────┘
```

Each arm is described by a rectangle starting at its region's pivot. These rectangles specify the shape of the region. The starting tiles cross the join between the arms.

| Region | Pivot | First arm | Second arm | Area of each arm |
|---|---|---|---|---:|
| A | (29, 3H) | 16 left, upwards | 15 left, downwards | 3H |
| B | (13, 4H) | 13 left, downwards | 16 right, downwards | 13H |
| C | (14, 0) | 14 left, upwards | 15 right, upwards | 42H |

On the left, C and B have heights 3H and H. On the right, B comes down to 3H + 3H/16 and C rises to 3H − 3H/15. The two arms of A fill those differences exactly. Total area is 2(3 + 13 + 42)H = 116H.

## 2. The only growth move

At level m each arm has area 2m. Suppose the next level is j = m+1. Keep the pivot fixed. Shrink the entire region horizontally by (2j−1)/(2j) and stretch vertically by its reciprocal. In each arm of length R fill the missing L with

- a full-height **stub** of width R/(2j) at the outer end, and
- a **bar** of width R(2j−1)/(2j) across the remaining gap, away from the pivot.

The stub has height 2j/R. The bar height is 2j/[R(2j−1)]. Both areas are 1. This also shows that the horizontal shrink and the two L additions produce exactly the required new shape, including when the arms point in different directions.

The starting levels for A, B, C are 10, 7, 12 respectively. Use the given 40, 28, 48 starting tiles. Grow to M = cH/2 with c = 3, 13, 42 respectively. Each region then has 4M tiles. The three tilings meet without overlap by Section 1. All dimensions are rational. Divide x by 29 and y by 4H to obtain a unit square. Multiplying by a common denominator gives an integer square.

It remains to prove that shapes never repeat for large enough H, and that there is no smaller rectangular union.

## 3. A convenient way to track the widths

Write

    F₀ = 1,      Fᵢ = (2/1)(4/3)⋯(2i/(2i−1)).

For one region at final level M, multiply horizontal coordinates relative to the pivot by F_M and divide vertical coordinates by F_M. In these coordinates the old drawing stays exactly where it was when we add a level. A seed width w at starting level m becomes the fixed number wF_m. A bar and stub added at level i+1 have fixed widths

    R Fᵢ,       R Fᵢ/(2i+1),       m ≤ i < M.

Call these the scaled widths. Actual widths on the 29-wide board are obtained by dividing them by F_M.

Let v(x) count the factors of 2 in a nonzero rational number, subtracting denominator factors. Write f(i) = v(Fᵢ). Every step increases f by at least one, since the denominators in Fᵢ are odd. In fact

    f(i) = i + v(i!) = 2i − s₂(i),

where s₂ counts ones in binary. This follows by counting multiples of 2, 4, 8, … in the factorial and summing the contributions of the binary digits. Both new widths at index i have valuation f(i) + v(R). The possible R are 13, 14, 15, 16.

### No repeated widths within one region

The finite check tests distinctness through level 60. Each scaled seed width has valuation less than 60. If a repeated width involves an index at least 60, both widths must therefore come from growth. Their indices differ by at most 4 because 0 ≤ v(R) ≤ 4 and f increases by at least one. The smaller index is at least 56.

Over at most four such steps the ratio of two F values is less than 16/15 in either order when the larger value is put on top. Indeed it is at most (114/113)⁴. The same holds for Fᵢ/(2i+1), whose successive ratios are (2i+2)/(2i+3). Distinct radii within an arm pair have ratio at least 16/15. Thus two bars or two stubs cannot agree across arms. On a single arm the two sequences are strictly monotone. A bar cannot match a stub because the latter has the additional divisor 2i+1 ≥ 113, while the radius ratio is at most 16/13.

### No repeated widths between regions

Suppose there are coincidences along an unbounded sequence of powers H. Pass to a subsequence with fixed regions, arms and types. Write their coefficients as c < d. The larger region has final index M = dH/2.

First, the width in that region must come from an index i with i/M → 1. Otherwise along a subsequence it is a seed or 2i+1 ≤ (1−ε)dH for some fixed ε > 0. Choose a prime p strictly between

    max(cH, dH/2, (1−ε)dH)   and   dH.

Such a prime exists for all sufficiently large H by the [prime number theorem](https://dlmf.nist.gov/27.2), since the endpoints are fixed, distinct proportions of H. In F_M the odd prime p occurs exactly once in the denominator and never in the numerator, since 2p > dH. It does not occur in the scaled width. The actual width therefore has a factor p. The smaller region's width has no factor p in its numerator or denominator. This contradicts equality.

Since f(i) = 2i + O(log(i+1)), the valuation of this larger region's actual width is o(H). Equality forces the smaller region's index to be within o(H) of its own final index too. In particular neither width is a seed. In this range Fᵢ/F_M tends to 1, since it is a product of o(H) factors each within O(1/H) of 1.

A bar tends to its radius R. A stub, multiplied by H, tends to R/c or R/d for its respective region. The six numbers

    16/3, 15/3, 13/13, 16/13, 14/42, 15/42

are distinct. Only two bars of equal radius could still match.

For such a bar put b = M−i. It is positive and o(H). The bar width divided by its radius is

    ∏ from h = 0 to b−1 of (1 − 1/(2M−2h)).

For b < H/2 its negative valuation is exactly

    v(2M) + f(b−1).

Indeed for 0 < h < H/2 we have v(2M−2h) = v(2h), since H is a power of two dividing 2M. The coefficients 3, 13 and 42 have nondecreasing valuations 0, 0, 1. Hence equality of the two bar widths forces the larger region to have b no greater than the smaller region. Yet the product is strictly larger for larger M at fixed positive b, and removing factors only increases it. This final contradiction proves distinctness for all sufficiently large H.

### No rotated pair

For H = 2ᴺ, a growth width has valuation at most 4−N, since the denominator F_M includes the final factor 2M/(2M−1). The finitely many seed widths satisfy the same bound for large H because f(M) grows linearly. A rotated match after squaring up the board would require two original widths to multiply to 29/(4H), of valuation −N−2. Their product has valuation at most 8−2N, strictly smaller for N > 10. This proves perfection.

## 4. Why the construction is irreducible

We use two simple properties of the drawing. Its cuts have no four-way crossings. And its vertical seams give a graph that cannot be disconnected by deleting two vertices.

### No four-way crossings

The seed drawings and the three drawings at level 60 are checked for crossings. In the scaled coordinates of Section 3, a growth step adds an L to the outside of each arm. Within one arm a new bar meets the old boundary along a single side. Its corners and the stub make T junctions. A new crossing can arise only if opposite subdivisions meet across the line where the arms touch.

For A this line is horizontal. The new vertical joins along it are at distances R Fᵢ from the pivot. For B and C the line is vertical. The new horizontal joins are at distances 2i/(R Fᵢ) from the pivot. Both formulas refer to an old outer edge at level i becoming internal. For i above the starting level the latter distance is the reciprocal of the scaled stub width added at level i. Thus equality between two newly created joins would repeat two bar widths or two stub widths, already excluded. Joins with the original seed boundary are covered by the finite check through level 60. The checker also verifies that every nonzero scaled seed coordinate on the relevant axis has absolute valuation less than 60. Later joins have absolute valuation at least 60 on A and on B and C, using 2i/Fᵢ = (2i−1)/Fᵢ₋₁. The first join with i = 60 in B or C already has f(59) > 60. Checking level 60 covers previous joins because these drawings are nested in the scaled coordinates and any crossing persists.

Between regions there are only three horizontal joins. Where B and C touch, their outer stubs end at distances 1/H and 1/(3H) from the left. Where A touches B, the stubs are at opposite ends of a length-16 segment, of widths 16/(3H) and 16/(13H). Where A touches C, they are at opposite ends of a length-15 segment, of widths 15/(3H) and 15/(42H). The vertical contacts at 13 and 14 each face a single full-height stub from A. These facts rule out all crossings for H ≥ 8.

### A graph that stays connected

Take each maximal connected vertical seam as a vertex, including the outer left and right sides. Join the two sides of each tile by an edge. Add a distinguished edge joining the extreme boundaries. We count disconnected seams at equal horizontal positions separately.

Start with each seed grown just once. Identify their pivots and outer endpoints according to the four labels 0, 13, 14, 29. This is an abstract graph. The three regions need not have compatible heights yet. The finite check verifies that this simple graph has **67 vertices and 129 edges** and stays connected after every two vertex deletions.

At every subsequent step on one arm, its endpoint has a single incident stub within that arm. The new drawing subdivides this stub edge by a vertex at the old outer end, then connects that vertex to the pivot with the new bar. These are three different neighbors. Indeed the old stub has its inner end strictly between pivot and outer end. The pivot seam stays connected because the bars start at the pivot. All other vertical joins inside the old drawing remain unchanged. At assembly the only seam identifications are the four stated terminals. An additional continuation across a horizontal contact would be a crossing, which we have ruled out.

This graph operation preserves 3-connectivity. If the new vertex survives, at least one of its three neighbors survives, and paths between old vertices can use the subdivided edge. If the new vertex is deleted, at most one old vertex has been deleted. The remaining old graph is still 2-connected, so losing one edge cannot disconnect it. This proves the graph claim by induction.

### A rectangular block would contradict connectivity

Suppose a proper rectangle is a union of at least two tiles. There is an internal vertical seam in it, since otherwise all its tiles have the same width. It cannot continue past the top or bottom of the block, because that would make a crossing. Its interior vertical seams are therefore cut off from all outside seams by deleting the two vertical sides of the block.

There is an outside vertex left. If the block does not span the width, at least one extreme side remains. If it spans the width, the part outside has an internal vertical seam, since a full-width tile would give a duplicate of the distinguished edge, impossible in our simple graph. Thus the two deletions disconnect the graph, a contradiction.

## Checking the finite part

In this directory run

```sh
python3 -B infinite.py
python3 -B infinite.py 8 example928.csv
```

The first command checks the seeds, level-60 calculations and graph. The second also constructs a 928-tile example, verifies coverage and distinct lengths directly, and writes integer coordinates. It also constructs the geometric seam graph from the actual coordinates and checks 3-connectivity. The CSV uses the bottom-left origin of this proof. The example is a separate finite check. The asymptotic argument does not assert a numerical threshold for all subsequent powers. See the [recorded checks](verification.txt).
