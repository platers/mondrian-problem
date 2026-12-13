#!/bin/bash
# After generating z5todo, bloom14 and the previous lists.
set -euo pipefail
for src in multi quickmod screen;do
 g++ -std=c++17 -O3 -march=native -I.. -I../../blocks "$src.cpp" -o "$src"
done
mkdir -p z5run
head -60000 z5todo >prefix60
for j in 0 1 2;do
 ./multi 1100000 "$j" 3 <prefix60 >"z5run/left-$j" 2>"z5run/run-$j"
done
./screen <z5todo >final-z5todo 2>counts-z
diff -u expected-z5todo counts-z
python3 -B recoverzero.py >checkpoint
diff -u prefix-check.txt checkpoint
bash quickrun.sh
