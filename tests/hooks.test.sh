#!/bin/sh
. "$(dirname "$0")/lib.sh"
mode() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }
live=$$

event a1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'start says where the state is kept' has "$(cat "$base/out")" "$store/a1"
check 'start says nothing of others when there are none' not has "$(cat "$base/out")" 'was not taken over'

event a1 "$live" Stop '{"last_assistant_message":"the real answer","note":"\"agent_id\": quoted"}'
check 'stop is kept as sent, a quoted agent_id included' grep -q 'the real answer' "$store/a1/Stop.json"
check 'folder mode' [ "$(mode "$store/a1")" = 700 ]
check 'file mode' [ "$(mode "$store/a1/Stop.json")" = 600 ]
check 'no half file is left' [ -z "$(find "$store/a1" -name '.part.*')" ]

event a1 "$live" Stop '{"agent_id":"x","last_assistant_message":"subagent"}'
check 'a subagent is ignored' grep -q 'the real answer' "$store/a1/Stop.json"

event a1 "$live" UserPromptSubmit '{"prompt":"three poems"}'
check 'a prompt opens a turn' [ -f "$store/a1/turn" ]
check 'the last request received is kept' grep -q 'three poems' "$store/a1/UserPromptSubmit.json"
event a1 "$live" StopFailure '{"agent_id":"x","error":"rate_limit"}'
check 'a subagent failure closes nothing' [ -f "$store/a1/turn" ]
event a1 "$live" StopFailure '{"error":"rate_limit","last_assistant_message":"limit"}'
check 'a failure closes the turn' [ ! -f "$store/a1/turn" ]
check 'a failure keeps the last answer' grep -q 'the real answer' "$store/a1/Stop.json"

event b1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a new conversation is told of the stopped one' has "$(cat "$base/out")" 'conversation a1 of this project is stopped on an API error (rate_limit)'
check 'and that its process runs' has "$(cat "$base/out")" 'still runs'
event b1 "$live" SessionStart '{"source":"resume"}' >"$base/out"
check 'not on resume' not has "$(cat "$base/out")" 'was not taken over'
event b1 "$live" SessionStart '{"source":"compact"}' >"$base/out"
check 'not after a compaction' not has "$(cat "$base/out")" 'was not taken over'
event b1 "$live" SessionStart '{"source":"fork"}' >"$base/out"
check 'a copy is told what it lost' has "$(cat "$base/out")" 'is a copy'

mkdir "$base/other"
in_project "$base/other" event c1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'another project hears nothing' not has "$(cat "$base/out")" 'a1'

git -C "$base/project" init -q
git -C "$base/project" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m one
git -C "$base/project" worktree add -q "$base/tree"
event a1 "$live" SessionStart '{"source":"resume"}' >/dev/null
in_project "$base/tree" event d1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a worktree is the same project' has "$(cat "$base/out")" 'conversation a1'

touch -t 202001010000 "$store/a1"
event e1 "$live" SessionStart '{"source":"clear"}' >"$base/out"
check 'an old one is swept' [ ! -d "$store/a1" ]
check 'and not told' not has "$(cat "$base/out")" 'conversation a1'

event f1 "$live" UserPromptSubmit
event f1 "$live" StopFailure '{"error":"rate_limit"}'
old=$(date -v-5d +%Y%m%d0000 2>/dev/null || date -d '5 days ago' +%Y%m%d0000)
touch -t "$old" "$store/f1"
event g1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'past the recent days it is kept' [ -d "$store/f1" ]
check 'and not told' not has "$(cat "$base/out")" 'conversation f1'

sleep 60 >/dev/null 2>&1 &
gone=$!
event h1 "$gone" UserPromptSubmit
event i1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a turn open in a running process is not a stop' not has "$(cat "$base/out")" 'conversation h1'
kill "$gone"
wait "$gone" 2>/dev/null
event j1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a turn open in an ended process is a cut' has "$(cat "$base/out")" 'conversation h1 of this project is cut in the middle'
event h1 "$live" UserPromptSubmit
event h1 "$live" Stop
event k1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a finished turn is not a stop' not has "$(cat "$base/out")" 'conversation h1'
printf '%s\nanother start\n' "$live" >"$store/h1/process"
: >"$store/h1/turn"
event l1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a pid given again is another process' has "$(cat "$base/out")" 'conversation h1'

running='{"background_tasks":[{"id":"t","type":"shell","status":"running"}]}'
sleep 60 >/dev/null 2>&1 &
gone=$!
event x1 "$gone" UserPromptSubmit
event x1 "$gone" Stop "$running"
event x2 "$live" UserPromptSubmit
event x2 "$live" Stop "$running"
event x3 "$gone" UserPromptSubmit
event x3 "$gone" Stop '{"last_assistant_message":"\"status\":\"running\""}'
kill "$gone"
wait "$gone" 2>/dev/null
event y1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a background task lost with its process is a cut' has "$(cat "$base/out")" 'conversation x1 of this project is cut while a background task ran'
check 'not while the process runs' not has "$(cat "$base/out")" 'conversation x2'
check 'not for a text that quotes it' not has "$(cat "$base/out")" 'conversation x3'

printf 'taker-1\n' >"$store/h1/taken"
event h1 "$live" UserPromptSubmit >"$base/out"
status=$?
check 'the old conversation hears it was taken over' has "$(cat "$base/out")" 'taken over by conversation taker-1'
check 'and is never blocked' [ "$status" -eq 0 ]
event m1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a taken one is not told' not has "$(cat "$base/out")" 'conversation h1'

check 'the summary rule is printed' has "$(event a2 "$live" PreCompact)" 'scheduled jobs'
event a2 "$live" PostCompact '{"compact_summary":"sum"}'
check 'the summary is kept' grep -q sum "$store/a2/PostCompact.json"

export CLAUDE_CODE_SKIP_PROMPT_HISTORY=1
for e in SessionStart UserPromptSubmit Stop StopFailure PostCompact; do event n1 "$live" "$e" >/dev/null; done
check 'no history, nothing written' [ ! -e "$store/n1" ]
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY

event '../escape' "$live" Stop
check 'an id that is a path writes nothing' [ ! -e "$HOME/escape" ]
check 'an unknown event is quiet' event a2 "$live" Nothing

event p1 "$live" StopFailure '{"error":"rate_limit"}'
event q1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a failure alone, with no start seen, is still told' has "$(cat "$base/out")" 'conversation p1'
# At a limit reset Claude Code goes on by itself, with no prompt.
event p1 "$live" Stop
event r1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'an answer ends the failure before it' not has "$(cat "$base/out")" 'conversation p1'
printf 'the goal: three poems\n' | run s1 "$live" pause >"$base/out"
check 'pause says it is safe to close' grep -q 'paused, safe to close' "$base/out"
check 'the note is private' [ "$(mode "$store/s1/note.md")" = 600 ]
event s1 "$live" Stop
event t1 "$live" UserPromptSubmit
event t1 "$live" StopFailure '{"error":"rate_limit"}'
event u1 "$live" SessionStart '{"source":"startup"}' >"$base/out"
check 'a paused one is told' has "$(cat "$base/out")" 'conversation s1 of this project is paused'
check 'and told first' has "$(grep 'was not taken over' "$base/out" | head -1)" 'conversation s1'
listing=$(run u1 "$live" list)
check 'and listed first' has "$(printf '%s\n' "$listing" | head -1)" 's1	paused by its agent'
check 'read shows the note first' has "$(run u1 "$live" read s1 | sed -n 2p)" 'three poems'
check 'an empty note is refused' not run v1 "$live" pause </dev/null 2>/dev/null
check 'and pauses nothing' [ ! -e "$store/v1/paused" ]
for opener in open xdg-open; do
  printf '#!/bin/sh\nprintf "%%s\\n" "$1" >>"%s"\n' "$base/links" >"$base/bin/$opener"
  chmod +x "$base/bin/$opener"
done
export LIGAMEN_OPEN_GAP=0
decoded() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.stdin.read()), end="")' <"$base/links"; }
run u1 "$live" reopen vscode >"$base/out"
link='vscode://anthropic.claude-code/open?prompt=/ligamen:continue '
check 'reopen opens the paused one first' [ "$(decoded | head -1)" = "${link}s1" ]
check 'and the stopped one' has "$(decoded)" "${link}t1"
check 'and not one that only finished its turn' not has "$(decoded)" "${link}p1"
check 'and says each' grep -qx 'opened: s1' "$base/out"
: >"$base/links"
mkdir "$base/a & b?#%"
printf '%s\n' "$base/a & b?#%" >"$store/s1/folder"
run u1 "$live" reopen terminal >/dev/null
check 'in a terminal the link names the folder of the work' [ "$(decoded | head -1)" = "claude-cli://open?cwd=$base/a & b?#%&q=/ligamen:continue s1" ]
check 'and nothing in it can be read as a part of the link' [ "$(head -1 "$base/links" | tr -cd '&?#' )" = '?&' ]
: >"$base/links"
rmdir "$base/a & b?#%"
run u1 "$live" reopen terminal >/dev/null
check 'a folder that is gone gives way to the project' has "$(decoded | head -1)" "cwd=$base/project&q="
: >"$base/links"
check 'a surface it does not know is refused' not run u1 "$live" reopen fax 2>"$base/out"
check 'and it says which it knows' has "$(cat "$base/out")" 'vscode or terminal'
check 'and opens nothing' [ ! -s "$base/links" ]
mkdir -p "$base/empty"
check 'with nothing to reopen it says so' not in_project "$base/empty" run u1 "$live" reopen vscode 2>/dev/null
event s1 "$live" UserPromptSubmit
check 'a new prompt ends the pause' [ ! -e "$store/s1/paused" ]
check 'and keeps the note' grep -q 'three poems' "$store/s1/note.md"
export CLAUDE_CODE_SKIP_PROMPT_HISTORY=1
check 'no history, no note' not run w1 "$live" pause <<'NOTE' 2>/dev/null
x
NOTE
check 'nothing kept of it' [ ! -e "$store/w1" ]
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY

rm -rf "${store:?}"
: >"$store"
event a3 "$live" UserPromptSubmit 2>/dev/null
check 'a store that cannot be written never blocks' [ $? -eq 0 ]
mkdir -p "$base/broken/bin"
cp "$root/bin/ligamen" "$base/broken/bin/"
"$SH" "$base/broken/bin/ligamen" hook UserPromptSubmit </dev/null 2>/dev/null
check 'a broken install never blocks' [ $? -eq 0 ]
done_testing
