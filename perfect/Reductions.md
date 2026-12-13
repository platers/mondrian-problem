# Two reductions for all tile counts

The [explicit witness](Original.md) supplies a starting tiling for these reductions. These theorems concern unrestricted layouts with integer coordinates. The side of a square or a tile is always a positive integer. At least two tiles are required.

## One board per tile count

Suppose a square of side n is tiled by k rectangles of the same area A. Every height h satisfies

    n divides k! h.

Transpose the tiling to obtain the same conclusion for every width. Repeated shapes are allowed in this argument. The bound gives an explicit common denominator for all side lengths after scaling the square to side 1.

**Proof.** Fix a prime power q = pᵇ dividing n. Let S be the tiles with height indivisible by q, and m their number. Sampling one row in each consecutive group of q rows gives

    q Σᵢ∈S wᵢ (floor((yᵢ+hᵢ)/q) − floor(yᵢ/q)) = m A.

Indeed, each sampled row has total width n. Each tile outside S contributes exactly A to the sum multiplied by q. This is `Perfect.Rows.sample`.

We prove that q divides m! h for **every** tile height h, by induction on b. If m is zero the definition suffices. Otherwise fix h and set F = (m−1)! h.

Take any j in S. Write hⱼ = pᶜ v with p not dividing v. Then c < b. Fewer than m tiles have height indivisible by pᶜ because j has dropped out. Induction at c shows pᶜ divides F. If pᵃ is the exact power dividing A, the equality wⱼ hⱼ = A now implies pᵃ divides F wⱼ. Multiply the sampling identity by F. The left side is divisible by pᵃ⁺ᵇ, so pᵇ divides m F = m! h. This proves `Perfect.Rows.localDenominator`. Since m ≤ k, combine the result for all prime powers dividing n to obtain the claim.

**Rescaling the board.** In `Extension.Board`, containment and disjoint interiors give a width sum of at most n on each row. Equality of the total areas forces equality on every row. This provides the hypotheses used above. Rescale each coordinate x to floor(k! x / n). A tile width rescales exactly because k! w / n is an integer, so the operation preserves lengths up to a common factor and preserves separation. The same holds in the vertical direction. The rescaled areas sum to the board area and all shape distinctions survive. This proves `Extension.Board.fixed_k`.

The finite grid can be large. The result alone gives no upper bound on the first successful k.

## Rotated pairs may be allowed during a search

Call a tiling weak if all widths are distinct and all areas equal. Its heights also differ. A perfect tiling additionally forbids a width-height pair from reappearing in reverse order.

Suppose we have a weak tiling of side n with k tiles. Turn the board if necessary so no tile has full width. A full-width tile and a full-height tile would overlap, and the board has more than one tile.

1. Transpose the board. Multiply horizontal lengths by k and vertical lengths by k+1. Each old tile becomes k h by (k+1) w.
2. Append a strip of width n and height (k+1)n on the right. The new board is a square. Every area is (k+1)n² since k w h = n².
3. The old widths after scaling are distinct and exceed n, since w < n implies k h > n. Every new width is strictly smaller than the new side. We can repeat the operation.

Choose any prime p greater than k that does not divide n. Grow to p tiles. Just before the final step the side is N = n (k+1) … (p−1), so p does not divide N. Each old dimension divides N². After the last step every height is divisible by p and every width is indivisible by p, including the new strip. Rotated copies are impossible. This is `Extension.Board.primeExtension`.

Together these give `Extension.canonical`. One perfect tiling exists if and only if for every sufficiently large prime p there is a perfect tiling of side p! with p tiles. A weak starting tiling would suffice. The 42-tile solution supplies it. Its only prime factors in the side length are 2, 3, 5, 7 and 11, so every prime above 42 works.

## Why the line tests alone cannot finish the proof

`example.json` lists 48 shapes with area 4,762,800 for side 15,120, along with 95 candidate rows and 98 candidate columns. Bit i in a mask represents tile i, counting from zero. Run `python3 check_example.py` to check the masks, dimensions, prime-power counts and local denominator bounds. For every row, the columns meeting it in exactly one tile together cover all 48 labels, and conversely. These families survive even if the test starts with all possible lines.

Yet the shapes cannot tile. Among the tiles of odd height, only the 2,800 by 1,701 tile has width indivisible by 3. On the horizontal axis, give each coordinate weight 1 if it agrees modulo 3 with that tile's right endpoint, and 0 otherwise. Sum the change in weight from left to right times the height of each tile. Column coverage makes this a multiple of 15,120. Every term is even except the contribution of the singled-out tile. This is a contradiction, verified in `Perfect.exampleImpossible`.

The residue argument uses the isolation idea from the [AFTD two-prime result](https://rainwangphy.github.io/aftd-platform/blog/2026-10-26-op-280/). The more general `Perfect.Rows.noBridge` permits any integer-valued function in place of the residue indicator.

## An area bound after removing two scale factors

For k tiles with equal area A, the following divisibility holds for every i and j.

    A divides (k−1)! hᵢ wⱼ.

Equivalently the reduced denominator of hᵢ/hⱼ divides (k−1)!, since wⱼ hⱼ = A. If all widths are divided by their greatest common divisor g and all heights by theirs h, the resulting tile area A/(gh) divides (k−1)!. The reduced board can be a rectangle. These are `Perfect.Square.ratioBound` and `Extension.Board.reducedArea`.

**Proof.** Fix a prime p and let a and b be its exponents in A and n. The two exponents of a tile's dimensions sum to a. The exponent of p in k equals 2b−a.

First suppose some tile has height and width exponents c and d both at most b. Let X count the heights with exponent below c and Y the widths with exponent below d. These sets do not overlap since c+d = a, and the chosen tile is in neither. Thus X+Y ≤ k−1. The local denominator theorem gives

    pᶜ divides X! hᵢ,     pᵈ divides Y! wⱼ.

Multiply and use X!Y! dividing (X+Y)! to get the desired bound at p.

If there is no such tile, use threshold b on each axis. The two sets are still disjoint, so X+Y ≤ k. The same multiplication gives p²ᵇ dividing k! hᵢ wⱼ. Removing the factor k from the factorial subtracts 2b−a from its exponent and gives the claim.

Finally, write hᵢ = h Hᵢ and wⱼ = g Wⱼ. Cancel gh from the divisibility. For each prime dividing the reduced area choose Hᵢ and Wⱼ individually avoiding that prime. This proves the area bound.

## A smaller grid without spanning tiles

If no tile has full height, `Perfect.Rows.shortDenominator` improves the grid bound on heights to n dividing k (k−2)! hᵢ. Apply the result on the other axis when there is no full-width tile. For k = p+1 with p prime, this removes p from the grid entirely. A primitive square whose side contains p at that tile count must have a spanning tile.

For the proof fix a prime p not dividing k, and let b be its exponent in n. A height missing pᵇ has a width divisible by pᵇ⁺¹, since the tile area contains exactly 2b copies of p. Each row has total width n. Thus every row meets a tile whose height is divisible by pᵇ. The top and bottom rows require two different such tiles because no tile spans the height. At most k−2 tiles miss pᵇ, so the local denominator bound uses at most (k−2)!. For primes dividing k, one can already cancel k−1 from k! without losing a factor of p.
