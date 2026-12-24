#!/bin/sh
# The pure rules, and the shape of the code.
. "$(dirname "$0")/lib.sh"
. "$root/lib/conversation.sh"
. "$root/lib/surfaces.sh"

while read -r event before after; do
  check "$event from $before" is "$(state_after "$event" "$before")" "${after:-}"
done <<'TABLE'
UserPromptSubmit nothing asked
UserPromptSubmit answered asked
UserPromptSubmit paused asked
Stop asked answered
Stop failed answered
Stop paused paused
StopFailure asked failed
StopFailure paused paused
PostCompact asked
TABLE

while IFS='|' read -r state runs task how; do
  check "left, $state, running $runs, task $task" is "$(left_as "$state" "$runs" "$task")" "$how"
done <<'TABLE'
paused|yes|no|paused, with a note
failed|yes|no|stopped by an error
asked|no|no|cut in the middle of a turn
asked|yes|no|
asked|unknown|no|
answered|no|yes|cut while a background task ran
answered|no|no|
answered|yes|yes|
|no|no|
TABLE

decoded() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))' "$1"; }
odd="/a & b?#%=é"
check 'a tab of VS Code' is "$(decoded "$(link_on vscode '/go 1' "$odd")")" 'vscode://anthropic.claude-code/open?prompt=/go 1'
check 'a terminal, in its folder' is "$(decoded "$(link_on terminal '/go 1' "$odd")")" "claude-cli://open?cwd=$odd&q=/go 1"
check 'nothing of a folder reads as a part of the link' is "$(link_on terminal x "$odd" | tr -cd '&?#=')" '?=&='
check 'another surface has no link' not link_on fax x y

for id in '' '../up' 'a b' 'a/b' '*'; do check "not an id: $id" not is_id "$id"; done
check 'an id' is_id 8c0fbfa5-05bd

check 'only the repository knows where things are' is "$(cd "$root" && grep -l STORE bin/* lib/*)" lib/store.sh
done_testing
