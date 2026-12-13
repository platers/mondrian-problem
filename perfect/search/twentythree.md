# Excluding 23 tiles

Use the same [graph reduction](../layouts/Layouts.md) and [shorter grid](README.md) as before. The new grid has side F = 23! / 22. The common area on that grid is F²/23. Every potential difference along an ordinary edge must have absolute value in [F/23, F] and divide this area.

The [solver](layout23.cpp) precomputes the **713,704** eligible divisors by multiplying prime powers, using the valuations of F and F/23 to avoid forming the full product. It lifts a nonsingular solution to q = P⁷ at prime P, starting at P = 29. With P ≤ 61, the largest inverse update uses a difference bounded by F and an inverse residue below 61⁶. Their product fits signed 128 bits.

For each absolute edge difference v, sort the smaller of v mod q and −v mod q into a table. A residue missing from the table eliminates the branch. A residue occurring once forces the exact length. Two edges forced to have that same length also eliminate the branch. A singular lift or an inconclusive table test requires trying the entire distinguished edge again at another prime. The initial prime is 29. A second full run used a [different arithmetic test](Triples.md) starting at 31.

The [recorded run](run23.txt) covered 4,280,533 graphs and 102,732,792 choices of distinguished edge. It left no unresolved cases. The graph counts by vertex count were 233, 79,773, 1,263,032 and 2,937,495 at 10 through 13 vertices. This is computer-assisted evidence with a mathematical reduction, outside Lean.

From this folder, after building plantri 5.8 as described in [the previous stage](README.md), run

```sh
c++ -std=c++17 -O3 layout23.cpp -o layout23
bash run23.sh 23 15 29
test ! -s k23-p29/output
cat k23-p29/b???? | sha256sum
```

The middle argument is CPU concurrency. The graph digest in the run record refers to the concatenated input stream. The source digest uses the original filename layout.cpp, now layout23.cpp. The final line shows one 16,000-graph batch with the size of its divisor table.
