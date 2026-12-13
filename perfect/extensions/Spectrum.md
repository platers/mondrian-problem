# Five numbers describe infinitely many squares

Start with the unique 24-piece layout. Add any number of single strips, one at a time, each along an entire edge. Allow turning, reflecting, stretching to a square and enlarging by any integer factor. Require a perfect square only at the end.

**An integer side works in this family exactly when it is a multiple of at least one of the following five numbers.** Each row supplies a drawing. No number on the list divides any other.

| Side | Pieces in the witness | Coordinates |
|---:|---:|---|
| 2,402,400 | 26 | [Two extra strips](../solution26.csv) |
| 4,435,200 | 24 | [The original](../solution24.csv) |
| 32,432,400 | 27 | [Three extra strips](strip27.csv) |
| 15,550,254,720 | 31 | [Seven extra strips](strip31.csv) |
| 894,669,753,007,645,655,040 | 43 | [Nineteen extra strips](strip43.csv) |

This proves the minimum side 2,402,400 in the whole family. Other layouts might have other side lengths.

## Why a long chain stops giving new answers

Write A for the common area in the finished integer picture. Number each new strip by the number j of tiles in the rectangle just after it is added. Let tⱼ be its thickness. Two consecutive strips must be perpendicular, since two parallel ones have equal long sides and equal areas. The rectangle just after strip j has width j times the strip's thickness in that direction. This is the length of the next strip. Hence

    A = j × tⱼ × tⱼ₊₁.

**Every intermediate count j divides A.** At 126 or more tiles, the available j include 27, 125, 28 and 33. Thus 27, 125, 7 and 11 all divide A.

We need a few extra factors of two. Comparing consecutive equations and cancelling the shared thickness gives

    j × tⱼ = (j+1) × tⱼ₊₂.

When j is even the next thickness on the same axis gains at least one factor of two. Apply this fifteen times, starting with j = 26 and ending with j = 54. So 2¹⁵ divides t₅₆ and therefore A.

The square's area n² is a multiple of A. We have proved that 2¹⁵ × 3³ × 5³ × 7 × 11 divides n². Round each exponent up to half when passing from n² to n. Thus **4,435,200 divides n**. Every possible side from that point on was already available at 24.

### The same argument inside any drawing

The starting count barely matters. Suppose **any** square contains 126 consecutive strip additions around an arbitrary rectangle, even deep inside another layout. The 125 intermediate counts include a multiple of every positive integer up to 125. They also contain enough even indices for the same fifteen steps. So the side is a multiple of 4,435,200. It is also divisible by 13, which does not divide 4,435,200.

Call a successful side basic if no smaller divisor works. **No basic side admits such a chain anywhere in the drawing.** The original 24-piece square would work on a proper divisor. This gives a restriction on the [unrestricted side problem](../density/README.md).

## The remaining finite check

Only the counts 24 to 125 remain. Keep a pair (a,b) saying that the current rectangular block needs width divisible by a and height divisible by b. [Two tiles](../Grid.md) give the starting pair (16128, 6600) or its transpose.

With j tiles, add a strip of thickness t on the right. The old width was jt and the new width is (j+1)t. Therefore a divides jt exactly when a/gcd(a,j) divides t. Transpose for the next step. The entire update is

    (a,b)  ↦  (b, (j+1) × a/gcd(a,j)).

At each step the least square grid is lcm(a,b). The choice of which end receives a strip does not affect the dimensions. At count 25 the smaller grid 184,800 forces pieces 13 and 19 to be rotations of each other, even after enlargement. Skip this final picture but keep going from its grid, since stretching later can break the match.

The [short calculation](spectrum.py) checks both orientations and finds the five numbers above. It also verifies the drawings by rational arithmetic. Integer multiples follow simply by enlarging every length.

## What Lean checks

[StripSpectrum.lean](../lean/StripSpectrum.lean) proves the grid update from the integer strip equations, checks both lists of divisibilities by kernel computation and proves the infinite tail using the 126-piece prefix. Its separate theorem `any126` proves the proper-divisor argument for any starting count from the equations for successive thicknesses. The geometric explanation of those equations is above.

[StripExamples.lean](../lean/StripExamples.lean) proves the rotation equality at 25 and verifies the additional witnesses at 27, 31 and 43. Together with the original certificates at 24 and 26, `Mondrian.StripExamples.allMultiples` proves that **every positive multiple of any of the five** admits a perfect square. The restriction to strip constructions is needed for necessity.

## Sides with the 24-piece design through 42 tiles

Here the surrounding tiles can be arranged arbitrarily. At most 41 tiles forces strips by the [weighted graph proof](frames/README.md). At 42 the two new outside arrangements give eight further scales. Each of those eight is already divisible by 2,402,400 or 4,435,200. Thus precisely the multiples of the **first four** numbers work with a 24-piece block through 42 pieces. The 43-piece entry is the first new side after 31 in the strip family.

By inclusion and exclusion the density of multiples of the first four numbers is 74,623 / 116,626,910,400. For all five it is 92,000,708,368,033 / 143,786,210,304,800,194,560. Both are close to one side in 1,562,882. These are exact densities for the specified families.

Run `python3 -B extensions/spectrum.py`, `python3 -B extensions/frames/verify.py` from the perfect tilings directory. Run `lake build StripExamples` in [lean/](../lean/).
