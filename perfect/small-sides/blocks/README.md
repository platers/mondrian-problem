# A lower bound of 5,040 by splitting the seam graph

**A perfect Mondrian square must have side at least 5,040.** The [previous computation](../flow/README.md) reached 3,960. Here we exclude all remaining candidates below 5,040. This is a computer-assisted result. Lean checks the two algebraic lemmas that make the new search smaller.

## The trick at side 3,960

Only the case of 33 tiles remains at this side. The common area is 475,200. It contains exactly one factor of 11. Each of the 41 possible shapes has a side divisible by 11 and another side that avoids 11. On either axis, the number of sides avoiding 11 must be a multiple of 11. Turn the square to put the smaller number of such sides in the vertical direction. That number is 0 or 11.

Suppose it is 11. There are 3,159,461,968 ways to choose those 11 shapes. We can reduce that to **5,669** before considering any of the 22 other tiles. We know the orientation of every chosen tile because its height must avoid 11. The 22 remaining tiles must face the opposite way with respect to divisibility.

## Why an entire group stays together

Let p be a prime dividing the square side and the tile area. Write the area as qC where q is the largest power of p dividing it. Consider just the tiles whose heights avoid p. Their widths are all multiples of q.

Take the vertical seams of the original drawing as vertices, including the left and right boundary. A tile is an edge directed from its left seam to its right seam. Draw the edge through the tile and contract the seams. The graph is planar. At a crossing a vertical seam continues straight through. Distinct widths forbid parallel edges, and a positive width forbids loops.

At every seam, the sum of incoming heights equals the sum of outgoing heights modulo p. This includes the exterior because the side is divisible by p. Delete all edges whose heights are divisible by p. The balance survives.

Now split the graph into connected components and split at any articulation vertex. Each part balances separately. Indeed, the sum of all imbalances of a part is zero since each edge contributes its height once with each sign. If only the separating vertex could be unbalanced then it too must balance. A single edge cannot balance. Thus each final part is a simple 2-connected planar graph.

Write X for a seam's horizontal coordinate divided by q and rounded down. Across a retained tile the change in X is exactly its width divided by q. Multiply the balance at each vertex by X and sum over a part. Every edge contributes exactly C, so the edge count times C is zero modulo p. Since C is coprime to p, **the number of edges in every part is divisible by p**.

[Blocks.lean](../../lean/Blocks.lean) proves the balance at a separating vertex and the edge count from the balance and equal-area equations. The construction of the graph from the drawing is the geometric argument above. At p edges there is only one part. At 2p edges there is one part of size 2p or two parts of size p. We allow any two disjoint smaller shape sets to combine. This can keep spurious possibilities and never removes a real one.

## Generating all the small parts

[graphs.py](graphs.py) builds a list for each required edge count m. There are at most m vertices since the minimum degree is two. Through floor(2m/3) vertices we use plantri 5.8 in simple 2-connected planar mode. Start with a triangle for three vertices. For larger orders, the sum of degrees forces a degree-two vertex. If its neighbors are adjacent, delete the vertex. Otherwise suppress it by joining the neighbors. Either operation preserves simplicity, planarity and 2-connectivity. The inverse operations add a triangle on an edge or subdivide an edge. We retain every smaller edge count up to m during this recursion.

To remove duplicates, record the lengths of paths between branching vertices after suppressing degree-two vertices. The multigraph with these path lengths reconstructs the graph. A pure cycle is recorded separately. Only identical descriptions under vertex relabeling are merged. For large permutation sets the generator may retain duplicates. At 11 edges a direct run of plantri through all orders gives 630 embedded graphs. The shorter list has 320 entries and produced the identical list of 5,669 shape sets at side 3,960.

[block.cpp](block.cpp) assigns residues to X modulo p. Adjacent residues differ. The height is C divided by the positive difference in X. Thus each vertex satisfies the reciprocal balance equation modulo p. Translate one endpoint of an edge to zero and scale the other to one. Try every assignment, forcing the final neighbor of a vertex from its balance whenever possible. Restore every nonzero scale up to reflection.

For each residue assignment try actual positions, translating one point to zero and using signed steps allowed by the divisors of C. The span is at most floor(n/q), since the physical differences are multiples of q and each part is connected. Every closed edge must give a legal unused length. Reject when the sum of heights of the part on a vertical line exceeds n. These are only necessary tests. The output is a list of masks indexed by increasing width divided by q.

For 14 edges at side 4,200 with 35 tiles, [collapsed.cpp](collapsed.cpp) avoids enumerating orders inside degree-two paths. All successive signed steps in a path have the same nonzero residue by the degree-two equation. For each possible residue, form subsets of distinct steps, indexed by count and signed sum. The residue fixes the sign because p is odd. Match the endpoint differences using these tables, requiring disjoint masks. For a pure cycle require sum zero. Ignoring intermediate positions and the height bound in this version only enlarges the list of possibilities.

## Joining the pieces

We use the [shape and valuation tests](../README.md) on a least successful side, which must be [even](../../Followups.md). The [minimum-count result](../../search/Minimum.md) covers every count through 24 in this range. The arithmetic sieve leaves seven pairs of side and tile count.

* At sides 3,960, 4,368, 4,620 and 4,680 use primes 11, 13, 11 and 13 respectively. In each case the area contains the chosen prime exactly once. The tile count is two or three times that prime. As in the opening example the smaller group has size zero or p. [complement.cpp](complement.cpp) matches the omitted shapes by the number of widths in each valuation class modulo each other prime. Heights are complementary because each tile has the same area. The last exponent bin follows from the total count. [halves.cpp](halves.cpp) splits the omission list in two to speed up the larger cases. For k = 2p it also tries disjoint pairs of p-edge groups directly when both axes have p tiles.
* At side 4,200 with 25 tiles the area contains 7². Exactly 25 available shapes have a side avoiding 7. For a least successful side, the number of those shapes selected must be positive. Each axis contributes a multiple of seven. Up to transposition, the splits are (0,7), (0,14), (7,7), (0,21) or (7,14). Use the small graph lists through 14, and keep every 21-element subset for (0,21). [twentyfive.cpp](twentyfive.cpp) pairs these choices with the remaining shapes by their valuation counts. A square tile has only one orientation.
* At side 4,200 with 35 tiles each shape contains 7 exactly once. The smaller group has size 0, 7 or 14. [fast35.cpp](fast35.cpp) joins each group with the possible six omissions. For both counts at side 4,200 apply the same graph test at prime 5 to groups of 5 or 10.

The [ordinary](lines.hpp) and [accelerated](fast.hpp) checks apply the [endpoint and line tests](../flow/README.md) and the full two-axis sweep. The accelerated version tracks 64 possible perpendicular lines in a word, recording which currently meet a row zero times or once. It preserves exactly the same rows as the direct implementation on [11,200 regression cases](auditfilter.cpp). A search cap or a possible completion is always reported as open.

## Verification

[The recorded results](records.txt) have one row per work partition. The fields are n, k, zero-based partition, partition count, two enumeration counters, candidates after joining, candidates entering line tests, candidates passing the initial line checks, candidates entering the sweep, sweep calls and status. The two enumeration counters are specific to the algorithm. At 35 tiles they count omission masks and potential groups before matching, including the empty group. [The audit](audit.py) verifies the case list, partition coverage and exclusion flags. It does not repeat the searches.

Use a scratch copy of the project with Python 3.10 or later, GNU tools and a C++17 compiler. Build plantri as in [the graph search](../../search/README.md). From this directory run

```sh
python3 -B audit.py
bash run.sh ../../search/plantri 12
```

The last command regenerates the graphs and masks and compares every count with the recorded run. It uses six parallel tasks in the first stage and up to the specified number of workers in the last stage. A full replay from a clean copy matched all 18 records. The [summary](checked.txt) aggregates the partitions. The lower bound leaves side 5,040 itself undecided.
