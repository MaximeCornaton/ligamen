#!/bin/sh
# The pure rules, and the shape of the code.
. "$(dirname "$0")/lib.sh"
LIB=$root/lib
. "$LIB/basics.sh"
. "$LIB/conversation.sh"
. "$LIB/programs.sh"
. "$LIB/agents.sh"

while read -r event yes before after; do
  [ "$before" != - ] || before=
  check "$event, $yes, after '$before'" is "$(state_after "$event" "$yes" "$before")" "${after:-}"
done <<'TABLE'
UserPromptSubmit no - asked
UserPromptSubmit yes noted asked
UserPromptSubmit no paused asked
Pause no asked noted
Pause no paused noted
Pause no - noted
Pause yes noted asked
Pause yes paused asked
Stop no noted paused
Stop yes noted noted
Stop no asked answered
Stop yes asked waiting
Stop no paused answered
Stop yes paused waiting
Stop no answered answered
Stop no - answered
Stop no waiting answered
Stop no failed answered
StopFailure no noted failed
StopFailure yes paused failed
UserPromptExpansion no paused
FileChanged no paused
PostCompact no noted
TABLE

# What who asked all to pause is told: state, runs, several windows, request.
while IFS='|' read -r state runs several request may said; do
  said_of "$state" "$runs" "$several" "$request"
  check "told of $state, $runs, several $several, request $request" is "$MAY $SAID" "$may $said"
done <<'TABLE'
paused|yes|no|none|no|paused, safe to close
paused|no|no|none|no|paused, safe to close
paused|unknown|no|none|no|paused, safe to close
paused|yes|no|stands|yes|paused, safe to close
paused|yes|yes|none|no|open in several windows, not asked: close all but one, then pause it there
asked|yes|yes|stands|no|open in several windows, not asked: close all but one, then pause it there
asked|yes|no|none|yes|not paused
noted|yes|no|none|yes|not paused
answered|yes|no|stands|yes|not paused
answered|yes|no|old|no|not paused
answered|yes|no|none|no|not paused
waiting|yes|no|none|no|not paused
failed|yes|no|none|no|not paused
|yes|no|none|no|not paused
noted|no|no|none|no|closed before it paused
asked|no|no|stands|no|closed before it paused
asked|unknown|no|none|no|cannot be asked: pause it in its own window, if it is still open
noted|unknown|no|none|no|cannot be asked: pause it in its own window, if it is still open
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
waiting|no|none|cut while it waited for a task or a scheduled job
waiting|yes|note|paused
waiting|no|note|cut while it waited for a task or a scheduled job
waiting|yes|taken|
waiting|no|taken|cut while it waited for a task or a scheduled job
answered|yes|none|
answered|no|none|
answered|yes|note|paused
answered|no|note|paused
noted|yes|note|paused
noted|no|note|paused
noted|no|none|
noted|no|taken|ended with work it had taken over
paused|yes|note|paused
paused|no|note|paused
paused|no|none|
paused|unknown|none|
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
for state in failed asked waiting answered noted paused ''; do
  for promise in none note taken; do
    left_as "$state" no "$promise"
    [ -z "$HOW" ] || continue
    for runs in yes unknown; do
      left_as "$state" "$runs" "$promise"
      check "nothing is left, $runs, that is not with no: $state, $promise" is "$HOW" ''
    done
  done
done

# Which programs are left: pid, parent, terminal, age. 10 is a live agent. 20 and 22 carry the id and
# have one tree, 30 has a terminal below, 60 has a live agent below, 40 and 41 go round, as a list read while pids are given again can.
listing='    1     0 ??  9
   10     1 ??  1
   11    10 ??  1
   20     1 ?   2
   21    20 ?   2
   22    21 ??  2
   30     1 ??  3
   31    30 ttys001 3
   40    41 ??  4
   41    40 ??  4
   50     1 pts/0 5
   60     1 ??  6
   61    60 ??  6
   70    71 ttys002 7
   71    70 ??  7'
# Held to a few seconds of the processor: a walk that never ends is killed, and fails.
roots() (
  ulimit -t 5
  printf '%s\n' "$listing" | left_roots "$(printf '%s\n' "$@")" "$(printf '10\n61')"
)
check 'the highest of a tree' is "$(roots 22 20)" '20	2'
check 'whatever is between' is "$(roots 22)" '22	2'
check 'nothing of a live agent, itself included' is "$(roots 10 11)" ''
check 'nothing of a tree with a terminal' is "$(roots 30 31 50)" ''
check 'nor of a tree that holds one' is "$(roots 60)" ''
check 'one that is not listed is gone' is "$(roots 99)" ''
check 'a walk up a list that goes round ends' holds "$(roots 40)" '4'
check 'and so does that from a terminal' is "$(roots 71)" ''
check 'nothing that moves a cursor or makes a column' is "$(printf 'a\tb\033c\177\302\233d\302\302\233\233 \303\251\nnext\n' | plain)" "$(printf 'abcd \303\251\nnext')"

check 'what its programs inherit is said by Claude Code' is "$(claude_marks abc)" 'CLAUDE_CODE_SESSION_ID=abc'
check 'and by no other yet' not codex_marks abc

decoded() { python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))' "$1"; }
odd="/a & b?#%=é"
check 'a tab of VS Code' is "$(decoded "$(claude_link vscode '/go 1' "$odd")")" 'vscode://anthropic.claude-code/open?prompt=/go 1'
check 'a terminal, in its folder' is "$(decoded "$(claude_link terminal '/go 1' "$odd")")" "claude-cli://open?cwd=$odd&q=/go 1"
check 'nothing of a folder reads as a part of the link' is "$(claude_link terminal x "$odd" | tr -cd '&?#=')" '?=&='
check 'the Codex app, in its folder' is "$(decoded "$(codex_link app '$go 1' "$odd")")" "codex://threads/new?prompt=\$go 1&path=$odd"
check 'another surface has no link' not claude_link fax x y
check 'nor has that of another agent' not codex_link vscode x y

# The port and its agents need nothing of the layers above, which a hook or an act puts over them.
check 'the port says no by itself' holds "$( (export CLAUDE_CODE_SESSION_ID=a CODEX_THREAD_ID=b && find_agent) 2>&1)" 'two agents, claude and codex'
code() { grep -hv '^ *#' "$root"/lib/*.sh "$root"/lib/agents/*.sh; }
check 'the folder of who names none is said once' is "$(code | grep -c '\$PWD}\{0,1\}$')" 1
check 'so is the process' is "$(code | grep -cE 'none}|process\.none|_PROCESS=none')" 1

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
    assert len(groups) == 1
    for hook in groups[0]["hooks"]: print(event, groups[0].get("matcher"), *hook["args"], hook.get("timeout"), hook.get("asyncRewake"), hook["command"], sorted(hook))' "$root/hooks/hooks.json"; }
check 'every event is asked for, and none can hold a conversation' is "$(hooks)" "$(
  while read -r event matcher timeout wakes; do
    keys="'args', 'command', 'timeout', 'type'"
    [ "$timeout" != None ] || keys="'args', 'command', 'type'"
    [ "$wakes" = None ] || keys="'args', 'asyncRewake', 'command', 'timeout', 'type'"
    echo "$event $matcher hook claude $event $timeout $wakes \${CLAUDE_PLUGIN_ROOT}/bin/ligamen [$keys]"
  done <<'EVENTS'
SessionStart None 10 None
SessionEnd None None None
UserPromptSubmit None 10 None
UserPromptExpansion ^ligamen:pause$ 10 None
FileChanged None 10 True
Stop None 10 None
StopFailure None 10 None
PreCompact None 10 None
PostCompact None 10 None
EVENTS
)"
codex_hooks() { python3 -c 'import json, sys
manifest = json.load(open(sys.argv[1] + "/.codex-plugin/plugin.json"))
print(manifest["name"], manifest["hooks"])
for event, groups in json.load(open(sys.argv[1] + "/" + manifest["hooks"]))["hooks"].items():
    for hook in groups[0]["hooks"]: print(event, hook.get("timeout"), hook["command"], sorted(hook))' "$root"; }
# Codex knows no args, and reads no other hooks file than the one its manifest names.
check 'Codex is asked for its events, each in one line of shell' is "$(codex_hooks)" "$(
  echo 'ligamen ./hooks/codex.json'
  for event in 'SessionStart 10' 'SessionEnd 3' 'UserPromptSubmit 10' 'Stop 10'; do
    echo "$event \"\$PLUGIN_ROOT\"/bin/ligamen hook codex ${event% *} ['command', 'timeout', 'type']"
  done
)"
# Claude Code loads none from the root of a plugin, and `claude plugin validate --strict` refuses one there.
check 'the rules for changing the code are no part of the plugin' [ ! -e "$root/CLAUDE.md" ]
for skill in "$root"/skills/*/; do
  skill=${skill%/}
  check "${skill##*/} is named, as Codex asks" grep -qx "name: ${skill##*/}" "$skill/SKILL.md"
done

surfaces() { sed -n '/^[a-z]*_link() {$/,/^}$/s/^    \([a-z]*\)) .*/\1/p' "$root"/lib/agents/*.sh; }
check 'there are surfaces to offer' is "$(surfaces | wc -l | tr -d ' ')" 3
for surface in $(surfaces); do
  check "the reopen skill offers $surface" grep -qF "\`$surface\`" "$root/skills/reopen/SKILL.md"
done
check 'and may ask what to paste' grep -qF 'Bash(ligamen prompts)' "$root/skills/reopen/SKILL.md"

for act in list 'list finished' 'read *' 'asked *' 'take *'; do
  check "continue may run: $act" grep -qF "Bash(ligamen $act)" "$root/skills/continue/SKILL.md"
done
# step <number> <skill>: that step, in one line.
step() { sed -n "/^$1\. /,/^$(($1 + 1))\. /p" "$root/skills/$2/SKILL.md" | sed '$d' | tr '\n' ' ' | tr -s ' '; }
check 'an open conversation is not taken before it reads as closed' holds "$(step 5 continue)" '`still open: yes` is proof that it is not: ask the person to close it, run `ligamen read <id>` again, and take it once that says `no`.'
check 'where nothing can tell, the word of the person is enough' holds "$(step 5 continue)" '`unknown` proves nothing: ask the person whether it is closed, their word is enough.'
check 'a yes that stays is left to another window' holds "$(step 5 continue)" 'If it still says `yes` once they have closed it, as it can after a `/clear`, ask them to close this window too and go on from another. Otherwise run `ligamen take <id>`.'
check 'once taken, its messages are asked for by the id of who took it' holds "$(step 5 continue)" 'Once taken, its folder is in yours: from then on, run `ligamen asked` with your own id. Given the old one, it names yours, the conversation that took the work over, and shows only what was sent to the old one since.'
check 'which is said once' is "$(grep -c 'still open' "$root/skills/continue/SKILL.md")" 1
check 'the summaries written since the note are read, or the newest, and what was told the work, to its end' holds "$(step 2 continue)" 'Read each `PostCompact.json` written after the note, or the newest if none was, and all that `ligamen asked <id>` prints, saved to a file or not. Without a note, read each. Search anything older for one thing, as before an act that cannot be undone. A summary of another task is an agent'\''s: take the next.'
for skill in continue reopen; do
  check "$skill says of each work what tells it apart" holds "$(tr '\n' ' ' <"$root/skills/$skill/SKILL.md" | tr -s ' ')" 'its name, when it was last written, how it was left'
done
check 'a note has a name whatever its writer has' grep -qF 'Name: <the name of this conversation, else a few words that name the work>' "$root/skills/pause/SKILL.md"

# A message that is cut leaves no half of a character or of an escape, wherever the cut falls.
. "$LIB/store.sh"
text='a\\b \"c\" é € 🎉 \n \t \u00e9 \\u12 \ud83c\udf89 \\ud83c \\\\ end'
printf '%s' "$text" >"$base/message"
bytes=$(($(wc -c <"$base/message")))
# ends_of <text> <head> <tail>
ends_of() { printf 'its.place: %s\n' "$1" | ends "$2" "$3" '"prompt":"'; }
cuts=1
while [ "$cuts" -lt "$bytes" ]; do
  ends_of "$text" "$cuts" 0
  ends_of "$text" 0 "$cuts"
  cuts=$((cuts + 1))
done >"$base/cuts"
check 'at every bound, whole ends of the text, a head some bytes short at most, a tail some bytes more' python3 -c 'import json, sys
whole = open(sys.argv[1], "rb").read()
cuts = [line[len("its.place: "):] for line in open(sys.argv[2], "rb").read().split(b"\n")[:-1]]
assert len(cuts) == 2 * (len(whole) - 1), (len(cuts), len(whole))
for at, cut in enumerate(cuts):
    bound = at // 2 + 1
    head, tail = cut.split(b" [cut: read the file] ")
    assert whole.startswith(head) and whole.endswith(tail), cut
    assert (bound - 12 < len(head) <= bound and not tail) if at % 2 == 0 else (bound <= len(tail) < bound + 12 and not head), (bound, cut)
    json.loads("\"" + (head + tail).decode() + "\"").encode()' "$base/message" "$base/cuts"
check 'one of just its two bounds is whole' is "$(ends_of "$text" 10 "$((bytes - 10))")" "its.place: $text"
check 'from what follows the field of a message to its closing quote' is "$(ends_of '{"a":": ","prompt":"x\"y","b":2}' 4 0)" "its.place: x\\\"y"
check 'else all of it' is "$(ends_of '{"a":1}' 7 0)" "its.place: {\"a\":1}"
check 'the newest that fit, the end of each line counted' is "$(printf 'one\ntwo\nsix\n' | newest 8)" 'two
six'
check 'to the byte' is "$(printf 'one\ntwo\nsix\n' | newest 7)" six
check 'and all when they do' is "$(printf 'one\ntwo\n' | newest 8)" 'one
two'
# kinds <bytes>: of four lines, the first and the third of the kind that comes later.
kinds() { printf 'a: <x 1\nb: not <x\nc: <y 3\nd: four\n' | newest "$1" '<x <y'; }
check 'a line that starts so is taken only once all the others are, the newest of its kind first' is "$(kinds 26)" 'b: not <x
c: <y 3
d: four'
check 'none where the others take it all' is "$(kinds 8)" 'd: four'
check 'nor one that would fit where another did not' is "$(printf 'a: 1\nb: <x\nc: 22222222\nd: 3\n' | newest 12 '<x')" 'd: 3'
check 'a blank before it does not hide a relay, to one as to the other' is "$(printf 'a: one\nb: \\n <x\n' | newest 8 '<x')" 'a: one'
# first <line...>: of those, the text that names the work.
first() { printf '%s\n' "$@" | opening '<x <y'; }
check 'the first line of the first message that no relay sent' is "$(first 'a: <x 1' 'b: \n <y 2' 'c: \t\n  ' 'd: a\\nb \"c\"\td\nrest' 'e: later')" 'a\nb "c" d'
check 'none when every one is a relay' is "$(first 'a: <x 1')" ''
check 'a message is known as a relay by how Claude Code begins it' is "$(relayed)" '<agent-message <cross-session-message <task-notification '
for skill in continue reopen; do
  check "what a name is, the list says, not $skill" not grep -qF 'no request' "$root/skills/$skill/SKILL.md"
done
check 'no other work is forgotten before the person knows what was asked of it last' holds "$(step 1 continue)" 'tell them what it was last asked, by `ligamen asked <id>`, since its name can be older, and with their yes run `ligamen forget <id>`'
check 'a filter opens no file' not grep -q getline "$LIB/basics.sh"
check 'a message makes no folder: one would have no place' is "$(add never text; ls -d "$store/never" 2>/dev/null)" ''
check 'nothing of a note is run' grep -qF "ligamen pause <<'END_OF_LIGAMEN_NOTE'" "$root/skills/pause/SKILL.md"
check 'pause may run' grep -qF 'allowed-tools: Bash(ligamen pause *)' "$root/skills/pause/SKILL.md"
for skill in continue pause; do
  check "$skill may show what runs" grep -qF 'Bash(ligamen running)' "$root/skills/$skill/SKILL.md"
  check "and $skill does" grep -qiF 'run `ligamen running`' "$root/skills/$skill/SKILL.md"
  check "$skill may end its own work, and no other" is "$(grep -o 'Bash(ligamen forget[^)]*)' "$root/skills/$skill/SKILL.md")" 'Bash(ligamen forget)'
done

# A pause ends only what its note holds, and only once that note is kept: the words of each act that ends or starts.
before_the_note=$(sed '1,/^# Pause/d;/^4\. /,$d' "$root/skills/pause/SKILL.md" | sed '/^       /d')
check 'a pause ends nothing before its note' is "$(printf '%s' "$before_the_note" | tr '\n' ' ' | grep -oiwE 'stop|stopping|delete|remove|cancel|kill|last line|end (none|them|it|all|your|the)')" 'End none'
check 'it reaches a safe point' is "$(step 1 pause)" '1. Reach a safe point. Finish the current step if it is short, else undo it. Wait for the end of a command that would do harm cut halfway, as a migration: closing this window would cut it. Start nothing new. Commit only what you were already allowed to commit. '
check 'it gets what the note needs' is "$(step 2 pause)" '2. No other conversation can reach the jobs, agents and commands of this one. So get what you do not hold of them: of each scheduled job, its schedule and its whole prompt; of each agent that has not finished, its task as a brief for a new one, and where it stands; of a loop or goal that starts your turn again, what it does. Run `ligamen running` too, for the programs that outlive them, such as a test database. It can miss some that you know you started: name those in the note too. End none of them yet. '
check 'it ends what the note holds, once it is kept' is "$(step 4 pause)" '4. If it printed anything but `paused, safe to close`, end nothing: say what it printed, and that the conversation is not safe to close, and stop here. Else delete the jobs, end such a loop or goal, and stop the agents and commands you started, unless the person wants one left running. For the programs that the note names, follow the last line of `ligamen running`. Leave any other: the next conversation looks for them too. '
check 'it corrects its note, and says it last' is "$(step 5 pause)" '5. If the note is no longer true, as when a stop was refused or an agent gave something back, do step 3 again with the whole note, corrected. Then say `paused, safe to close`, if that is what the last one printed; if it did not, the first note stands: say what it lacks. '
check 'it removes no file: that is for who finishes the work' is "$(sed '1,/^# Pause/d' "$root/skills/pause/SKILL.md" | grep -ciwE 'remove|temporary folder can stay')" 0
check 'it does about the others what it was told then, and a wake never waits' is "$(sed -n '/^7\. /,$p' "$root/skills/pause/SKILL.md" | tr '\n' ' ' | tr -s ' ')" '7. If Ligamen said with this command that other conversations were asked to pause, do then what it said. With `""` quoted at the top, as when Ligamen woke this conversation, never run `ligamen wait`. '
for act in 'request' 'wait'; do
  check "pause may run: $act" grep -qF "Bash(ligamen $act)" "$root/skills/pause/SKILL.md"
done
check 'what wakes names the act that answers, and the skill' is "$(grep -c 'Run ligamen request\. .*the skill ligamen:pause now, giving it nothing, up to and including the command ligamen pause' "$root/lib/hooks.sh")" 1

# What a request is worth at an age.
while read -r written now worth; do
  [ "$written" != - ] || written=
  check "a request written at $written, at $now" is "$(request_worth "$written" "$now")" "$worth"
done <<'TABLE'
1000 1000 stands
1000 1599 stands
1000 1600 old
1000 999 old
- 1000 old
10x 1000 old
TABLE

# Who was started by no agent: a process that is seen to have been given no mark.
given_to_windows
# clean <var=value...>: whether such a process, given that, is seen as one that no agent started.
clean() (
  open_window one "$@"
  sleep 1
  started_by_no_agent "$one"
  status=$?
  kill "$one"
  exit "$status"
)
check 'one that the person started' clean NOTE=plain
check 'one that Claude Code started' not clean CLAUDE_CODE_CHILD_SESSION=1
check 'one that Codex started' not clean CODEX_THREAD_ID=x
check 'a longer name is another' clean CLAUDE_CODE_CHILD_SESSIONS=1
check 'one that is gone cannot be told' not started_by_no_agent 999999
# macOS shows the environment of no program of its own, so a sleep that no window stands for shows none.
if [ ! -r /proc/self/environ ]; then
  sleep 30 &
  check 'one whose environment is not shown is not taken for unmarked' not started_by_no_agent $!
  { kill $! && wait $!; } 2>/dev/null
fi
check 'its note names the programs' holds "$(step 3 pause)" 'what a pause stops, programs too, and how to start each again'
check 'the note is alone in its reply' holds "$(step 3 pause)" 'nothing else in the same reply'
check 'one rule says what is started again' is "$(step 7 continue)" '7. Run `ligamen running`, for the programs that this work left, and follow the last line it prints. Use as it is what the work still needs, and say what you stopped. Then go on, without asking again: work where its work was. The agents, commands and scheduled jobs it had are in its note and, without one or where what was written after it differs, in `background_tasks` and `session_crons` of the newest `Stop.json` under `from.*`. A pause stops them before that file is written: what its note says it stopped still counts. Most ended with their window. Name them, start again and say which, each that is still needed, that the person did not end, and that neither runs now nor had finished: search the messages kept under `from.*` for its end. In doubt, or where doing it twice would do harm, as a deploy or a message sent, ask. '
check 'no skill says how a program is stopped' is "$(cd "$root" && grep -ilwE 'abandoned|kill|pg_ctl|thrown away' skills/*/SKILL.md)" ''
check 'the rule for stopping has one home' is "$(cd "$root" && grep -rl 'kill -9' lib skills docs README.md)" lib/acts.sh
# A look at every conversation asks for the taken folders once for each: the store is listed once.
mkdir -p "$store/a" "$store/b/from.1.a" "$store/c/from.2.a" "$store/b/from.3.xa"
shown() { printf '%s ' "$1"; }
check 'a conversation has its folder and each that was taken of it' is "$(each_folder a shown)" 'a b/from.1.a c/from.2.a '
each_folder a true
mkdir -p "$store/d/from.4.a"
check 'listed once by a process, however many ask' is "$(each_folder a shown)" 'a b/from.1.a c/from.2.a '
holder_of a
check 'who holds a work is read from that listing' is "$HOLDER" c
finish e
holder_of a
check 'which is made again once a folder may have moved' is "$HOLDER" d
check 'the core names no agent and no software' is "$(cd "$root" && grep -il 'claude\|codex\|vscode' bin/ligamen lib/*.sh)" ''
check 'only the repository knows where things are' is "$(cd "$root" && grep -rl STORE bin lib)" lib/store.sh
done_testing
