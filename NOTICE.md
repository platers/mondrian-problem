# License and credits

The [MIT license](LICENSE) covers all original material in this repository, including code, Lean proofs, papers, figures, data and documentation. The project was developed with OpenAI Codex.

## Imported drawings

The file [peg3000.txt.gz](verification/data/peg3000.txt.gz) combines original drawings with imported ones. Each row starts with the side length and a source tag. Imported material retains its upstream terms.

| Tag | Rows | Source |
| --- | ---: | --- |
| `local` | 1,062 | Original searches in this project |
| `known` | 1,857 | Mia Muessig and Thomas Garrison, [coordinate catalogue](https://github.com/PhoenixSmaug/mondrian-heuristic/blob/7769a787de67fbca3de56ae885cfe27973261201/records/solutions.json) · [MIT notice](docs/upstream/mondrian-heuristic-LICENSE.txt) |
| `oeis` | 78 | [A276523](https://oeis.org/A276523) grids via the [catalogue’s OEIS import](https://github.com/PhoenixSmaug/mondrian-heuristic/blob/7769a787de67fbca3de56ae885cfe27973261201/data/import/oeis_solutions.txt), converted to coordinates |
| `houston` | 1 | [MondrianPuzzle, order 97](https://github.com/HoustonWeHaveABug/MondrianPuzzle/blob/8d85e62c96a92cdf7f54213c9c235d13ea47f2d4/mondrian_achievements.txt) · [GPLv3 notice](docs/upstream/MondrianPuzzle-LICENSE.txt) |

The [24-tile construction](README.md) and its [coordinates](perfect/solution24.csv) are original to this project. They use none of the imported drawings.

## Citing the work

Please identify the [repository](https://github.com/platers/mondrian-problem), the commit you used and the relevant theorem, file or [paper number](papers/). On GitHub, press `y` on a file page to get a permanent link to that revision. See [sources and credits](docs/sources.md) for the mathematical background.
