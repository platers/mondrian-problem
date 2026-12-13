"""Small-case check for the alternating-strip lemma."""
from math import gcd

def check(limit):
    oddfac = odd_lcm = product = 1
    for r in range(1, limit + 1):
        t = r
        while t % 2 == 0:
            t //= 2
        oddfac *= t
        odd_lcm *= (2*r - 1) // gcd(odd_lcm, 2*r - 1)
        product *= 4*r - 1
        assert product > 2 * oddfac * odd_lcm, r
    print(f"Odd product inequality checked for 1 through {limit}.")

if __name__ == "__main__":
    check(8500)
