# Additional bounds and earlier search results

**Reductions verified in Lean.** If any zero-score square exists with k tiles, one exists with k tiles on the square of side k!. Also, a single tiling in which all widths differ, even if some tiles are rotated copies, would imply genuine solutions for every sufficiently large prime tile count. After dividing widths and heights by their respective common factors, the tile area divides (k−1)!. [The proofs and their limits](Reductions.md) cover all three results.

**Exactly 24 tiles are needed.** The [construction and uniqueness check](search/Minimum.md) attain the lower bound. The [initial search](layouts/Layouts.md) covers all side lengths through 19 tiles. The [extension](search/README.md) covers 20 through 22. [The next stage](search/twentythree.md) covers 23. It uses a mathematical reduction, the Lean denominator theorem and an exact computer search. The stages through 22 were run twice with different starting primes. A [separate arithmetic argument](layouts/Strips.md) excludes an infinite family of layouts made of interlocking L shapes from being a smallest solution.

**At least six prime factors are needed.** If an integer square of side n has a perfect Mondrian tiling, then Ω(n) ≥ 6. Here Ω counts prime factors with multiplicity. For example, 6,270 = 2 × 3 × 5 × 11 × 19 is excluded. This is a computer-assisted result. The [24-rectangle example](README.md) settles existence. The minimum side length remains undetermined.

We require at least two axis-parallel rectangles with positive integer sides, equal areas, and distinct shapes up to rotation. There is no restriction on the layout. Integer coordinates follow by taking a horizontal or vertical line through the interior of each tile and adding integer lengths from the boundary.

## What was checked

| Claim | Evidence |
|---|---|
| The divisibility rule for all prime powers | Lean, `Perfect.Rows.powerCount` |
| Forced common factor when the remaining part has too few divisors | Lean, `Perfect.Rows.forceFactor` and `liftFactor` |
| Impossibility for the recursively defined family `Peels` | Lean, `Perfect.noPerfect` |
| One round of the row and column test preserves genuine patterns | Lean, `Perfect.preserve` |
| Deriving both line sums from the coordinates | Lean, `Extension.Board.projections` |
| Reducing each tile count to one board size | Lean, `Extension.Board.fixed_k` |
| Turning a tiling with distinct widths into perfect tilings | Lean, `Extension.Board.primeExtension` and `Extension.canonical` |
| A set of 48 shapes passes both line tests but cannot tile | Python certificate and Lean, `Perfect.exampleImpossible` |
| Exclusion through five prime factors | Mathematical reduction and exhaustive Python check |

The last row is **not** a theorem compiled by Lean. The coordinate model derives the row and column sums. The pruning lemma assumes the intersection property, justified geometrically in Section 4. The 48-shape example shows how these tests can be inconclusive.

## 1. Count heights instead of layouts

Let k be the tile count and A the common area. Then kA = n². Two equal heights would give equal widths, so all heights are distinct. The same is true of the widths.

For every prime p and every power q = pʲ, let H(q) count heights divisible by q. The following rule holds, also with widths in place of heights.

- If q divides n, then H(q) ≡ k modulo p.
- Otherwise H(q) ≡ 0 modulo p.

**Proof.** A tile of width w, height h and bottom coordinate y contributes

    q w ( floor((y+h)/q) − floor(y/q) ).

Summed over all tiles this equals q n floor(n/q). To see this, give each unit row r weight q times the change in floor(r/q) when r advances by one. The widths covering that row sum to n. Adding the weights gives the identity by cancellation.

Write A = pᵃ u with p not dividing u. Work modulo pᵃ⁺¹. When q divides h, the contribution is exactly A. Otherwise the exponent of p in h is below j. Since wh is divisible by pᵃ, qw is divisible by pᵃ⁺¹, so the contribution vanishes modulo pᵃ⁺¹. The canvas obeys the same rule because pᵃ divides n². Cancel pᵃ and then the invertible factor u to get the claim. This uses no assumption on the kinds of cuts allowed.

For example, on a square whose side is divisible by 7, the number of heights avoiding 7 is a multiple of 7. Even one such tile requires at least seven.

## 2. Reduce infinitely many sides to a finite list

Suppose a perfect tiling with Ω(n) ≤ 5 exists. Choose the smallest such n. For each prime p dividing n, some tile has width or height avoiding p. Otherwise, all coordinates are multiples of p by the same line-sum argument, and dividing all lengths by p gives a smaller counterexample.

Write n = pᵇ m with p not dividing m. In at least one direction there are at least p lengths avoiding p by Section 1. Each is a different divisor of m², since it divides A and therefore n². In particular

    p ≤ k    and    p ≤ τ(m²) ≤ 3^(Ω(n)−1) ≤ 81,

where τ counts positive divisors. The middle bound uses 2e+1 ≤ 3ᵉ for each exponent e in m. This is the crucial finite cutoff. It is derived for the *smallest* hypothetical example. A general square may contain arbitrarily large primes.

A second, fully Lean-checked consequence is the family `Peels`. Start with side 1. From an excluded side m in this family, append any power of a prime p larger than τ(m²). Every resulting side is excluded. For example, starting at 1, append 2, then 5, then 11, then any power of 29. The divisor counts before the four steps are 1, 3, 9, 27. This excludes 110 × 29ᵇ for every b ≥ 0. The formal proof tracks common divisors of both dimensions throughout, without rebuilding the geometry after each division.

## 3. Enumerate the shapes

The verifier generates each product of one through five primes with repetition up to the proven cutoff and applies the individual bounds from Section 2. The side 1 cannot have two positive-area tiles.

1. Enumerate k dividing n², with k at least the largest prime divisor of n. For A = n²/k, the possible shapes are the factor pairs x ≤ y of A with y ≤ n. There must be at least k. During enumeration, fixing additional exponents of k can only decrease τ(A) and increase or preserve k, so the branch can be discarded as soon as 2k > τ(A)+1.
2. If p divides both n and A, a tile has at most one dimension avoiding p. The number of selected shapes with such a dimension is a positive multiple of p. If the available pool contains c of these, at least c mod p must be discarded. Eliminate the pool if it is too small to meet this condition.
3. For each shape choose omission or one orientation. If k is prime and occurs once in n, it occurs once in A. Exactly one side of every rectangle avoids k. Both directional counts must be multiples of k, so all tiles have the factor on the same axis. We can transpose the entire square to put that factor in the widths.
4. Split the pool in half. Enumerate both halves, joining selections whose counts add to k and whose counts of sides avoiding each prime power dividing n add to zero modulo the corresponding prime on each axis. Retain only primitive choices as in Section 2. This is an exact finite join using integers.

## 4. Rule out tilings by crossing rows and columns

Label the chosen tiles. A horizontal line through the middle of a unit row hits a subset of labels whose widths sum to n. A vertical line similarly hits a subset whose heights sum to n. Generate **every** such subset, ignoring order. If a tile cannot appear in either direction, reject the set.

Every actual row meets every actual column in exactly one tile. Indeed their crossing lies inside one tile, and any rectangle meeting both lines must contain their crossing. Also, every tile occurs in some row and in some column.

For a candidate row X, collect all candidate columns Y with exactly one label in common with X. If their union misses a tile, X is impossible. Remove it. Apply the same test to columns, using the surviving rows, and repeat to a fixed point. Genuine rows and columns can never be removed by this process. An empty list proves impossibility. A nonempty fixed point would be inconclusive, and the verifier would stop with an error.

## 5. Reproducible counts

| Stage | Remaining |
|---|---:|
| Side and tile-count pairs after the initial tests | 68 |
| Oriented tile sets after the modular tests | 7,501 |
| Sets where every tile can occur in both directions | 1,203 |
| Sets surviving the intersection test | 0 |

The first two rows count different objects. The final 1,203 sets occur at just eight side lengths, 660, 1,092, 2,730, 3,570, 3,990, 4,830, 5,610 and 6,270. The detailed transcript is in `search.txt`. The audit regenerates the 68 pools independently, permutes the shape order in the orientation join, and recomputes line patterns and their elimination with a second algorithm. Both runs share the orientation-join implementation. Neither uses a search timeout or a numerical tolerance.

## Reproduction

With Python 3.10 or later, run these commands in this folder. The programs use the standard library. Keep assertions enabled.

```sh
python3 verify.py
python3 audit.py
python3 check_example.py
```

With the Lean version manager installed, use the included toolchain and Lake configuration. The checked run used Lean 4.24.0 with Mathlib at commit f897ebcf72cd16f89ab4577d0c826cd14afaafc7. The accompanying log records the axioms reported by Lean.

```sh
cd lean
lake exe cache get $(awk '/^import Mathlib/ {print $2}' *.lean | sort -u)
lake build Perfect
```

## Context and limits

[Earlier work on prime factorizations](https://arxiv.org/abs/2007.09639) and the [published search through side 1,000](https://arxiv.org/abs/2311.02385) give useful comparisons. The [AFTD work on two-prime tile areas](https://rainwangphy.github.io/aftd-platform/blog/2026-10-26-op-280/) states that the common area and the side each have at least three distinct prime factors. See also the [row-coloring proof](factors/). The [bounded-defect construction](https://arxiv.org/abs/2610.19193) gives arbitrarily large squares with a bounded gap, without giving the exact zero construction above. No priority claim is intended.

The specific cutoff 81 grows with the permitted number of prime factors. The proof gives no uniform bound on that number for a smallest hypothetical solution. The separate positive construction means that an exclusion of all square sizes would be false.
