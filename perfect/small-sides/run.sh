#!/bin/bash
# From the small-sides directory, with GNU xargs.
set -euo pipefail
c++ -std=c++17 -O3 sizes.cpp -o sizes
base=$(mktemp -d ./recheck.XXXXXX)
python3 -B size.py 3359 > "$base/boards"
while read -r n k a m;do
  case "$n-$k" in
    1680-28|2100-25|2520-24) parts=10 ;;
    2520-28|2520-30) parts=6 ;;
    3120-26) parts=5 ;;
    3150-25) parts=3 ;;
    *) parts=1 ;;
  esac
  for ((i=0; i<parts; i++));do
    echo "$n $k $a $m" > "$base/$n-$k-$i.in"
    echo "$base/$n-$k-$i $i $parts"
  done
done < "$base/boards" |xargs -n3 -P "${1:-4}" bash -c './sizes 3500000000 "$1" "$2" < "$0.in" > "$0.out" 2>"$0.err"'
cat "$base"/*.out |sort -n -k1,1 -k2,2 -k3,3 > "$base/recheck.txt"
python3 -B audit.py "$base/recheck.txt"
diff results.txt "$base/recheck.txt"
