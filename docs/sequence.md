# Bounds for the Mondrian sequence

[OEIS A276523](https://oeis.org/A276523) indexes the square’s **side length**. Its value is the least attainable difference between the largest and smallest tile areas.

## Exact zeros

The [24-piece square](../perfect/solution24.csv) gives $a(4435200)=0$. The [26-piece square](../perfect/solution26.csv) gives $a(2402400)=0$. Every positive multiple of either side also has value zero. Multiply every coordinate and dimension by the same positive integer. The areas remain equal and the shapes remain distinct.

This leaves the [first zero](questions.md#how-small-can-a-perfect-square-be) open.

## The published table and later searches

The [sequence entry](https://oeis.org/A276523) lists consecutive exact terms through side 66 as of 13 December 2026. [MondrianPuzzle](https://github.com/HoustonWeHaveABug/MondrianPuzzle/blob/8d85e62c96a92cdf7f54213c9c235d13ea47f2d4/mondrian_achievements.txt) reports optimal spreads of 16, 16, 16 and 15 for sides 67–70 and a lower bound of 16 for side 71. [Oleg567](https://math.stackexchange.com/questions/2041189/mondrian-art-problem-upper-bound-for-defect/5153601#5153601) gives a drawing of spread 16 at 71. Taken together these reports would extend the consecutive values through 75, since the entry marks 72–75 as optimal. The external lower-bound searches have not been repeated here.

## Examples used for Pegg’s bound

The small drawings in [Paper 7](../papers/07-pegg.pdf) certify an inequality. For a given side, finding a drawing shows an upper bound. Proving a positive optimum also requires excluding every smaller spread. The following examples illustrate how the bounds in the 2025 OEIS comment have changed.

| Side | [Muessig, OEIS, 19 Nov 2025](https://oeis.org/A276523) | Our drawing | [Oleg567](https://math.stackexchange.com/a/5153601) |
| ---: | ---: | ---: | ---: |
| 87 | 22 | 21 | 18 |
| 93 | 22 | 17 | 17 |
| 96 | 24 | 20 | 18 |

The checker also includes sides 98, 99 and 100 with spreads 20, 21 and 23. Run this from the repository root to verify the six drawings and print their coordinates in the order `x y width height`, measured from the top left.

```sh
python3 verification/selected.py
```

The [checker](../verification/selected.py) reads only rows tagged `local` from the [coordinate collection](../verification/data/). It checks containment, disjoint interiors, total area and uniqueness of unordered dimensions before computing the spread. These comparisons use a dated comment and make no claim about current records.
