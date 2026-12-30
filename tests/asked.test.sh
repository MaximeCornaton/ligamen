#!/bin/sh
# What was sent to a work, where it is kept through every move, and what a forget ends.
. "$(dirname "$0")/lib.sh"

stepped_clock
hundred=$(printf '%0100d' 0)
# refused <act...>: of an act that fails, its status and what it says.
refused() { as "$@" 2>"$base/said" || echo "$?"; grep '^Ligamen' "$base/said"; }
not_forgotten='1
Ligamen: a could not be forgotten'
# sent_at <seconds> <id> <text>
sent_at() { at "$1" say "$2" "$3"; }

part 'the request log: nothing said to a work is removed before its folder'
start a >/dev/null
check 'a work that was sent nothing shows none' is "$(as new read a | grep -c '^messages')" 0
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
say a 'What stands under finished.* was said finished. finished.1.2/3.4: done'
check 'no message passes for a finished one by its words' is "$(placed a | tail -1 | cut -d: -f1)" asked
check 'what is not kept has no brief' holds "$(as new read z 2>&1)" 'nothing is kept'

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
check 'nor does it where nothing was sent' is "$(as e forget)$(placed e)$(ls "$store/e" | grep finished)" 'forgotten: e'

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
brief=$(as b take "$hundred")
check 'every message is kept and ordered' is "$(heard b | sed -n '1p;$p')" 'message 1
message 17000'
check 'the brief shows the newest' holds "$brief" ': message 17000
'
check 'and counts the others' holds "$brief" 'messages not shown, of agents and jobs or older: 16'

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

done_testing
