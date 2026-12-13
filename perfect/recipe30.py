"""A proof by construction in thirty numbers. Run with Python 3."""
widths = [
    45144,175104,19152,101376,46080,27648,16896,84480,11880,14256,
    19008,21120,40320,69120,96768,15120,29400,111720,93100,18620,
    69825,23275,57024,99225,71280,45360,53865,83160,95760,143640
]
heights = [0] * 239400
sides = set()
for w in widths:
    h, remainder = divmod(21235737600, w)
    assert remainder == 0 and h > 0
    y = min(heights)
    x = heights.index(y)
    assert heights[x:x+w] == [y] * w
    heights[x:x+w] = [y+h] * w
    sides.update([1056*w, 95*h])
assert heights == [2661120] * 239400
assert 239400 * 1056 == 2661120 * 95 == 252806400
assert len(sides) == 60
print("30 equal areas, 60 different side lengths, one square.")
