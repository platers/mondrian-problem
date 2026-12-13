#!/bin/bash
# Requires mask files, bothlist and bloom14 from balanced.sh.
set -euo pipefail
for src in thirtymix front screen phase;do
 g++ -std=c++17 -O3 -march=native -I.. -I../../blocks "$src.cpp" -o "$src"
done
./thirtymix 5 <bothlist 2>mix-counts | ./front 1 0 1 2>mix-lines | ./screen >mix-cases 2>mix-screen
test "$(wc -l <mix-cases)" -eq 949
./phase 1000000 0 1 <mix-cases >mix-hard 2>mix-sweep
test "$(wc -l <mix-hard)" -eq 34
./phase 50000000 0 1 <mix-hard >mix-last 2>mix-final
test ! -s mix-last
{
 tail -1 mix-counts |sed 's/ cpu .*//'
 for f in mix-lines mix-sweep mix-final;do tail -1 "$f" |cut -d' ' -f1-8;done
 cat mix-screen
} >mix-results
diff -u five.txt mix-results
