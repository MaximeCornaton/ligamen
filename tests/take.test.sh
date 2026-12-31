#!/bin/sh
# Work taken over: it goes from one conversation to the next, and has one place.
. "$(dirname "$0")/lib.sh"

part 'work goes from one conversation to the next'
ended pause a POEMS >/dev/null
ask b
check 'one takes the work over' is "$(took b take a)" 'taken over: a'
check 'it is not offered while that one works' is "$(offered)" ''
check 'which, taking it again, is told how to read it' is "$(as b take a 2>&1)" 'Ligamen: this conversation took the work of a: run ligamen read b'
finish b
check 'nor between two turns' is "$(offered)" ''
check 'the old one hears of it' holds "$(ask a)" 'conversation b took over the earlier work'
finish a
check 'another cannot take it, and hears who has it' holds "$(as c take a 2>&1)" 'taken over by b: that is the one to go on with'
check 'and takes nothing' is "$(ls "$store/c" 2>/dev/null)" ''
rm -r "$store/a"
for act in take read; do check "even once nothing else is kept of it, to $act" holds "$(as c "$act" a 2>&1)" 'taken over by b'; done
event b SessionEnd
check 'once that one ended, it is offered again with its name' is "$(offered)" 'b|ended with work it had taken over|Name: POEMS'
check 'with its note' holds "$(as c read b)" 'All that follows is the note of this work:
Name: POEMS'
ended fail_at b
as c take b >/dev/null
fail_at c
check 'from one to the next, whatever stops them' is "$(offered)" 'c|stopped by an error|Name: POEMS'
check 'all of the line is in one place' is "$(ls "$store/c" | grep -c '^from\.')" 2
check 'and the first one hears of the last, and how to take it back' holds "$(ask a)" 'conversation c took over the earlier work of this one. Delete the scheduled jobs that moved there. When the person says to go on with that work here: skill ligamen:continue c,'
event c SessionEnd
as a take c >/dev/null
check 'it can come back to the first' is "$(ask a)" ''
fail_at a
check 'which is offered in turn' is "$(offered)" 'a|stopped by an error|Name: POEMS'
pause a VERSES >/dev/null
check 'a new note speaks for the whole line' is "$(offered)" 'a|paused|Name: VERSES'
check 'and nothing of the line is removed' is "$(grep -rl POEMS "$store/a" | wc -l | tr -d ' ')" 1

# The window of each stays open: the process of this test.
kept_open='is not taken: it is still open'
part 'a paused conversation whose window stayed open'
rested a POEMS >/dev/null
check 'is not taken without the word of the person' holds "$(as b take a 2>&1)" 'it is still open after its pause, and what is typed there starts it again: ask the person to close it, or on their word that it has stopped, add stopped after the id'
taken=$(as b take a stopped)
check 'and is taken on that word' is "$(printf '%s\n' "$taken" | sed -n 1,2p)" 'taken over: a
Ligamen: the old one is still open, and is to be closed first: what is typed there starts it again'
check 'and only once' holds "$(as c take a stopped 2>&1)" 'taken over by b'
check 'the old window is told so when it is typed in' holds "$(ask a)" 'conversation b took over the earlier work'

part 'a message queued during a turn, whose Stop then comes'
say a 'first task'
say a 'second task'
finish a
check 'an answer is no rest: it is not taken, whatever the person says' holds "$(as b take a stopped 2>&1)" "$kept_open"

part 'a pause queued during a turn, the note written, its turn not over'
say a 'first task'
say a '/ligamen:pause'
finish a
/bin/sleep 1
printf 'Name: POEMS\n' | as a pause >/dev/null
check 'the Stop of the turn before is older than the note' holds "$(as b take a stopped 2>&1)" "$kept_open"

part 'a message typed after the pause'
rested a POEMS >/dev/null
say a more
check 'at its turn it is not taken' holds "$(as b take a stopped 2>&1)" "$kept_open"
/bin/sleep 1
finish a
check 'nor once that turn is over: it may have set another one going' holds "$(as b take a stopped 2>&1)" "$kept_open"

part 'a pause that left a job to wake it'
rested a POEMS >/dev/null
event a Stop '{"session_crons":[{"id":"1"}]}'
check 'is not taken' holds "$(as b take a stopped 2>&1)" "$kept_open"

part 'two notes in one pause'
ask a >/dev/null
/bin/sleep 1
printf 'Name: POEMS\n' | as a pause >/dev/null
printf 'Name: VERSES\n' | as a pause >/dev/null
check 'between them and the end of the turn it is not taken' holds "$(as b take a stopped 2>&1)" "$kept_open"
/bin/sleep 1
finish a
check 'after it, it is, with the last one' holds "$(as b take a stopped 2>&1)" 'Name: VERSES'

part 'times that fall in one second, where no order is known'
rested a POEMS >/dev/null
touch -r "$store/a/note.md" "$store/a/state"
check 'the end of a turn in the second of the note proves nothing' holds "$(as b take a stopped 2>&1)" "$kept_open"
rested a POEMS >/dev/null
second=$(LC_ALL=C date -r "$store/a/note.md" +%s)
printf '{"prompt":"queued"}\n' >"$store/a/asked/$second.1"
check 'nor does a message of that second count as before it' holds "$(as b take a stopped 2>&1)" "$kept_open"

part 'what the old conversation does later is new work'
ended pause a FIRST >/dev/null
as b take a >/dev/null
ended pause a SECOND >/dev/null
check 'new work of the old one is offered by itself' is "$(offered)" 'a|paused|Name: SECOND'
check 'to another too' is "$(took c take a)" 'taken over: a'
check 'and each keeps its own' is "$(cat "$store"/b/from.*/note.md "$store"/c/from.*/note.md | grep Name)" 'Name: FIRST
Name: SECOND'
mv "$store"/b/from.*.a "$store/b/from.9999999999.a"
check 'the last one that took it is the one it hears of, whatever its name' holds "$(ask a)" 'conversation b took over'
start e >/dev/null
held_by_b='its earlier work was taken over by: b'
check 'and the one to read' is "$(as e read a | sed -n 4p)" "$held_by_b"
say a since
check 'what was sent since is not told as if it was all' holds "$(as e read a)" "$held_by_b
"
check 'and it is shown' holds "$(as e read a)" ': since'
: >"$store/.part.a.1"
: >"$store/.part.ab.1"
check 'nor is what was taken forgotten with the rest' is "$(as e forget a)" "forgotten: a
$held_by_b"
check 'half files are, its own alone' is "$(ls -A "$store" | grep part)" .part.ab.1
start a >/dev/null
check 'nor does none sent since pass for none ever sent' holds "$(as e read a)" "$held_by_b
"
check 'which shows none' is "$(as e read a | grep -c '^messages')" 0
afresh
ended say a one
as b take a >/dev/null
event b SessionEnd
as a take b >/dev/null
for act in read forget; do check "once the work is back, no other is named, to $act" lacks "$(as e "$act" a)" 'taken over by'; done

part 'one conversation, one work'
ended pause a ONE >/dev/null
ended pause b TWO >/dev/null
as c take a >/dev/null
check 'one that took work over takes no other' not as c take b 2>/dev/null
check 'nor one that is paused' not as b take c 2>/dev/null
check 'so each stays where it was' is "$(offered)$(ls "$store/c" | grep -c '^from\.')" 'b|paused|Name: TWO1'
check 'its work once finished, it is no longer offered' is "$(as c forget && event c SessionEnd && offered)" 'forgotten: c
b|paused|Name: TWO'
ended ask c >/dev/null
as c forget >/dev/null
check 'what it does after that is work like any other' is "$(offered)" 'b|paused|Name: TWO
c|cut in the middle of a turn|'
check 'no id is not an empty one' not as c forget '' 2>/dev/null
finish c
check 'where it is stays known' is "$(sed -n 2p "$store/c/where")" "$base/project"
check 'and it can go on with another' is "$(took c take b)" 'taken over: b'
event c StopFailure
check 'which is offered in turn, wherever that began' is "$(offered)" 'c|stopped by an error|Name: TWO'
as new forget c >/dev/null
check 'until the person says to forget it' is "$(offered)$(ls "$store")" ''
check 'which needs one that is kept' not as d forget ../project 2>/dev/null
ended ask a >/dev/null
as b take a >/dev/null
event a StopFailure
check 'one taken in the middle of its turn is still found if it fails after' is "$(offered)" 'a|stopped by an error|'

part 'refused, or won by one'
mkdir -p "$HOME/up" "$store"
start d >/dev/null
check 'it cannot take itself' holds "$(as d take d 2>&1)" 'does not take itself over'
check 'nor a folder that is not a conversation' holds "$(as d take ../up 2>&1)" 'nothing is kept'
check 'nor what is not kept' holds "$(as d take z 2>&1)" 'nothing is kept'
ended fail_at w
printf '#!/bin/sh\nexit 1\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'what cannot be moved is said' holds "$(as d take w 2>&1)" 'w could not be taken over'
rm "$base/bin/mv"
check 'and stays offered' is "$(offered)" 'w|stopped by an error|'
check 'one wins of many at the same time' is "$(
  for i in 1 2 3 4 5 6 7 8; do took "t$i" take w 2>/dev/null & done
  wait
)" 'taken over: w'
check 'and it is in one place' is "$(find "$store" -name 'from.*.w' | wc -l | tr -d ' ')" 1
afresh
ended fail_at x
ended fail_at y
as x take y stopped >/dev/null 2>&1 &
as y take x stopped >/dev/null 2>&1
wait
# The one taken first can take all back at once: what counts is that nothing is lost nor in two hands.
works() { (cd "$store" && find . -name StopFailure.json | cut -d/ -f2); }
check 'of two that take each other, both works are kept' is "$(works | wc -l | tr -d ' ')" 2
check 'and one conversation holds them' is "$(works | sort -u | wc -l | tr -d ' ')" 1

part 'another takes the work between the look of this one and its own rename'
ended fail_at a
start b >/dev/null
start c >/dev/null
real=$(command -v mv)
printf '#!/bin/sh\ncase $1 in\n  */.ligamen/a) "%s" "$1" "${1%%/*}/b/from.1.a" 2>/dev/null ;;\nesac\nexec "%s" "$@"\n' "$real" "$real" >"$base/bin/mv"
chmod +x "$base/bin/mv"
late=$(as c take a 2>&1)
rm "$base/bin/mv"
check 'the one that comes second is told who has the work' holds "$late" 'the work of a was taken over by b'

part 'one that was told nothing of yet takes a work from another folder'
ended fail_at a
mkdir -p "$base/elsewhere"
check 'the brief says the folder of the work, not that of who takes it' holds "$(within "$base/elsewhere" as b take a 2>/dev/null)" "
folder: $base/project
"
done_testing
