#!/bin/sh
# Compile each independent article. Run from anywhere inside the checkout.
set -eu
cd "$(dirname "$0")/../papers/src"
for article in [0-9][0-9]-*.tex; do
    tectonic --outdir .. "$article"
done
