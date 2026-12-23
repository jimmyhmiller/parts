#!/bin/sh
# Builds what is in src and runs it: ./run.sh ARGS…
# The player, which exported programs are linked with, is built beside it.
cd "$(dirname "$0")" && mkdir -p build || exit 1
# Coil up to December 2026 looks only at .coil files in stogir/ to see whether Stogir's unit is out
# of date (fixed on Coil's branch units-current; this can go once that is installed).
unit=.coil/units/native/stogir/unit.o
backend=$(sed -n 's/^native-backend = { path = "\.\.\/\(.*\)" }/\1/p' stogir/Coil.toml)
[ -d "$backend" ] || { echo "stogir/Coil.toml: there is no backend at '$backend'"; exit 1; }
if [ -f "$unit" ] && [ -n "$(find "$backend" -name .git -prune -o -name .coil -prune -o -type f -newer "$unit" -name '*.*' -print -quit)" ]; then rm -f "$unit"; fi
coil build -o build/parts || exit 1
coil build src/player.coil --emit obj -o build/player.o || exit 1
exec build/parts "$@"
