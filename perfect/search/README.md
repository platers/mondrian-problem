# Extending the layout exclusion through 22 tiles

This stage gives **at least 23 tiles**. The [next stages](Minimum.md) prove that 24 is the minimum. This is a computer-assisted result. The [earlier reduction and search](../layouts/Layouts.md) covers through 19. Its graph argument applies equally to the three further cases here.

| Tiles | Graphs | Choices of distinguished edge | Unresolved in each run |
|---:|---:|---:|---:|
| 20 | 72,405 | 1,520,505 | 0 |
| 21 | 377,049 | 8,295,078 | 0 |
| 22 | 822,788 | 18,924,124 | 0 |

For each row, two runs started at different primes, 23 and 29. All distinguished edges of each graph were considered. The graphs include possible dual copies. See [records.txt](records.txt) for the counts and SHA-256 hashes.

## Changes from the earlier method

For a smallest graph, neither it nor its dual can have an ordinary terminal-to-terminal edge. Thus every ordinary difference is strictly less than 1 in each graph. The cut argument in the earlier reduction supplies the hypotheses of [the strengthened denominator theorem](../lean/Nosplit.lean), `Perfect.Rows.shortDenominator`, in both directions. The following integer grids suffice.

| k | F |
|---:|---:|
| 20 | 20! |
| 21 | 21! / 20 |
| 22 | 22! / 21 |

For 20 and 21 the [first solver](layout21.cpp) lifts until the potentials are determined. Both primes recover the same 374 and 871 distinct assignments respectively after deduplication. All have repeated lengths. The grid is below 2.56 × 10¹⁸, which fits signed 64 bits. Moduli and products use signed 128-bit integers. The pre-lift modulus q is at most F and the inverse residue is below q. A difference times that residue is bounded in magnitude by F². All primes used are at most 61.

For 22 the grid is F = 53,523,844,179,886,080,000. The [second solver](layout22.cpp) stops lifting at the first q ≥ 10¹⁸. All inverse updates before that use a difference at most F times a residue below 10¹⁸, so the product fits signed 128 bits. The final q is below 61 × 10¹⁸. No value of F² is computed for this case.

Given a lifted residue of an ordinary edge difference d, try all v in [F/k, F] congruent to d or −d modulo q. A possible absolute length v must divide F²/k, since its partner is also integral at scale F. Equivalently

    v / gcd(v,F) divides F/k.

If an edge has no possible length, discard this branch. If two edges have the same forced unique length, discard it too. A surviving branch or a singular Jacobian requires starting the entire distinguished edge over at another prime. An edge choice still undecided after the list of primes is reported as unresolved. Both full runs had zero such cases. This method only needs to eliminate distinct lengths. It does not recover the 22-tile assignments with repetitions.

## Reproduction

Use [plantri 5.8](https://users.cecs.anu.edu.au/~bdm/plantri/plantri58.tar.gz), a C++17 compiler with signed 128-bit integers and GNU command-line tools. Keep assertions enabled. From this folder with plantri extracted locally, run

```sh
cc -O3 plantri58/plantri.c -o plantri
c++ -std=c++17 -O3 layout21.cpp -o layout21
c++ -std=c++17 -O3 layout22.cpp -o layout22
export LC_ALL=C
for k in 20 21 22
do
  for p in 23 29
  do
    bash run.sh "$k" 8 "$p"
  done
  cmp "graph$k-23/hits" "graph$k-29/hits"
done
cmp hits20 graph20-23/hits
cmp hits21 graph21-23/hits
test ! -s graph22-23/hits
python3 -B audit.py
```

The middle argument to the script is the number of concurrent workers. The original directories named with suffix 0 used the default minimum prime, which also starts at 23. The logs count a prime attempt each time a distinguished edge is restarted. Only the commands running the C++ search check all branches. The Python audit independently verifies the saved repeated assignments with exact rational arithmetic.
