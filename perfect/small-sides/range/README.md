# Searching for a shorter side

A [26-piece tiling](../../solution26.csv) sets an upper bound of 2,402,400 on the least successful side. To improve it, the [classification through 26 pieces](../../search/order26/) forces at least 27 tiles. This computation filters candidate pairs of side and tile count over the interval from 5,040 through 2,402,399.

| Stage | Pairs retained | Distinct sides |
| --- | ---: | ---: |
| [Arithmetic census](census.cpp) | 169,525 | 25,758 |
| [Counts and orientations](prune.cpp) | 161,841 | 20,857 |
| [Additional column test](neutral.cpp) | 160,999 | 20,842 |

These are intermediate lists. Passing the filters gives no tiling. Further [geometric exclusions](../join/) eliminate some of these pairs.

## Replay

Run the following in this directory with Bash, Python 3.11 or newer and a C++17 compiler. The script writes its intermediate files in the temporary directory.

```sh
base=$(cd .. && pwd)
scratch=$(mktemp -d)
cp *.cpp *.py *.txt *.sh "$scratch/"
(cd "$scratch" && bash run.sh "$base")
```

The [driver](run.sh) compares totals and SHA-256 digests with the [recorded results](expected.txt). The [Python cross-check](cross.py) independently generates the first list below side 40,000 and checks that the later filters retain the known 26-tile example. The [summary audit](audit.py) alone reads the stored counts.
