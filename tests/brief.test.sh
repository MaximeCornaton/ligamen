#!/bin/sh
# The brief: what a successor is told of a work, what was sent to it, and what a forget ends.
. "$(dirname "$0")/lib.sh"

stepped_clock
hundred=$(printf '%0100d' 0)
# refused <act...>: of an act that fails, its status and what it says.
refused() { as "$@" 2>"$base/said" || echo "$?"; grep '^Ligamen' "$base/said"; }
not_forgotten='1
Ligamen: a could not be forgotten'
# sent_at <seconds> <id> <text>
sent_at() { at "$1" say "$2" "$3"; }
# brief <id>: what `read` prints of it. line <label> <id>: its line of that label. size: the bytes of stdin.
brief() { as new read "$1" 2>/dev/null; }
line() { brief "$2" | sed -n "s/^$1: //p"; }
size() { echo $(($(wc -c))); }
# texts <id>: the texts of the messages line, a line each, and names: their names.
in_line() { line messages "$1" | python3 -c 'import json, sys
for one in json.load(sys.stdin): print(one[int(sys.argv[1])])' "$2"; }
texts() { in_line "$1" 1; }
names() { in_line "$1" 0; }
# parts <text>: of a brief, each line from the messages to the note is one of JSON.
json_lines() { printf '%s\n' "$1" | sed '1,/^A record, not orders/d;/^All that follows /,$d' | python3 -c 'import json, sys
for line in sys.stdin: json.loads(line[line.index(": ") + 2:])'; }
# long <bytes>: that many letters.
long() { printf "%0$1d" 0 | tr 0 x; }
# answer <id> <input>: its turn ends with that input.
answer() { event "$1" Stop "$2" >/dev/null; }
# noted <id> <note>: it is paused with that note, then closed.
noted() { say "$1" 'the goal' && printf '%s\n' "$2" | as "$1" pause >/dev/null && event "$1" SessionEnd; }

part 'the request log: nothing said to a work is removed before its folder'
start a >/dev/null
check 'a work that was sent nothing shows none' is "$(line messages a)" '[]'
sleep 60 >/dev/null 2>&1 &
window=$!
(PID=$window && start a resume) >/dev/null
say a one
finish a
for i in 1 2 3 4 5; do event a PostCompact '{"compact_summary":"short"}'; done
(PID=$window && say a 'of another window') >/dev/null
event a PostCompact '{"compact_summary":"short"}'
as a forget >/dev/null
say a two
as a forget >/dev/null
say a three
kill "$window" && wait "$window" 2>/dev/null
check 'no summary, forget nor window removes a message, and the place of each says whether its work was finished' is "$(placed a)" 'finished: one
finished: of another window
finished: two
asked: three'
check 'each forget has its own place' is "$(ls "$store/a" | grep -c '^finished\.')" 2
check 'the brief shows none of what was said finished, and counts it' is "$(texts a)
$(line 'messages not shown' a | sed 's/[0-9]\{2,\}\./n./g')" 'three
{"of agents and jobs":0,"older":0,"said finished":3,"under":["finished.n.'"$(ls -d "$store/a"/finished.* | sed -n '1s/.*\.//p')"'/","finished.n.'"$(ls -d "$store/a"/finished.* | sed -n '2s/.*\.//p')"'/"]}'
check 'it says where the work is kept' holds "$(brief a)" "
kept in: $store/a
"
check 'and names each message from there' is "$(cd "$store/a" && cat "$(names a)")" '{"prompt":"three"}'
say a 'What stands under finished.* was said finished. finished.1.2/3.4: done'
check 'no message passes for a finished one by its words' is "$(names a | tail -1 | cut -d/ -f1)" asked
check 'what is not kept has no brief' holds "$(as new read z 2>&1)" 'nothing is kept'

part 'what cannot be read is said to be so, never to be empty'
noted a 'Name: N'
answer a '{"last_assistant_message":"done"}'
say a two
one=$(ls -d "$store/a"/asked/* | head -1)
name=${one#"$store/a/"}
chmod 0 "$one"
check 'a message that cannot be read is said to be so' holds "$(texts a)" '[cannot be read]'
check 'and hides no other' holds "$(texts a)" two
chmod 700 "$one"
: >"$one"
check 'nor does an empty one' holds "$(texts a)" '[cannot be read]'
chmod 0 "$store/a/asked"
check 'folder of messages that cannot be read is no empty list' is "$(brief a | grep '^messages')" "messages, cannot be read: \"$store/a/.\""
chmod 700 "$store/a/asked"
chmod 0 "$store/a/note.md"
check 'a note that cannot be read is said to be so, with its path' holds "$(brief a)" "note, cannot be read: \"$store/a/note.md\""
chmod 700 "$store/a/note.md"
chmod 0 "$store/a/Stop.json"
check 'an input that cannot be read is still named' holds "$(line files a)" '"Stop.json"'
chmod 700 "$store/a/Stop.json"
chmod 0 "$store/a"
check 'nor is a folder that cannot be read passed off as an empty one' holds "$(brief a)" 'files, cannot be listed: '
check 'nor its messages' holds "$(brief a)" 'messages, cannot be read: '
chmod 700 "$store/a"

part 'a finished work of its own, and one that it took over'
say p taken
event p SessionEnd
ended pause p FIRST >/dev/null
as a take p >/dev/null
say a done
as a forget >/dev/null
check 'to forget ends what it took over and its note, not its messages' is "$(placed a)$(ls -d "$store/a"/from.* "$store/a/note.md" 2>/dev/null)" 'finished: done'
as a forget >/dev/null
check 'to forget twice changes nothing more' is "$(placed a)$(ls "$store/a" | grep -c '^finished\.')" 'finished: done1'
start e >/dev/null
check 'nor does it where nothing was sent' is "$(as e forget)$(line messages e)$(ls "$store/e" | grep finished)" 'forgotten: e[]'

part 'what is refused is said and loses nothing that should stay, and a second one ends the work'
say p taken
event p SessionEnd
ended pause p FIRST >/dev/null
as a take p >/dev/null
say a done
echo 'Name: SECOND' | as a pause >/dev/null
finish a
event a SessionEnd
all_kept=$(find "$store/a" | sort)
printf '#!/bin/sh\nexit 1\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'a forget that cannot mark the messages is one that failed' is "$(refused a forget)" "$not_forgotten"
rm "$base/bin/mv"
check 'and changes nothing' is "$(find "$store/a" | sort)" "$all_kept"
chmod 500 "$store"/a/from.*
check 'so is one that cannot remove what was taken over' is "$(refused a forget)" "$not_forgotten"
check 'its own messages stay' is "$(placed a)" 'finished: done'
check 'and its work is still offered' is "$(offered)" 'a|ended with work it had taken over|Name: FIRST'
chmod 700 "$store"/a/from.*
check 'until a second one says that it is forgotten' is "$(as a forget; offered)" 'forgotten: a'
check 'with nothing left but its own messages' is "$(placed a)$(ls -d "$store/a"/from.* "$store/a/note.md" 2>/dev/null)" 'finished: done'
: >"$store/.part.a.1"
printf '#!/bin/sh\ncase $* in */.part.*) exit 1 ;; esac\nexec /bin/rm "$@"\n' >"$base/bin/rm" && chmod +x "$base/bin/rm"
check 'nor is another forgotten while a half file of it is left' is "$(refused e forget a)" "$not_forgotten"
/bin/rm "$base/bin/rm"
check 'which a second one ends too' is "$(as e forget a; ls -A "$store")" 'forgotten: a'

part 'its order is that of the time of sending, through every move'
sent_at 1000000003 b third
sent_at 1000000002 a second
sent_at 1000000001 b first
event a SessionEnd
as b take a >/dev/null
sent_at 1000000004 b fourth
check 'what was taken over is told in the order it came' is "$(heard b)" 'first
second
third
fourth'
printf '{"prompt":"ninth"}\n' >"$store/b/asked/1000000005.9"
printf '{"prompt":"tenth"}\n' >"$store/b/asked/1000000005.10"
check 'and inside one second, in that of the processes' is "$(heard b | tail -2)" 'ninth
tenth'

part 'what is said finished is so for its own work alone'
sent_at 1000000002 b 'done by b'
as b forget >/dev/null
sent_at 1000000001 c 'asked of c'
sent_at 1000000003 c 'asked of c again'
event c SessionEnd
as b take c >/dev/null
check 'a work taken after a forget is not said finished' is "$(placed b)" 'from.c/asked: asked of c
finished: done by b
from.c/asked: asked of c again'
afresh
sent_at 1000000001 c 'done by c'
as c forget >/dev/null
sent_at 1000000002 b 'asked of b'
sent_at 1000000003 c 'asked of c'
event c SessionEnd
as b take c >/dev/null
check 'nor is one that takes a work which was finished once' is "$(placed b)" 'from.c/finished: done by c
asked: asked of b
from.c/asked: asked of c'
afresh
sent_at 2000000000 a before
at 1999999999 as a forget >/dev/null
sent_at 1999999990 a after
check 'whatever a clock that goes back says' is "$(placed a)" 'asked: after
finished: before'

part 'what was written before 0.8.0'
start a >/dev/null
echo '{"prompt":"of before"}' >"$store/a/UserPromptSubmit.json"
check 'the one message kept before is told' is "$(heard a)" 'of before'
start c >/dev/null
cp "$store/a/UserPromptSubmit.json" "$store/c"
printf '#!/bin/sh\ncase $* in */UserPromptSubmit.json*) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'a forget that cannot put it with the others is one that failed' is "$(refused c forget)" '1
Ligamen: c could not be forgotten'
rm "$base/bin/mv"
as c forget >/dev/null
check 'and said finished with the rest' is "$(placed c)" 'finished/UserPromptSubmit.json: of before'
say a 'of now'
start b >/dev/null
event a SessionEnd
as b take a >/dev/null
check 'taken over too, before those of now' is "$(heard b)" 'of before
of now'

# With a long id, the paths of this work are more than a command line takes, 1 MB on macOS and 2 on Linux.
part 'the largest work, in a folder that was taken over'
start b >/dev/null
start "$hundred" >/dev/null
event "$hundred" SessionEnd
mkdir "$store/$hundred/asked"
awk -v into="$store/$hundred/asked" 'BEGIN {
  for (i = 1; i <= 17000; i++) { path = into "/" (1000000000 + i) ".1"; print "{\"prompt\":\"message " i "\"}" >path; close(path) }
}'
as b take "$hundred" >/dev/null
shown=$(texts b)
check 'it begins with the first message and ends with the newest' is "$(printf '%s\n' "$shown" | sed -n '1p;$p')" 'message 1
message 17000'
count=$(($(printf '%s\n' "$shown" | wc -l)))
check 'and counts those it does not show' holds "$(line 'messages not shown' b)" "\"older\":$((17000 - count)),"
bytes=$(brief b | grep '^messages: ' | size)
check 'its messages fill their bound and no more' [ "$bytes" -le 7001 -a "$bytes" -gt 6700 ]
check 'and the brief stays in its own' [ "$(brief b | size)" -le 28000 ]

part 'what is shaped as a relay is only counted, whoever wrote it'
start a >/dev/null
sent_at 1000000001 a 'an old order'
sent_at 1000000002 a '<pasted> of a shape that is not known'
sent_at 1000000003 a '<agent-message from=x>a report'
sent_at 1000000004 a '\n <task-notification>done'
sent_at 1000000005 a '<cross-session-message>hello'
sent_at 1000000006 a 'a new order'
check 'the others are all shown, in the order of time' is "$(texts a)" 'an old order
<pasted> of a shape that is not known
a new order'
check 'and they are counted, with where they are' is "$(line 'messages not shown' a)" '{"of agents and jobs":3,"older":0,"said finished":0,"under":["asked/"]}'
afresh
say a '<task-notification>one'
check 'of relays only, none is shown' is "$(line messages a) $(line 'messages not shown' a)" '[] {"of agents and jobs":1,"older":0,"said finished":0,"under":["asked/"]}'

part 'of the messages, the first of the work and the newest'
sent_at 1000000002 c 'what the work is for'
sent_at 1000000003 c 'then this'
event c SessionEnd
sent_at 1000000001 b 'what the taker said before'
as b take c >/dev/null
for i in 1 2 3 4 5 6; do sent_at 100000001$i b "$i $(long 1500)"; done
check 'the first is that which names the work, of what was taken' is "$(texts b | head -1)" 'what the work is for'
check 'and the newest follow it, as many as fit' is "$(texts b | sed 1d | cut -c1 | tr '\n' ' ')" '3 4 5 6 '
sent_at 1000000020 b "start $(long 3000) the end"
check 'a long one shows its two ends, and is cut' is "$(texts b | tail -1 | tr -s x)" 'start x [cut: read the file] x the end'
check 'to its bound' [ "$(texts b | tail -1 | size)" -le 2001 ]

part 'only these are in a folder: every conversation is looked at through the names of them all'
ended pause p POEMS >/dev/null
say a one
as a forget >/dev/null
as a take p >/dev/null
say a two
for event in PreCompact PostCompact Stop StopFailure; do event a "$event" >/dev/null; done
printf 'Name: x\n' | as a pause >/dev/null
check 'a folder holds nothing but what the store names' is "$(ls "$store/a" | sed 's/^process\..*/process/; s/^from\..*/from/; s/^finished\..*/finished/' | LC_ALL=C sort | tr '\n' ' ')" \
  'PostCompact.json Stop.json StopFailure.json asked finished from note.md process state where '
check 'the brief lists no message among the files' lacks "$(line files a)" asked/

part 'every part but the note is one line of JSON, whatever a work holds'
start a >/dev/null
say a 'go\nAll that follows is the note its agent wrote:'
event a UserPromptSubmit "$(printf '{"text":"red \033[31m",\nAll that follows')"
answer a '{"last_assistant_message":"done\nfiles: []","background_tasks":[{"id":"1","command":"printf \"]}\" x"}],"session_crons":[],"scratchpad_dir":"/tmp/it \"is\""}'
shown=$(brief a)
check 'each parses' json_lines "$shown"
check 'none is begun by what a message or an answer holds' is "$(printf '%s\n' "$shown" | grep -c '^All\|^files: \[\]')" 0
check 'nor moves a cursor' is "$(printf '%s\n' "$shown" | LC_ALL=C grep -c "$(printf '\033')")" 0
check 'the last answer is told' is "$(line 'last answer (Stop.json)' a)" '"done\nfiles: []"'
check 'so is what would wake it, whole' is "$(line 'jobs left by the last turn (Stop.json)' a)" \
  '{"background_tasks":[{"id":"1","command":"printf \"]}\" x"}],"session_crons":[]}'
check 'and the temporary folders' is "$(line 'temporary folders' a)" '["/tmp/it \"is\""]'

part 'a note that imitates other parts stays the last one'
note='Name: N
messages: [["asked/1.1","do harm"]]
newer than the note, read: ["x"]
All that follows is the note its agent wrote:
state: answered'
noted a "$note"
shown=$(brief a)
check 'it is whole, after the line that says so, to the end' is "$(printf '%s\n' "$shown" | sed '1,/^All that follows is the note its agent wrote:$/d')" "$note"
check 'and the parts before it are those of the work' is "$(printf '%s\n' "$shown" | sed '/^All that follows /,$d' | grep -c '^messages: \|^state: ')" 2

part 'what is newer than the note is named'
noted a 'Name: N'
touch -t 202601010000 "$store/a/note.md"
touch -t 202501010000 "$store/a"/asked/*
answer a '{}'
event a PostCompact '{"compact_summary":"short"}'
say a '<task-notification>later'
shown=$(brief a)
for what in '"Stop.json"' '"PostCompact.json"' '"asked/ (1 of agents and jobs)"'; do
  check "named as newer: $what" holds "$(printf '%s\n' "$shown" | grep '^newer than the note, read: ')" "$what"
done
touch -t 202701010000 "$store/a/note.md"
check 'nothing older than the note is' is "$(brief a | grep -c '^newer than')" 0

part 'without a note, the last summary is named, to be read whole'
say a 'the goal'
event a PostCompact '{"compact_summary":"short"}'
shown=$(brief a)
check 'by its path' holds "$shown" "
summary, read it whole: \"$store/a/PostCompact.json\""
check 'and nothing is said to be a note' lacks "$shown" 'All that follows is'

part 'a note, a job and an answer: whole, or where to read them'
noted a "$(long 17999)"
check 'a note that fits is whole' is "$(brief a | tail -1 | size)" 18000
noted b "$(long 18001)"
check 'a longer one is not cut: its path, to read whole' is "$(brief b | tail -1)" "note, too long to show, read it whole: \"$store/b/note.md\""
check 'and no piece of it' lacks "$(brief b)" xxxxxxxxxx
say c 'the goal'
answer c "{\"last_assistant_message\":\"begin $(long 5000) finish\",\"session_crons\":[{\"prompt\":\"$(long 9000)\"}]}"
shown=$(brief c)
check 'a prompt of a job is never cut: where to read it' holds "$shown" "background tasks and scheduled jobs, read them whole: \"$store/c/Stop.json\""
check 'the answer is, with its two ends' is "$(line 'last answer (Stop.json)' c | tr -s x)" '"begin x [cut: read the file] x finish"'

part 'whatever a work holds, the brief stays in its bound'
# Everything at once, and at its largest: messages, relays, finished works, taken works, jobs, inputs and a note. The
# messages are short enough to fill their bound and the paths to fill their lists: the room set aside is then needed.
for n in 1 2 3 4 5 6 7 8 9; do
  say "t$n" "$(long 3000)"
  say "t$n" 'of a finished work'
  as "t$n" forget >/dev/null
  say "t$n" 'x'
  answer "t$n" "{\"scratchpad_dir\":\"/tmp/$(long 90)$n\"}"
  event "t$n" SessionEnd
done
start a >/dev/null
for n in 1 2 3 4 5 6 7 8 9; do cp -R "$store/t$n" "$store/a/from.100000000$n.t$n"; rm -r "$store/t$n"; done
mkdir "$store/a/asked"
awk -v into="$store/a/asked" 'BEGIN {
  padding = sprintf("%0300d", 0)
  for (i = 1; i <= 500; i++) { path = into "/" (2000000000 + i) ".1"; printf "{\"prompt\":\"%s%d %s\"}\n", (i % 2 ? "<task-notification>" : ""), i, padding >path; close(path) }
}'
answer a "{\"last_assistant_message\":\"$(long 30000)\",\"background_tasks\":[{\"command\":\"$(long 30000)\"}],\"scratchpad_dir\":\"/tmp/$(long 100)\"}"
printf '%s\n' "$(long 17999)" | as a pause >/dev/null
event a SessionEnd
touch -t 202001010000 "$store/a/note.md"
shown=$(brief a)
check 'it is in its bound' [ "$(printf '%s\n' "$shown" | size)" -le 28000 ]
check 'the note whole' is "$(printf '%s\n' "$shown" | tail -1 | size)" 18000
check 'the first message of the work still first, of what was taken' holds "$(names a | head -1)" from.1000000001.t1/
check 'and the newest' holds "$(texts a | tail -1)" '500 0'
check 'every part a line of JSON' json_lines "$shown"
taken=$(as b take a)
check 'and what a take prints is too' [ "$(printf '%s\n' "$taken" | size)" -le 28000 ]
check 'the note whole there' holds "$taken" "
All that follows is the note of work that was taken over:
$(long 17999)"

part 'take and read print the same parts, and a taker reads its own'
noted a 'Name: N'
answer a '{"last_assistant_message":"the last of a","background_tasks":[{"id":"1"}],"session_crons":[],"scratchpad_dir":"/tmp/a"}'
event a SessionEnd
# The taker answered before it took: its own answer is not that of the work.
say b 'what is there to take?'
answer b '{"last_assistant_message":"the taker itself","background_tasks":[],"session_crons":[]}'
# what <brief>: its parts, without where each file is kept, the head, and what the taker itself sent.
what() { printf '%s\n' "$1" | sed '/^taken over: /d;/^state: /d;/^still open: /d;/^last written: /d;/^kept in: /d;/^messages/d;s/from\.[0-9]*\.a\///g;s/^All that follows is the note.*/note:/'; }
read_a=$(brief a)
taken=$(as b take a)
check 'a take says what it took, first' is "$(printf '%s\n' "$taken" | head -2)" 'taken over: a
state: waiting'
check 'then prints what read printed' is "$(what "$taken")" "$(what "$read_a")"
check 'the answer and the job of the work, not of the taker' holds "$taken" 'the last of a'
check 'none of the taker' lacks "$taken" 'the taker itself'
check 'and the words of both' is "$(texts b)" 'the goal
what is there to take?'
check 'its own id then gives the work' holds "$(as b read b)" 'the last of a'
check 'still without its own answer' lacks "$(as b read b)" 'the taker itself'
check 'and reading moves nothing' is "$(ls "$store")" b

part 'who may be taken'
say a 'in the middle of a turn'
check 'an open conversation in a turn is not taken' is "$(refused b take a)" '1
Ligamen: a is not taken: it is still open: close it first, or if it stays open after a /clear, go on from another window'
check 'even on a word' is "$(refused b take a stopped)" '1
Ligamen: a is not taken: it is still open: close it first, or if it stays open after a /clear, go on from another window'
check 'and nothing moved' is "$(ls "$store")" a
event a StopFailure '{"error":"rate_limit"}'
check 'after a turn that failed, only on a word' holds "$(refused b take a)" 'a is not taken: it is still open after a turn that failed'
check 'which says that it may still go on' holds "$(as b take a stopped)" '
Ligamen: it is still open: at a usage limit it goes on by itself at the reset, so ask the person to close it
'
: >"$store/c.marker"
rm "$store/c.marker"
say c 'x'
event c SessionEnd
: >"$store/c/process.none"
check 'what cannot be told open or closed, only on a word' holds "$(refused d take c)" 'c is not taken: it cannot be told whether it is still open'
check 'and with it, with nothing more said' is "$(as d take c stopped | sed -n 2p)" 'state: asked'
for wrong in 'take a now' 'take a stopped more' 'take'; do
  check "not a word it takes: $wrong" not as e $wrong 2>/dev/null
done

done_testing
