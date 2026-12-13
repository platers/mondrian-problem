"""Exhaust all potential defect-at-most-seven tilings on sides 10 and 13."""

if not __debug__:
    raise SystemExit("Run without -O")


def search(y, seen, A):
    global nodes
    nodes += 1
    h = min(y)
    if h == n:
        return len(seen) > 1
    bits = 1
    for w, z in possible:
        if (w, z) not in seen:
            bits |= bits << (w * z)
    if not (bits >> (n * n - sum(y))) & 1:
        return False
    i = y.index(h)
    for w in range(1, n + 1 - i):
        if y[i + w - 1] != h:
            break
        for z in range((A + w - 1) // w, 1 + min(n - h, (A + 7) // w)):
            size = tuple(sorted([w, z]))
            if size in seen:
                continue
            if search(y[:i] + (h + z,) * w + y[i + w :], seen | {size}, A):
                return True
    return False


for n in [10, 13]:
    nodes = 0
    for A in range(1, n * n // 2 + 1):
        possible = [
            (w, z)
            for w in range(1, n + 1)
            for z in range(w, n + 1)
            if A <= w * z <= A + 7
        ]
        assert not search((0,) * n, set(), A), A
    print("No tiling on side", n, "with spread at most 7.", nodes, "states visited.")
