#!/bin/bash
# Compare equal budgets on the same two groups. Retain every inconclusive case.
set -euo pipefail
for a in fast next;do
   c++ -std=c++17 -O3 -march=native "$a.cpp" -o "compare-$a"
done
mkdir -p ahead
for size in 10 5;do
    head -1000 "small-$size/list-0" >"ahead/$size"
    test "$(wc -l <"ahead/$size")" -eq 1000
    for a in fast next;do
       "./compare-$a" 250000 0 1 <"ahead/$size" >"ahead/$size-$a" 2>"ahead/$size-$a.log"
       tail -1 "ahead/$size-$a.log"
       REVERSE=1 "./compare-$a" 250000 0 1 <"ahead/$size-$a" >"ahead/$size-$a.end" 2>"ahead/$size-$a.endlog"
       tail -1 "ahead/$size-$a.endlog"
       if test -s "ahead/$size-$a.end";then
          ./mods 20000000 0 1 <"ahead/$size-$a.end" >"ahead/$size-$a.left" 2>"ahead/$size-$a.retry"
          test ! -s "ahead/$size-$a.left"
          tail -1 "ahead/$size-$a.retry"
       fi
    done
done
