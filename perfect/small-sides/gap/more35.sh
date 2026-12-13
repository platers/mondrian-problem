#!/bin/bash
# Regenerate the 6,930 search for 35 pieces using groups at 3.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
pt=${1:-$src/../../search/plantri}
pt=$(cd "$(dirname "$pt")" && pwd)/$(basename "$pt")
test -x "$pt"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
cd "$d"
cc=("${CXX:-c++}" -O3 -std=c++17 -march=native)
printf '3 bc,ac,ab\n' >g3
for j in 6 9 12;do
 python3 -B "$src/../blocks/graphs.py" "$j" "$pt" >"g$j" 2>"types-$j"
done
"${cc[@]}" -DSIDE=6930 -DTILES=35 -DPRIME=3 "$src/../blocks/collapsed.cpp" -o graph
for j in 3 6 9 12;do
   ./graph <"g$j" >"q6930-35-$j" 2>"make-$j"
done
sed -e 's/6601/7561/g' -e 's/6602/7562/g' -e 's/\[105\]/[120]/g' -e '/fillmask(5,j);/d' -e '/fillmask(7,j);/d' -e '/return good\[5\].count(mask);/d' -e '/return good\[7\].count(mask);/d' "$src/advance.hpp" >advance.hpp
cp "$src/flex.cpp" .
"${cc[@]}" flex.cpp -o flex
./flex 6930 35 0 1 >actual
diff -u "$src/6930.txt" actual
cat actual
