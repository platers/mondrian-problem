# Two interlocking L shapes cannot give a smallest solution

Here is an exclusion for arbitrarily many tiles. It applies only to the layout family defined below. The proof is mathematical, with an exact integer check for a short inequality. This part has not been verified in Lean.

## The layout

Split a rectangle by a vertical segment from the top, a horizontal step to the right, and a vertical segment to the bottom. All three segments have positive lengths and stay inside the board except at the endpoints. The two parts are L shapes. Each part is a rectangle with a rectangular corner missing. Call that missing corner its notch.

Suppose each L is filled by successively peeling a single tile from one of the two full sides opposite the notch. Each peel spans the current bounding box in one direction. The notch stays fixed until only the notch is left. A tile may expose the whole notch edge near the end, leaving a rectangular remainder.

We exclude a solution of this kind with distinct widths, equal areas, rational lengths and no tile spanning the full height of the board. The last condition holds in a smallest solution. Otherwise deleting a spanning tile splits off one or two smaller rectangular boards. If the remaining pieces are all single tiles they have the same dimensions as the spanning tile. Otherwise a smaller board with at least two tiles can be stretched to a square and denominators cleared.

Two successive peels in the same direction would have identical dimensions. The first peel on each side must be horizontal because a vertical one would span the full board height. So the peels alternate. Each L needs at least two tiles.

## The two equations

Use tile area as the unit of area. Write a, b for the tile counts and t, u for the two positive notch areas. The two notches have the same width, and their heights sum to the board height. Thus t+u is the area of their common vertical strip.

Consider the first L. When j tiles remain, its box has area t+j. Removing a vertical tile multiplies the box width by (t+j−1)/(t+j). Horizontal peels leave the width unchanged. At the end, the width equals the notch width. Multiplying by the initial board height gives

    Dₐ(t) = (t+a) ∏ over j = a−1, a−3, … ≥ 1 of (t+j−1)/(t+j)
          = t+u.

Define fₐ(t) = Dₐ(t) − t. The second L gives the same formula with the roles exchanged. We need

    u = fₐ(t),      t = fᵦ(u).

## A denominator must grow

For any a ≥ 2 and positive reduced fraction t = c/v with v ≥ 2, the reduced denominator of fₐ(t) is **strictly greater than v**.

To prove this, put r = floor(a/2). Write Dₐ(t) = U/(v V). Here U is the product of c+jv for j = a, a−2, … ≥ 0, while V uses j = a−1, a−3, … ≥ 1. There are r+1 factors in U and r in V. Since U−cV vanishes modulo v and V is coprime to v, the reduced denominator of fₐ(t) is V/gcd(U,V).

Let M be the odd part of r! times the least common multiple of 1, 3, …, 2r−1. Then gcd(U,V) divides M. Indeed, a shared prime must be odd and must avoid v. A power of this prime dividing a factor from each side divides a nonzero odd index difference of size at most 2r−1. For a fixed shared prime p, choose the side with the smaller maximum p-adic valuation among its factors. At each power pʲ up to that maximum, at most floor(r/pʲ)+1 indices on that side can give multiples of pʲ, by the spacing of the progression. Adding over j bounds the valuation of the gcd by the valuation of r! plus floor(logₚ(2r−1)). This proves the divisibility.

For r = 1, V ≥ 1+v and M = 1. For r ≥ 2,

    V / v ≥ ∏ᵢ₌₁…ᵣ (1+(2i−1)v) / v ≥ ∏ᵢ₌₁…ᵣ (4i−1) / 2 > M.

For the middle inequality, the product divided by v is increasing for v ≥ 2. The first two factors divided by v give 1/v+4+3v, and the remaining factors are increasing. The last strict inequality is proved below. Hence the reduced denominator exceeds v.

It follows that t and u must both be integers. If either were nonintegral, choose the one with larger denominator and apply the lemma to contradict maximality.

## Integer notches are impossible

Exchange the two sides if needed so that a ≥ b. Since D₀(x) = x, D₁(x) = x+1 and Dⱼ(x) = Dⱼ₋₂(x)(x+j)/(x+j−1), each increase by two in the index adds strictly less than 1. Indeed Dⱼ₋₂(x) ≤ x+j−2 from the product. Consequently t = fᵦ(u) < ceil(b/2) ≤ a.

Now Dₐ(t) must be integral. If t+a is odd, the denominator product is even and the numerator product is odd, impossible. Otherwise t+a is even and at least 4. Bertrand's postulate gives an odd prime strictly between (t+a)/2 and t+a. It exceeds t, occurs in the denominator product of odd integers, and has no multiple in the numerator product of even integers. Again integrality is impossible.

## The product inequality

For 1 ≤ r ≤ 8,500, run `python3 ochain.py` to check ∏(4i−1) > 2M using arbitrary precision integers. For larger r write L = lcm(1,…,2r). The [Rosser–Schoenfeld bound, Theorem 12](https://denisevellachemla.eu/Rosser-Schoenfeld-1962.pdf) gives log L ≤ 1.03883 × 2r. The odd part of L is L divided by 2^floor(log₂(2r)). The exponent of 2 in r! is r minus the number of ones in the binary expansion of r. That count is at most floor(log₂(2r)). Thus M ≤ r! L / 2ʳ.

The product ∏(4i−1) exceeds ∏(4i−2) = (2r)!/r!. Since the central binomial coefficient is at least 4ʳ/(2r+1), we obtain

    ∏(4i−1)/(2M) > exp((log 8 − 2.07766) r)/(2(2r+1)).

The right side exceeds 1 at 8,500 and increases thereafter. For example, log 8 > 2.0794 gives an exponent greater than 14 at 8,500 and a logarithmic derivative greater than 0.0017 − 1/r for larger r.
