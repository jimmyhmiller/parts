#!/bin/sh
# Builds what is in src and runs it: ./run.sh ARGS…
# The player, which exported programs are linked with, is built beside it.
cd "$(dirname "$0")" && mkdir -p build || exit 1
coil build ${O:--O1} src/player.coil --emit obj -o build/player.o & player=$!
coil build ${O:--O1} src/main.coil -o build/parts; main=$?
wait $player && [ $main = 0 ] && exec build/parts "$@"
