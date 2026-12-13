#!/bin/bash
set -euo pipefail
export LC_ALL=C
for t in inputs/*.*;do case "$t" in *.done|*.stat)continue;;esac;head -n 4 "$t";done > random-check
sha256sum random-check
for f in order26 vec26;do
  g++ -march=native -O3 -std=c++17 "$f.cpp" -o "check-$f"
  ./"check-$f" 29 <random-check >"$f".sample 2>"$f".report
  cat "$f".report
done
cmp order26.report vec26.report
cmp order26.sample vec26.sample
sed -e 's/k==26/k==24/g;s/i==s?26:i==t?3:0/i==s?24:i==t?5:0/g' vec26.cpp > known.cpp
g++ -march=native -O3 -std=c++17 known.cpp -o known
echo '13 bcde,aefc,abfd,acge,adhijkfb,bekc,dlh,egm,emlj,eik,ejf,gim,hli' | ./known 29 >known.out
cat known.out
grep -q 'hli 2 5$' known.out
