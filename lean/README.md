# The positive lower limit is one

This is a standalone Lean 4 proof of the main theorem of [Paper 12](../papers/12-spread-one.pdf). The final declaration in [Theorem.lean](Theorem.lean) is

```lean
theorem infinitely_many (L : ℕ) : ∃ n > L, n%2 = 1 ∧ ExactOne n ∧ Witness n
```

For every proposed bound there is a larger odd board of optimum one. The witness has exactly 5,525 rectangles. A single centered square has area one above that of every other rectangle. The lower bound excludes *every* legal perfect drawing on the same board, with any number of tiles.

## Audit the statement

Read the definitions in [Base.lean](Base.lean) and the two definitions and deductions in [Theorem.lean](Theorem.lean). Natural-number coordinates and positive integer dimensions describe half-open rectangles. The union covers each integer unit cell exactly once. This is equivalent to the usual geometric condition for such rectangles. Even if only the lengths are assumed integral in the original problem, following a generic horizontal or vertical line from the boundary shows that the coordinates are integral too. The predicate `Legal` requires at least two tiles and explicitly forbids equal unordered pairs of lengths. `ExactOne` asserts that both consecutive area values occur and a one-area drawing is impossible.

## Replay

The [toolchain](lean-toolchain) pins Lean 4.24.0. The [Lake manifest](lake-manifest.json) pins mathlib and its dependencies. With [elan](https://github.com/leanprover/elan) installed, run `make lean-one` from the repository root. The equivalent commands in this directory are

```sh
lake exe cache get $(awk '/^import Mathlib/ {print $2}' *.lean | sort -u)
lake build
```

Lake downloads the dependencies and the compiled modules needed by this proof. Allow several GB for the first installation and for memory during compilation. The recorded [sequential replay](checked.txt) used the same compiler and mathlib commit. The final declaration reports only `propext`, `Classical.choice` and `Quot.sound`. All finite checks use kernel reduction. There are no proof placeholders, additional axioms, external oracle results or native evaluation shortcuts.

## Proof map

* [Corners](Corners.lean) and [Odd](Odd.lean) prove the obstruction on odd squares by counting internal sides. At each point where a pair of vertical sides starts together, their unequal odd lengths force at least two more sides to start before the next such pair. The horizontal count is the same. Every lower-left tile corner except the origin supplies at least one pair. This needs at least 4(k−1) internal sides, impossible with more than four sides on the boundary.
* [Power](Power.lean) and [Pell](Pell.lean) use a pair (a,b) to denote a+b+b√5525. Binary powering gives one admissible residue and one positive period. The proof can multiply by this period as often as necessary. It proves the dimensions grow, remain integral and satisfy the exact area equation.
* [Geometry](Geometry.lean) derives cell coverage from containment, pairwise separation and total area. [Blueprint](Blueprint.lean), [Realize](Realize.lean) and [Arms](Arms.lean) build the four arms from single tiles and 24-piece patterns using verified joins. The expanded blueprints contain all data needed by Lean.
* [Sorted](Sorted.lean) repeatedly partitions widths by a Boolean predicate and checks the remaining short lists for equality. The proof works even with hash collisions. [Decode](Decode.lean) shows that exactly one side of each scaled arm tile is divisible by the horizontal scale. Dividing this side by that scale recovers the original width in either orientation.
* [Spiral](Spiral.lean) assembles four arms and a central square. [Theorem](Theorem.lean) combines the results.

The formal theorem covers the main 5,525-piece family. The extra assertion about avoiding primes through a million and the 5,133-piece family have separate Python checks and paper arguments. The other research papers are outside this formalization.
