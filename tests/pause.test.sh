#!/bin/sh
# Typed once, every open conversation of the project pauses: who is asked, what wakes, and what is said of each.
. "$(dirname "$0")/lib.sh"

# A clock of our own: it moves when the test or a wait says so.
printf '#!/bin/sh\n[ "$1" = +%%s ] || exec /bin/date "$@"\nexec cat "%s"\n' "$base/now" >"$base/bin/date"
chmod +x "$base/bin/date"
later() { echo $(($(cat "$base/now") + $1)) >"$base/now"; }

given_to_windows
open_window person
open_window other

# typed <id> [argument]: the person types the pause there, in the window of the VS Code extension.
typed() (
  export CLAUDE_CODE_ENTRYPOINT="${ENTRY-claude-vscode}"
  PID=${PID:-$person}
  event "$1" UserPromptExpansion "{\"command_name\":\"ligamen:pause\",\"command_args\":\"${2-all}\"}"
)
# changed <id> [path]: its watcher says that a file changed. Sets STATUS, and SAID to what wakes it.
changed() {
  STATUS=0
  SAID=$(event "$1" FileChanged "{\"file_path\":\"${2:-$store/$1/request}\",\"event\":\"add\"}" 2>&1) || STATUS=$?
}
asked_to() { [ -f "$store/$1/request" ]; }
request() { as "$1" request; }
note() { printf 'Name: %s\n' "$2" | as "$1" pause; }
state() { cat "$store/$1/state" 2>/dev/null; }
# window <id>: a conversation that is open and was sent something, its turn ended. It pauses in a turn: ask, note,
# finish. woken <id>: as Claude Code does, a wake is a message.
window() {
  start "$1" >/dev/null
  say "$1" "work of $1"
  finish "$1"
}
woken() { say "$1" '<task-notification>'; }
paused() { woken "$1" && note "$1" "$2" >/dev/null && finish "$1"; }
# fresh <id...>: an empty store with these open.
fresh() {
  afresh
  echo 1000000 >"$base/now"
  for one; do window "$one"; done
}
# meanwhile <commands>: run once, by the first wait that sleeps. There `run <id> <act...>` is ligamen as that one.
meanwhile() { printf '%s\n' "$1" >"$base/meanwhile"; }
# waited <id>: what it is told by `wait`. Sets SLEPT, how often it slept, each time for STEP seconds of our clock.
waited() {
  rm -f "$base/slept"
  cat >"$base/bin/sleep" <<SHIM
#!/bin/sh
echo \$((\$(cat "$base/now") + ${STEP:-100})) >"$base/now"
echo >>"$base/slept"
run() {
  id=\$1
  shift
  CLAUDE_CODE_SESSION_ID=\$id CLAUDE_PID=$$ CLAUDE_PROJECT_DIR="$base/project" "$SH" "$root/bin/ligamen" "\$@"
}
if [ -f "$base/meanwhile" ]; then
  mv "$base/meanwhile" "$base/meanwhile.run"
  cd "$base/project" && . "$base/meanwhile.run"
fi
SHIM
  chmod +x "$base/bin/sleep"
  as "$1" wait 2>/dev/null
  rm "$base/bin/sleep"
}
slept() { cat "$base/slept" 2>/dev/null | wc -l | tr -d ' '; }
quietly() { "$@" >/dev/null; }
# full_disk <name>: no file of that name can be written. full_disk with nothing ends that.
full_disk() {
  rm -f "$base/bin/mv"
  [ -z "${1:-}" ] || { printf '#!/bin/sh\ncase $3 in */%s) exit 1 ;; esac\nexec /bin/mv "$@"\n' "$1" >"$base/bin/mv" && chmod +x "$base/bin/mv"; }
}
safe='paused, safe to close'
all='Ligamen: all can be closed'
not_all='Ligamen: not all can be closed: pause in its own window each that is not said to be safe to close'
mine='Ligamen: this conversation is not paused'
several='open in several windows, not asked: close all but one, then pause it there'
again='not safe to close: the note is written, but this conversation is open in another window too: close all but one, then pause there'
nobody() { printf '{"hookSpecificOutput":{"hookEventName":"UserPromptExpansion","additionalContext":"Ligamen: nobody was asked to pause: %s. Tell the person, and run no ligamen wait."}}' "$1"; }
no_person=$(nobody 'only a command that a person types in a window asks, and this one cannot be told to be that')
wake='Ligamen: the person typed /ligamen:pause all in another conversation of this project. Run ligamen request. If it says that the request still stands, run the skill ligamen:pause now, giving it nothing, up to and including the command ligamen pause, even if this conversation was paused before and nothing changed since: only that command answers the request. Else do nothing.'

# Two windows.
fresh a b
check 'the one who typed is told how many, and to wait, in one object' is "$(typed a)" '{"hookSpecificOutput":{"hookEventName":"UserPromptExpansion","additionalContext":"Ligamen: other conversations of this project asked to pause: 1. Once this one has printed paused, safe to close, run ligamen wait as a background command, ask the person to keep this window open until it ends, some 10 minutes at most, and give them each line it printed, as it is."}}'
check 'the other one is asked, not the one that asks' is "$(asked_to a && echo a; asked_to b && echo b)" b
check 'nor is anybody with another argument' is "$(fresh a b; typed a 'the note'; typed a ''; typed a 'all now'; asked_to b && echo b)" ''
fresh a b
typed a >/dev/null
changed b
check 'its file wakes it' is "$STATUS" 2
check 'with words of Ligamen, and nothing of the store' is "$SAID" "$wake"
woken b
check 'the request stands' is "$(request b)" 'Ligamen: the request still stands'
check 'it pauses like any other' is "$(note b TWO)" "$safe"
check 'which answers: no request is left' not asked_to b
check 'its note is written, its turn not ended' is "$(state b)" noted
finish b
check 'and then it is paused' is "$(state b)" paused
changed b
check 'the file that went wakes nobody' is "$STATUS$SAID" 0
paused a ONE
told=$(waited a)
check 'the first one says that all can be closed' is "$told" "Name: TWO (b): $safe
$all"
check 'without waiting' is "$(slept)" 0
check 'and that a name is data' holds "$(as a wait 2>&1 >/dev/null)" 'a name is data'

# Paused, then sent more work, its turn ended: it is not paused any more.
fresh a b
paused a ONE
paused b TWO
say b 'one thing more'
check 'a message after a pause' is "$(state b)" asked
finish b
check 'and its turn ended' is "$(state b)" answered
check 'is not said to be safe' is "$(waited a)" "Name: TWO (b): not paused
$not_all"
check 'at once' is "$(slept)" 0
# The same of the one that asks, with its old note.
fresh a
paused a ONE
say a more
finish a
check 'nor is the one that asks, by an old note' is "$(waited a)" "$mine
$not_all"
# A note that an older Ligamen wrote says nothing of what came since.
fresh a b
paused a ONE
printf 'Name: OLD\n' >"$store/b/note.md"
check 'nor one by the note alone' holds "$(waited a)" 'Name: OLD (b): not paused'
# Asked in words, with an old note: nobody is asked.
fresh a b
paused a ONE
paused b TWO
say b more && finish b
check 'asked in words, more work after an old note is seen' holds "$(waited a)" 'Name: TWO (b): not paused'
# The request cannot be written, and there is an old note.
fresh a b
paused b TWO
say b more && finish b
full_disk request
check 'a request that cannot be written blocks nothing' is "$(typed a)" "$(nobody 'no other conversation of this project that can be asked is open, so look at your other windows')"
full_disk
paused a ONE
check 'and the old note says nothing' holds "$(waited a)" 'Name: TWO (b): not paused'

# A state that cannot be written is removed: an old paused would speak for what came since.
fresh a b
paused b TWO
full_disk state
say b 'one thing more'
full_disk
check 'no state is left' is "$(state b)" ''
finish b
paused a ONE
check 'and no state is never paused' holds "$(waited a)" 'Name: TWO (b): not paused'
fresh a
ask a >/dev/null
full_disk state
check 'a pause whose state cannot be written fails' not note a ONE 2>/dev/null
full_disk
fresh a b
typed a >/dev/null
full_disk note.md
check 'so does one whose note cannot' not note b TWO 2>/dev/null
full_disk
check 'which keeps the request' asked_to b

# Another plugin sends it on after its Stop: from the second Stop on it is not paused.
fresh b
paused b TWO
check 'a second end of the same turn' is "$(finish b; state b)" answered

# One that does not answer, or is in the turn that pauses it.
fresh a b
typed a >/dev/null
paused a ONE
told=$(waited a)
check 'one asked is waited for as long as its request stands' is "$(slept)" 6
check 'then not paused' is "$told" "first words: work of b (b): not paused
$not_all"
check 'and its request is withdrawn' not asked_to b
changed b
check 'so that a late wake does nothing' is "$STATUS$SAID$(request b)" '0Ligamen: no request stands'
fresh a b
typed a >/dev/null
paused a ONE
woken b && note b TWO >/dev/null
told=$(STEP=1 && waited a)
check 'one in its pausing turn is waited for, by looks that are counted' is "$(slept)" 200
check 'and is not paused' holds "$told" 'Name: TWO (b): not paused'
fresh a b
typed a >/dev/null
paused a ONE
told=$(STEP=-100 && waited a)
check 'a clock set back ends the wait no later: its request reads as old' is "$(slept)" 1
ask b >/dev/null
told=$(STEP=-100 && waited a)
check 'and a turn that runs is waited for that many looks, whatever the clock says' is "$(slept)" 200
fresh a b
typed a >/dev/null
paused a ONE
cat >"$base/end" <<END
echo '{}' | run b hook claude Stop
END
meanwhile 'echo "{}" | run b hook claude UserPromptSubmit
printf "Name: TWO\n" | run b pause >/dev/null
mv "'"$base/end"'" "'"$base/meanwhile"'"'
told=$(waited a)
check 'once its turn ends, it is paused' is "$told" "Name: TWO (b): $safe
$all"
check 'as soon as it does' is "$(slept)" 2
fresh a b
paused a ONE
paused b TWO
event b Stop '{"background_tasks":[{"id":"1","status":"running","command":"make"}]}'
check 'a paused one with a task that will wake it is not' holds "$(waited a)" 'Name: TWO (b): not paused'
fresh a b
paused a ONE
fail_at b
check 'nor one whose turn failed' holds "$(waited a)" 'first words: work of b (b): not paused'

# Forgotten in a turn that still runs: it has a line.
fresh a b
paused a ONE
ask b >/dev/null
as b forget >/dev/null
check 'one that forgot in a turn that still runs has a line' holds "$(waited a)" '(b): not paused'
finish b
check 'and none once it ended' is "$(waited a)" "$all"

# The same conversation in two windows.
fresh a b
open_window second
(PID=$second && start b resume >/dev/null)
check 'it is asked in neither' is "$(typed a)" "$(nobody 'no other conversation of this project that can be asked is open, so look at your other windows')"
paused a ONE
check 'and said open in several' is "$(waited a)" "first words: work of b (b): $several
$not_all"
check 'at once' is "$(slept)" 0
ask b >/dev/null
check 'a pause there writes its note and says that it is not safe' is "$(note b TWO)" "$again"
check 'the note is there' grep -q 'Name: TWO' "$store/b/note.md"
check 'and it is not noted' is "$(state b)" asked
finish b
kill "$second" && wait "$second" 2>/dev/null
check 'so once one window is closed it is still not said safe' holds "$(waited a)" 'Name: TWO (b): not paused'
# Asked, then opened a second time: both are woken, and neither note is said safe.
fresh a b
typed a >/dev/null
open_window second
(PID=$second && start b resume >/dev/null)
woken b
check 'the first note of two says it' is "$(note b ONE)" "$again"
check 'and so does the second' is "$(PID=$second && note b TWO)" "$again"
finish b && finish b
check 'which is never paused' is "$(state b)" answered
kill "$second" && wait "$second" 2>/dev/null
# A window that was opened and closed again changes nothing.
fresh a b
paused a ONE
paused b TWO
(ended start b resume >/dev/null)
check 'a window that closed is not counted' holds "$(waited a)" "Name: TWO (b): $safe"
# Work taken over while its conversation stays open: one window, in two folders.
fresh a b
start c >/dev/null
as c take b >/dev/null
say b 'go on here'
ask b >/dev/null
check 'a process that two folders hold is one window' is "$(note b NEW)" "$safe"

# Who is asked.
fresh a b
ended window closed
start empty >/dev/null
mkdir "$base/other"
within "$base/other" window elsewhere
window forgotten
as forgotten forget >/dev/null
codex() { printf '{"session_id":"x","prompt":"p"}' | (export CODEX_THREAD_ID=x CODEX_SESSION_ID=x && cd "$base/project" &&
  "$SH" "$root/bin/ligamen" hook codex "$1"); }
codex UserPromptSubmit
typed a >/dev/null
check 'only an open one of this project with messages of its own' is "$(cd "$store" && ls */request)" 'b/request'
paused a ONE
paused b TWO
check 'one that cannot be asked is said so, and the others are not listed' is "$(waited a | LC_ALL=C sort)" "$not_all
Name: TWO (b): $safe
first words: p (x): cannot be asked: pause it in its own window, if it is still open"
codex SessionEnd
check 'once it ended, it has no line' is "$(waited a | grep -c '(x)')" 0
printf 'Name: CODEX\n' | (export CODEX_THREAD_ID=x CODEX_SESSION_ID=x && cd "$base/project" &&
  "$SH" "$root/bin/ligamen" pause >/dev/null)
codex SessionStart >/dev/null
codex Stop
check 'a Codex one that paused in its turn is safe' holds "$(waited a)" "Name: CODEX (x): $safe"

# Closed meanwhile, or cleared.
fresh a b
typed a >/dev/null
paused a ONE
meanwhile 'echo "{}" | run b hook claude SessionEnd'
told=$(waited a)
check 'one that closes before it answers is not waited for longer' is "$(slept)" 1
check 'and is said so' is "$told" "first words: work of b (b): closed before it paused
$not_all"
fresh a b
paused a ONE
woken b && note b TWO >/dev/null
meanwhile 'echo "{}" | run b hook claude SessionEnd'
check 'one that closes in its pausing turn is not dropped without a word' holds "$(waited a)" 'Name: TWO (b): closed before it paused'
fresh a b
typed a >/dev/null
paused a ONE
event b SessionEnd '{"reason":"clear"}'
start new clear >/dev/null
check 'after a clear, the work left behind is said' holds "$(waited a)" '(b): closed before it paused'
fresh a b
paused a ONE
paused b TWO
event b SessionEnd
check 'one that paused and closed needs no word' is "$(waited a)" "$all"

# Taken over meanwhile.
fresh a b
typed a >/dev/null
paused a ONE
start c >/dev/null
say c 'go on'
meanwhile 'run c take b >/dev/null
printf "Name: THREE\n" | run c pause >/dev/null
echo "{}" | run c hook claude Stop'
told=$(waited a)
check 'what took the work over speaks for it' is "$told" "Name: THREE (c): $safe
$all"
check 'and the request that moved with it wakes nobody' is "$(changed b; echo "$STATUS")" 0

# Two that ask: where a request stands, the second only pauses.
fresh a b
typed a >/dev/null
check 'another window already asks' is "$(PID=$other && typed b)" "$(nobody 'another window already asks all to pause, so this one only pauses')"
check 'and nothing asks the first' not asked_to a
# The one that asks ends paused, though its own wait will wake it.
fresh a b
typed a >/dev/null
ask a >/dev/null
note a ONE >/dev/null
waits='{"id":"1","type":"shell","status":"running","description":"d","command":"ligamen wait"}'
event a Stop "{\"background_tasks\":[$waits],\"session_crons\":[]}"
check 'its wait is not what will wake it' is "$(state a)" paused
woken b && note b TWO >/dev/null && finish b
check 'so another can close it' holds "$(PID=$other && waited b)" "Name: ONE (a): $safe"
for tasks in "$waits,{\"id\":\"2\",\"status\":\"running\",\"command\":\"make\"}" "{\"id\":\"2\",\"type\":\"subagent\",\"status\":\"running\"},$waits" \
  '{"id":"2","status":"running","command":"echo \"command\":\"ligamen wait\""}'; do
  ask a >/dev/null && note a ONE >/dev/null
  event a Stop "{\"background_tasks\":[$tasks]}"
  check "another task will: $tasks" is "$(state a)" noted
done
ask a >/dev/null && note a ONE >/dev/null
event a Stop "{\"background_tasks\":[$waits],\"session_crons\":[{\"id\":\"3\"}]}"
check 'and so does a scheduled job' is "$(state a)" noted

# Only a person asks.
fresh a b
for ENTRY in cli claude-vscode claude-desktop claude-desktop-3p; do
  typed a >/dev/null
  check "a person, in: $ENTRY" asked_to b
  rm "$store/b/request"
done
for ENTRY in sdk-cli sdk-ts sdk-py mcp '' 'cli ' Cli; do
  check "not a person, in: '$ENTRY'" is "$(typed a)$(asked_to b && echo asked)" "$no_person"
done
unset ENTRY
for mark in CLAUDE_CODE_CHILD_SESSION CODEX_THREAD_ID; do
  open_window marked "$mark=1"
  check "one that an agent started: $mark" is "$(PID=$marked && typed a)$(asked_to b && echo asked)" "$no_person"
done
check 'one whose environment cannot be read' is "$(PID=999999 && typed a)$(asked_to b && echo asked)" "$no_person"
open_window named "NOTE=a CLAUDE_CODE_CHILD_SESSIONS"
(PID=$named && typed a >/dev/null)
check 'a value that only reads like the mark is no mark' asked_to b

# Asked in words, and not typed: nobody is asked, and what each is, is said.
fresh a b
paused a ONE
check 'nobody is asked' is "$(waited a)" "first words: work of b (b): not paused
$not_all"
check 'and nothing is waited for' is "$(slept)" 0

# A request past its age, still on the disk.
fresh a b
typed a >/dev/null
later 600
changed b
check 'an old request wakes nobody' is "$STATUS$SAID" 0
check 'and does not stand' is "$(request b)" 'Ligamen: no request stands'
later -1
changed b
check 'one of a moment before does' is "$STATUS" 2

# A request there before the watch gives no event.
fresh a b
typed a >/dev/null
one_object() { python3 -c 'import json, sys
said = json.loads(sys.stdin.read())
assert said["hookSpecificOutput"]["hookEventName"] == "SessionStart"
print(said["hookSpecificOutput"].get("additionalContext", "-"))
print(*said["hookSpecificOutput"]["watchPaths"])'; }
told=$(start_raw b resume | one_object)
check 'its start says it, in one object with the file to watch' is "$told" "$wake
$store/b/request"
later 600
check 'an old one is not said' is "$(start_raw b resume | one_object)" "-
$store/b/request"
check 'and is dropped' not asked_to b
# The greeting and the watch are one object too.
afresh
check 'the first one is greeted in that one object' holds "$(start_raw a | tee "$base/first" | one_object)" "$store/a/request"
check 'with the greeting' holds "$(cat "$base/first")" '"systemMessage":"Ligamen is on'
fresh a
fail_at a
check 'and so is one told of work left' is "$(start_raw b | python3 -c 'import json, sys
said = json.load(sys.stdin); print(sorted(said), sorted(said["hookSpecificOutput"]))')" "['hookSpecificOutput', 'systemMessage'] ['additionalContext', 'hookEventName', 'watchPaths']"

# Who waits.
fresh a b
paused b TWO
check 'all cannot be closed while this one has no note' is "$(waited a)" "$mine
Name: TWO (b): $safe
$not_all"
fresh a
paused a ONE
check 'a window alone can be closed' is "$(waited a)" "$all"
gone=$(PID=999999 && as a wait 2>&1)
check 'where no other program can be seen, nothing is said to be closed' is "$gone" 'Ligamen: which conversations are open cannot be told from here: look at your other windows'

# Only its own request wakes, and only a wake exits 2.
fresh a b
typed a >/dev/null
for wrong in "$base/project/.envrc" "$store/a/request" "$store/b/requests"; do
  changed b "$wrong"
  check "no wake for another file: ${wrong##*/}" is "$STATUS$SAID" 0
done
for hook in SessionStart UserPromptSubmit UserPromptExpansion Stop SessionEnd; do
  check "and $hook exits 0, whatever the environment holds" eval '(export HOOK_STATUS=2 && event b '"$hook"' >/dev/null 2>&1)'
done
check 'so does a broken install, on a wake too' eval 'mkdir -p "$base/broken/bin" && cp "$root/bin/ligamen" "$base/broken/bin/" && HOOK_STATUS=2 "$SH" "$base/broken/bin/ligamen" hook claude FileChanged </dev/null 2>/dev/null'
# shellcheck disable=SC2086 # the processes, one a word
{ kill $windows && wait $windows; } 2>/dev/null
done_testing
