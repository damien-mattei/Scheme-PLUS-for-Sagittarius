#!/bin/bash
# Runs a program of Sagittarius with the libraries of Scheme+ : tools/run-program.sh program.sps [argument ...]
# SAGITTARIUS : the Sagittarius to use (by default the one of make , written in .sagittarius , else sagittarius)
# SAGITTARIUS_LOADPATH : other directories of libraries , separated by : (of Sagittarius)
D=$(cd "$(dirname "$0")/.." && pwd)
exec "${SAGITTARIUS:-$(cat "$D/.sagittarius" 2>/dev/null || echo sagittarius)}" -n -L "$D" "$@" # -n : the procedure main of a program is not called by Sagittarius
