# Lean proofs for perfect tilings

[Perfect tilings](../) · [How to check the search](../search/Minimum.md) · [Spread one on odd squares](../../lean/)

The file [Minimum.lean](Minimum.lean) constructs three examples. Its name refers to the 24-piece drawing. The exclusion of all smaller counts and the uniqueness of the drawing depend on the [graph enumeration](../search/Minimum.md) outside Lean.

Start with [Witness.lean](Witness.lean) for `Mondrian.Perfect`, [Minimum.lean](Minimum.lean) for `Mondrian.Case24.witness` and [Counts.lean](Counts.lean) for `Mondrian.all_scores_zero`. The last theorem quantifies over every integer count of at least 24. Its proof constructs a side and a tiling, proves exact coverage of every unit cell, and computes the score.

For the explicit examples, `make lean-witness` needs only Lean 4.24.0 and its standard library. It checks the arithmetic, containment, pairwise separation and distinct dimensions. The general coverage theorem and the induction use Mathlib.

Run `make lean-perfect` from the repository root with [elan](https://github.com/leanprover/elan) installed. The [manifest](lake-manifest.json) pins the dependencies. The [construction in words](../AllCounts.md) explains how the induction prevents rotated matches.

## What Lean proves

| Theorem | Statement |
|---|---|
| `Mondrian.witness` | All 42 rectangles satisfy the [finite geometric and arithmetic checks](../Original.md). |
| `Mondrian.all_cells` | For every pair of grid indices inside the square, exactly one tile contains that cell. |
| `Mondrian.score_of_witness` | The maximum tile area minus the minimum tile area equals zero. |
| `Mondrian.zero_score` | A tiling with those properties exists. |
| `Mondrian.Case24.witness`, `Case25.witness`, `Case26.witness` | Exact arithmetic and geometry for the new starting boards and the smaller side. |
| `Mondrian.Case24.integerScales`, `Mondrian.Case25.integerScales`, `Mondrian.Case26.integerScales` | [Scale.lean](Scale.lean) checks exactly which rescalings of these patterns have integer dimensions. |
| `Perfect.Square.areaThree`, `Perfect.Square.sideThree` | [At least three primes](TwoPrimes.lean) divide the area and at least three divide the side. |
| `Perfect.Rows.paired` | [A modular restriction](Paired.lean) when only two tiles can contribute to a row sum. |
| `Perfect.Gap.no5220` | [The gap proof](Gap.lean) excludes 29 tiles at side 5,220. |
| `Perfect.Sample.take`, `split`, `two`, `three` | [Sampling rows](Rows.lean) preserves the covering rule and forces equal total areas in the smaller pictures. |
| `Mondrian.Case24.exactCore`, `Mondrian.Case24.allFive` | [CoreScales.lean](CoreScales.lean) derives the smallest rectangular grid and all five scale conditions. |
| `Mondrian.Case24.all_cells`, `Mondrian.Case26.all_cells` | Every cell is covered exactly once. |
| `Mondrian.Case30.all_cells` and `Mondrian.Case37.all_cells` | Every cell in the two new examples is covered exactly once. |
| `Mondrian.Case39.witness` | The 39 pieces pass all finite checks. The same holds for Case40 and Case41. |
| `Mondrian.Case39.all_cells` | Every cell of the 39-piece square is covered exactly once. |
| `Mondrian.all_scores_zero` | Every integer k ≥ 24 is achievable, with unique coverage and zero score. |
| `Joining.join`, `Joining.firstJoin` | [A shared height](../extensions/Joining.md) forces a lower bound on the side for the listed pairs of blocks. |
| `Rigid.mixed`, `Rigid.unique` | [Mixing widths and heights](../Three.md) proves rigidity for fixed directed vertical seam data. |
| `Blocks.joint`, `Blocks.count` | Cutting a balanced graph at a single vertex preserves balance. [The number of edges in each resulting block](../small-sides/blocks/README.md) is a multiple of the prime. |
| `Strips.fiveStrips` | [Five successive outer strips](../extensions/Five.md) require a side above 2,402,400 given the derived thickness and projection data. |
| `Perfect.Square.primeBound` | [For every prime count p ≥ 29](../Prime.md), the side is at least 360p. |
| `Mondrian.every_large_prime` | For each prime p > 42, a perfect square with p tiles exists. |

[The proof for all counts](../AllCounts.md) starts at 24 and 25 and uses strip extensions with a power-of-two invariant. The prime theorem also follows by extending the witness with strips. [The general reductions](../Reductions.md) give the proof. For example, the construction works at 43 tiles. Scaling all coordinates by any positive integer also gives infinitely many square sizes with 42 tiles.

## Replay this project

The standalone 42-piece certificate uses only Lean 4.24.0 and its standard library. It contains the coordinates as literals and proves the checks by kernel reduction. The Python search and CSV are not inputs to the Lean proof.

```sh
lean Witness.lean
```

For the explicit union, unique coverage, score and extension proofs, use the included Lake project with Lean 4.24.0 and Mathlib at commit `f897ebcf72cd16f89ab4577d0c826cd14afaafc7`.

```sh
lake exe cache get $(awk '/^import Mathlib/ {print $2}' *.lean | sort -u)
lake build Perfect
```

[Lean's axiom reports](lean-check.txt) show only standard Lean axioms. No theorem uses a placeholder proof, an external solver as an axiom, or native decision evaluation. The full build was checked against a local checkout of the pinned Mathlib commit.
