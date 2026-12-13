# Thirty sides pointing the same way

In a perfect 42-tile square of side 5,040, suppose precisely 30 of the 84 tile dimensions are indivisible by five. **They cannot all point the same way.** The argument below makes no assumption about divisibility by seven. It combines a short coloring rule with a finite check.

## A rule for any square

Draw the horizontal grid lines in repeating colors. Start with red, blue, yellow and repeat. At every internal grid line, the total width of tiles starting there equals the width of tiles ending there. The only exceptions are the top and bottom boundaries. These have matching colors because three divides 5,040, so their contributions cancel too.

Each tile is now just an arrow. It moves its width from the color of its bottom edge to the color of its top edge. Every color has to balance. Tiles whose heights are multiples of three can be ignored. Try all ways to choose a starting color for each other tile, allowing even choices that might be geometrically impossible. If none balances, there is no tiling. The [Lean theorem](../../../lean/Parity.lean) `Perfect.Rows.period` proves the identity for any number of colors dividing the side.

## A short check for this case

The common area is 604,800. The shorter side lies between 120 and 777 inclusive. Of the 50 factor pairs, 31 have one side indivisible by five, the other 19 have neither. Turn the square so that all 30 exceptional sides are vertical. Omit one of the 31 shapes, then choose 12 of the 19 others with either orientation.

* The [prime-power rule](../../../lean/Perfect.lean) requires the number of widths divisible by each of 2, 4, …, 128 to be even. For 3, 9 and 27 the counts must be multiples of three. For 7 the count must be a multiple of seven. These follow from `Rows.powerCount` on the transpose because 42 is divisible by all three primes. Index the first 11 of the 19 shapes by their counts and look up the missing counts for each choice on the other eight. Include the total number of shapes in the key.
* Alternate rows have equal total area. Exactly the tiles of odd height contribute an extra row, so their widths must separate into two groups with equal sums. Apply the same test to columns.
* Every tile sits on a horizontal line of widths adding to 5,040 and a vertical line of heights adding to 5,040. Test for those subset sums.
* Apply the arrow rule for 3, then 4, then 8 colors. Fix the first arrow at color zero by cyclic symmetry. Split the arrows in two groups and match each imbalance from one group to its negative from the other.

| Widths indivisible by 7 | Count test | Alternating | Lines | 3 colors | 4 colors | 8 colors |
|---:|---:|---:|---:|---:|---:|---:|
| 21 | 65,583 | 4,251 | 514 | 18 | 2 | 0 |
| 28 | 58,348 | 6,165 | 318 | 7 | 0 | 0 |

Only these two counts occur at the first stage. The two finalists each have just eight tiles whose heights are indivisible by eight. Neither can balance them.

Run `python3 thirty.py` with assertions enabled to reproduce the [table](thirty.txt). The [standalone script](thirty.py) needs only the Python standard library. Lean verifies the general counting and coloring identities. The finite enumeration is in Python.
