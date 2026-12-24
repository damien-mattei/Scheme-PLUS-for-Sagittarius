#!/bin/bash
# Loads each library of Scheme+ alone in Sagittarius : tools/check-libraries.sh (make does it : Sagittarius compiles the libraries
# at the first load and keeps them in its cache , ~/.sagittarius or $SAGITTARIUS_CACHE_DIR)
# SAGITTARIUS : the Sagittarius to use (by default the one of make , written in .sagittarius , else sagittarius)
D=$(cd "$(dirname "$0")/.." && pwd); cd "$D" || exit 1
export SAGITTARIUS=${SAGITTARIUS:-$(cat .sagittarius 2>/dev/null || echo sagittarius)}
T=$(mktemp -d) || exit 1
one() { # directory , library name
  p=$1/$(echo "$2" | tr ' /()' '____').scm
  echo "(import (only (rnrs) display) (prefix $2 loaded:)) (display \"LOADED\")" > "$p"
  "$SAGITTARIUS" -L . "$p" < /dev/null > "$p.out" 2>&1
  grep -q '^LOADED' "$p.out" || { echo "$2 : NOT LOADED"; head -${LINES_SHOWN:-12} "$p.out"; }; }
export -f one
"$SAGITTARIUS" -L . -e '(import (Scheme+))' -e '(exit 0)' < /dev/null > /dev/null 2>&1 # the cache first , by one process
names=$(sed -n 's/^(library *\(([^()]*)\).*/\1/p' Scheme+/*.sls Scheme+.sls SRFI-105/*.sls SRFI-110/*.sls)
echo "$names" | tr '\n' '\0' | xargs -0 -P 8 -I{} bash -c 'one "$0" "$1"' "$T" {} > "$T/report"
cat "$T/report"; n=$(grep -c 'NOT LOADED' "$T/report")
echo "$(echo "$names" | wc -l) libraries , $n not loaded"; [ "$n" = 0 ]
