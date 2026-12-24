#!/bin/bash
# Checks the Sagittarius given (version 0.9.15 or later) and writes its full path in .sagittarius , where the scripts of the
# parsers , of the tests and of the examples find it (make does it) : tools/find-sagittarius.sh sagittarius
D=$(cd "$(dirname "$0")/.." && pwd)
P=$(command -v "$1") || { echo "$1 not found ; give the path of Sagittarius : make SAGITTARIUS=/path/to/sagittarius" >&2; exit 1; }
V=$("$P" --version < /dev/null 2> /dev/null | sed -n 's/.*version \([0-9][0-9.]*\).*/\1/p')
if [ -z "$V" ] || ! printf '0.9.15\n%s\n' "$V" | sort -V -C; then
  echo "Scheme+ for Sagittarius needs Sagittarius 0.9.15 or later : $P gives the version '$V'" >&2
  exit 1
fi
P=$(cd "$(dirname "$P")" && pwd)/$(basename "$P")
[ "$(cat "$D/.sagittarius" 2> /dev/null)" = "$P" ] || echo "$P" > "$D/.sagittarius"
