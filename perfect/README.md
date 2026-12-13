# The 24-tile perfect Mondrian square

**A square can be dissected into 24 non-congruent integer rectangles of equal area.** The [Lean construction](lean/Counts.lean) works for every count from 24 onward. A separate [graph search](search/Minimum.md) excludes smaller counts and finds one pattern at 24, up to rotation, reflection and scaling.

[How to draw it](Three.md) · [Coordinates](solution24.csv) · [Check the drawing](check.py) · [Lean proofs](lean/) · [Search argument](search/Minimum.md) · [All results](../RESULTS.md)

<p align="center">
  <a href="square24.svg"><img src="square24.svg" width="480" alt="The 24 equal-area rectangles"></a>
</p>

The square has side **4,435,200**. Each piece covers **819,624,960,000** unit cells. All 48 side lengths are distinct. In the [coordinate file](solution24.csv), $x$ increases to the right and $y$ increases downwards from the top left. Hover any tile in the SVG — or open the [numbered diagram](square24-numbered.svg) — to see its tile number and exact dimensions.

## Draw it by hand

Start with a 3 × 8 rectangle. Put a unit square at the bottom left, then a ½ × 2 rectangle on the right half of its top edge. To the right of the square, fit a ⅓ × 3 rectangle reaching the same height. Now the remaining width along the bottom is 5/3, so the next piece must be 3/5 high. Continue taking reciprocals until all 24 pieces fit. Stretch the whole rectangle into a square and clear denominators.

[All the steps](Three.md) · [Two other constructions](Draw.md) · [How the pattern was found](assembly/) · [The original 42-piece solution](Original.md)

For an interactive version, open [Start.html](Start.html) or [Build.html](Build.html) **locally** after downloading the repository. GitHub shows their source. Start uses the drawing order above. Build follows the labels on the square. Select a tile or use the arrow keys to step through each construction.

## Which tile counts work?

| Tiles | Patterns up to symmetry and scaling | Least integer side | Evidence |
| ---: | ---: | ---: | --- |
| 2–23 | 0 | — | [Graph reduction](layouts/Layouts.md) and [exclusions](search/Minimum.md) |
| 24 | 1 | 4,435,200 | [Search](search/Minimum.md) and [scale proof](lean/Scale.lean) |
| 25 | 2 | 110,880,000 | [Classification](search/order25/) and drawings [A](search/order25/case25a.csv) and [B](search/order25/case25b.csv) |
| 26 | 8 | 2,402,400 | [Classification](search/order26/) and [coordinates](solution26.csv) |
| Every count ≥ 27 | At least 1 | Varies | [Construction for every count ≥ 24](AllCounts.md) |

**Existence is proved in Lean.** [Minimum.lean](lean/Minimum.lean) checks the coordinates at 24, 25 and 26. [Counts.lean](lean/Counts.lean) proves `Mondrian.all_scores_zero`. Starting from 25 pieces, the construction adds a strip and uses divisibility by powers of two to rule out matches after rotation.

**Minimality and uniqueness rely on computation outside Lean.** Encoding the cuts as a planar graph makes it possible to search all side lengths at once. At 24 pieces, the first search considered 9,679,205 graphs and 241,980,125 choices of boundary edge. [One case remained](search/run24.txt). Its [exact solution](search/survivor.py) gives two placements exchanged by reflection. A [second arithmetic test](search/Triples.md) reached the same answer. Both searches use the same graph generator.

**Two rectangles force the grid.** As fractions of the square's side, tile 1 has width $1/21$ and tile 12 measures $275/2304$ by $96/275$. The least common multiple of 21, 2304 and 275 is 4,435,200. The drawing attains that side. Its positive multiples give [every integer scale](Grid.md) of this pattern.

## How small can the square be?

The [26-piece drawing](square26.svg) fits on a smaller square than the 24-piece drawing. The least side over all tile counts remains open between **5,040 and 2,402,400**. The [search below 7,560](small-sides/join/) leaves one possibility, [42 tiles at side 5,040](small-sides/5040/). No tiling at that side is known in this work. The [larger census](small-sides/range/) filters possible improvements over the entire interval.

| Further result | Where to look |
| --- | --- |
| The side and tile area each have at least three distinct prime divisors. | [Row coloring](factors/) · [Lean](lean/TwoPrimes.lean) |
| For every prime tile count $p\ge29$, the side is at least $360p$. | [Argument](Prime.md) · [Lean](lean/PrimeBound.lean) |
| The set of perfect sides has natural density $\delta$ with $1/1{,}561{,}000 < \delta < 0.013421$. | [Convergence and computation](density/) · [20 base sizes](assembly/bases.csv) |
| Infinitely many *simple* (irreducible) perfect tilings have no proper rectangle made of two or more whole tiles. | [Construction and finite certificate](infinite/) · [Catalogue](catalogue/) |
| Every perfect square needs at least eleven internal horizontal strokes and eleven vertical ones. | [Search and definition of a stroke](search/walls/) |
| Five base sizes describe every side obtainable by adding strips to the 24-tile pattern. The least is 2,402,400. | [Five sizes](extensions/Spectrum.md) · [Lean](lean/StripSpectrum.lean) |
| Without a spanning tile, the first possible proper rectangular block occurs at 42 pieces. | [Frame search](extensions/frames/) · [Examples in Lean](lean/Inset.lean) |

[Six questions and their proofs](Followups.md) · [General reductions](Reductions.md) · [Earlier bounds](Bounds.md) · [Aspect ratios](extensions/Aspect.md) · [Joining patterns](extensions/Joining.md)

## Reproduce the evidence

From the repository root with Python 3.11 or newer, run `make witness`. It verifies every pair of tiles and compares both rational constructions with the CSV, the SVG and the offline drawings. Leave assertions enabled.

| Command from the repository root | What it checks |
| --- | --- |
| `make perfect` | The 24-piece square, the 24-width recipe, the seven retained cases of the second search, the surviving geometry and the 25/26 records |
| `make replay-search` | Both C++17 solvers on the seven retained graphs, followed by exact integer lifting in Python |
| `make perfect-audit` | The quick checks plus catalogue, joins, strips, frames, side exclusions, arithmetic tests and the density calculation from the saved prefix |
| `make lean-perfect` | All 30 modules in the [Lean project](lean/), including coverage and score for every count ≥ 24 |

The short checks use recorded search output. To repeat the exclusions, follow the stages in order using a scratch copy of this directory. Keep the batches from 23 and 24 for the second pass.

1. [Graph reduction and enumeration through 19](layouts/Layouts.md)
2. [Counts 20–22 and plantri setup](search/README.md)
3. [Count 23](search/twentythree.md) and [count 24](search/Minimum.md)
4. [Second pass at 23 and 24](search/Triples.md)
5. [Count 25](search/order25/) and [count 26](search/order26/)

The [sources and credits](../docs/sources.md) cover both parts of this repository. These are research results for independent review.
