"""Reconstruct the witness from two 3-terminal networks with exact fractions.

The search is unnecessary for verification. The last step packs the edges
in a supplied order, checking that the top edge of every tile is level.
Only Python's standard library is needed.
"""
from fractions import Fraction as Q
from math import lcm
from check_solution import read_tiles, check

def imbalance(edges, u):
    return sum((1/(u-v) for a,b in edges for x,v in [(a,b),(b,a)] if x == u), Q(0))

def fragment(last):
    # Three exposed points in increasing order. The internal point is balanced
    # since 4 - 3 - 1 = 0.
    terminals = [Q(-1,4), Q(1,3), Q(1)]
    edges = [(Q(0), u) for u in terminals]
    common = [(1,[0]), (1,[2]), (1,[0]), (1,[])] + [(1,[0])]*4
    for i, neighbors in common + [last]:
        u = terminals[i]
        edges.extend((u,terminals[j]) for j in neighbors)
        v = u + 1/imbalance(edges,u)
        edges.append((u,v))
        assert imbalance(edges,u) == 0
        terminals[i] = v
        terminals.sort()
    lo,mid,hi = terminals
    def normalize(x):
        return (x-lo)/(hi-lo)
    out = [(normalize(x),normalize(y)) for x,y in edges]
    return normalize(mid), out

def build():
    t,left = fragment((2,[0]))
    u,right = fragment((1,[0,2]))
    assert t == u == Q(105,121)
    assert (len(left),len(right)) == (20,21)
    assert (t*imbalance(left,t), t*imbalance(right,t)) == (9,-10)
    edges = left + right + [(Q(0),t)]
    k = len(edges)
    cuts = sorted(set(z for e in edges for z in e))
    assert all(imbalance(edges,x) == 0 for x in cuts[1:-1])
    assert (imbalance(edges,Q(0)),imbalance(edges,Q(1))) == (-k,k)
    widths = [abs(x-y) for x,y in edges]
    heights = [1/(k*w) for w in widths]
    assert len(set(widths + heights)) == 2*k
    n = lcm(*(z.denominator for z in widths+heights))
    print(f"Join at {t}. Common scale {n:,}.")
    order = [36,37,32,33,20,22,29,21,24,25,26,28,31,35,39,23,27,30,34,38,
             41,40,14,15,10,11,7,8,3,4,6,0,1,5,9,13,17,19,2,12,16,18]
    assert sorted(order) == list(range(k))
    level = [Q(0)] * (len(cuts)-1)
    tiles = []
    for e in order:
        a,b = sorted(edges[e])
        i,j = cuts.index(a),cuts.index(b)
        y = level[i]
        assert all(t == y for t in level[i:j])
        level[i:j] = [y+heights[e]]*(j-i)
        coordinates = [n*z for z in (a,y,widths[e],heights[e])]
        assert all(z.denominator == 1 for z in coordinates)
        tiles.append(tuple(map(int,coordinates)))
    assert all(t == 1 for t in level)
    return tiles

if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    T = build()
    check(T)
    assert T == read_tiles()
    print("Every reconstructed rectangle matches the certificate.")
