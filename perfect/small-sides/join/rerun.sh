#!/bin/bash
# From a scratch directory, with a copy of these sources.
set -euo pipefail
P=$1
S=$2
jobs=${JOBS:-5}
cc=("${CXX:-c++}" -O3 -march=native -std=c++17)
for j in 5 6 7 9 10 11 13 14 15;do
 python3 -B "$S/blocks/graphs.py" "$j" "$P" >"g$j" 2>"types-$j"
done
printf '3 bc,ac,ab\n' >g3
for k in 32 33;do
 n=6720; ps='3 5 7'
 if ((k==33));then n=6930;ps='3 5 7 11';fi
 for p in $ps;do
    sizes="$p $((2*p))";src="$S/blocks/collapsed.cpp"
    if ((p==3));then sizes="3 6";src="$S/blocks/block.cpp";if ((k==33));then src=nine.cpp;sizes='3 6 9';fi;fi
    if ((p==11));then sizes=11;fi
    "${cc[@]}" -DSIDE="$n" -DTILES="$k" -DPRIME="$p" "$src" -o graph
    for j in $sizes;do
       ./graph <"g$j" >"q$n-$k-$j" 2>"gen-$k-$j"
    done
 done
done
"${cc[@]}" -DPRIME=3 -DSIDE=6720 -DTILES=32 nine.cpp -o nine
./nine <g9 >q6720-32-9 2>gen-32-9
"${cc[@]}" -DPRIME=5 -DSIDE=6720 -DTILES=32 fifteen.cpp -o fifteen
./fifteen <g15 >set15 2>log15
sed 's/6601/7561/g;s/6602/7562/g;s/\[105\]/[120]/g;s/n==6300/n%7==0/g' "$S/gap/advance.hpp" >advance.hpp
for name in zip cut sixty geometry geom69;do
 "${cc[@]}" "$name.cpp" -o "$name"
done
./zip 0 1 >all32 2>jlog
./cut <all32 >cut32 2>cutlog
./sixty >all69 2>log69
./geom69 5000000 <all69 >remain69 2>stats69
test ! -s remain69
mkdir check32
split -l 50000 -a 2 cut32 check32/p
printf '%s\n' check32/p??|xargs -P "$jobs" -n1 sh -ec '
 ./geometry 1000000 <"$1" >"$1.out" 2>"$1.log"
 test ! -s "$1.out"
' sub
python3 -B audit.py --raw >result
diff -u expected.txt result
