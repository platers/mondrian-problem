# A perfect Mondrian in 24 rectangles

**Can you divide a square into two or more rectangles of equal area so that no two match, even after rotation?**

Every rectangle must have integer side lengths and its edges must run parallel to the sides of the square. For example, a 2 × 6 rectangle can appear alongside a 3 × 4 rectangle, but a 6 × 2 would repeat the 2 × 6.

**Yes.** The 4,435,200 × 4,435,200 square below contains 24 rectangles, each of area 819,624,960,000. All 48 widths and heights are distinct.

<a href="perfect/square24.svg"><img src="perfect/square24.svg" width="360" alt="The 24 rectangles, numbered as in the coordinate file"></a>

Each width is given in units of 275. Place each tile in the leftmost gap on the first unfinished row, starting at the top. This Python 3 script checks the tiling and prints [`x y width height`](perfect/solution24.csv) for each tile.

```python
n = 4_435_200
if not __debug__:
    raise SystemExit("Run with assertions enabled")
depth = [0] * (n // 275)
sides = set()
for k in (768, 1280, 14080, 1408, 12672, 1584, 11088, 1848,
          7700, 1540, 5775, 1925, 4200, 1575, 1920, 6720,
          1680, 3465, 2688, 1792, 2240, 5040, 5376, 8960):
    y = min(depth)
    x = depth.index(y)
    w = 275 * k
    h = n * n // (24 * w)
    assert 24 * w * h == n * n and depth[x:x+k] == [y] * k
    depth[x:x+k] = [y+h] * k
    sides.update((w, h))
    print(275 * x, y, w, h)
assert min(depth) == max(depth) == n and len(sides) == 48
```

[Gordon Hamilton](https://mathpickle.com/project/mondrian-art-puzzles/) introduced the Mondrian puzzle in 2015. That same year, Bernardo Recamán Santos [asked whether an equal-area integer solution exists](https://mathoverflow.net/questions/220567/tiling-a-square-with-rectangles).

This construction was found using GPT 6.3 Astra.

[Earlier work and acknowledgments](docs/sources.md) · [Further results](RESULTS.md)
