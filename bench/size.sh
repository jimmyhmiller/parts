#!/bin/bash
# How long keys take in programs of about N parts, how long opening does, and how much memory it takes.
#   bench/size.sh N…        with PARTS=FILE another build than build/parts
cd "$(dirname "$0")/.."; p=${PARTS:-build/parts}; t=$(mktemp -d)
for n in "$@"; do
  echo "== $(python3 bench/grow.py $n $t/$n)"
  $p $t/$n speed mark:saved > /dev/null       # so that its files are as the editor writes them
  /usr/bin/time -l $p $t/$n speed key:cmd-k type:play-3 key:enter mark:"finding a part" \
    key:enter 'type:score-3 += 10' key:enter 'type:seen += 1' key:escape mark:"in a function that one other calls" \
    key:cmd-k type:play key:enter mark:"finding play" key:down key:enter 'type:seen += 1' key:escape mark:"in play" \
    key:cmd-k type:Drop-3 key:enter key:enter 'type:weight: number' key:escape mark:"in a shape" \
    key:cmd-k 'type:cell extra' key:enter type:whole key:tab type:5 key:escape mark:"a new cell" key:cmd-p frames:60 mark:"playing" 2> $t/$n.time
  grep -v 'real\|resident\|average\|page\|swaps\|block\|messages\|signals\|context\|instructions\|cycles\|footprint' $t/$n.time
  awk '/real/ {print "  " $1 " s from beginning to end"} /peak memory/ {printf "  %.0f MB at most\n", $1 / 1048576}' $t/$n.time
done
