# Six questions about perfect Mondrian squares

A **perfect** square here uses at least two rectangles. All side lengths are positive integers. The tiles cover the square, have equal area, and differ in shape even after turning them.

**The minimum is 24 pieces.** Each tile covers one twenty-fourth of this square, including the thin warm-gray strip at the left. No two of the 48 sides have the same length.

![The 24 equal-area rectangles](square24.svg)

[Draw the minimum](Start.html) · [Why the dimensions are forced](Three.md) · [Certificate order](Build.html) · [Exact fractions](third.py) · [Coordinates](solution24.csv) · [Lean certificate](lean/Minimum.lean) · [All larger counts](lean/Counts.lean)

## 1. How few pieces?

**Exactly 24.** The [graph reduction](layouts/Layouts.md) covers every possible side length. A [computer search](search/Minimum.md) excludes all smaller counts and shows that the answer at 24 is unique up to rescaling, rotation and reflection. The proof of minimality uses plantri and exact C++ arithmetic outside Lean. The [construction method](assembly/README.md) joins three partial drawings around a common point.

**How many straight lines?** Even with arbitrarily many tiles, [at least 11 horizontal strokes and 11 vertical ones](search/walls/README.md) are necessary. The 24-piece drawing has 11 and 12. Count each unbroken straight line once, continuing through crossings and ignoring the outside frame.

## 2. How small a square?

**Exactly 4,435,200 with 24 pieces. Between 5,040 and 2,402,400 for unrestricted counts.** The [26-piece square](square26.svg) sets the current upper bound here. See the [coordinates](solution26.csv), [Lean proof](lean/Minimum.lean) and [lower-bound computation](small-sides/blocks/README.md).

**For every prime tile count p ≥ 29, the side is at least 360p.** The [short divisor proof](Prime.md) and [Lean verification](lean/PrimeBound.lean) rule out all prime counts below side 10,440, independently of the layout searches.

**At 25 pieces the exact minimum is 110,880,000.** [Both possible patterns](search/order25/README.md) require this same side. **At 26 pieces the exact minimum is 2,402,400.** Every solution consists of two strips and the 24-piece core. There are eight possibilities up to symmetry and scale. Four require side 2,402,400 and the other four require 2,882,880,000. The [exhaustive search](search/order26/README.md) leaves no other patterns. A smaller square needs at least 27 pieces.

At 27 pieces, [all 16 compound (reducible) drawings](search/order26/README.md) need a side of at least 32,432,400. A 27-piece improvement would have to be simple (irreducible).

**Only one case remains below 7,560.** The [first gap proof](Gap.md) uses a clash between divisibility by 3 and 25 at 5,220. The [next stage](small-sides/gap/README.md) covers the other cases below 6,720. The [later exclusions](small-sides/join/) leave just [5,040 with 42 tiles](small-sides/5040/README.md), still unresolved.

At 5,040 each tile would have area **604,800**. Exactly 21 widths and 21 heights would be divisible by seven. Exactly **25 dimensions are indivisible by five**. The [indexed search](small-sides/5040/split/Index.md) and [10 + 20 calculation](small-sides/5040/split/Extra.md) leave only **10 widths and 15 heights indivisible by five**, up to rotation. [Column colors](small-sides/5040/split/Faster.md) saved 43% of first-pass CPU time in a matched trial. [Lean checks the row identity](lean/RowColors.lean).

The [36-tile exclusion](small-sides/5040/Draw.md) and the [14 + 28 exclusion](small-sides/5040/split/README.md) use a [simple trick](small-sides/5040/split/Colors.md). Keep every second or third row and close up the gaps. The new picture still tiles. [Lean checks the rule](lean/Rows.lean) even when the smaller rectangles differ in area. The finite searches are outside Lean.

[Tiles 3 and 14 alone](Grid.md) force the whole rectangular grid. To get to 26, multiply the 24-tile widths by 24 and the heights by 25. Add a strip of width one old side, then divide every length by 600. The side is now 184,800. This intermediate drawing has rotated matches. Transpose, multiply widths by 25 and heights by 26, add a strip of width 184,800, and halve everything. The final drawing has 52 distinct lengths.

**Adding strips to the 24-piece pattern.** The best possible side is 2,402,400, [no matter how many strips we allow](extensions/Five.md). The four ways to attain it differ by flipping the inner pattern while keeping both strips fixed. More generally, any perfect square with five successive removable outer strips has side strictly above 2,402,400.

**The first hidden rectangle.** Can some of the tiles form a smaller rectangle while no single tile spans the square? [Yes, first at 42 pieces](extensions/frames/README.md). There are two possible arrangements after reducing the surrounding tiles. With a 24-piece block, the exact minimum at 42 is 20,055,974,400. The minimum with a 24-piece block and at most 42 pieces is **2,402,400**.

**Joining copies.** The same minimum of 2,402,400 holds for [any number of copies of the 30 verified starting patterns](extensions/Joining.md), with single tiles, joined by straight cuts across each current rectangle. The only winning recipe uses the 24-piece pattern and two strips.

## 3. Which counts work?

**Exactly the integers from 24 onward.** The [proof](AllCounts.md) checks 24 and 25 directly, then adds a strip at each step. Powers of two prevent rotated copies. Lean proves the entire positive direction, including cell coverage and score, in `Mondrian.all_scores_zero`. The exclusions come from question 1.

## 4. Can every tile be at most twice as long as it is wide?

**No.** The proof works even for real dimensions. It also explains a restriction on the integer side length.

Call a straight internal cut a seam. Continue it straight through T junctions where it forms the bar of the T. At a four-way crossing stop all four arms. Include T junctions on the outer boundary in the count of T junctions.

**There is a seam with one tile side facing exactly two.** To see why, count all tile corners. With k tiles, T junctions and C crossings we have

    4k = 4 + 2T + 4C.

The four outside corners contribute one each. Each T contributes two, each cross four. Counting the two endpoints of each of the S seams gives

    2S = T + 4C,    hence S = k − 1 + C.

Every tile side belongs entirely to the boundary or a single seam. A tile side cannot run through a cross. Each seam has at least one tile on each side. One against one would give two equal widths or two equal heights, hence congruent tiles. If every seam used at least four tile sides, the internal sides would number at least 4(k − 1). The outside requires more than four because four unsplit boundary edges would force a single tile at all four corners. That exceeds the 4k available sides. So some seam uses exactly three.

In the diagram, the bottom edge of tile 3 meets the tops of tiles 4 and 5. Their widths give a concrete example.

    3,872,000 = 387,200 + 3,484,800.

Write the three lengths as a, b and a + b, where a < b. Equality of a and b is forbidden by equal area and different shapes. Thus the large length is **strictly more than twice** the small one. If all aspect ratios were at most 2 and every area were A, every side would lie from √(A/2) to √(2A), an interval whose endpoints differ by a factor of exactly 2. This contradicts the seam.

The [30-piece example](square30.svg) gives an upper bound of 98,304 / 6,125 ≈ 16.050 on the best possible worst ratio. Tile 2 attains it on this board. [This ratio is optimal](extensions/Aspect.md) among all squares built by stretching and joining any number of the 30 starting patterns and individual tiles along full edges. The unrestricted optimum is unknown here. The strict inequality for every board allows the infimum to be 2.

**A consequence for odd squares.** Two odd numbers cannot add up to an odd number. At least one side in the triple is even, so its area is even. Then kA = n² is even, forcing n even. This rules out every odd side length.

[Seams.lean](lean/Seams.lean) checks the counting implication, the evenness results and the aspect inequality from the stated seam data. The passage from a geometric tiling to these data is the hand proof above. That part is outside Lean.

## 5. Can we keep finding genuinely different irreducible examples?

Call a tiling **irreducible** if no collection of two or more whole tiles, short of the entire board, makes a rectangle. The 24-, 30- and 37-piece examples are irreducible. The [earlier catalogue](catalogue/README.md) contains **27** other such tilings on **19** different tile counts, from 39 to 80. They differ even after rescaling and symmetry. For each one we tested all choices of a top-left and a bottom-right tile to detect rectangular unions by exact area.

**There are infinitely many.** [The three-region construction](infinite/README.md) gives irreducible tilings with 116H pieces for every sufficiently large power of two H. Imagine a top region and a bottom region whose steps leave a narrow gap. The third region fills the gap. Each grows by adding L-shaped pairs of tiles to its two arms. We can keep the regions fitting together while preventing any smaller rectangle from closing up.

The proof uses a finite check of three starting tilings and their seam graph. The checker also builds a 928-tile example directly. The proof of infinitude is on paper with that finite certificate. The simpler strip construction used for all counts leaves the previous board as a rectangular block.

## 6. Which side lengths work?

Every positive multiple of a successful side works by scaling. **For at most 26 pieces we know the complete answer.** The side must be a multiple of 2,402,400 or 4,435,200, and either condition suffices. The [exact density](Grid.md) is 1 in 1,601,600.

**There is also a complete answer for any number of strips around the 24-piece design.** The side must be a multiple of one of [five numbers](extensions/Spectrum.md), and each one works. For arbitrary surroundings of that design with at most 42 tiles total, the first four numbers suffice. The [Lean proof](lean/StripSpectrum.lean) also shows that a square with 126 consecutive strips anywhere inside always has a smaller successful divisor. This works for every starting pattern.

For all counts, the [20 base sizes](assembly/bases.csv) are pairwise incomparable under divisibility, and each has a construction. They have not been proved minimal among all successful sizes. The union of their multiples has natural density greater than **1 / 1,561,000**, by exact inclusion-exclusion. **The natural density exists.** A [convergence proof and arithmetic sieve](density/README.md) put it between 1 / 1,561,000 and 0.013421. In particular fewer than one in 74 positive integers work in the limit.

**Every successful side is even and needs at least three different primes.** The common tile area also needs at least three distinct prime divisors. [Coloring the rows](factors/README.md) gives a short proof for any number of pieces. [Lean verifies it](lean/TwoPrimes.lean).

Counting repetitions, the side needs **at least ten prime factors if it uses just three different primes, seven if it uses four, and six in all cases**. The [finite check](factors/sieve.py) leaves only 17 cases with three primes. Two geometry calculations rule out all 17. These stronger bounds use computation outside Lean.

### Removing an entire prime power

Let n = pᵃm with a ≥ 1, prime p and p not dividing m. Write D for the number of divisors of m². If

    p > (D + 1) / 2,

then n works **if and only if** m works, with the same number of tiles. This strengthens the earlier threshold p > D for this square problem. For example, 210² has 81 divisors, so multiplying 210 by any power of 43 cannot help. The same conclusion holds after any sequence of removals that satisfy the rule at each step.

**Proof.** Suppose there is a perfect tiling. Factor the common area as A = pᵉB with p not dividing B. Since kA = n² we have B dividing m² and vₚ(k) = 2a − e. The number of unordered factor pairs of A bounds k. Therefore

    k ≤ ((e + 1)D + 1) / 2 < (e + 1)p.

In fact k ≤ pᵉ. If e = 0, then k < p while p² divides k, impossible. If e = 1, then k < 2p and p divides k, hence k = p. For e ≥ 2 and p ≥ 3, use e + 1 ≤ pᵉ⁻¹. The remaining case p = 2 forces D = 1 by the hypothesis. Then k ≤ (e + 2)/2 ≤ 2ᵉ.

Every width w satisfies w ≥ A/n, because the tile height is at most n. Since (A/n)² = A/k ≥ B, we have w ≥ √B. A width avoiding p must divide B. There are at most (D + 1)/2 such divisors at or above √B, by pairing each divisor with its complement. Widths are distinct. By the [prime counting rule](Bounds.md), the number of widths avoiding p is a multiple of p, so it must be zero. Likewise every height is divisible by p.

All coordinates are then multiples of p by summing lengths along interior lines from the boundary. Divide the drawing by p and repeat until the side is m. Scaling by pᵃ gives the converse. This proof is on paper and uses the Lean-checked counting rule. It leaves a full characterization open.
