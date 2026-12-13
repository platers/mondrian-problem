#!/bin/bash
# Run in a scratch directory with a copy of the join sources.
set -euo pipefail
P=$1
S=$2
cc=("${CXX:-c++}" -std=c++17 -O3 -march=native)
sed 's/6601/7561/g' "$S/gap/upto.hpp" >upto.hpp
sed 's/s.n==5880?7:11/s.n==7020?13:17/;s/1000000000/100000000000LL/' "$S/gap/outside.cpp" >outside.cpp
sed 's/5801/7561/g;s/5802/7562/g;s/\[82\]/[120]/g;s/100000000==/10000000==/' "$S/5040/split/phase.hpp" >broad.hpp
sed 's/phase.hpp/broad.hpp/' "$S/gap/faster.cpp" >m39.cpp
sed '/^check(/d' "$S/gap/forced.py" >check7020.py
echo "check(7020,27,13,'masks13-27')" >>check7020.py
sed 's/6601/7561/g;s/6602/7562/g;s/\[105\]/[120]/g;s/n==6300/n%7==0/g' "$S/gap/advance.hpp" >advance.hpp
sed 's/<=15/<=17/' "$S/blocks/graphs.py" >graphs17.py
sed 's/\[16\]/[18]/g;s/\[15\]/[18]/g;s/t>14/t>17/;s/n<=14/n<=17/' "$S/blocks/collapsed.cpp" >big17.cpp
python3 -B graphs17.py 17 "$P" >g17 2>types-17
test "$(wc -l <g17|tr -d ' ')" = 922222
"${cc[@]}" -DSIDE=7140 -DTILES=34 -DPRIME=17 big17.cpp -o B34
./B34 <g17 >b17-34 2>log17-34
for j in 5 6 7 9 10 13 14;do
 python3 -B "$S/blocks/graphs.py" "$j" "$P" >"g$j" 2>"types-$j"
done
printf '3 bc,ac,ab\n' >g3
for p in 7 5 3;do
 src="$S/blocks/collapsed.cpp"
 case $p in
  7) sizes="7 14";;
  5) sizes="5 10";;
  3) src=nine.cpp;sizes="3 6 9";;
 esac
 "${cc[@]}" -DPRIME="$p" -DSIDE=7140 -DTILES=34 "$src" -o graph
 for j in $sizes;do
    ./graph <"g$j" >"q7140-34-$j" 2>"logx-$j"
 done
done
"${cc[@]}" pair17.cpp -o duo
./duo <b17-34 >all71 2>log71
test ! -s all71
"${cc[@]}" outside.cpp -o outside
./outside 7200 30 >s7200 2>l7200
./outside 7140 35 >s7140a 2>l7140a
for k in 27 39;do
 "${cc[@]}" -DSIDE=7020 -DTILES="$k" -DPRIME=13 "$S/blocks/block.cpp" -o b13
 ./b13 <g13 >masks13-$k 2>log13-$k
done
PYTHONPATH="$S" python3 -B check7020.py >sub27
./outside 7020 27 13 <sub27 >s7020a 2>l7020a
"${cc[@]}" -DSIDE=7020 -DTILES=39 -DPRIME=13 m39.cpp -o solver39
./solver39 <masks13-39 >s7020b 2>l7020b
cat s7020a s7020b log71 s7140a s7200 >result-later
diff -u later.txt result-later
cat result-later
