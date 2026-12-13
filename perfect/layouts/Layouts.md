# An exact lower bound on the number of tiles

**First stage.** A perfect tiling needs at least 20 tiles. The [second stage](../search/README.md) strengthens this to 23. The same lower bound holds even if rotated pairs are allowed, provided widths are distinct. The proof combines a mathematical reduction, a Lean-checked bound on denominators, the plantri graph generator and an exhaustive C++ check. This entire result has not been verified in Lean.

## Why the graphs cover the problem

Consider the following larger class of objects. A connected planar graph has two terminals s and t, joined by a distinguished edge, and k other edges. Each vertex has a rational potential x with x(s) = 0 and x(t) = 1. Every ordinary edge has nonzero potential difference. The absolute differences on ordinary edges are all different. At each nonterminal vertex i require

    Σ over adjacent j of 1/(x(i) − x(j)) = 0.

Allow parallel edges at first. The distinguished edge is omitted from the sum. All vertices must belong to the ordinary network, which must be connected. We require k ≥ 2.

A tiling gives such a graph. Take the connected horizontal seams, including the top and bottom of the square, as vertices. Join the bottom and top of each tile by an edge through its interior. Contract the seams and add the distinguished edge in the exterior face. This is planar even at a four-way junction, where the horizontal seam continues straight through the junction. Each internal seam has the same total width above and below. Since each width is proportional to the reciprocal of its height, normalized seam heights satisfy the displayed equation. Heights are distinct by equal area and distinct widths.

It suffices to exclude a smallest graph in this larger class. The following arguments apply to these graphs without having to reconstruct any tiling.

1. Direct edges towards higher potential. Every interior vertex has an incoming and an outgoing edge. Since the graph is finite and potentials strictly increase along directed edges, every ordinary edge belongs to a path from s to t. All internal potentials lie strictly between 0 and 1.
2. Ordinary parallel edges would have equal differences. If an ordinary edge joins s to t, delete it. What remains is connected by the path property. A single remaining edge would repeat the original terminal difference, so this contradicts minimality. The graph is simple.
3. Removing one vertex cannot disconnect the graph. Otherwise a component away from both surviving terminals would have to enter and leave through the same vertex on a directed path. Here and below, when both terminals survive, the distinguished edge keeps them together. An interior vertex of degree two would give two equal differences. Thus a graph on at most three vertices is impossible.
4. Suppose removing a and b disconnects the graph. Choose a component containing no surviving terminal. Each of its vertices lies on a path entering via one of a and b and leaving via the other. Keep just the edges incident to this component and add a distinguished edge from a to b. The edge can be drawn along a path in the discarded part, since any other component attaches to both a and b by the previous step. Rescale potentials affinely between a and b. The component gives at least two and strictly fewer than k ordinary edges with the same properties, a contradiction. The graph is therefore 3-connected.

## Why we can use the smaller of the graph and its dual

The total reciprocal current into t is k. Indeed, multiply the net incoming current at every vertex by its potential, then add. Each ordinary edge contributes exactly one and each internal vertex has zero net current.

On an oriented edge i to j put signed current 1/(x(j)−x(i)). Put current −k on the distinguished edge from s to t. This has zero net current at each vertex. It therefore gives potential differences on the faces of the plane graph, with consistent signs from left to right. To see path independence, the sum around a simple dual cycle equals the net current across the cut enclosing its interior, hence zero. Closed walks split into cycles. Divide these potentials by k, shift and order the two distinguished faces to obtain terminal values 0 and 1. Each ordinary dual difference now has absolute value 1/(k |x(j)−x(i)|). These are distinct. Reciprocal balance around each nondistinguished face follows by telescoping the original potential differences around its boundary. The dual is connected even after removing the distinguished edge because the original distinguished edge is not a loop. Thus it gives another graph in the same class with k ordinary edges. By minimality it too satisfies the previous steps.

Write m = k+1 for the edge count. Euler's formula gives V + V* = m+2. At least one choice has V ≤ floor((m+2)/2). Simplicity and planarity give V ≥ ceil((m+6)/3). These are the exact bounds used in the script.

## The finite grid

For each ordinary edge write h for its absolute difference and w = 1/(k h). Every horizontal cut between potential levels has total w equal to 1, by summing the net currents below the cut. Choose a common denominator n of the potentials, widths and heights. Regarding the lower endpoint of each edge as a bottom coordinate gives precisely the row hypotheses of `Perfect.Rows.denominator` on side n with area n²/k. Consequently F h is integral for F = k!. The dual argument gives F w integral as well. Summing signed differences along paths shows each potential is an integer multiple of 1/F.

Let X = F x. Each ordinary difference in X divides F²/k because its matching width on this scale is integral. For a prime P > k, no such difference can vanish modulo P.

## The search

For each edge count from 6 to 20 we used [plantri 5.8](https://users.cecs.anu.edu.au/~bdm/plantri/) in simple 3-connected planar mode and tried every distinguished edge. Its ends are interchangeable by the substitution x ↦ 1−x. The 45,976 generated graphs gave 901,566 edge choices. A graph and its dual can both occur in these counts.

The solver enumerates residue assignments of x modulo P. Both terminals are fixed. When a known vertex has only one unassigned neighbor, the reciprocal balance gives at most one choice for the neighbor, since the missing reciprocal must be nonzero. Otherwise all residues distinct from adjacent assigned values are tried. Completed equations are checked immediately. At s and t the ordinary sums are −k and k respectively.

Each solution is then lifted one digit at a time. At a solution modulo q = Pʲ, adding q times a digit vector to X changes the equations modulo Pq by q times the Jacobian applied to that vector. This follows from

    1/(d+qz) ≡ 1/d − qz/d² (mod Pq).

For a singular matrix we leave that branch unresolved and restart the **entire edge choice** at another prime. A nonsingular matrix forces every next digit uniquely. The program uses the Jacobian in x variables, multiplying the residual correction by F² to account for the switch to X variables. Once q > F, each coordinate in [0,F] is determined, and the ordinary differences, widths and all equations are checked with exact integers. The code uses signed 128-bit integers for products. For k ≤ 19 and the listed primes, the final modulus is at most 61 × 19!, which fits in signed 64 bits. Inverse updates multiply a difference of magnitude at most 19! by a residue less than 19! before the final lift. Width sums are bounded by 19 × 19! after individual range checks.

The recorded run ended with zero unresolved edge choices. All 618 distinct assignments printed by this run have repeated lengths. They include symmetry-related copies. A second run starting at prime 29 recovered exactly the same 618 assignments after sorting and deduplication. An assignment may be printed twice if another residue branch is singular, prompting a restart at a different prime. These tests depend on the graph generator and search implementation. The Python audit checks the recorded counts and recovered assignments, without independently enumerating the missing branches.

## Reproduction

Download and extract [plantri 5.8](https://users.cecs.anu.edu.au/~bdm/plantri/plantri58.tar.gz) into this directory. Use a C++17 compiler with 128-bit integer support and leave assertions on.

```sh
cc -O3 plantri58/plantri.c -o plantri
c++ -std=c++17 -O3 layout.cpp -o layout
bash runlayouts.sh 6 20 > found.txt 2> stats.txt
python3 layout_audit.py stats.txt found.txt
diff counts.txt stats.txt
diff repeated.txt found.txt
```

The optional second run changes `if(prime<=k)continue;` to `if(prime<=k || prime<29)continue;`. Compare sorted unique assignments since the prime choices alter traversal order.

## Background

The reciprocal equations are a special case of [Abrams and Kenyon's fixed-energy networks](https://arxiv.org/abs/1505.05785). [Peter Taylor's floorplan enumeration](https://mathoverflow.net/questions/507645/floorplans-for-the-mondrian-art-puzzle/507946) gives an earlier comparison using polynomial elimination. The argument here only needs the implication from tilings to plane graphs. It applies without a generic-position assumption.
