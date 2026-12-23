#!/bin/bash
# limited.sh SECONDS COMMAND…: a command that may take so long. If it is stopped for that it says so by name, so
# that nobody takes it for a crash. LIMIT=SECONDS in the environment goes before what is written in a check.
limit=${LIMIT:-$1}; shift
timeout "$limit" "$@"; code=$?
[ $code = 124 ] && echo "TIME LIMIT: stopped after $limit s, not a crash; load of the computer$(uptime | sed 's/.*averages*://')"
exit $code
