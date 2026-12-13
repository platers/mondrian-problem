# The papers

These 22 research drafts form a series. Several proofs depend on earlier papers. The [results index](../RESULTS.md) distinguishes formal proofs, computational searches and arguments awaiting independent review. Numbers are stable across the series. The matching [LaTeX sources](src/) use the same filenames. From the repository root, run `make papers` with [Tectonic](https://tectonic-typesetting.github.io/) installed.

**Short route.** Start with [12](12-spread-one.pdf) for the spread-one construction. Read [6](06-square-root.pdf) for the uniform upper bound $n^{1/2+o(1)}$. For the obstruction on typical boards read [2](02-zero-or-growing.pdf) followed by [18](18-central-divisors.pdf). Only the main spread-one theorem has a [Lean proof](../lean/).

## Unrestricted tilings

| Paper | Main result |
| --- | --- |
| [01 · Alternating cuts](01-alternating-cuts.pdf) | Every square admits a drawing of spread $O(n^{2/3}(\log n)^{8/3})$ with nearly square pieces. |
| [02 · Zero or growing](02-zero-or-growing.pdf) | The set of perfect sides has natural density. All fixed bounds on the score have that same density. Includes the first logarithmic gap and the stability argument. |
| [06 · A square-root exponent](06-square-root.pdf) | Long thin tiles give spread $n^{1/2+o(1)}$ on every side. Matching lower exponent for guillotine tilings. |
| [07 · Pegg’s ceiling](07-pegg.pdf) | A sharp all-side bound, with an explicit exception analysis and a [reproducible computer check](../verification/). |
| [08 · Three sides on a wall](08-three-sides.pdf) | Three lengths on a common seam give two quadratic equations. A structural alternative yields power lower bounds for certain connected layouts. |
| [12 · Spread one](12-spread-one.pdf) | Infinitely many odd boards have optimum one. Includes the construction data and an additional small-prime avoidance result. |
| [16 · Quantitative bounds](16-quantitative.pdf) | The factor above $\sqrt n$ in the uniform construction is at most $\exp(O(\sqrt{\log n\log\log n}))$. |
| [18 · Counting divisors](18-central-divisors.pdf) | Counting widths in their available range improves the lower exponent on the logarithm to 0.1865. |
| [19 · Long walls](19-long-walls.pdf) | On typical primes a spread below $(\log n)^{1-\epsilon}$ forces many long seams and many repeated three-length ratios. |
| [20 · Short paths](20-short-paths.pdf) | Many pairs of seams must have high edge connectivity but few short disjoint connections. |

## A fixed number of pieces

| Paper | Main result |
| --- | --- |
| [03 · Fixed counts](03-fixed-counts.pdf) | A classification by the rational rank of the limiting dimensions. Binary quadratic forms govern bounded positive spreads. Exact lower limits through ten tiles. |
| [09 · Frequency and prime sides](09-frequency.pdf) | Eleven is the first count allowing sublinear scores along some sequence of primes. Also gives a limiting law at fixed count and the eleven-tile lower limit. |

## Only two areas

Here $r$ denotes the number of exceptional rectangles of area $A+d$. Every other rectangle has area $A$. The total count can vary unless a result says otherwise.

| Paper | Main result |
| --- | --- |
| [11 · Two areas on a prime square](11-two-areas.pdf) | A 569-piece pattern and two explicit large prime examples. A fixed positive spread is attainable on odd boards avoiding any prescribed finite list of prime factors. |
| [13 · One or two exceptions](13-one-or-two-exceptions.pdf) | For $r=1,2$ the optimum in this class has exponent one on almost all primes. |
| [14 · Projections](14-projections.pdf) | Modular corner identities force four factors when $r=3$. Also rules out even multiplicities below nine at small power spread on typical primes. |
| [15 · The cube modulo five](15-cube-modulo-five.pdf) | Eight squared models form a cube modulo five. Interpolation gives a lower exponent of $1/2$ for $r=3$. |
| [22 · Keep the ordinary area](22-three-exceptions.pdf) | Keeping $A$ as a coordinate raises that exponent to $4/5$. Uses the signed model tests from Paper 15. |

## Guillotine cuts and stages

A guillotine cut crosses one whole current rectangle. A stage allows any number of parallel cuts in each current rectangle. The axis alternates, and a rectangle may skip a stage. Write $G_j(n)$ for the minimum with at most $j$ stages and $G(n)$ for the minimum without a stage cap. Lower bounds for these restricted minima need not hold for $M(n)$.

| Paper | Main result |
| --- | --- |
| [04 · The strip constant](04-strip-constant.pdf) | Two stages give $(C+o(1))n^{5/6}$ with $1.35368<C<1.35369$. |
| [05 · Three and four stages](05-three-and-four-stages.pdf) | Three stages cost order $n^{10/13}$. Four stages already achieve exponent $2/3$. |
| [10 · Beyond a constant](10-guillotine-lower-bound.pdf) | $G(n)\gg\sqrt n(\log n)^{1/1000}$ even with arbitrarily many cuts. |
| [17 · Six stages](17-six-stages.pdf) | Six and seven stages have exponent $7/12$ on primes. The best subsequential exponent is $4/7$. |
| [21 · The cost of a cutting stage](21-typical-stages.pdf) | For $2h+4$ and $2h+5$ stages, $h\ge1$, the median exponent and typical prime exponent both equal $1/2+1/(6\cdot2^h)$. |

[Paper 6](06-square-root.pdf) also gives the best subsequential exponent $2/(4-2^{-h})$ for each such pair of stage counts, and the exponent under aspect-ratio constraints.
