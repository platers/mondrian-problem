# Why two primes can never be enough

**Every tile in a perfect Mondrian square has area divisible by at least three different primes.** The side of the square must contain all three, since the area divides the square of the side. This holds with any number of pieces. [Lean checks the argument](../lean/TwoPrimes.lean) from the two line sums, containment, distinct widths and heights, positive area and at least two tiles.

The [AFTD note of 26 October 2026](https://rainwangphy.github.io/aftd-platform/blog/2026-10-26-op-280/) states both conclusions. Below we give a row-coloring proof and its Lean formalization.

For example, no square whose side is a power of 2 times a power of 3 can ever work. Increasing either exponent does nothing to help.

## Color the rows in a repeating pattern

Suppose the common area A uses only primes p and q. An exponent can be zero. Let n be the side. **Every power of p dividing n divides every width.**

To see this, start at 1. Suppose every width is divisible by d, a power of p, and pd divides n. Look at the widths that fail the next step. Each is d times a power of q, because it divides A.

If there are any, take the widest such tile and call its height h. Every other exceptional width divides that width with a quotient divisible by q. Their heights, by equal area, are all multiples of qh.

Color the unit rows in a repeating cycle of qh colors. Consider the color of the first row of our chosen tile, and any color missing from that tile. There is a missing color because h is smaller than qh.

- The total area in each color is a multiple of pd, because every row is n units wide.
- Each other exceptional tile covers equal areas of the two colors, because its height is a multiple of the cycle length.
- All remaining tiles contribute multiples of pd to each color.

Subtract the two totals. The chosen tile contributes its width exactly once. That width must be divisible by pd after all. This proves the step. [The formal proof](../lean/Perfect.lean) subtracts consecutive row colors using a difference of endpoint weights.

Repeat for q, then turn the square to get the same result for heights. If A = pʳqˢ, the identity kA = n² forces

    c = p^⌈r/2⌉ q^⌈s/2⌉

to divide n. So both sides of every tile are at least c, and c² is at least A. Equality is the only possibility. Every tile would be the same c by c square.

## How many factors are needed if repetitions count?

Write ω for the number of distinct primes in the side, and Ω for the number counting repeats. For example 5,040 = 2⁴ × 3² × 5 × 7 has ω = 4 and Ω = 8.

| Different primes in the side | Necessary number of factors counting repeats |
|---|---:|
| 0, 1 or 2 | Impossible |
| 3 | At least 10 |
| 4 | At least 7 |
| 5 or more | At least 6 |

Only the first row is the general Lean proof above. The other rows use a finite calculation and the earlier classifications. These are necessary conditions. Existence at the thresholds is open here.

### A finite list with no arbitrary cutoff on the side

Take the least counterexample to any of the bounds in the table. Removing a prime or lowering an exponent preserves the violation of the table. Thus there is no prime dividing every dimension. Otherwise divide all lengths, including the coordinates, by it. Integer coordinates after division follow by adding whole tile lengths along lines from the boundary.

The [classification through 26 pieces](../Followups.md) requires a multiple of 4,435,200 or 2,402,400. Both already satisfy the table. We need only k ≥ 27. The [seam argument](../Followups.md) forces n and A to be even.

Fix the exponents in n. For every pᵇ exactly dividing n, the [prime removal rule](../Followups.md) gives

    p ≤ (1 + number of divisors of (n / pᵇ)²) / 2.

The right hand side depends only on the other exponents. It gives a short list of primes even when n has no upper bound. Also p ≤ k, since the counts of widths and heights avoiding p are multiples of p and at least one is nonzero. We try the divisors k of n² up to the number of unordered factor pairs of n². For A = n²/k form all unordered factor pairs fitting in the square.

Group those pairs by the smaller exponent u of p in the two factors. Let j be the exponent of p in A. The exponents in that group are u and j−u. The [prime counting rule](../Bounds.md), subtracted at consecutive powers, says the number selected in that group is congruent to k modulo p if either exponent equals b, and to zero otherwise. For distinct exponents count both possible orientations of the width. For equal exponents count just one. Round each available group size down to the required residue. A negative result or a total below k excludes this case.

When j is positive, at least p selected pairs must have smaller exponent zero. At p = 2 this improves to four. Indeed, there must be an even positive count of odd widths or of odd heights. Two odd widths alone are impossible. Color the rows with period the height of the taller of those two tiles. The shorter one is then isolated by the same subtraction as above. Turn for odd heights.

### What remains

[The sieve](sieve.py) leaves just four cases with four or five different primes.

- At (5,220, 29), (6,090, 29) and (6,510, 31), the [prime-count theorem](../Prime.md) requires n ≥ 360k, a contradiction.
- At (15,810, 31), write n = 31 × 510. By the [same reduction](../lean/PrimeOrder.lean), after a turn if needed, the heights are 31 distinct divisors of 510² from 510 to 15,810. There are exactly 31 and nine are odd. An even side requires an even count of odd heights.

With three different primes, there are no cases through eight factors and [17 cases](sweep.txt) with nine. All 17 are excluded. The two checks agree on all 2,644,026 choices of sets of shapes, all 1,272,408 orientations reaching the line tests, and all 227,575 inputs passing those tests. They share the arithmetic and orientation code. They use different geometry tests.

1. Choose sets satisfying the group counts. Orient them in both directions, fixing one nonsquare tile by transposition. In each direction, the number of widths of exponent u must meet the exact residue for that exponent. If only one orientation of a remaining group can achieve this, force it.
2. For widths avoiding p, place edges between the vertical endpoints of each tile and give them flow equal to the width modulo p. The change of total covered width at every level is zero modulo p. Hence there is no bridge, and every edge length is a signed sum of other lengths. Check the triangle and gcd conditions. At two the edges form cycles, so the lengths partition into two parts of equal sum. For small groups the code also tries the possible endpoints, starting a balanced component at zero by translation. A search limit here retains the group.
3. Every label must occur in a subset of widths summing to n and a subset of heights summing to n. A horizontal line and a vertical line intersect in exactly one label.
4. [The first check](sweep.cpp) uses the [accelerated sweep](../small-sides/5040/Draw.md) with subset tests for starts, ends and replacements. [The second](recheck.cpp) lists full rows and columns, discards rows lacking perpendicular support for any tile, and tries every remaining row compatible with the current live and retired tiles. Both jump directly to the next ending height. A label cannot return after ending. Testing even one axis is enough for an exclusion. A complete sweep or a final search limit reports an open case.

The two text files list side, pieces, part index, part count, selected sets, orientation search nodes, oriented sets tried, line passes, sweeps started, recursive sweep calls and outcome. The [audit](sieve.py) regenerates the arithmetic cases and checks the records. To rerun both C++17 checks in scratch storage from this directory, use

    python3 -B sieve.py
    bash replay.sh
