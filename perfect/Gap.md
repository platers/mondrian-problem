# The two forbidden lengths

**If a perfect square has side below 5,460, it must have side 5,040 and exactly 42 tiles.** We have no solution at 5,040. Every other case below 5,460 is excluded in this work.

The [earlier lower bound](small-sides/blocks/README.md) gets us to 5,040. The [new 36-piece exclusion](small-sides/5040/Draw.md) leaves [only 42](small-sides/5040/README.md) at that side. On any side under 5,460 the drawing must already be reduced. If a common integer factor could be removed, we would have a solution of side below 2,730.

Between these endpoints the [prime-power sieve](small-sides/size.py) leaves just three possibilities. The [audit](small-sides/gap.py) can be run with `python3 -B small-sides/gap.py`.

| Side | Tiles | Why it fails |
|---:|---:|---|
| 5,220 | 29 | Two counts disagree, as proved below. |
| 5,280 | 24 | The [only pattern at 24](search/Minimum.md) requires at least 4,435,200. |
| 5,400 | 25 | [Both patterns at 25](search/order25/README.md) require at least 110,880,000. |

## A short proof for 5,220

Use the [counting rule](Bounds.md). For each prime power, the number of heights divisible by it agrees, modulo the prime, with the total number of tiles if the power divides the board side, and with zero otherwise. The rule applies to widths too.

**Turn the board once.** Since 5,220 = 29 × 180, every tile has area 29 × 180². Each tile has just one side divisible by 29. The count of such widths must be 0 or 29. Turn the board if needed so that all widths are multiples of 29.

The heights must be 29 different divisors of 180² between 180 and 5,220. We have **32** choices, so just three can be left out.

**Three rules two lengths out.** Only 200 and 400 escape divisibility by three. Indeed any such divisor of 180² divides 400. The number of heights escaping must be a multiple of three, so we must leave out both 200 and 400.

**Twenty-five puts them back in.** Of our 32 choices, 15 are multiples of 25. Since 25 does not divide 5,220, the number used must be a multiple of five. We can omit only three heights, so all 15 must be used. That includes both 200 and 400. This is impossible.

## Checking the two counts by hand

* The number 180² = 2⁴ × 3⁴ × 5² has 75 divisors. Pair the small ones with the large ones. Including 180 itself, there are 38 at least 180. The ones above 5,220 pair with 1 through 6. That leaves 32.
* Divide the multiples of 25 by 25. We want divisors of 1,296 from 8 through 208. There are 25 divisors in all. The five below 8 are 1, 2, 3, 4 and 6. Their partners are exactly the five above 208. That leaves 15.

[Lean](lean/Gap.lean) proves the 5,220 case from the row and column covering equations, equal area, distinct heights and widths, and the count of 29. It checks the tiny divisor counts by indexing each tile by its width divided by 29. The rest of the gap uses the cited computer searches outside Lean. The argument makes no assertion about 5,460 itself.
