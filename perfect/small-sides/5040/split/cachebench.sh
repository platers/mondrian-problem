#!/bin/bash
set -euo pipefail
mkdir -p cachebench
for a in fast cache cachetest;do
  c++ -std=c++17 -O3 -march=native "$a.cpp" -o "cachebench/$a"
done
./cachebench/cachetest
for g in 17 0;do
 for size in 10 5;do
    h=cachebench/$size-$g
    head -500 "small-$size/list-$g" >"$h"
    test "$(wc -l <"$h")" -eq 500
    for a in cache fast;do
       ./cachebench/$a 250000 0 1 <"$h" >"$h-$a" 2>"$h-$a.log"
       echo "$g $size $a" "$(tail -1 "$h-$a.log")"
       REVERSE=1 ./cachebench/$a 250000 0 1 <"$h-$a" >"$h-$a.end" 2>"$h-$a.endlog"
       if test -s "$h-$a.end";then
          ./mods 20000000 0 1 <"$h-$a.end" >"$h-$a.left" 2>"$h-$a.retry"
          test ! -s "$h-$a.left"
       fi
    done
 done
done
echo complete
