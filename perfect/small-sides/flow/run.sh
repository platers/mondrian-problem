#!/bin/bash
set -euo pipefail
mkdir valid
for k in 2 3;do g++ -O3 -march=native -std=c++17 flow$k.cpp -o flow$k;done
printf "3600 25 518400 30\n3900 25 608400 28\n" | ./flow2 10000000 >valid/k25
seq 0 29|xargs -P 15 -n 1 bash -c 'set -eo pipefail; echo "3360 28 403200 38" | ./flow3 12000000000 "$0" 30 >valid/k28."$0" 2>valid/log."$0"'
cat valid/k28.*
seq 0 29|xargs -P 15 -n 1 bash -c 'set -eo pipefail; echo "3360 32 352800 39" | ./flow2 5000000000 "$0" 30 >valid/k32."$0" 2>valid/m."$0"'
cat valid/k32.*
cat valid/k25
