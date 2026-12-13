#!/bin/bash
set -euo pipefail
for p in cyclecheck mods phase;do
 g++ -std=c++17 -O3 -march=native "$p.cpp" -o "$p"
done
./cyclecheck
for code in mods phase;do
 ./"$code" 600000 0 1 <trial75.txt >"rest-$code" 2>"log-$code"
 tail -1 "log-$code" | cut -d' ' -f1-8
done >new-trial
diff -u trial75-counts.txt new-trial
