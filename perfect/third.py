"""Construct the minimum pattern from a third and its midpoint. Python 3.9+."""
from fractions import Fraction as Q
from math import lcm

# Capital letters mark successive x positions, lowercase successive y positions.
# Each four-letter word names left, right, top, bottom, in that order.
# A,N and a,m are the four edges of the unit square.
cuts = dict(A=Q(0), N=Q(1), a=Q(0), m=Q(1), G=Q(1,3))
cuts['D'] = cuts['G']/2
pieces = {}
for word in 'AGkm DGik ABak BDgk BCag CNab CEbg ENbc EFcg FNcd FHdg DJgi GIim IJil INlm JKgl KNjl HKfg KLfj HLef HMde MNdh LMeh LNhj'.split():
    left,right,top,bottom = word
    x,X,y,Y = map(cuts.get, word)
    if x is None: cuts[left] = X - 1/(24*(Y-y))
    if X is None: cuts[right] = x + 1/(24*(Y-y))
    if y is None: cuts[top] = Y - 1/(24*(X-x))
    if Y is None: cuts[bottom] = y + 1/(24*(X-x))
    x,X,y,Y = map(cuts.get, word)
    assert 0 <= x < X <= 1 and 0 <= y < Y <= 1
    assert (X-x)*(Y-y) == Q(1,24)  # includes all three fully determined gaps
    for a,b,c,d in pieces.values():
        assert b <= x or X <= a or d <= y or Y <= c
    pieces[word] = x,X,y,Y

lengths = {u for x,X,y,Y in pieces.values() for u in (X-x,Y-y)}
assert len(pieces) == 24 and len(lengths) == 48
side = lcm(*(u.denominator for u in lengths))
assert side == 4435200
if __name__ == '__main__':
    print('24 disjoint pieces of area 1/24, 48 distinct lengths. Integer side', side)
