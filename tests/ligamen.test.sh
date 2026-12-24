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
check 'a stopped one is told to a new one' holds "$(start b)" '1 conversation(s)'
check 'and after a clear' holds "$(start b clear)" '1 conversation(s)'
for source in resume compact fork; do check "not on $source" is "$(start b "$source")" ''; done
check 'it is listed with its state and process' is "$(as b list)" 'a	stopped by an error	still open: yes	'
check 'the last answer outlives the failure' grep -q 'the answer' "$store/a/Stop.json"
event a Stop
check 'an answer after a limit ends the failure' is "$(as b list)" ''

cut_one() { start c && event c UserPromptSubmit; }
in_ended_process cut_one
check 'a turn whose process ended was cut' holds "$(as b list)" 'c	cut in the middle of a turn	still open: no'
lose_a_task() { start c resume && event c UserPromptSubmit && event c Stop '{"background_tasks":[{"status":"running"}]}'; }
in_ended_process lose_a_task
check 'so was a background task' holds "$(as b list)" 'c	cut while a background task ran'
quote_a_task() { start c resume && event c UserPromptSubmit && event c Stop '{"last_assistant_message":"\"status\":\"running\""}'; }
in_ended_process quote_a_task
check 'not a text that quotes one' is "$(as b list)" ''
start c resume
event c UserPromptSubmit
sed -i.bak '4s/.*/another start/' "$store/c/where" && rm "$store/c/where.bak"
check 'a pid given again is another process' holds "$(as b list)" 'c	cut'
start c resume

event a UserPromptSubmit
check 'a pause says it is safe to close' is "$(printf 'Name: POEMS\nthe goal\n' | as a pause)" 'paused, safe to close'
event a Stop
check 'the end of the turn leaves it paused, with its name' is "$(as b list)" 'a	paused, with a note	still open: yes	Name: POEMS'
check 'it is read whole' holds "$(as b read a)" "folder: $base/project
Name: POEMS
the goal
$store/a/Stop.json"
check 'an empty note is refused' not as b pause </dev/null 2>/dev/null
check 'and pauses nothing' [ ! -f "$store/b/note.md" ]

git -C "$base/project" init -q
git -C "$base/project" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m one
git -C "$base/project" worktree add -q "$base/tree"
start a resume
event a UserPromptSubmit
printf 'Name: POEMS\n' | as a pause >/dev/null
check 'a worktree is the same project' holds "$(PROJECT=$base/tree start d)" '1 conversation(s)'
check 'a paused one is not offered to itself' is "$(as a list)" ''
mkdir "$base/other"
check 'another folder is not' is "$(PROJECT=$base/other start e)" ''

for command in open xdg-open; do printf '#!/bin/sh\nprintf "%%s\\n" "$1" >>"%s"\n' "$base/links" >"$base/bin/$command"; done
printf '#!/bin/sh\n' >"$base/bin/sleep"
chmod +x "$base/bin/"*
opened() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.stdin.read()), end="")' <"$base/links"; rm "$base/links"; }
check 'reopen says what it opened' is "$(as d reopen vscode)" 'opened: a'
check 'one tab of VS Code' is "$(opened)" 'vscode://anthropic.claude-code/open?prompt=/ligamen:continue a'
as d reopen terminal >/dev/null
check 'or one terminal in the folder of the work' is "$(opened)" "claude-cli://open?cwd=$base/project&q=/ligamen:continue a"
sed -i.bak '1s/$/ gone/' "$store/a/where" && rm "$store/a/where.bak"
PROJECT=$base/tree start d >/dev/null
as d reopen terminal >/dev/null
check 'or in this one when that folder is gone' is "$(opened)" "claude-cli://open?cwd=$base/tree&q=/ligamen:continue a"
check 'a surface without a link is refused' not as d reopen fax 2>/dev/null
check 'and opens nothing' [ ! -e "$base/links" ]
rm "$base/bin/sleep"

check 'one takes the work over' is "$(as d take a)" 'taken over: a'
check 'twice is the same' is "$(as d take a)" 'taken over: a'
check 'another cannot' holds "$(as e take a 2>&1)" 'already taken over by d'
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
check 'fresh work is offered' holds "$(start g)" '1 conversation(s)'
touch -t "$(days_ago 9)" "$store/f"
check 'old work is kept and not offered' is "$(start g)$(ls "$store")" "f
g"
touch -t "$(days_ago 40)" "$store/f"
start g
check 'then it goes' is "$(ls "$store")" g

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
