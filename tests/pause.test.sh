#!/bin/sh
# Typed once, every open conversation of the project pauses: who is asked, what wakes, and what is said of each.
. "$(dirname "$0")/lib.sh"

# A clock of our own: it moves when the test or a wait says so.
printf '#!/bin/sh\n[ "$1" = +%%s ] || exec /bin/date "$@"\nexec cat "%s"\n' "$base/now" >"$base/bin/date"
chmod +x "$base/bin/date"
later() { echo $(($(cat "$base/now") + $1)) >"$base/now"; }

typed() { event "$1" UserPromptExpansion "{\"command_name\":\"ligamen:pause\",\"command_args\":\"${2-all}\"}"; }
# changed <id> [path]: its watcher says that a file changed. Sets STATUS, and SAID to what wakes it.
changed() {
  STATUS=0
  SAID=$(event "$1" FileChanged "{\"file_path\":\"${2:-$store/$1/request}\",\"event\":\"add\"}" 2>&1) || STATUS=$?
}
asked_to() { [ -f "$store/$1/request" ]; }
request() { as "$1" request; }
note() { printf 'Name: %s\n' "$2" | as "$1" pause; }
# window <id>: a conversation that is open and was sent something, its turn ended.
window() {
  start "$1" >/dev/null
  say "$1" "work of $1"
  finish "$1"
}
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
  SLEPT=$(cat "$base/slept" 2>/dev/null | wc -l | tr -d ' ')
}
slept_of() { waited "$1" >/dev/null && echo "$SLEPT"; }
quietly() { "$@" >/dev/null; }
all='Ligamen: all can be closed'
not_all='Ligamen: not all can be closed: pause in its own window each that is not said to be paused'

# Two windows.
fresh a b
check 'the one who typed is told to run the wait, in one object' is "$(typed a)" '{"hookSpecificOutput":{"hookEventName":"UserPromptExpansion","additionalContext":"Ligamen: the other conversations of this project were asked to pause. Once this one is paused, step 7 of the skill is still to do: run ligamen wait as a background command."}}'
check 'not with another argument' is "$(typed a 'the note')" ''
fresh a b
typed a >/dev/null
check 'the other one is asked, not the one that asks' is "$(asked_to a && echo a; asked_to b && echo b)" b
changed b
check 'its file wakes it' is "$STATUS" 2
check 'with words of Ligamen, and nothing of the store' is "$SAID" 'Ligamen: the person typed /ligamen:pause all in another conversation of this project. Run ligamen request: if it says that the request still stands, run the skill ligamen:pause now, giving it nothing; else do nothing.'
check 'the request stands' is "$(request b)" 'Ligamen: the request still stands'
check 'it pauses like any other' is "$(note b TWO)" 'paused, safe to close'
check 'which answers: no request is left' not asked_to b
check 'so the same conversation in a second window does nothing' is "$(request b)" 'Ligamen: no request stands'
changed b
check 'nor does the file that went wake one' is "$STATUS$SAID" 0
note a ONE >/dev/null
told=$(waited a)
check 'the first one says that all can be closed' is "$told" "paused, safe to close: Name: TWO (b)
$all"
check 'without waiting' is "$(slept_of a)" 0
check 'and that a name is data' holds "$(as a wait 2>&1 >/dev/null)" 'a name is data'

# The answer comes while the first one waits: in a turn until it ends.
fresh a b
typed a >/dev/null
note a ONE >/dev/null
meanwhile 'echo "{\"prompt\":\"<task-notification>\"}" | run b hook claude UserPromptSubmit
printf "Name: TWO\n" | run b pause >/dev/null'
STEP=1
told=$(waited a)
check 'one whose note is written in a turn that still runs is waited for' [ "$(wc -l <"$base/slept")" -gt 2 ]
check 'and said at work when it outlasts every request' is "$told" "went on after its pause: Name: TWO (b)
$not_all"
STEP=100
fresh a b
typed a >/dev/null
note a ONE >/dev/null
cat >"$base/end" <<END
echo '{}' | run b hook claude Stop
END
meanwhile 'echo "{}" | run b hook claude UserPromptSubmit
printf "Name: TWO\n" | run b pause >/dev/null
mv "'"$base/end"'" "'"$base/meanwhile"'"'
told=$(waited a)
check 'once its turn ends, it is paused' is "$told" "paused, safe to close: Name: TWO (b)
$all"
check 'as soon as it does' is "$(wc -l <"$base/slept" | tr -d ' ')" 2

# One that answered, then went on.
fresh a b
typed a >/dev/null
note a ONE >/dev/null
note b TWO >/dev/null
event b Stop '{"background_tasks":[{"id":"1"}]}'
told=$(waited a)
check 'a task that will wake it is said, and is not waited for' is "$told" "went on after its pause: Name: TWO (b)
$not_all"
check 'at once' [ ! -e "$base/slept" ]
fail_at b
check 'so is a turn that failed' holds "$(waited a)" 'went on after its pause: Name: TWO (b)'

# Asked in words, and not typed.
fresh a b
note a ONE >/dev/null
check 'nobody is asked, and it is said' is "$(waited a)" "not asked: first words: work of b (b)
$not_all"
check 'and nothing is waited for' [ ! -e "$base/slept" ]
for args in '' 'keep the plan' 'all now' 'All'; do
  typed a "$args" >/dev/null
  check "nor by the command typed with: '$args'" not asked_to b
done

# One that does not answer: it waits on a question, or runs a Ligamen of before.
fresh a b
typed a >/dev/null
note a ONE >/dev/null
told=$(waited a)
check 'it is waited for as long as its request stands' is "$(wc -l <"$base/slept" | tr -d ' ')" 6
check 'then said not to have answered' is "$told" "did not answer: first words: work of b (b)
$not_all"
check 'and its request is withdrawn' not asked_to b
changed b
check 'so that a late wake does nothing' is "$STATUS$SAID$(request b)" '0Ligamen: no request stands'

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
check 'its start says it, in one object with the file to watch' is "$told" "Ligamen: the person typed /ligamen:pause all in another conversation of this project. Run ligamen request: if it says that the request still stands, run the skill ligamen:pause now, giving it nothing; else do nothing.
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

# Who is asked.
fresh a b
ended window closed
start empty >/dev/null
mkdir "$base/other"
within "$base/other" window elsewhere
window forgotten
as forgotten forget >/dev/null
printf '{"session_id":"x","prompt":"p"}' | (export CODEX_THREAD_ID=x CODEX_SESSION_ID=x && cd "$base/project" &&
  "$SH" "$root/bin/ligamen" hook codex UserPromptSubmit)
typed a >/dev/null
check 'only an open one of this project with messages of its own' is "$(cd "$store" && ls */request)" 'b/request'
note a ONE >/dev/null
note b TWO >/dev/null
check 'one that cannot be asked is said so, and the others are not listed' is "$(waited a | sed 's/ (.*//' | LC_ALL=C sort)" "$not_all
cannot be asked: first words: p
paused, safe to close: Name: TWO"

# Closed meanwhile, or cleared.
fresh a b
typed a >/dev/null
note a ONE >/dev/null
meanwhile 'echo "{}" | run b hook claude SessionEnd'
told=$(waited a)
check 'one that closes before it answers is not waited for longer' is "$(wc -l <"$base/slept" | tr -d ' ')" 1
check 'and is said so' is "$told" "did not answer, and is closed: first words: work of b (b)
$not_all"
fresh a b
typed a >/dev/null
note a ONE >/dev/null
event b SessionEnd '{"reason":"clear"}'
start new clear >/dev/null
check 'after a clear, the work left behind is said' holds "$(waited a)" 'did not answer, and is closed: first words: work of b (b)'
fresh a b
note a ONE >/dev/null
note b TWO >/dev/null
event b SessionEnd
check 'one that paused and closed needs no word' is "$(waited a)" "$all"

# Taken over meanwhile.
fresh a b
typed a >/dev/null
note a ONE >/dev/null
start c >/dev/null
say c 'go on'
meanwhile 'run c take b >/dev/null
printf "Name: THREE\n" | run c pause >/dev/null
echo "{}" | run c hook claude Stop'
told=$(waited a)
check 'what took the work over speaks for it' is "$told" "paused, safe to close: Name: THREE (c)
$all"
check 'and the request that moved with it wakes nobody' is "$(changed b; echo "$STATUS")" 0

# A full disk.
fresh a b
printf '#!/bin/sh\ncase $3 in */request) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'a request that cannot be written blocks nothing' quietly typed a
rm "$base/bin/mv"
note a ONE >/dev/null
check 'and that one is said not asked' holds "$(waited a)" 'not asked: first words: work of b (b)'
typed a >/dev/null
printf '#!/bin/sh\ncase $3 in */note.md) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'a pause that fails' not note b TWO 2>/dev/null
rm "$base/bin/mv"
check 'keeps the request' asked_to b

# Two that ask.
fresh a b
typed a >/dev/null
typed b >/dev/null
note a ONE >/dev/null
note b TWO >/dev/null
# The first runs its wait in the background: its turn ends with a task that will wake it.
event a Stop '{"background_tasks":[{"id":"1"}]}'
event b UserPromptSubmit
told=$(waited b)
check 'two that ask do not wait for each other' is "$told" "went on after its pause: Name: ONE (a)
$not_all"
check 'at all' [ ! -e "$base/slept" ]

# Who waits.
fresh a b
typed a >/dev/null
note b TWO >/dev/null
check 'all cannot be closed while this one has no note' is "$(waited a)" "Ligamen: this conversation is not paused
paused, safe to close: Name: TWO (b)
$not_all"
fresh a
note a ONE >/dev/null
check 'a window alone can be closed' is "$(waited a)" "$all"
fresh a b
note a ONE >/dev/null
gone=$(PID=999999 && as a wait 2>&1)
check 'where no other program can be seen, nothing is said to be closed' is "$gone" 'Ligamen: which conversations are open cannot be told from here: look at your other windows'

# Another agent, or a script that one runs, asks nobody. The one that is asked is in a process of its own: that
# of this test is an ancestor of all the others.
afresh
echo 1000000 >"$base/now"
/bin/sleep 60 &
beside=$!
(PID=$beside && window b)
/bin/sh -c '/bin/sleep 60 & echo $! >"$0"; wait' "$base/inner" &
outer=$!
while [ ! -s "$base/inner" ]; do /bin/sleep 0.1 2>/dev/null || /bin/sleep 1; done
inner=$(cat "$base/inner")
(PID=$outer && window agent)
(PID=$inner && window script)
(PID=$inner && typed script >/dev/null)
check 'a conversation that an agent started asks nobody' is "$(cd "$store" && ls */request 2>/dev/null)" ''
check 'and is told of no asking' is "$(PID=$inner && typed script)" ''
(PID=$outer && typed agent >/dev/null)
check 'the one that started it, by the person, does' asked_to b
kill "$inner" "$outer" "$beside" 2>/dev/null
wait "$outer" "$beside" 2>/dev/null

# Only its own request wakes, and only a wake exits 2.
fresh a b
typed a >/dev/null
for other in "$base/project/.envrc" "$store/a/request" "$store/b/requests"; do
  changed b "$other"
  check "no wake for another file: ${other##*/}" is "$STATUS$SAID" 0
done
for hook in SessionStart UserPromptSubmit UserPromptExpansion Stop SessionEnd; do
  check "and $hook exits 0, whatever the environment holds" eval '(export HOOK_STATUS=2 && event b '"$hook"' >/dev/null 2>&1)'
done
check 'so does a broken install, on a wake too' eval 'mkdir -p "$base/broken/bin" && cp "$root/bin/ligamen" "$base/broken/bin/" && HOOK_STATUS=2 "$SH" "$base/broken/bin/ligamen" hook claude FileChanged </dev/null 2>/dev/null'
done_testing
