# Open questions

These are conjectures and research directions. Paper numbers refer to the [index](../papers/).

## How small can a perfect square be?

With exactly 24 tiles the least possible side is [4,435,200](../perfect/Grid.md). Yet [26 pieces](../perfect/solution26.csv) fit on a square of side 2,402,400. For an unrestricted tile count the [lower bound is 5,040](../perfect/small-sides/blocks/). The [exclusions below 7,560](../perfect/small-sides/join/) leave only one case, [42 tiles on side 5,040](../perfect/small-sides/5040/). Does such a drawing exist?

See [six questions about perfect tilings](../perfect/Followups.md) for related results on tile counts, aspect ratios and divisibility.

## 1. Does the hardest square have square-root exponent?

For $W(X)=\max_{X\le n<2X} M(n)$, we conjecture

$$
W(X)=X^{1/2+o(1)}.
$$

[Paper 6](../papers/06-square-root.pdf) supplies the upper bound. [Paper 16](../papers/16-quantitative.pdf) makes the loss explicit. The missing direction asks for at least one square in **every** sufficiently large doubling interval on which **every** legal tiling has spread at least $X^{1/2-\epsilon}$, for each fixed $\epsilon>0$.

The obstruction from a shared whole side already proves this lower bound on a large class of layouts. A counterexample by a fixed power has no repeated side length on distinct tiles. Indeed every area has at most $n^{o(1)}$ unordered factor pairs. A spread $D\le n^{1/2-\epsilon}$ permits at most $(D+1)n^{o(1)}$ tiles, so every tile has area at least $n^{3/2+\epsilon-o(1)}$. Even its shorter side is greater than $D$. Two tiles sharing a dimension would have equal areas or differ by more than $D$. The former would make them congruent.

Thus the remaining task concerns layouts in which every interior wall meets at least three tile sides. [Paper 8](../papers/08-three-sides.pdf) treats walls that meet exactly three. The main challenge is how longer walls connect the resulting groups of tiles.

## 2. Is there any power lower bound on prime squares?

Does there exist a fixed $c>0$ with $M(p)\ge p^c$ for infinitely many primes? A stronger prediction is $M(p)=p^{1/2+o(1)}$ for almost all primes. The stronger statement implies the first conjecture. Infinitely many primes alone would allow gaps between successive examples.

[Paper 18](../papers/18-central-divisors.pdf) gives a logarithmic lower bound in the unrestricted setting. [Papers 19](../papers/19-long-walls.pdf) [and 20](../papers/20-short-paths.pdf) describe the wall and graph structure required by smaller spreads. With two areas and the rarer area used three times, [Paper 22](../papers/22-three-exceptions.pdf) gives a proposed power bound. The first unresolved multiplicity for any power bound in this two-area question is five.

## 3. How sparse are the small positive scores?

For every fixed $b>0$, are there only $X^{o(1)}$ sides up to $X$ with $0<M(n)\le b$? At fixed tile count the rigidity estimate in [Paper 2](../papers/02-zero-or-growing.pdf) gives $O(\log X)$ possibilities. [Paper 12](../papers/12-spread-one.pdf) attains that order for a fixed family with spread one. The unrestricted question allows the number of tiles to grow.

A different question asks for the least odd side of score one. The infinite family has a compact certificate but an enormous first side.

## 4. How much do additional cutting stages help?

For $d=2^h$ with $h\ge1$, we conjecture that the worst-case exponent with $2h+4$ or $2h+5$ stages is $1/2+1/(6d)$. The first undecided pair is eight and nine stages. The typical-prime exponent there is $13/24$, the best subsequential exponent is $8/15$, and the all-side construction gives $11/20$. See [Paper 21](../papers/21-typical-stages.pdf).

Without a stage cap, can the ratio of the guillotine optimum to $\sqrt n$ be bounded by a fixed power of $\log n$ along an infinite sequence? [Paper 10](../papers/10-guillotine-lower-bound.pdf) rules out a constant.
