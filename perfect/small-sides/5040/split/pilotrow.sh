#!/bin/bash
set -euo pipefail
head -1000 small-5/list-0 >pilotinput
./fast 250000 0 1 <pilotinput >first-pilot
REVERSE=1 ./fast 250000 0 1 <first-pilot >second-pilot
test "$(wc -l <first-pilot)" -eq 45
test ! -s second-pilot
sha256sum first-pilot
