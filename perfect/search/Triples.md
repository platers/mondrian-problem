# A second arithmetic test for 23 and 24

The [original test](Minimum.md) uses a table of possible lengths. This rerun tests ratios instead and recomputes the modular equations directly on a unit square. It starts at 31 for 23 tiles and 29 for 24 tiles. It shares the graph inputs, modular equation search and Jacobian inversion with the first method. It is a cross-check, with those shared dependencies.

## Only a few triples are possible

If an internal vertex has three incident edges, the three signed reciprocal differences sum to zero. On any triangle avoiding the distinguished edge, the three signed differences sum to zero. Their absolute values are distinct. After rescaling and reordering, either relation has the form

    a + b = c,    0 < a < b,    gcd(a,b) = 1.

The three integers are pairwise coprime. Each divides (k−1)! by the [ratio theorem](../Reductions.md), applied to ratios of pairs. That theorem uses the two families of line sums and the area equations. The graph and its dual supply these hypotheses by the cut argument. Consequently abc divides (k−1)! and c ≤ ka, since every normalized length lies in [1/k,1].

Assign each prime power of (k−1)! in whole or in part to a, to b, or to neither. Test c = a+b for divisibility. There are 1,253 triples at 23 and 2,459 at 24. The [checker](triple_test.cpp) tabulates ordered ratios from (a,b,−c) modulo P, P², P³ and P⁴. Interchanging the order also covers the reciprocal test. It can reject a branch as soon as a pair is missing. Singular branches that pass the initial check force a restart on that boundary edge at a new prime.

At least one triple is available. The sum of 4 minus degree over vertices and faces together is 8 by Euler's formula, and all degrees are at least 3. The two boundary vertices and two faces containing the marked edge account for at most four units of this sum. A remaining degree-three face or vertex gives the test. Checking extra triangles is also safe by telescoping.

For the rerun, signed 128-bit intermediate values in generating pairs are bounded by twice 23! or by a partial product of distinct prime powers in 23!. A retained triple satisfies a³ < 23! and c ≤ 24a, so every tabulated entry times a residue below 61⁴ fits signed 64 bits. The lift recomputes inverses by the Euclidean algorithm, using 64-bit integers.

## Reproduction

Keep the input batches from the 23- and 24-tile runs. From this folder use GNU command-line tools, assertions enabled, and Python 3.10 or later.

```sh
c++ -O3 -std=c++17 triple_test.cpp -o triple_test
bash cross.sh
cat cross23/output cross24/output > retained
python3 -B finishcross.py retained
```

For each retained case, [Python](finishcross.py) enumerates the finite-field equations again, tries a different prime if a matrix is singular, and lifts exactly to a modulus larger than F = k × (k−2)!. It then checks distinctness, range and divisibility of all differences with unbounded integers. The [single-case proof](survivor.py) identifies the exact geometry.

## Recorded results

The [rerun](recheck.txt) left two provisional cases at 23 and five at 24. The [integer lift](lifted.txt) discards six and recovers the exact potentials of the remaining 24-piece case. It agrees with the first method on both counts.
