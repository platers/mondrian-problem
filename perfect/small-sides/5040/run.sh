#!/bin/bash
# In a scratch copy of the full distribution, start here. Requires plantri 5.8.
set -euo pipefail
pt=${1:-../../search/plantri}
cc=(g++ -std=c++17 -O3 -march=native -I../blocks)
mkdir -p logs
printf '3 bc,ac,ab\n' >g3
for m in 5 6 7 9 10 14;do
 python3 -B ../blocks/graphs.py "$m" "$pt" >"g$m" 2>"logs/g$m"
done
for k in 28 30 32 35 36 42;do
 for p in 3 5 7;do
   sizes="$p $((p*2))"
   if [[ $p == 3 ]];then sizes="3 6 9";fi
   for m in $sizes;do
     if (( k==42 && m==14 ));then continue;fi
     algo=../blocks/block
     if (( m>7 ));then algo=../blocks/collapsed;fi
     if (( k==30 && p==3 ));then algo=../blocks/collapsed;fi
     if (( k==30 && p==5 ));then algo=widest;fi
     if (( k>=36 && p==3 && m==9 ));then algo=nine;fi
     "${cc[@]}" -DSIDE=5040 -DTILES="$k" -DPRIME="$p" "$algo.cpp" -o masks
     ./masks <g"$m" >"sets$k-$p-$m" 2>"logs/$k-$p-$m"
     expected=$(awk -v key="$k-$p-$m" '$1==key{print $2}' groups.txt)
     test "$(wc -l <"sets$k-$p-$m")" -eq "$expected"
   done
 done
done
for src in boundary joining qmid quick35 core36 new36 forty;do
 "${cc[@]}" "$src.cpp" -o "$src"
done
sed -n '2,3p' inputs.txt | ./boundary 50000000 | sed 's/^/all /' >replay.txt
while read -r mode n k i d rest;do
 case "$k" in
  25|27) continue ;;
  28) cmd=(./joining "$i");;
  30|32) cmd=(./qmid "$i" "$d" "$k");;
  35) cmd=(./quick35 "$i" "$d");;
  36) if (( mode < 2 ));then cmd=(./new36 "$i" "$d" "$mode");else cmd=(./core36 "$i" "$d" "$mode");fi;;
  42) cmd=(./forty "$i" "$d");;
  *) exit 1;;
 esac
 "${cmd[@]}" 2>"logs/run-$k-$mode-$i" | sed "s/^/$mode /" >>replay.txt
done <records.txt
diff -u records.txt replay.txt
