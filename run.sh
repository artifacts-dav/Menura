#!/bin/sh
# Builds Menura if needed and opens it.
#
#   ./run.sh            opens the player
#   ./run.sh --build    rebuilds before opening it
set -eu
root=$(cd "$(dirname "$0")" && pwd)
if [ "${1:-}" = --build ] || [ ! -x "$root/bin/menura" ]; then
    [ "${1:-}" = --build ] && shift
    "$root/tools/blood.sh" build -o bin/menura
fi
LD_LIBRARY_PATH="$root/bin${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" exec "$root/bin/menura" "$@"
