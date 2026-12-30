#!/bin/sh
# What a long time without a word removes.
. "$(dirname "$0")/lib.sh"

afresh
days_ago() { date -v-"$1"d +%Y%m%d0000 2>/dev/null || date -d "$1 days ago" +%Y%m%d0000; }
pause f OLD >/dev/null
touch -t "$(days_ago 29)" "$store/f"
check 'what is kept is offered' is "$(offered)" 'f|paused|Name: OLD'
touch -t "$(days_ago 32)" "$store/f"
start f resume
check 'one that comes back after a long time keeps its note' is "$(offered)" 'f|paused|Name: OLD'
touch -t "$(days_ago 32)" "$store/f"
: >"$store/.part.x.1"
touch -t "$(days_ago 32)" "$store/.part.x.1"
start g
check 'the others go, and what a write that died left' is "$(ls -A "$store")" g

done_testing
