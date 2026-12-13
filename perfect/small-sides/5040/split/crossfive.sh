#!/bin/bash
set -euo pipefail
for src in loose direct;do
  g++ -std=c++17 -O3 -march=native "$src.cpp" -o "$src"
done
./loose <mix-cases >loose-list 2>loose-trace
test "$(wc -l <loose-list)" -eq 28
./direct <loose-list >direct-list 2>direct-trace
test ! -s direct-list
{ cat loose-trace;cat direct-trace; } >cross-check
diff -u cross-five.txt cross-check
