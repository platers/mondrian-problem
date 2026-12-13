# How common are successful side lengths?

Write S for the set of positive integers n for which an n by n square admits a perfect Mondrian tiling.

**The natural density of S exists and is computable to arbitrary precision in principle.** The argument for existence of the limit needs no enumeration. Combining it with the finite calculations in this folder gives

    1 / 1,561,000  <  density of S  <  0.013421.

In particular fewer than 1 in 74 positive integers work in the limit. The lower bound uses the [known examples](../assembly/verified.txt). The gap between the two estimates is substantial.

## Why a limit exists

Call a successful side basic if no proper divisor works. Every successful side is a multiple of a basic one. We can check membership at any fixed side by finite search.

Write D(u) for the number of divisors of u². For a basic side m = pᵃu with largest prime p and p not dividing u, the [prime removal rule](../Followups.md) gives

    D(u) ≥ 2p − 1.

Now consider all integers n divisible by any such m. They are divisible by p. If v is the part of n built from primes strictly below p, then D(v) ≥ D(u) ≥ 2p − 1.

Here is a bound uniform in the size X of the sample 1 through X. Put

    U(p) = product over primes q < p of (q+1)/(q−1).

The fraction of the sample meeting the two necessary conditions for p is at most

    U(p) / (p(2p−1)).

Indeed D(v) is the sum of 2^ω(d) over divisors d of v, where ω counts distinct primes. Both sides are multiplicative and equal 1+2e on a prime power qᵉ. For each d the fraction of n divisible by pd is at most 1/(pd). Sum first over d with prime factors below p. Each prime contributes 1 + 2/q + 2/q² + … = (q+1)/(q−1). Finally divide by 2p−1.

**The sum of these bounds converges.** For y = 2ʲ and j ≥ 22 there are at most 2y/j primes in [y,2y). Their product divides the central binomial coefficient (2y choose y), which is at most 4ʸ. Each contributes at most 1 + 2/(y−1) to U. The sum of these added fractions is at most 4y/(j(y−1)) < 1/4, so the product is at most 4/3 by the geometric series. Thus U(2y) ≤ 4U(y)/3. Bounding each denominator p(2p−1) from below by y², the sum on this block is at most 8U(y)/(3jy). These upper bounds decrease by a factor of at least 3/2 on each successive block. The entire tail from y onward is therefore at most

    8U(y) / (jy).

For basic sides with largest prime below y we can also truncate the exponents. The omitted fraction with any exponent at least E is bounded by the finite sum of q⁻ᴱ over primes q < y. The remaining finite union of multiples has a density by periodicity. Both errors can be made arbitrarily small uniformly in X. This proves existence and gives an algorithm to approximate the limit, though exhaustive tiling tests at the resulting large sides would be costly.

## Getting a numerical upper bound

The following calculations use necessary conditions only. They can count failures as successes. All rounding enlarges the upper bound. They rely on the [small-side exclusion](../small-sides/blocks/README.md), [prime-factor bound](../Bounds.md), [24-piece classification](../search/Minimum.md), and [odd-side argument](../Followups.md).

1. For primes through 151, take the part b of n made up of just these primes. Only even n can work. Enumerate all even b through 2,500,000,000. If a basic side with primes through 151 divides a b in this range, it occurs among those enumerated values. Test the necessary conditions below and mark all multiples of every passing candidate. Keeping an already marked multiple without further testing is safe. Count every larger b as potentially successful.
2. An unmarked b has exact density (1/b) times the product of (1−1/p) for p ≤ 151, by divisibility and inclusion-exclusion. Group these lower bounds for unmarked even numbers by D(b).
3. For each next prime p below 262,144, distribute each group over the possible exponents a of p. The relative frequency for exponent a is (p−1)/pᵃ⁺¹, by coprimality. If a is positive and D(b) ≥ 2p−1, give up on this part of the group, allowing a success. Otherwise replace D by (2a+1)D. Here b now includes all processed prime factors. Values at least 524,288 are equivalent for the remaining comparisons. Truncate terms below the working precision and round down, so the remaining mass is a lower bound for even numbers free of qualifying divisors with largest prime below 262,144. Subtract it from 1/2.
4. For primes from 262,144 to 2²⁵ use the uniform bound above for each prime. For the rest use the block estimate. Round these contributions up.

The first filter checks only possible basic sides. A basic side must be even, at least 5,040 and have at least six prime factors with multiplicity. The largest prime must pass the removal rule. A basic drawing has at least p tiles avoiding p in one direction for each prime p in its side, by the prime-power counting rule. Hence k ≥ p. At 24 and 25 use the [exact classifications](../search/order25/README.md). Otherwise try divisors k of b² with k ≥ 26, up to the unordered shape count. Count available pairs of dimensions of area b²/k that fit. Apply the combined valuation capacities from the [small-side test](../small-sides/README.md). Cases with D(b) > 1,700 skip the more expensive filters. For b ≤ 2,500,000,000 all squared quantities fit in signed 64 bits. The lists in the expensive tests have at most 850 shapes, since their number is at most half the divisor count rounded up. The divisor count D(b) fits in 32 bits. Indeed D(b) ≤ 8√b by bounding (2e+1)/qᵉᐟ² separately at q = 2, 3, 5, 7 by 5/2, 7/4, 7/5 and 6/5, respectively, and by 1 for q ≥ 11.

### A further test for short lists

For a prime p dividing b and the tile area, take the list of possible shapes having a side indivisible by p. For each such shape write down the opposite length. For example, if widths avoid p, these are the heights. At each horizontal seam, including the two outer boundaries, widths balance modulo p. Therefore the retained edges form a graph with no bridges. A bridge would carry a nonzero flow across a cut with no other retained edge. Each used edge is on a cycle, so its length participates in a signed sum of distinct available lengths giving zero. The cycle has at least three edges. The entire group on this axis has size divisible by p, so the cycle can use at most the largest multiple of p within the list size. The same argument works on the other axis.

At p = 2 the graph has all degrees even. Decompose it into cycles and add their signed relations using every edge of that axis exactly once. The resulting relation has even size, hence at least four. A basic side cannot have all lengths even. Thus at least four shapes with an odd dimension must be available.

For a list of at most 13 shapes, [the sieve](prefix.cpp) splits it into halves. Match equal sums with coefficients −1, 0, 1 on the two halves. Keep only shapes participating in some allowed relation, even if different matches cannot all occur together. Repeat the simple shape and prime availability checks after these deletions. For larger lists just skip the relation test. The [comparison](check_cycles.cpp) checks this matching step against direct enumeration on 180 small inputs.

## Reproduce

Use a C++17 compiler with 128-bit integer support and Python 3.10 or later.

```sh
c++ -O3 -std=c++17 check_cycles.cpp -o check_cycles
./check_cycles
c++ -O3 -std=c++17 prefix.cpp -o prefix
./prefix 151 2500000000 > prefix-check.txt
diff prefix.txt prefix-check.txt
python3 -B tail.py 151 prefix-check.txt
```

The [prefix computation](prefix.cpp) visits 7,459,395 even numbers and marks multiples of 737,823 candidate generators. The second column of [prefix.txt](prefix.txt) is the sum of floor(10¹⁵/b) for each retained group. The [tail calculation](tail.py) uses exact integers throughout. The decimal values in [results.txt](results.txt) are for readability. The combined upper bound in units of 10⁻¹⁵ is 13,420,824,655,763. These numerical checks are outside Lean.
