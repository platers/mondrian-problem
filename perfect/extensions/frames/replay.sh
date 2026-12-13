#!/bin/bash
# Run in a scratch copy of this directory. plantri 5.8, C++17, GMP and Python 3.10+.
set -euo pipefail
P=${PLANTRI:-../../search/plantri}
J=${JOBS:-4}
C=${CXX:-c++}
"$C" -O3 -std=c++17 weighted.cpp -o ring
"$C" -O3 -std=c++17 -DSMALL_BLOCK weighted.cpp -o more
"$C" -O3 -std=c++17 ${CPPFLAGS:-} exact.cpp ${LDFLAGS:-} -o exact -lgmpxx -lgmp
make_graphs(){
    for m in "$@";do
      for ((v=(m+8)/3;v<=(m+2)/2;v++));do
          "$P" -pa -e"$m" "$v"
      done
    done
}
test ! -e larger && test ! -e last || { echo "Use a fresh scratch copy"; exit 1; }
mkdir larger last
make_graphs {6..17} >g1
make_graphs 17 18 19 >g41
make_graphs 20 >g42
./ring 42 <g1 >new 2>g1.log
./exact <new >checked 2>checklog
split -l 1500 -a 2 g41 larger/g
split -l 700 -a 2 g42 last/g
printf '%s\n' larger/g?? | xargs -n1 -P"$J" sh -ec '
  ./more 42 <"$1" >"$1.new" 2>"$1.log"
  for k in 41 42;do
    grep " $k$" "$1.new" >"$1-$k"
    ./exact <"$1-$k" >"$1.${k}out" 2>"$1.${k}sum"
  done
' sh
printf '%s\n' last/g?? | xargs -n1 -P"$J" sh -ec '
  ./more 42 <"$1" >"$1.new" 2>"$1.log"
  ./exact <"$1.new" >"$1.out" 2>"$1.summary"
' sh
python3 -B ledger.py --raw >regenerated.txt
diff ledger.txt regenerated.txt
python3 -B verify.py
