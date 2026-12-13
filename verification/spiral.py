"""Check the four rectangular patterns, the spiral, and prime certificates.
Run with ordinary Python 3, assertions enabled. The optional argument 1032
selects the larger example.
"""

import csv
import json
import sys
from fractions import Fraction as F
from math import gcd, isqrt, lcm, prod
from pathlib import Path
from check import check

root = Path(__file__).resolve().parent / "data"


def curves(n, a, P, D, order):
    """Check D*P affine, or order*P infinite if D=order.
    Coordinates are Jacobian (x=X/Z^2, y=Y/Z^3). Before the final inverse
    addition all Z's must be units, also after reducing modulo every p | n.
    """
    x, y = P
    X, Y, Z = x, y, 1
    guard = 1
    bits = bin(D)[3:]
    for i, b in enumerate(bits):
        # Double.
        newZ = 2 * Y * Z % n
        A = X * X % n
        B = Y * Y % n
        C = B * B % n
        E = 4 * X * B % n
        h = Z * Z % n
        T = (3 * A + a * (h * h % n)) % n
        X = (T * T - 2 * E) % n
        Y = (T * (E - X) - 8 * C) % n
        Z = newZ
        guard = guard * Z % n
        if b == "1":
            h = Z * Z % n
            R = (x * h - X) % n
            S = y * (h * Z % n) % n
            if D == order and i == len(bits) - 1:
                assert R == 0 and (S + Y) % n == 0
                assert gcd(guard, n) == 1
                return
            T = (S - Y) % n
            rr = R * R % n
            w = X * rr % n
            rrr = R * rr % n
            X = (T * T - rrr - 2 * w) % n
            Y = (T * (w - X) - Y * rrr) % n
            Z = Z * R % n
            guard = guard * Z % n
    assert D != order and gcd(guard, n) == 1
    inv = pow(Z, -1, n)
    return (X * inv**2 % n, Y * inv**3 % n)


def certify(cert):
    end = {int(q): (a, {int(p): e for p, e in f.items()}) for q, a, f in cert["small"]}

    def prime(q):
        if q <= 100000:
            assert q >= 2 and all(q % i for i in range(2, isqrt(q) + 1))
            return
        a, f = end[q]
        assert prod(p**e for p, e in f.items()) == q - 1 and pow(a, q - 1, q) == 1
        for p, e in f.items():
            assert e > 0 and 2 <= p < q
            prime(p)
            assert pow(a, (q - 1) // p, q) != 1

    q = cert["last"]
    prime(q)
    for n, t, s, a, P in reversed(cert["ecpp"]):
        x, y = P
        assert n > q and gcd(n, 6) == 1 and s > 0 and t * t < 4 * n
        assert q > (isqrt(isqrt(n)) + 2) ** 2 and q * s == n + 1 - t
        b = (y * y - x * x * x - a * x) % n
        assert gcd(n, 4 * a**3 + 27 * b * b) == 1
        # s*P has order q modulo every prime divisor of n.
        # Hasse's bound rules out any divisor at most sqrt(n).
        # Certify q times the affine point s*P.
        Q = curves(n, a, P, s, 0)
        curves(n, a, Q, q, q)
        q = n
    return q


def pattern(recipe, seed):
    """Evaluate a pattern on a unit rectangle."""
    tokens = iter(recipe + "#")

    def piece():
        c = next(tokens)
        if c == "x":
            return [(0, 0, 1, 1)]
        if c == "0":
            return seed
        if c == "!":
            return [(y, x, h, w) for x, y, w, h in piece()]
        assert c == "("
        a = piece()
        assert next(tokens) == ","
        b = piece()
        assert next(tokens) == ")"
        r = F(len(a), len(a) + len(b))
        return [(r * x, y, r * w, h) for x, y, w, h in a] + [
            (r + (1 - r) * x, y, (1 - r) * w, h) for x, y, w, h in b
        ]

    B = piece()
    assert next(tokens) == "#"
    return B


def scale(B, xsize, ysize):
    R = [(x * xsize, y * ysize, w * xsize, h * ysize) for x, y, w, h in B]
    assert all(int(a) == a for t in R for a in t)
    return [tuple(map(int, t)) for t in R]


def geometry():
    with (root / "24.csv").open() as f:
        base = [
            tuple(F(int(r[c]), 4435200) for c in ("x", "y", "width", "height"))
            for r in csv.DictReader(f)
        ]
    assert check(1, base) == 0 and len(base) == 24
    arms = [pattern(s, base) for s in (root / "arm142.txt").read_text().splitlines()]
    assert len(arms) == 4
    M = H = 1
    grids = []
    for B in arms:
        assert len(B) == 142
        # In a rectangle the orientations are fixed. Rotated matches
        # in the unit normalization do not matter.
        xsize = lcm(*(w.denominator for x, y, w, h in B))
        ysize = lcm(*(h.denominator for x, y, w, h in B))
        M, H = lcm(M, xsize), lcm(H, ysize)
        grids.append((xsize, ysize))
        # Stretch only to make a direct noncongruence check automatic.
        assert (
            check(143 * xsize * ysize, scale(B, 143 * xsize * ysize, ysize), ysize) == 0
        )
        scale(B, xsize, ysize)
    assert grids == [
        (95274709024768, 6824354439375),
        (24980563951616, 999780890625),
        (95274709024768, 5469163486875),
        (290471673856, 26081240625),
    ]
    assert len({w for B in arms for x, y, w, h in B}) == 568
    assert M == 4096812488065024 and H == 143222214792580171875 and gcd(M, H) == 1
    assert M * H % 142 == 0
    # Seed of norm -568 D0. It is used only as a congruence class.
    X0 = 2 * M * pow(M, -1, H) - 1
    D0 = 895037692517970357817454302791215720367436210705767411849013911552000001
    assert X0 > 1 and (1 + X0) % (2 * M) == (1 - X0) % (2 * H) == 0
    assert 569 * X0 * X0 - 1 == 568 * D0
    assert 16760473211643448449**2 - 569 * 702635588524014320**2 == 1
    return arms, M, H


def spiral(arms, U, V):
    n = U + V
    assert U > V > 0
    boxes = [(V, V, U - V, U - V)]
    for i, pat in enumerate(arms):
        B = scale(pat, U, V)
        for _ in range(i):
            B = [(n - y - h, x, h, w) for x, y, w, h in B]
        boxes.extend(B)
    return boxes


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    digits = int(sys.argv[1]) if len(sys.argv) > 1 else 434
    arms, M, H = geometry()
    cert = json.loads((root / f"spiral{digits}.json").read_text())
    u, v = cert["uv"]
    U, V = M * u, H * v
    n = U + V
    assert len(str(n)) == digits and n == cert["ecpp"][0][0]
    boxes = spiral(arms, U, V)
    D = check(n, boxes)
    assert len(boxes) == 569 and len({w * h for x, y, w, h in boxes}) == 2
    assert D == abs((U - V) ** 2 - U * V // 142) > 0
    assert (
        D
        == {
            434: 4687441026151188859515618015353538769,
            1032: 2664230314422455031729367477028698631,
        }[digits]
    )
    assert D ** ({434: 10, 1032: 25}[digits]) < n
    print(
        f"Checked {len(boxes)} rectangles on a {digits}-digit board, spread {D}.",
        flush=True,
    )
    assert certify(cert) == n
    print(
        "Primality verified using",
        len(cert["ecpp"]),
        "elliptic curves and a final order certificate.",
    )
