# The Mondrian art problem

Cut an $n \times n$ square into at least two axis-parallel rectangles with positive integer side lengths. No two pieces may be congruent, even after rotation. **How close can their areas be?**

The score $M(n)$ is the minimum possible difference between the largest and smallest tile areas.

![Three verified drawings, from six tiles on a ten-by-ten board to 569 tiles on a 1,032-digit prime square](docs/boards.svg)

[Research papers](papers/) · [Lean proof](lean/) · [Reproduce the checks](verification/) · [Sources and credits](docs/sources.md)

## Infinitely many odd squares have score exactly one

**Proved in Lean 4.** For every bound $L$, there is an odd $n>L$ with $M(n)=1$.

An odd square cannot be tiled perfectly. Yet four rectangular arms of 1,381 tiles each can surround a single square so that **5,524 tiles have area $x^2-1$ and one has area $x^2$**. A Pell equation supplies arbitrarily large integer dimensions. The obstruction to score zero applies to every tile count.

[Three-page proof](papers/12-spread-one.pdf) · [Formal statement](lean/Theorem.lean) · [Definitions](lean/Base.lean) · [Certificate](verification/data/one.txt)

## How bad can the hardest boards be?

The remaining results are **research drafts for independent review**. The programs check finite claims and examples. The Lean proof covers the theorem above.

| Question | Proposed result |
| --- | --- |
| Can every square be tiled with small spread? | **Yes.** $M(n) \le n^{1/2+o(1)}$ for every sufficiently large $n$. The construction uses long, thin rectangles. [Proof](papers/06-square-root.pdf) · [Quantitative bound](papers/16-quantitative.pdf) |
| Can a fixed constant bound all scores? | **No.** For almost all primes $p$, the score exceeds $(\log p)^{0.1865}$. The same lower bound holds on almost every nonperfect side. [Density argument](papers/02-zero-or-growing.pdf) · [Improved exponent](papers/18-central-divisors.pdf) |
| How common is score zero? | The sides with $M(n)=0$ have a positive natural density. For every fixed $b$, the sides with $M(n)\le b$ have **exactly that same density**. In particular, spread one occurs infinitely often but on a set of density zero. [Proof](papers/02-zero-or-growing.pdf) |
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

## Two more results worth exploring

* **Eleven is the first fixed tile count allowing sublinear spread along an infinite sequence of prime sides.** The fixed-count papers also give the exact lower limits 280, 320, 23,040, 2,352 and 258,720 for seven through eleven tiles on integer squares. [Paper 3](papers/03-fixed-counts.pdf) · [Paper 9](papers/09-frequency.pdf)
* **A 1,032-digit prime square has a 569-tile drawing with spread below the twenty-fifth root of its side.** In the rightmost drawing above, only the red center has a different area. The checker verifies the integer geometry and primality. A single example gives no asymptotic conclusion about typical primes. [Construction](papers/11-two-areas.pdf) · [Certificate](verification/data/spiral1032.json)

## Verify a result

With Python 3.11 or newer, run from the repository root.

```sh
python3 -B verification/one.py
```

This expands the four arms, checks the geometry and verifies the modular arithmetic for the 5,525-tile family. To check the infinite theorem in Lean, install [elan](https://github.com/leanprover/elan) and run `make lean`. For all 22 papers, see the [annotated index](papers/README.md). The [verification guide](verification/README.md) separates quick checks from longer computations.

The research was developed with OpenAI Codex. The [source notes](docs/sources.md) identify earlier work, imported examples, and the companion work on perfect tilings. No claim of peer review or priority is made.
