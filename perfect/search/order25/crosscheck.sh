#!/bin/bash
set -euo pipefail
export LC_ALL=C
g++ -march=native -O3 -std=c++17 control.cpp -o control
for f in inputs/*.[a-z][a-z][a-z][a-z];do
 case "$f" in *.done|*.stat) continue;; esac
 head -n 100 "$f"
done > sample31
wc -l sample31
sha256sum sample31
./control 31 <sample31 >found31 2>log31
cat log31
test ! -s found31
