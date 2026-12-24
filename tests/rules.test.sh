#!/bin/sh
# The pure rules, and the shape of the code.
. "$(dirname "$0")/lib.sh"
. "$root/lib/conversation.sh"
. "$root/lib/surfaces.sh"

while read -r event wakes after; do
  check "$event, to wake: $wakes" is "$(state_after "$event" "$wakes")" "${after:-}"
done <<'TABLE'
UserPromptSubmit no asked
UserPromptSubmit yes asked
Stop no answered
Stop yes waiting
StopFailure no failed
StopFailure yes failed
PostCompact no
TABLE

while IFS='|' read -r state runs promise how; do
  left_as "$state" "$runs" "$promise"
  check "left, $state, running $runs, promise $promise" is "$HOW" "$how"
done <<'TABLE'
failed|yes|none|stopped by an error
failed|no|none|stopped by an error
failed|yes|note|stopped by an error
failed|yes|taken|stopped by an error
asked|yes|none|
asked|no|none|cut in the middle of a turn
asked|yes|note|paused
asked|no|note|cut in the middle of a turn
asked|yes|taken|
asked|no|taken|cut in the middle of a turn
waiting|yes|none|
waiting|no|none|cut while a task or a scheduled job was to wake it
waiting|yes|note|paused
waiting|no|note|cut while a task or a scheduled job was to wake it
waiting|yes|taken|
waiting|no|taken|cut while a task or a scheduled job was to wake it
answered|yes|none|
answered|no|none|
answered|yes|note|paused
answered|no|note|paused
answered|yes|taken|
answered|no|taken|ended with work it had taken over
|yes|none|
|no|none|
|no|note|paused
|yes|taken|
|no|taken|ended with work it had taken over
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
check 'nor has what is not a process' is "$(start_of none)" ''
check 'that of any process is said' [ -n "$(start_of 1)" ]
check 'two processes have two starts' [ "$(start_of 1)" != "$(start_of $$)" ]

hooks() { python3 -c 'import json, sys
for event, groups in json.load(open(sys.argv[1]))["hooks"].items():
    for hook in groups[0]["hooks"]: print(event, *hook["args"], hook.get("timeout"), hook["command"], sorted(hook))' "$root/hooks/hooks.json"; }
check 'every event is asked for, and none can hold a conversation' is "$(hooks)" "$(
  for event in 'SessionStart 10' 'SessionEnd None' 'UserPromptSubmit 10' 'Stop 10' 'StopFailure 10' 'PreCompact 10' 'PostCompact 10'; do
    case $event in (*None) keys="'args', 'command', 'type'" ;; (*) keys="'args', 'command', 'timeout', 'type'" ;; esac
    echo "${event% *} hook $event \${CLAUDE_PLUGIN_ROOT}/bin/ligamen [$keys]"
  done
)"
for act in 'read *' 'take *'; do
  check "continue may run: $act" grep -qF ", Bash(ligamen $act)" "$root/skills/continue/SKILL.md"
done
check 'nothing of a note is run' grep -qF "ligamen pause <<'END_OF_LIGAMEN_NOTE'" "$root/skills/pause/SKILL.md"
check 'pause may run' grep -qF 'allowed-tools: Bash(ligamen pause *)' "$root/skills/pause/SKILL.md"
for skill in continue pause; do
  check "$skill may end its own work, and no other" is "$(grep -o 'Bash(ligamen forget[^)]*)' "$root/skills/$skill/SKILL.md")" 'Bash(ligamen forget)'
done

known=$(sed -n 's/^  \(hook .*\))$/\1/p' "$root/bin/ligamen" | tr -d ' ')
for act in $(grep -oh '`ligamen [a-z]*\|Bash(ligamen [a-z]*\|^ *ligamen [a-z]*' "$root"/skills/*/SKILL.md "$root/README.md" | sed 's/.*ligamen //' | sort -u); do
  check "a skill asks for an act that exists: $act" holds "|$known|" "|$act|"
done
check 'only the repository knows where things are' is "$(cd "$root" && grep -l STORE bin/* lib/*)" lib/store.sh
done_testing
