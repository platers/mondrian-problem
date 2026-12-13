#!/bin/bash
# Regenerate the 6,840 search in a temporary directory.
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
for j in 5 6 9 10 12;do
 python3 -B "$src/../blocks/graphs.py" "$j" "$pt" >"g$j" 2>"types-$j"
done
for p in 3 5;do
 "${cc[@]}" -DSIDE=6840 -DTILES=38 -DPRIME="$p" "$src/../blocks/collapsed.cpp" -o graph
 sizes=(5 10)
 if ((p==3));then sizes=(3 6 9 12);fi
 for j in "${sizes[@]}";do
    ./graph <"g$j" >"q6840-38-$j" 2>"make-$j"
 done
done
sed -e 's/6601/7561/g' -e 's/6602/7562/g' -e 's/\[105\]/[120]/g' -e 's/n==6300/n%7==0/g' "$src/advance.hpp" >advance.hpp
cp "$src/flex.cpp" .
"${cc[@]}" flex.cpp -o flex
./flex 6840 38 0 1 >actual
diff -u "$src/6840.txt" actual
cat actual
