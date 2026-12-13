# The Mondrian art problem

**A perfect Mondrian square in 24 rectangles.** Every rectangle has the same area and all 48 side lengths are different. An [exhaustive search](perfect/search/Minimum.md) gives 24 as the minimum and finds just one pattern up to symmetry and scale.

<p align="center">
  <a href="perfect/square24.svg"><img src="perfect/square24.svg" width="460" alt="A perfect square tiled by 24 numbered, equal-area rectangles of different shapes"></a>
</p>

The square measures **4,435,200 × 4,435,200**. The thin red strip on the left (tile 1) measures 211,200 × 3,880,800. The blue rectangle near the lower right (tile 18) measures 952,875 × 860,160. Each covers exactly **819,624,960,000** unit squares, as do the other 22 tiles.

[Draw it by hand](perfect/Three.md) · [Exact coordinates](perfect/solution24.csv) · [Check the drawing](perfect/check.py) · [Perfect tilings guide](perfect/)

## Exactly which tile counts work?

**Every count from 24 onward, and only those counts.** The two directions have different proofs.

* **Existence, proved in Lean 4.** [The 24-piece certificate](perfect/lean/Minimum.lean) gives the square above. [The general theorem](perfect/lean/Counts.lean) constructs an integer square for every $k\ge24$ and proves that every cell is covered exactly once with score zero. [Read the induction](perfect/AllCounts.md).
* **Minimality and uniqueness, by exhaustive computer search.** The [graph enumeration](perfect/search/Minimum.md) excludes 2 through 23 tiles. At 24 it leaves exactly one pattern up to rotation, reflection and scaling. The [last case](perfect/search/survivor.py) can be checked in seconds. Repeating the exclusions requires the full search.

The fewest tiles and the shortest side are different questions. At [25 tiles](perfect/search/order25/) there are two patterns. At [26](perfect/search/order26/) there are eight, and four fit on a square of side **2,402,400**. The [shortest possible side](docs/questions.md#how-small-can-a-perfect-square-be) across all counts remains open.

## The original problem

Cut an $n\times n$ square into at least two axis-parallel rectangles with positive integer side lengths, with no two congruent even after rotation. Let $M(n)$ be the least possible difference between the largest and smallest tile areas. **A perfect tiling gives $M(n)=0$. How small can the gap be when zero is impossible?**

[22 research papers](papers/) · [Lean proofs for perfect tilings](perfect/lean/) · [Lean proof for spread one](lean/) · [Reproduce the results](verification/) · [Sources and credits](docs/sources.md)

### Infinitely many odd squares have score exactly one

**Proved in Lean 4.** For every bound $L$, there is an odd $n>L$ with $M(n)=1$.

An odd square cannot be tiled perfectly. Yet four rectangular arms of 1,381 tiles each can surround a single square so that **5,524 tiles have area $x^2-1$ and one has area $x^2$**. A Pell equation supplies arbitrarily large integer dimensions. The obstruction to score zero applies to every tile count.

[Three-page proof](papers/12-spread-one.pdf) · [Formal statement](lean/Theorem.lean) · [Definitions](lean/Base.lean) · [Certificate](verification/data/one.txt)

### How bad can the hardest boards be?

The following bounds are **research drafts for independent review**. The programs check finite claims and examples. The general estimates below remain outside the formal proofs.

| Question | Proposed result |
| --- | --- |
| Can every square be tiled with small spread? | **Yes.** $M(n) \le n^{1/2+o(1)}$ for every sufficiently large $n$. The construction uses long, thin rectangles. [Proof](papers/06-square-root.pdf) · [Quantitative bound](papers/16-quantitative.pdf) |
| Can a fixed constant bound all scores? | **No.** For almost all primes $p$, the score exceeds $(\log p)^{0.1865}$. The same lower bound holds on almost every nonperfect side. [Density argument](papers/02-zero-or-growing.pdf) · [Improved exponent](papers/18-central-divisors.pdf) |
| How common is score zero? | The sides with $M(n)=0$ have a positive natural density. For every fixed $b$, the sides with $M(n)\le b$ have **exactly that same density**. In particular, spread one occurs infinitely often but on a set of density zero. [Proof](papers/02-zero-or-growing.pdf) · [Numerical density bounds](perfect/density/) |
| Is the square-root exponent sharp for guillotine cuts? | **Yes.** When every cut crosses a whole current rectangle, the optimum is $n^{1/2+o(1)}$ on every side. Its ratio to $\sqrt n$ tends to infinity. [Lower bound](papers/10-guillotine-lower-bound.pdf) |
| Does Pegg’s bound hold for every side? | **Yes.** $M(n)\le \lceil n/\log n\rceil+3$ for all $n\ge3$. The additive constant is sharp at $n=10$. Already $M(n)< n/\log n$ for every $n\ge113$. [Proof](papers/07-pegg.pdf) · [Computer checks](verification/#peggs-bound) |

### The square-root conjecture remains open

Write $W(X)=\max_{X\le n<2X}M(n)$. The proposed bounds leave a wide gap.

$$
(\log X)^{0.1865}\ll W(X)\le \sqrt{X}\exp\!\left(O\!\left(\sqrt{\log X\log\log X}\right)\right).
$$

**Conjecture.** $W(X)=X^{1/2+o(1)}$. Even a power lower bound on infinitely many primes would be a substantial step.

A simple argument explains why the layout matters. If two rectangles of common height $h$ have distinct integer widths, their areas differ by at least $h$. In a tiling of spread $D$, this gives $h\le D$ and bounds every tile area by $(n+1)D$. Each integer area has only $n^{o(1)}$ factor pairs, so there are at most $(D+1)n^{o(1)}$ tiles. Covering the square forces $D\ge n^{1/2-o(1)}$. The last guillotine cut always gives such a pair. General tilings can avoid every such pair.

[More on unrestricted layouts](papers/19-long-walls.pdf) · [Open questions](docs/questions.md)

### Two more results worth exploring

![Three verified drawings, from six tiles on a ten-by-ten board to 569 tiles on a 1,032-digit prime square](docs/boards.svg)

* **Eleven is the first fixed tile count allowing sublinear spread along an infinite sequence of prime sides.** The fixed-count papers also give the exact lower limits 280, 320, 23,040, 2,352 and 258,720 for seven through eleven tiles on integer squares. [Paper 3](papers/03-fixed-counts.pdf) · [Paper 9](papers/09-frequency.pdf)
* **A 1,032-digit prime square has a 569-tile drawing with spread below the twenty-fifth root of its side.** In the rightmost drawing above, only the red center has a different area. The checker verifies the integer geometry and primality. A single example gives no asymptotic conclusion about typical primes. [Construction](papers/11-two-areas.pdf) · [Certificate](verification/data/spiral1032.json)

## Check the results

With Python 3.11 or newer, run the following from the repository root. These two checks use only the standard library.

```sh
python3 -B perfect/check.py
python3 -B verification/one.py
```

The first checks all 276 pairs in the 24-tile square and reconstructs the drawing twice. The second expands the four arms of the 5,525-tile family and checks the modular arithmetic.

Use `make check` for the quick tests. With [elan](https://github.com/leanprover/elan), use `make lean-perfect` or `make lean-one` to replay either formal proof. The [verification guide](verification/) distinguishes these checks from the [full graph searches](perfect/#reproduce-the-evidence).

The research was developed with OpenAI Codex. The [source notes](docs/sources.md) identify earlier work and imported examples. No claim of peer review or priority is made.
