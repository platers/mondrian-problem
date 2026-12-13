set -euo pipefail
last=$1
for ((r=4;r<=last-24;r++));do
 m=$((r+2))
 for ((v=(m+8)/3;v<=(m+2)/2;v++));do
   ../search/plantri -pa -e$m "$v"
 done
done|./shell "$last"
