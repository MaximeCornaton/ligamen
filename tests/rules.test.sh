#!/bin/sh
# The pure rules, and the shape of the code.
. "$(dirname "$0")/lib.sh"
LIB=$root/lib
. "$LIB/conversation.sh"
. "$LIB/surfaces.sh"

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
failed|unknown|none|stopped by an error
asked|unknown|none|cut, or still at work
asked|unknown|note|paused
asked|unknown|taken|cut, or still at work
waiting|unknown|none|cut, or still at work
waiting|unknown|note|paused
waiting|unknown|taken|cut, or still at work
answered|unknown|none|
answered|unknown|note|paused
answered|unknown|taken|holds work it had taken over, and may still be at it
|unknown|none|
|unknown|note|paused
|unknown|taken|holds work it had taken over, and may still be at it
TABLE

# how_left asks processes only about what is left when no.
for state in failed asked waiting answered ''; do
  for promise in none note taken; do
    left_as "$state" no "$promise"
    [ -z "$HOW" ] || continue
    for runs in yes unknown; do
      left_as "$state" "$runs" "$promise"
      check "nothing is left, $runs, that is not with no: $state, $promise" is "$HOW" ''
    done
  done
done

decoded() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))' "$1"; }
odd="/a & b?#%=é"
check 'a tab of VS Code' is "$(decoded "$(link_on claude vscode '/go 1' "$odd")")" 'vscode://anthropic.claude-code/open?prompt=/go 1'
check 'a terminal, in its folder' is "$(decoded "$(link_on claude terminal '/go 1' "$odd")")" "claude-cli://open?cwd=$odd&q=/go 1"
check 'nothing of a folder reads as a part of the link' is "$(link_on claude terminal x "$odd" | tr -cd '&?#=')" '?=&='
check 'the Codex app, in its folder' is "$(decoded "$(link_on codex app '$go 1' "$odd")")" "codex://threads/new?prompt=\$go 1&path=$odd"
check 'another surface has no link' not link_on claude fax x y
check 'nor that of another agent' not link_on codex vscode x y
check 'nor what is a path' not link_on claude ../claude/terminal x y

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
    echo "${event% *} hook claude $event \${CLAUDE_PLUGIN_ROOT}/bin/ligamen [$keys]"
  done
)"
codex_hooks() { python3 -c 'import json, sys
manifest = json.load(open(sys.argv[1] + "/.codex-plugin/plugin.json"))
print(manifest["name"], manifest["hooks"])
for event, groups in json.load(open(sys.argv[1] + "/" + manifest["hooks"]))["hooks"].items():
    for hook in groups[0]["hooks"]: print(event, hook.get("timeout"), hook["command"], sorted(hook))' "$root"; }
# Codex knows no args, and reads no other hooks file than the one its manifest names.
check 'Codex is asked for its events, each in one line of shell' is "$(codex_hooks)" "$(
  echo 'ligamen ./hooks/codex.json'
  for event in 'SessionStart 10' 'SessionEnd None' 'UserPromptSubmit 10' 'Stop 10'; do
    case $event in (*None) keys="'command', 'type'" ;; (*) keys="'command', 'timeout', 'type'" ;; esac
    echo "$event \"\$PLUGIN_ROOT\"/bin/ligamen hook codex ${event% *} [$keys]"
  done
)"
for skill in "$root"/skills/*/; do
  skill=${skill%/}
  check "${skill##*/} is named, as Codex asks" grep -qx "name: ${skill##*/}" "$skill/SKILL.md"
done

for surface in "$root"/lib/surfaces/*/*.sh; do
  surface=${surface##*/}
  check "the reopen skill offers ${surface%.sh}" grep -qF "\`${surface%.sh}\`" "$root/skills/reopen/SKILL.md"
done
check 'and may ask what to paste' grep -qF 'Bash(ligamen prompts)' "$root/skills/reopen/SKILL.md"

for act in 'read *' 'take *'; do
  check "continue may run: $act" grep -qF ", Bash(ligamen $act)" "$root/skills/continue/SKILL.md"
done
check 'nothing of a note is run' grep -qF "ligamen pause <<'END_OF_LIGAMEN_NOTE'" "$root/skills/pause/SKILL.md"
check 'pause may run' grep -qF 'allowed-tools: Bash(ligamen pause *)' "$root/skills/pause/SKILL.md"
for skill in continue pause; do
  check "$skill may end its own work, and no other" is "$(grep -o 'Bash(ligamen forget[^)]*)' "$root/skills/$skill/SKILL.md")" 'Bash(ligamen forget)'
done

check 'the core names no agent and no software' is "$(cd "$root" && grep -il 'claude\|codex\|vscode' bin/ligamen lib/*.sh)" ''
check 'only the repository knows where things are' is "$(cd "$root" && grep -rl STORE bin lib)" lib/store.sh
done_testing
