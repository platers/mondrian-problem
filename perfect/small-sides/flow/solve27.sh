#!/bin/bash
set -euo pipefail
mkdir at27
g++ -O3 -march=native -std=c++17 rare.cpp -o rare
seq 0 14|xargs -P 15 -n 1 bash -c 'set -eo pipefail; echo "3780 27 529200 42" | ./rare 9000000000 "$0" 15 >at27/k27."$0" 2>at27/q."$0"'
cat at27/k27.*
