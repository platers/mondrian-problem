# Certificate inputs

The files here are inputs to the [verification programs](../). [SHA256SUMS](SHA256SUMS) records the exact bytes used, including compressed files.

| File | Contents |
| --- | --- |
| `24.csv`, `26.csv`, `30.csv`, `37.csv`, `39.csv`, `42.csv` | Copies of the [perfect tilings](../../perfect/) under the filenames used by the papers. The checker compares all six. Columns are tile identifier, x, y, width and height. |
| `one.txt`, `one1283.txt` | Four equal-area arms for the two spread-one constructions. |
| `arm142.txt`, `spiral434.json`, `spiral1032.json` | Four arm expressions, scaling parameters and elliptic curve primality certificates. |
| `peg3000.txt.gz` | One drawing per side from 3 through 3,000. Each line has a side, a source tag and one or more quadruples of x, y, width and height. |
| `coordinates.txt.gz` | Same format without source tags, for 3,001 through 13,499. All 10,499 drawings were found in this project. |
| `trees.txt.gz` | Cutting patterns covering seven consecutive intervals. |
| `walls.json.gz` | Wall networks, polynomials, algebraic expressions for wall positions and isolating intervals. |

## Sources for the small boards

The input retains the source of every drawing. The conversion records integer coordinates. The checker reconstructs coverage, distinct unordered shapes and the claimed spread from scratch. These are witnesses for an inequality. A drawing need not be optimal.

| Tag | Number | Origin |
| --- | ---: | --- |
| `local` | 1,062 | Searches performed in this project |
| `known` | 1,857 | [PhoenixSmaug, records/solutions.json](https://github.com/PhoenixSmaug/mondrian-heuristic/blob/7769a787de67fbca3de56ae885cfe27973261201/records/solutions.json) |
| `oeis` | 78 | [OEIS grids imported by PhoenixSmaug](https://github.com/PhoenixSmaug/mondrian-heuristic/blob/7769a787de67fbca3de56ae885cfe27973261201/data/import/oeis_solutions.txt), related to [A276523](https://oeis.org/A276523) |
| `houston` | 1 | [HoustonWeHaveABug, order 97](https://github.com/HoustonWeHaveABug/MondrianPuzzle/blob/8d85e62c96a92cdf7f54213c9c235d13ea47f2d4/mondrian_achievements.txt) |

See the [research credits](../../docs/sources.md) and the upstream notices for [mondrian-heuristic](../../docs/upstream/mondrian-heuristic-LICENSE.txt) and [MondrianPuzzle](../../docs/upstream/MondrianPuzzle-LICENSE.txt). The imported data retain their original provenance.
