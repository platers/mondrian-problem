#!/bin/bash
set -euo pipefail
cat ten-sweep/left-? >ten-left
./mods 200000000 0 1 <ten-left >ten-final 2>ten-finallog
python3 -B check10.py >ten-result
diff -u ten-proof.txt ten-result
