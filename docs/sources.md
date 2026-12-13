# Sources and credits

This collection grew out of research conducted with OpenAI Codex. The mathematical arguments are drafts, with independent Lean projects for [perfect tilings](../perfect/lean/) and [spread one](../lean/), as well as [computational certificates](../verification/). For a claim in a paper, please give its number and filename. Earlier papers retain their original statements when a later draft improves a bound.

## Earlier work

* [Garrison, Seiler and Semchankau, Theorem 2.2](https://arxiv.org/abs/2609.01998) give 10 n^(5/6) for all sufficiently large sides. Their concluding questions concern avoiding shared faces and better algorithms. The thin-rectangle construction improves the exponent. The nearly square construction also has an all-different-length variant.
* [O’Kuhn and Slaughter, Section 4](https://arxiv.org/pdf/2610.19193#page=8) give the seven-tile Pell examples and propose 280 as the seven-tile lower limit. Their displayed notation drops the tile restriction. Read literally without the restriction, the lower limit is zero. Their rectangular bound below 280 follows from the seven-tile result here, with the unrestricted lower limit again zero.
* [Dalfó, Fiol, López and Martínez-Pérez](https://arxiv.org/abs/2007.09643) give the real equal-area layouts. Papers 3 and 9 include independent algebraic checks through eleven tiles. [Abrams and Kenyon](https://arxiv.org/abs/1505.05785) develop the network viewpoint.
* [Lebowitz-Lockard and Tenenbaum](https://tenenb.perso.math.cnrs.fr/PPP/Mondrian.pdf) establish upper density below one for perfect sides. The natural-density and positive-spread arguments in the present notes are distinct. The only input about the Erdős–Hooley function used in the final gap argument is [Koukoulopoulos and Tao, Theorem 1](https://arxiv.org/abs/2306.08615).
* [Vaughan’s exponential sum bound as stated by Srivastav, equation (1.1)](https://arxiv.org/pdf/2505.07803#page=2) supplies the prime counting estimate for eleven tiles.
* [Pila, Theorem A](https://www.numdam.org/article/AST_1995__228__183_0.pdf) supplies uniform integral point estimates in Papers 8 and 22.
* [Pegg’s question and later answers](https://math.stackexchange.com/questions/2041189/mondrian-art-problem-upper-bound-for-defect) motivate the finite check, the empirical two-thirds scale and the search that leaves a rectangle or an L-shaped region at each step.
* [PhoenixSmaug’s public catalogue](https://github.com/PhoenixSmaug/mondrian-heuristic/tree/7769a787de67fbca3de56ae885cfe27973261201) supplied 1,857 coordinate records and 78 OEIS grids. [HoustonWeHaveABug’s achievements file](https://github.com/HoustonWeHaveABug/MondrianPuzzle/blob/8d85e62c96a92cdf7f54213c9c235d13ea47f2d4/mondrian_achievements.txt) supplied side 97. The other 1,062 records through 3,000 and all 10,499 additional coordinate lists were found here. Every coordinate list was independently checked. These examples are upper bounds and were selected to certify the inequality, without attempting to gather the best known drawing for every size.

## Perfect tilings

The [perfect tilings project](../perfect/) studies the equal-area question posed in this [MathOverflow discussion](https://mathoverflow.net/questions/220567/tiling-a-square-with-rectangles). The [search](../perfect/search/Minimum.md) uses the reciprocal equations of [Abrams and Kenyon](https://arxiv.org/abs/1505.05785) and graphs generated with [plantri](https://users.cecs.anu.edu.au/~bdm/plantri/). The generator is a separate dependency. The minimality and uniqueness arguments rely on the reduction and the full enumeration. The Lean theorem for every count at least 24 is independent of the search. See [earlier exclusions and context](../perfect/Bounds.md) for related work.

The original problem and the perfect problem share six drawings and the odd-side obstruction. The 24-tile pattern reappears in the spread-one and prime-side constructions. The [paper inputs](../verification/data/) retain their original names. [The checker](../verification/check.py) compares them with the perfect project on every run. Paper 2 gives its own density argument. The [perfect tiling density calculation](../perfect/density/) uses additional exclusions to bound the same limit.

## Inputs and attributions

The [data inventory](../verification/data/README.md) describes every certificate file and identifies the source of imported coordinates. The upstream notices for [mondrian-heuristic](upstream/mondrian-heuristic-LICENSE.txt) and [MondrianPuzzle](upstream/MondrianPuzzle-LICENSE.txt) are reproduced here. Third-party material remains attributed to its original sources.

The [annotated reading list](reading-list.json) gives more references and the specific uses made of them. The bibliography in each paper gives the sources relevant to that argument.
