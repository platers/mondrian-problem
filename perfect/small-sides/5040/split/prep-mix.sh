#!/bin/bash
set -euo pipefail
for prog in groups30 front screen phase;do
 g++ -std=c++17 -O3 -march=native "$prog.cpp" -o "$prog"
done
