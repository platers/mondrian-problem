# Can stretching and joining improve the shape of the tiles?

**For the 30 starting patterns, the best square is the 30-piece drawing itself.** Its most elongated tile has length divided by breadth equal to 98,304 / 6,125, about 16.05. Every other square made by joining these patterns and individual tiles with straight cuts has a strictly worse tile, unless it is a rotated, reflected or rescaled version of the same drawing.

This is a restricted optimum. We can use any number of copies and any number of cuts. At each join two rectangles must match along a whole edge of each. We can turn, reflect and stretch the pieces independently along either axis. The finished square must have equal tile areas and distinct shapes up to rotation. The argument even allows real dimensions.

## Two numbers per drawing

Let W be the largest width divided by height and H the largest height divided by width, measuring the original drawing as a square. Stretch it into a rectangle whose width divided by height is t. The worst ratio is

    max(Wt, H/t) ≥ √(WH).

The product survives any stretch. Equal areas make its square root simply **the largest width divided by the smallest width**.

The [exact comparison](shape.py) of the 30 drawings gives a smallest value of 2,432 / 165 for the 30-piece pattern. The runner-up is 440 / 27 for 37 tiles, already worse than 98,304 / 6,125. So only copies of the 30-piece pattern could appear in a square as good as our record. In its [displayed orientation](../square30.svg) write

    W = 98,304 / 6,125     and     H = 88,445 / 6,534.

## Look at the first join

Aim for a worst ratio of at most W. Before any joins a piece is a single tile or a stretched copy of the 30-piece pattern. Consider the first two joined pieces in their final proportions. Turn everything so they have common height h. Let A denote one tile's area.

* **Two single tiles** with the same height would be identical.
* **Two patterns** have the same area 30A and the same height, hence the same width. Facing the same way, they repeat the tile shapes. If one is transposed, the two worst ratios together are at least max(Wt, W/t), which forces t = 1. Then the two copies are squares, so they still repeat the tile shapes up to rotation.
* **A pattern and one tile.** In either orientation its height divided by width is at least H/W if it meets the target. Thus h² ≥ 30A · H/W. The single tile of height h has height divided by width h²/A ≥ 30H/W > W. The last inequality follows from 30H > W².

Every first join is impossible. That leaves a single square copy of the 30-piece pattern. Run `python3 -B shape.py` in this folder to check the fractions and all 30 entries. The comparison uses the same catalogue as [the side-length argument](Joining.md).
