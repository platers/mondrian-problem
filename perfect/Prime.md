# The price of a prime number of pieces

**If a perfect Mondrian square has a prime number p of pieces, with p ≥ 29, its side is at least 360p.** So a square with 29 pieces needs side at least 10,440. A square with 31 needs at least 11,160. These are lower bounds. No examples at equality are assumed.

[Lean verifies the whole theorem](lean/PrimeBound.lean) from the two line-sum equations, containment, positive common area and distinct widths and heights. The proof never tries to draw a tile.

## Turn the square once

Let n be the side and A the common area. Since pA = n², the prime p divides n. Write n = pm, so A = pm². Count the widths indivisible by p. By the [counting rule](lean/Perfect.lean) their number is a multiple of p. Either all the widths are divisible by p or none are. In the second case every height is divisible by p, so turn the square.

A tile with width pd and height h satisfies **dh = m²**. Since d ≤ m the heights are p different divisors of m² in the interval from m through pm. This [reduction](lean/PrimeOrder.lean) works even if p also divides m.

## A short table

Suppose m < 360. We need at least 29 divisors d of m² between 1 and m. The [first check](lean/SmallGrid.lean) leaves just 13 possible values of m.

    120  168  180  210  240  252  264  270  280  300  312  330  336

For each, let p run through the primes from 29 up to the number of these divisors. Discard heights bigger than pm. If fewer than p heights remain, the case fails. Exactly 13 pairs survive, now involving just seven values of m.

The number of heights divisible by a prime power qʲ agrees modulo q with p if qʲ divides the board side and with zero otherwise. Subtract the counts at consecutive powers. In every class having an exact number of factors of q different from that of the board side, the selected count must be a multiple of q. A class with 17 choices and q = 7 therefore forces at least three omissions.

| m | p | Heights we can omit | Heights we must omit |
|---:|---|---|---|
| 180 | 29 | 3 | The clash below |
| 180 | 31 | 2 | At least 2 of the 2 avoiding 3, and 1 of the 4 with exactly one factor of 3 |
| 210 | 29, 31 | 5, 4 | All 4 avoiding 7, and 3 of the 17 divisible by 49 |
| 240 | 29 | 5 | 2 of the 7 avoiding 5, and 4 of the 14 divisible by 25 |
| 240 | 31 | 4 | The clash below |
| 252 | 29, 31 | 2, 0 | All 4 avoiding 7 |
| 300 | 29 | 0 | At least 1 of the 5 odd heights |
| 330 | 29, 31 | 3, 2 | At least 6 of the 17 divisible by 121 |
| 336 | 29, 31 | 4, 2 | All 5 avoiding 7 |

### The two clashes

For **m = 180 and p = 29**, only 200 and 400 avoid three, so leave both out. Exactly 15 heights are multiples of 25. We need a multiple of five of those and can omit only three, so keep all 15. That puts 200 and 400 back. The [short version](Gap.md) counts these by hand.

For **m = 240 and p = 31**, the same trick works with one number. Among the 35 possible heights, only **450** fails to be a multiple of four. The number selected that fail must be even, so leave 450 out. Exactly 15 of the heights are multiples of 25. We can omit only four, so all 15 must stay. That puts 450 back.

## Checking the proof

The [formal proof](lean/PrimeBound.lean) makes two divisibility tests per pair. They can differ from the hand tests above. Each height falls into one of four groups according to which tests it passes. Lean counts the available divisors in each group and proves that no four counts within those limits meet the required total and congruences. The largest divisor index it needs in the table is 359.

Run `lake build PrimeBound` in [lean/](lean/). The theorem is `Perfect.Square.primeBound`. The proof uses kernel computation and elementary arithmetic. Its [axiom report](lean/lean-check.txt) has only the standard Lean axioms.
