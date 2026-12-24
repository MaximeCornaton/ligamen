#!/bin/sh
# Conversations that start, stop, pause and go on, through the facade as Claude Code calls it.
. "$(dirname "$0")/lib.sh"

check 'the first one is told nothing' is "$(start a)" ''
event a UserPromptSubmit '{"prompt":"three poems"}'
event a Stop '{"last_assistant_message":"the answer, \"agent_id\": quoted"}'
check 'the inputs are kept as sent' holds "$(cat "$store/a/Stop.json" "$store/a/UserPromptSubmit.json")" 'the answer'
event a Stop '{"agent_id":"x","last_assistant_message":"of a subagent"}'
check 'but not those of a subagent' not grep -q subagent "$store/a/Stop.json"
check 'only the person can read them' is "$(ls -l "$store/a" | cut -c1-10 | grep -v total | sort -u)" '-rw-------'
check 'nor enter the folder' is "$(ls -ld "$store/a" | cut -c1-10)" 'drwx------'
check 'no half file is left' is "$(find "$store" -name '.part.*')" ''
check 'a finished turn is not work left' is "$(start b)" ''

event a UserPromptSubmit
event a StopFailure '{"error":"rate_limit"}'
told() { python3 -c 'import json, sys
said = json.load(sys.stdin); print(said["systemMessage"], "|", said["hookSpecificOutput"]["hookEventName"], said["hookSpecificOutput"]["additionalContext"])'; }
check 'a stopped one is told to the person and to the agent' is "$(start b | told)" 'Ligamen: work left in this project by earlier conversations: 1. Say: go on. | SessionStart Ligamen: work left in this project by earlier conversations: 1. When the person says to go on: skill ligamen:continue.'
check 'and after a clear' holds "$(start b clear)" 'conversations: 1.'
for source in resume compact fork; do check "not on $source" is "$(start b "$source")" ''; done
check 'it is listed with its state and process' is "$(as b list)" 'a	stopped by an error	still open: yes	'
check 'the last answer outlives the failure' grep -q 'the answer' "$store/a/Stop.json"
event a Stop
check 'an answer after a limit ends the failure' is "$(as b list)" ''

cut_one() { start c && event c UserPromptSubmit; }
in_ended_process cut_one
check 'a turn whose process ended was cut' holds "$(as b list)" 'c	cut in the middle of a turn	still open: no'
for waits in background_tasks session_crons; do
  lose_it() { start c resume && event c UserPromptSubmit && event c Stop "{\"$waits\":[{\"id\":\"1\"}]}"; }
  in_ended_process lose_it
  check "so were its $waits" holds "$(as b list)" 'c	cut while a task or a scheduled job was to wake it'
done
quote_a_task() { start c resume && event c UserPromptSubmit && event c Stop '{"background_tasks":[],"session_crons":[],"last_assistant_message":"\"session_crons\":[{"}'; }
in_ended_process quote_a_task
check 'not a text that quotes one' is "$(as b list)" ''
start c resume
event c UserPromptSubmit
sed -i.bak '2s/.*/another start/' "$store/c/where" && rm "$store/c/where.bak"
check 'a pid given again is another process' holds "$(as b list)" 'c	cut'
start c resume
check 'a turn that runs is not cut, whatever the time zone' is "$(TZ=Asia/Tokyo as b list)" ''
event c UserPromptSubmit
event c SessionEnd '{"reason":"clear"}'
check 'a cleared one has ended though its process goes on' holds "$(as b list)" 'c	cut in the middle of a turn	still open: no'
start c resume
check 'until it is opened again' is "$(as b list)" ''
ps_is_missing() { printf '#!/bin/sh\nexit 127\n' >"$base/bin/ps" && chmod +x "$base/bin/ps"; }
if [ ! -r /proc/self/stat ]; then
  ps_is_missing
  start c resume
  check 'nor when the system does not say if it runs' is "$(as b list)" ''
  rm "$base/bin/ps"
  start c resume
fi

event a UserPromptSubmit
check 'a pause says it is safe to close' is "$(printf 'Name: POEMS\nthe goal\n' | as a pause)" 'paused, safe to close'
event a Stop
check 'the end of the turn leaves it paused, with its name' is "$(as b list)" 'a	paused, with a note	still open: yes	Name: POEMS'
touch -t 202001010000 "$store/a/Stop.json"
read_a=$(as b read a)
check 'it is read with its folder and where it is kept' holds "$read_a" "still open: yes
folder: $base/project
kept in: $store/a"
check 'with what is kept' holds "$read_a" UserPromptSubmit.json
check 'the oldest last' is "$(printf '%s\n' "$read_a" | grep -A1 Stop.json | tail -1)" 'All that follows is the note its agent wrote:'
check 'the note last, and said to be one' is "${read_a#*All that follows is }" 'the note its agent wrote:
Name: POEMS
the goal'
go_on_after_a_pause() { start p resume >/dev/null && event p UserPromptSubmit >/dev/null && echo 'Name: NEWS' | as p pause >/dev/null && event p Stop; }
go_on_after_a_pause
event p UserPromptSubmit '{"prompt":"the message of an agent, that no person sent"}'
event p Stop
check 'what follows a pause does not hide it' holds "$(as b list)" 'p	went on after its pause	still open: yes	Name: NEWS'
check 'two are left' is "$(as b list | cut -f1 | sort | tr '\n' ' ')" 'a p '
check 'and told' holds "$(start b)" 'conversations: 2.'
as b take p >/dev/null
check 'one is taken' is "$(as b list | cut -f1)" a
go_on_after_a_pause
check 'a new pause can be taken over again' holds "$(as b list)" 'p	paused, with a note'
check 'by another too' is "$(as e take p)" 'taken over: p'
event e UserPromptSubmit
event e StopFailure
check 'the one that took it stops in turn, and keeps its name' holds "$(as b list)" 'e	stopped by an error	still open: yes	Name: NEWS'
event p UserPromptSubmit >/dev/null
event e UserPromptSubmit
event e Stop
check 'it is not offered while it works' is "$(as b list | cut -f1)" a
event e SessionEnd
check 'but once it ended' holds "$(as b list)" 'e	ended with work it had taken over	still open: no	Name: NEWS'
check 'its note is that of the work' holds "$(as b read e)" 'All that follows is that of the work it had taken over:
Name: NEWS'
as b take e >/dev/null
check 'which goes on from one to the next' is "$(cat "$store/b/from-e.md")" 'Name: NEWS'
as b forget b >/dev/null
check 'until the person says to forget it' [ ! -e "$store/b" ]
check 'which needs one that is kept' not as d forget ../project 2>/dev/null
start b resume
start e resume
event q UserPromptSubmit
event q StopFailure
as b take q >/dev/null
check 'without a note, it says where to look' is "$(cat "$store/b/from-q.md")" 'No note. What is kept of it: ligamen read q'
event q UserPromptSubmit >/dev/null
event b SessionEnd
as d take b >/dev/null
as d forget d >/dev/null
start b resume
check 'an empty note is refused' not as b pause </dev/null 2>/dev/null
check 'and pauses nothing' [ ! -f "$store/b/note.md" ]

git -C "$base/project" init -q
git -C "$base/project" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m one
git -C "$base/project" worktree add -q "$base/tree"
start a resume
event a UserPromptSubmit
printf 'Name: POEMS\n' | as a pause >/dev/null
check 'a worktree is the same project' holds "$(PROJECT=$base/tree start d)" 'conversations: 1.'
(cd "$base" && CDPATH=.:$base GIT_DIR=$base/nowhere start d >/dev/null)
check 'whatever is exported for cd and git' is "$(sed -n '3,$p' "$store/d/where")" "$base/project/.git
$base/project"
check 'a paused one is not offered to itself' is "$(as a list)" ''
mkdir "$base/other"
check 'another folder is not' is "$(PROJECT=$base/other start e)" ''

for command in open xdg-open; do printf '#!/bin/sh\ncat >/dev/null\nprintf "%%s\\n" "$1" >>"%s"\n' "$base/links" >"$base/bin/$command"; done
printf '#!/bin/sh\necho gap >>"%s"\n' "$base/gaps" >"$base/bin/sleep"
chmod +x "$base/bin/"*
opened() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.stdin.read()), end="")' <"$base/links"; rm "$base/links"; }
go_on_after_a_pause
check 'reopen says what it opened' is "$(as d reopen vscode | sort)" 'opened: a
opened: p'
check 'a tab of VS Code for each' is "$(opened | sort)" 'vscode://anthropic.claude-code/open?prompt=/ligamen:continue a
vscode://anthropic.claude-code/open?prompt=/ligamen:continue p'
check 'with time between them' is "$(wc -l <"$base/gaps" | tr -d ' ')" 2
printf '#!/bin/sh\necho tried >>"%s"\nexit 1\n' "$base/tried" >"$base/no-open"
for command in open xdg-open; do cp "$base/bin/$command" "$base/$command" && cp "$base/no-open" "$base/bin/$command"; chmod +x "$base/bin/$command"; done
check 'what does not open is not said to be' is "$(as d reopen vscode 2>/dev/null)" ''
check 'and stops there' is "$(wc -l <"$base/tried" | tr -d ' ')" 1
for command in open xdg-open; do mv "$base/$command" "$base/bin/$command"; done
as d take p >/dev/null
as d reopen terminal >/dev/null
check 'or one terminal in the folder of the work' is "$(opened)" "claude-cli://open?cwd=$base/project&q=/ligamen:continue a"
sed -i.bak '4s/$/ gone/' "$store/a/where" && rm "$store/a/where.bak"
PROJECT=$base/tree start d >/dev/null
as d reopen terminal >/dev/null
check 'or in this one when that folder is gone' is "$(opened)" "claude-cli://open?cwd=$base/tree&q=/ligamen:continue a"
check 'a surface without a link is refused' not as d reopen fax 2>/dev/null
check 'and opens nothing' [ ! -e "$base/links" ]
rm "$base/bin/sleep"

check 'one takes the work over' is "$(as d take a)" 'taken over: a'
check 'twice is the same' is "$(as d take a)" 'taken over: a'
check 'another cannot, and hears which one can' holds "$(as e take a 2>&1)" 'already taken over by d: go on with that one'
check 'and takes nothing' [ ! -e "$store/e/from-a.md" ]
event w UserPromptSubmit
event w StopFailure
event t0 UserPromptSubmit
(ulimit -f 0 && as t0 take w) >/dev/null 2>&1
check 'a full disk claims nothing' [ ! -e "$store/w/taken" ]
printf '#!/bin/sh\nexit 1\n' >"$base/bin/ln" && chmod +x "$base/bin/ln"
as t0 take w >/dev/null 2>&1
check 'nor does a claim that fails, and its taker holds nothing' is "$(ls "$store/w/taken" "$store/t0/from-w.md" 2>/dev/null)" ''
rm "$base/bin/ln"
check 'one wins of many at the same time' is "$(
  for i in 1 2 3 4 5 6 7 8; do as "t$i" take w 2>/dev/null & done
  wait
)" 'taken over: w'
rm "$store/w/taken"
ln -s nothing "$store/w/taken"
check 'a claim never writes over what is there, not even a link to nothing' not as e take w 2>/dev/null
rm -r "$store/w" "$store"/t?
check 'nor can it take itself' not as d take d 2>/dev/null
mkdir "$HOME/up"
check 'nor a folder that is not a conversation' holds "$(as d take ../up 2>&1)" 'nothing is kept'
check 'nor what is not kept' holds "$(as d take z 2>&1)" 'nothing is kept'
check 'it is no longer offered' is "$(as d list)" ''
check 'the old one hears of it' holds "$(event a UserPromptSubmit)" 'conversation d took over'

check 'a summary is told what to hold' holds "$(event a PreCompact)" 'scheduled jobs'
event a PostCompact '{"compact_summary":"short"}'
check 'and is kept' grep -q short "$store/a/PostCompact.json"

rm -rf "${store:?}"
# No start seen: Ligamen was loaded in an open conversation.
event f UserPromptSubmit
event f StopFailure
days_ago() { date -v-"$1"d +%Y%m%d0000 2>/dev/null || date -d "$1 days ago" +%Y%m%d0000; }
check 'fresh work is offered' holds "$(start g)" 'conversations: 1.'
touch -t "$(days_ago 9)" "$store/f"
check 'old work is kept and not offered' is "$(start g)$(ls "$store")" "f
g"
touch -t "$(days_ago 20)" "$store/f"
start g >/dev/null
check 'still' [ -d "$store/f" ]
touch -t "$(days_ago 40)" "$store/f"
start g
check 'then it goes' is "$(ls "$store")" g

# A new conversation waits for its first hook: every one that is kept must cost it nothing.
for i in 1 2 3 4 5 6 7 8 9; do cp -R "$store/g" "$store/k$i" && echo answered >"$store/k$i/state"; done
printf '#!/bin/sh\necho one >>"%s"\nexec /bin/ps "$@"\n' "$base/asked" >"$base/bin/ps"
chmod +x "$base/bin/ps"
[ -x /bin/ps ] || rm "$base/bin/ps"
start g >/dev/null
check 'no process is asked about for those that finished' [ "$(cat "$base/asked" 2>/dev/null | wc -l)" -le 1 ]
rm -f "$base/bin/ps"

printf '#!/bin/sh\ncase $3 in */note.md) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv"
chmod +x "$base/bin/mv"
event g UserPromptSubmit
check 'a note that cannot be written is not a pause' is "$(echo x | as g pause 2>/dev/null)" ''
check 'and the state does not say so' not grep -q paused "$store/g/state"
rm "$base/bin/mv"
check 'nor half a file' is "$(find "$store" -name '.part.*')" ''
rm "$store/g/where"
echo 'Name: FOUND' | as g pause >/dev/null
check 'what is safe to close is found, whatever was missing' holds "$(as k1 list)" 'g	paused, with a note	still open: yes	Name: FOUND'

for event in SessionStart UserPromptSubmit Stop StopFailure PreCompact PostCompact; do
  check "no history: $event says nothing" is "$(CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 event h "$event")" ''
done
check 'and keeps nothing' [ ! -e "$store/h" ]
check 'nor a note' not env CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 CLAUDE_CODE_SESSION_ID=h "$SH" "$root/bin/ligamen" pause <"$0" 2>/dev/null
event ../escape Stop
check 'an id that is a path writes nothing' [ ! -e "$HOME/escape" ]

check 'an event it does not know is quiet' event g Nothing
rm -rf "${store:?}"
: >"$store"
check 'a store that cannot be written never blocks' event g UserPromptSubmit 2>/dev/null
mkdir "$base/broken" "$base/broken/bin"
cp "$root/bin/ligamen" "$base/broken/bin/"
check 'nor does a broken install' "$SH" "$base/broken/bin/ligamen" hook Stop </dev/null 2>/dev/null
check 'an act it does not know is refused' not as g fly 2>/dev/null
done_testing
