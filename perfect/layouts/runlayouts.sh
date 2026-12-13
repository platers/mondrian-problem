set -euo pipefail
for m in $(seq "$1" "$2"); do
 echo "Edges $m" >&2
 for (( v=(m+8)/3; v<=(m+2)/2; v++ )); do
  ./plantri -pa -e$m $v 2>/dev/null
 done | ./layout
done
