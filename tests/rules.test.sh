#!/bin/sh
# The pure rules, and the shape of the code.
. "$(dirname "$0")/lib.sh"
. "$root/lib/conversation.sh"
. "$root/lib/surfaces.sh"

while read -r event before wakes after; do
  check "$event from $before, to wake: $wakes" is "$(state_after "$event" "$before" "$wakes")" "${after:-}"
done <<'TABLE'
UserPromptSubmit nothing no asked
UserPromptSubmit answered no asked
UserPromptSubmit paused no asked
Stop asked no answered
Stop asked yes waiting
Stop waiting no answered
Stop failed no answered
Stop paused no paused
Stop paused yes paused
StopFailure asked no failed
StopFailure paused no paused
PostCompact asked no
TABLE

while IFS='|' read -r state runs noted how; do
  check "left, $state, running $runs, note $noted" is "$(left_as "$state" "$runs" "$noted")" "$how"
done <<'TABLE'
paused|yes|yes|paused, with a note
failed|yes|no|stopped by an error
asked|no|no|cut in the middle of a turn
asked|yes|no|
asked|unknown|no|
asked|yes|yes|
waiting|no|no|cut while a task or a scheduled job was to wake it
waiting|yes|no|
waiting|unknown|no|
waiting|yes|yes|went on after its pause
answered|no|yes|went on after its pause
answered|yes|yes|went on after its pause
answered|no|no|
answered|yes|no|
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

# A process that sleeps: its start is the same text whatever the time zone, and none once it ended.
sleep 60 &
check 'the start of a process has no time zone' is "$(TZ=Asia/Tokyo start_of $!)" "$(TZ=America/Lima start_of $!)"
check 'and is said' [ -n "$(start_of $!)" ]
kill $! && wait $! 2>/dev/null
check 'an ended one has none' is "$(start_of $!)" ''
check 'nor has no process' is "$(start_of '')" ''

hooks() { python3 -c 'import json, sys
for event, groups in json.load(open(sys.argv[1]))["hooks"].items():
    for hook in groups[0]["hooks"]: print(event, *hook["args"], hook["timeout"])' "$root/hooks/hooks.json"; }
check 'every event is asked for, and none can hold a conversation' is "$(hooks)" "$(
  for event in SessionStart UserPromptSubmit Stop StopFailure PreCompact PostCompact; do echo "$event hook $event 10"; done
)"
for act in 'read *' 'take *'; do
  check "continue may run: $act" grep -qF ", Bash(ligamen $act)" "$root/skills/continue/SKILL.md"
done
check 'pause may run' grep -qF 'allowed-tools: Bash(ligamen pause *)' "$root/skills/pause/SKILL.md"

check 'only the repository knows where things are' is "$(cd "$root" && grep -l STORE bin/* lib/*)" lib/store.sh
done_testing
