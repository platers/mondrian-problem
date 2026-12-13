"""Make a perfect square from 24 unit areas. Python 3.9+, no packages."""
from fractions import Fraction as Q
from math import lcm

# Names for vertical cuts run from A to N, horizontal from a to m.
# Each word gives the left, right, top and bottom lines of one tile.
cuts = dict(A=Q(0), N=Q(3), a=Q(0), m=Q(8), G=Q(1), D=Q(1,2))
plan = """AGkm DGik GIim INlm IJil ABak BDgk DJgi BCag
          CNab CEbg ENbc EFcg FNcd FHdg
          JKgl KNjl HKfg KLfj HLef HMde MNdh LMeh LNhj"""
tiles = []
for i,word in enumerate(plan.split(), 1):
    left,right,top,bottom = word
    x,X,y,Y = map(cuts.get, word)
    assert len(set(word) - cuts.keys()) <= 1
    if x is None: cuts[left] = X - 1/(Y-y)
    if X is None: cuts[right] = x + 1/(Y-y)
    if y is None: cuts[top] = Y - 1/(X-x)
    if Y is None: cuts[bottom] = y + 1/(X-x)
    x,X,y,Y = map(cuts.get, word)
    assert 0 <= x < X <= 3 and 0 <= y < Y <= 8 and (X-x)*(Y-y) == 1
    for a,b,c,d in tiles:
        assert b <= x or X <= a or d <= y or Y <= c
    tiles.append((x,X,y,Y))
    if __name__ == '__main__':
        print(f'{i:2}  {word}  {str(X-x):>10} × {Y-y}')

# The total area is 24, so the disjoint interiors leave no gap.
# Scale width by 1/3 and height by 1/8 to get a unit square.
lengths = {u for x,X,y,Y in tiles for u in ((X-x)/3, (Y-y)/8)}
assert len(tiles) == 24 and len(lengths) == 48
side = lcm(*(u.denominator for u in lengths))
assert side == 4435200
if __name__ == '__main__':
    print('24 unit areas, 48 distinct lengths on the square. Integer side', side)
