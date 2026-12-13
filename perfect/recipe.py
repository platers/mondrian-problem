"""A perfect Mondrian square in 24 numbers. Run with Python 3."""
widths = [
    768, 1280, 14080, 1408, 12672, 1584, 11088, 1848,
    7700, 1540, 5775, 1925, 4200, 1575, 1920, 6720,
    1680, 3465, 2688, 1792, 2240, 5040, 5376, 8960,
]
depth = [0] * 16128
sides = set()
for w in widths:
    h, remainder = divmod(4435200, w)
    assert remainder == 0 and h > 0
    y = min(depth)
    x = depth.index(y)
    assert depth[x:x+w] == [y] * w
    depth[x:x+w] = [y+h] * w
    sides.update([275*w, 672*h])
assert depth == [6600] * 16128
assert 16128 * 275 == 6600 * 672 == 4435200
assert len(sides) == 48
print("24 equal areas, 48 different side lengths, one square.")
