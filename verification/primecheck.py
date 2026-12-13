"""Exact network certificates for prime thresholds and small counts.
Run in the verification directory with Python 3, SymPy 1.14, no -O.
A certificate gives a graph, a polynomial, its wall potentials expressed as
polynomials, and a sign bracket. No numerical approximations or Groebner
bases are used by the checker.
"""

if not __debug__:
    raise SystemExit("Run without -O")
import sympy as S, json, gzip
from sympy.matrices.normalforms import hermite_normal_form
from itertools import permutations, combinations
from collections import Counter
from pathlib import Path


def orders(E, n):
    """Enumerate stacks of active tiles in successive vertical slabs."""

    def rec(L, v):
        if v == n - 1:
            yield [L]
            return
        inc = [i for i, (a, b) in enumerate(L) if b == v]
        if v != 0 and (not inc or max(inc) - min(inc) >= len(inc)):
            return
        for o in permutations(sorted(e for e in E if e[0] == v)):
            if not o:
                continue
            M = L[: inc[0]] + o + L[inc[-1] + 1 :] if inc else o
            for r in rec(M, v + 1):
                yield [L] + r

    yield from rec((), 0)


def net(k, n):
    """Wall graphs with k tiles and n vertices, including two terminals."""
    all_edges = set(combinations(range(n), 2)) - {(0, n - 1)}
    for F in combinations(
        sorted(all_edges - {(0, 1), (n - 2, n - 1)}), len(all_edges) - k
    ):
        R = tuple(sorted((n - 1 - j, n - 1 - i) for i, j in F))
        if R <= F:
            continue
        E = all_edges - set(F)
        ns = [{a for a in range(n) if tuple(sorted((v, a))) in E} for v in range(n)]
        if len(ns[0]) < 2 or len(ns[-1]) < 2:
            continue
        if any(
            len(ns[i]) < 3 or min(ns[i]) >= i or max(ns[i]) <= i
            for i in range(1, n - 1)
        ):
            continue
        if any(ns[i] == ns[i + 1] for i in range(1, n - 2)):
            continue
        L = next(orders(E, n), None)
        if L:
            yield E, L


def key(E, n):
    """Forget labels. Reversing every edge interchanges the terminals."""
    return min(
        tuple(sorted((o[i], o[j]) if a == 0 else (o[j], o[i]) for i, j in E))
        for a, b in [(0, n - 1), (n - 1, 0)]
        for q in permutations(range(1, n - 1))
        for o in [(a,) + q + (b,)]
    )


t = S.Symbol("t")


def positive(v, a, b):
    # Exact interval Horner evaluation
    lo, hi = 0, 0
    for c in v.all_coeffs():
        x = [lo * a, lo * b, hi * a, hi * b]
        lo, hi = min(x) + c, max(x) + c
    return lo > 0


def test(n, k, data):
    E, f, P, a, b = data
    assert len(E) == k and len(P) == n and all(0 <= i < n and 0 <= j < n for i, j in E)
    a, b = map(S.Rational, [a, b])
    f = S.Poly.from_list([int(e) for e in f], gens=t, domain=S.QQ)
    X = [S.Poly.from_list(list(map(S.Rational, row)), gens=t, domain=S.QQ) for row in P]
    assert (
        a <= b and f.degree() >= 1 and f.is_irreducible and f.eval(a) * f.eval(b) <= 0
    )
    assert X[0].is_zero and X[-1].is_one
    W = [(X[j] - X[i]) % f for i, j in E]
    assert all(positive(w, a, b) for w in W)
    H = [(k * w).invert(f) for w in W]
    for v in range(n):
        netflow = sum(h for (i, j), h in zip(E, H) if i == v) - sum(
            h for (i, j), h in zip(E, H) if j == v
        )
        assert S.Poly(netflow, t, domain=S.QQ) == S.Poly(
            {0: 1, n - 1: -1}.get(v, 0), t, domain=S.QQ
        )
    if len(set(W)) < k:
        return "duplicate"
    if len({frozenset(row) for row in zip(W, H)}) < k:
        return "rotation"
    M = S.Matrix([[p.nth(i) for p in [X[-1], *W, *H]] for i in range(f.degree())])
    m = S.ilcm(*[v.q for v in M])
    HNF = hermite_normal_form(S.Matrix((M * m).tolist()))
    assert HNF[0, 0] > 0 and all(e == 0 for e in HNF[1:, 0]) and m % HNF[0, 0] == 0
    g = m // HNF[0, 0]
    return (int(g), HNF.cols, f.degree())


def verify(k, n, rows):
    seen = set()
    cases = Counter()
    for E, _ in net(k, n):
        seen.add(key(E, n))
    for i, data in enumerate(rows):
        seen.remove(key(data[0], n))
        kind = test(n, k, data)
        if (k, n, i) == (11, 6, 12):
            assert kind == (1, 8, 8)
            # Verify the example given in the text, in left-to-right order.
            E, _, V, a, b = data
            order = [0, 1, 2, 4, 3, 5]
            X = [
                S.Poly.from_list(list(map(S.Rational, V[u])), gens=t, domain=S.QQ)
                for u in order
            ]
            assert all(
                positive(v - u, S.Rational(a), S.Rational(b)) for u, v in zip(X, X[1:])
            )
            edges = {(order.index(i), order.index(j)) for i, j in E}
            stacks = [
                "01 03 04",
                "15 12 13 03 04",
                "15 25 23 13 03 04",
                "15 25 35 34 04",
                "15 25 35 45",
            ]
            assert [()] + [
                tuple(tuple(map(int, e)) for e in row.split()) for row in stacks
            ] in orders(edges, n)
        if isinstance(kind, tuple):
            g, r, d = kind
            if k < 11:
                assert g > 1
            if k >= 10:
                assert r >= 4
            if g == 1:
                assert r >= 8 and (r > 8 or d == 8)
        cases[kind] += 1
    for E in seen:
        # Two degree-three vertices form the symmetric interior of
        # a five-edge network. Reflection forces repeated widths.
        assert any(
            {e for e in E if i in e or j in e}
            == {(a, i), (a, j), (i, j), (i, b), (j, b)}
            for i, j in permutations(range(1, n - 1), 2)
            for a, b in permutations(set(range(n)) - {i, j}, 2)
        )
        cases["reflection"] += 1
    total = sum(cases.values())
    assert (total, len(rows)) == {
        (8, 5): (2, 2),
        (9, 6): (29, 29),
        (10, 6): (53, 53),
        (11, 6): (24, 24),
        (11, 7): (425, 422),
    }[k, n]
    if k >= 10:
        assert any(isinstance(c, tuple) and c[1] == 4 for c in cases)
    print(k, "tiles,", n, "walls,", total, "network classes", dict(cases), flush=True)
    return cases


if __name__ == "__main__":
    with gzip.open((Path(__file__).resolve().parent / "data" / "walls.json.gz"), "rt") as inp:
        data = json.load(inp)
        assert [(k, n) for k, n, _ in data] == [
            (8, 5),
            (9, 6),
            (10, 6),
            (11, 6),
            (11, 7),
        ]
        for k, n, rows in data:
            verify(k, n, rows)
