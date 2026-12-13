#!/bin/bash
set -euo pipefail
for ((i=0;i<31;i++));do
   test -f "sweep15/done-$i"
   test "$(wc -l <"sweep15/out-$i")" = "$(cat "sweep15/done-$i")"
   cat "sweep15/out-$i"
done >left15
./mods 200000000 0 1 <left15 >late15 2>loglate15
python3 -B final15.py >last15
cat last15
