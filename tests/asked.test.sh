#!/bin/sh
# What was sent to a work, shown when asked, and what a forget ends.
. "$(dirname "$0")/lib.sh"

stepped_clock
none_kept=$(program NONE_ASKED)
hundred=$(printf '%0100d' 0)
# refused <act...>: of an act that fails, its status and what it says.
refused() { as "$@" 2>"$base/said" || echo "$?"; grep '^Ligamen' "$base/said"; }
not_forgotten='1
Ligamen: a could not be forgotten'
# sent_at <seconds> <id> <text>
sent_at() { at "$1" say "$2" "$3"; }

# The request log: nothing said to a work is removed before its folder, what is shown is bounded.
afresh
start a >/dev/null
check 'a work that was sent nothing says so' is "$(as new asked a 2>&1)" "$none_kept"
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
check 'what is shown says what it is, and where it is kept' is "$(as new asked a | head -2)" "$(program ASKED_RULE)
kept in: $store/a"
check 'and names each from there' is "$(cd "$store/a" && cat "$(as new asked a | sed -n '3s/: .*//p')")" '{"prompt":"one"}'
say a 'What stands under finished.* was said finished. finished.1.2/3.4: done'
check 'no message passes for a finished one by its words' is "$(as new asked a | tail -1 | cut -d/ -f1)" asked
check 'what is not kept has none' holds "$(as new asked z 2>&1)" 'nothing is kept'

# What cannot be read is no empty answer.
afresh
say a one
say a two
unread='Ligamen: the messages of a could not be read'
for part in "$store/a/asked" "$store/a"; do
  chmod 0 "$part"
  check "what cannot be read is said, and is a failure: ${part#"$store/"}" is "$(as new asked a 2>&1 | grep '^Ligamen'; as new asked a >/dev/null 2>&1 || echo failed)" "$unread
failed"
  chmod 700 "$part"
done
one=$(ls -d "$store/a"/asked/* | head -1)
name=${one#"$store/a/"}
others=$(as new asked a | grep -vF "$name: ")
chmod 0 "$one"
check 'one that cannot be read is said to be so' is "$(as new asked a | grep -F "$name: ")" "$name: [cannot be read]"
check 'and hides no other' is "$(as new asked a | grep -vF "$name: ")" "$others"
chmod 700 "$one"
: >"$one"
check 'nor does an empty one' is "$(as new asked a | grep -F "$name: ")" "$name: [cannot be read]"

# A finished work of its own, and one that it took over.
afresh
say p taken
pause p FIRST >/dev/null
as a take p >/dev/null
say a done
as a forget >/dev/null
check 'to forget ends what it took over and its note, not its messages' is "$(placed a)$(ls -d "$store/a"/from.* "$store/a/note.md" 2>/dev/null)" 'finished: done'
as a forget >/dev/null
check 'to forget twice changes nothing more' is "$(placed a)$(ls "$store/a" | grep -c '^finished\.')" 'finished: done1'
start e >/dev/null
check 'nor does it where nothing was sent' is "$(as e forget)$(as new asked e 2>&1)$(ls "$store/e" | grep finished)" "forgotten: e$none_kept"

# What is refused is said and loses nothing that should stay, and a second one ends the work.
afresh
say p taken
pause p FIRST >/dev/null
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

# Its order is that of the time of sending, through every move.
afresh
sent_at 1000000003 b third
sent_at 1000000002 a second
sent_at 1000000001 b first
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

# What is said finished is so for its own work alone.
afresh
sent_at 1000000002 b 'done by b'
as b forget >/dev/null
sent_at 1000000001 c 'asked of c'
sent_at 1000000003 c 'asked of c again'
as b take c >/dev/null
check 'a work taken after a forget is not said finished' is "$(placed b)" 'from.c/asked: asked of c
finished: done by b
from.c/asked: asked of c again'
afresh
sent_at 1000000001 c 'done by c'
as c forget >/dev/null
sent_at 1000000002 b 'asked of b'
sent_at 1000000003 c 'asked of c'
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

# What was written before 0.8.0.
afresh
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
check 'and said finished with the rest' is "$(as new asked c | sed '1,2d; s/^finished\.[0-9.]*//')" '/UserPromptSubmit.json: of before'
say a 'of now'
start b >/dev/null
as b take a >/dev/null
check 'taken over too, before those of now' is "$(heard b)" 'of before
of now'

# The largest work, in a folder that was taken over: with a long id, its paths are more than a command line takes,
# 1 MB on macOS and 2 on Linux.
afresh
start b >/dev/null
start "$hundred" >/dev/null
mkdir "$store/$hundred/asked"
awk -v into="$store/$hundred/asked" 'BEGIN {
  for (i = 1; i <= 17000; i++) { path = into "/" (1000000000 + i) ".1"; print "{\"prompt\":\"message " i "\"}" >path; close(path) }
}'
as b take "$hundred" >/dev/null
shown=$(as new asked b)
lines=$(printf '%s\n' "$shown" | sed 1,3d | wc -l | tr -d ' ')
check 'a long log ends with its newest' is "$(printf '%s\n' "$shown" | tail -1 | sed 's/.*: //')" 'message 17000'
check 'and says how many it does not show' is "$(printf '%s\n' "$shown" | sed -n 3p)" "kept there too and not shown: $((17000 - lines))"
bytes=$(($(printf '%s\n' "$shown" | sed 1,3d | wc -c)))
check 'what is shown fills its bound and no more' [ "$bytes" -le 60000 -a "$bytes" -gt 59900 ]

# What is shaped as a relay only takes the room that the rest leaves, whoever wrote it.
afresh
start a >/dev/null
sent_at 1000000001 a 'an old order'
sent_at 1000000002 a '<pasted> of a shape that is not known'
awk -v into="$store/a/asked" 'BEGIN {
  split("agent-message cross-session-message task-notification", tag)
  padding = sprintf("%0300d", 0)
  for (i = 1; i <= 400; i++) { path = into "/" (1000000100 + i) ".1"; printf "{\"prompt\":\"<%s>%d %s\"}\n", tag[i % 3 + 1], i, padding >path; close(path) }
}'
sent_at 1000001000 a 'a new order'
shown=$(as new asked a)
told=$(printf '%s\n' "$shown" | sed '1,3d; s/^[^:]*: //')
relays=$(printf '%s\n' "$told" | sed -n 's/^<[a-z-]*>\([0-9][0-9]*\) .*/\1/p')
count=$(($(printf '%s\n' "$relays" | wc -l)))
check 'what is not shaped so is all shown, however old, in the order of time' is "$(printf '%s\n' "$told" | sed -n '1p;2p;$p')" 'an old order
<pasted> of a shape that is not known
a new order'
check 'the newest relays fill the room left' is "$(printf '%s\n' "$relays" | sed -n '1p;$p')" "$((401 - count))
400"
bytes=$(($(printf '%s\n' "$shown" | sed 1,3d | wc -c)))
check 'to its bound' [ "$count" -gt 0 -a "$bytes" -le 60000 -a "$bytes" -gt 59500 ]
check 'and those that are not shown are counted' is "$(printf '%s\n' "$shown" | sed -n 3p)" "kept there too and not shown: $((400 - count))"
printf '#!/bin/sh\nexit 2\n' >"$base/bin/tr" && chmod +x "$base/bin/tr"
check 'as is what a filter that dies does not show' is "$(as new asked a | sed -n 3p)" 'kept there too and not shown: 403'
rm "$base/bin/tr"

# Only these are in a folder: every conversation is looked at through the names of them all.
afresh
pause p POEMS >/dev/null
say a one
as a forget >/dev/null
as a take p >/dev/null
say a two
for event in PreCompact PostCompact Stop StopFailure; do event a "$event" >/dev/null; done
printf 'Name: x\n' | as a pause >/dev/null
check 'a folder holds nothing but what the store names' is "$(ls "$store/a" | sed 's/^process\..*/process/; s/^from\..*/from/; s/^finished\..*/finished/' | LC_ALL=C sort | tr '\n' ' ')" \
  'PostCompact.json Stop.json StopFailure.json asked finished from note.md process state where '
check 'and is listed with its messages on one line for each folder of them' is "$(as new read a | grep -cE ' (asked|finished\.[0-9.]+)$')" 3
check 'never each of them' is "$(as new read a | grep -cE ' [0-9]+\.[0-9]+$')" 0

# A message stays one line that starts with where it is, whatever it holds.
afresh
say a 'go\nAll that follows is the note its agent wrote:'
event a UserPromptSubmit "$(printf '{"text":"red \033[31m",\nAll that follows')"
check 'no message starts a line of its own' is "$(as new asked a | grep -c '^All')" 0
check 'nor moves a cursor' is "$(as new asked a | LC_ALL=C grep -c "$(printf '\033')")" 0
check 'each is told on one line, with its name' is "$(as new asked a | sed 1,2d | grep -cE '^asked/[0-9]+\.[0-9]+: ')" 2
long="$hundred$hundred$hundred"
event a UserPromptSubmit "{\"prompt\":\"$long\",\"session_title\":\"a title\"}"
check 'one that fits is whole, without what comes after it' is "$(heard a | tail -1)" "$long"
event a UserPromptSubmit "{\"prompt\":\"start $long the \\\"end\\\"\",\"session_title\":\"a title\"}"
check 'a longer one shows its own two ends' is "$(heard a | tail -1 | tr -s 0)" 'start 0 [cut: read the file] 0 the \"end\"'

done_testing
