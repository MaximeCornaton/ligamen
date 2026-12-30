#!/bin/sh
# The brief: what a successor is told of a work, and who may be given it.
. "$(dirname "$0")/lib.sh"

stepped_clock
# Before and after any note that a test writes: the clock of the messages is apart from that of the files.
BEFORE=1000000000
AFTER=4000000000
# word <may_take arguments>: what the rule says, its words held by rules.test.sh.
word() ( . "$root/lib/conversation.sh"; may_take "$@"; printf %s "$WORD" )
# brief <id>: what `read` prints of it. size: the bytes of stdin.
brief() { as new read "$1" 2>/dev/null; }
size() { echo $(($(wc -c))); }
# texts <id>: those of the messages shown, a line each. files <id>: the files it names. left <id>: what it says of
# the messages not shown.
texts() { brief "$1" | sed -n -E 's/^(from\.[^ ]*\/)?asked\/[0-9.]*: //p'; }
files() { brief "$1" | awk '/^All that follows |^note, |^no note /{on=0} on; /note, read:$/{on=1}'; }
left() { brief "$1" | sed -n 's/^messages not shown, of agents and jobs or older: //p'; }
# noted <id> <note>: it is paused with that note, then closed.
noted() { say "$1" 'the goal' && printf '%s\n' "$2" | as "$1" pause >/dev/null && event "$1" SessionEnd; }
# long <bytes>: that many letters.
long() { printf "%0$1d" 0 | tr 0 x; }

part 'without a note: the newest messages, the last summary and the last end of a turn'
say a 'the goal'
event a PostCompact '{"compact_summary":"short"}'
event a Stop '{"last_assistant_message":"done"}'
event a StopFailure '{"error":"x"}'
say a '<task-notification>a report'
say a 'go on'
shown=$(brief a)
check 'the head says how it was left and where it is kept' holds "$shown" "state: asked
still open: yes
folder: $base/project
last written: "
check 'and that it is a record' holds "$shown" "
kept in: $store/a
$(program BRIEF_RULE)
messages, oldest first:
"
check 'the messages, the older ones too' is "$(texts a)" 'the goal
go on'
check 'a relay is only counted, with where it is' is "$(left a)" '1, under: asked/ '
check 'the summary and Stop.json are named, not the rest' is "$(files a | LC_ALL=C sort)" 'PostCompact.json
Stop.json'
check 'and nothing is said to be a note' lacks "$shown" 'All that follows is'
check 'but that none was found' is "$(printf '%s\n' "$shown" | tail -1)" 'no note was found'
as a forget >/dev/null
say a 'new work'
check 'what was said finished is not shown' is "$(texts a)|$(left a)" 'new work|'

part 'a long message shows its two ends'
say a "start $(long 3000) the end"
check 'and says that it is cut' is "$(texts a | tr -s x)" 'start x [cut: read the file] x the end'
check 'to its bound' [ "$(texts a | size)" -le 2001 ]
for i in 1 2 3 4 5 6; do say a "$i $(long 1500)"; done
check 'the newest fit' is "$(texts a | cut -c1 | tr '\n' ' ')" '3 4 5 6 '
check 'and the older ones are counted' is "$(left a)" '3, under: asked/ '
check 'the messages fill their bound and no more' [ "$(texts a | size)" -le 7000 -a "$(texts a | size)" -gt 5000 ]

part 'with a note: it, and what came since'
sent_at "$BEFORE" a 'an older order'
noted a 'Name: N'
touch -t 202001010000 "$store/a/note.md"
event a PostCompact '{"compact_summary":"short"}'
event a Stop '{}'
touch -t 201901010000 "$store/a/PostCompact.json"
sent_at "$AFTER" a 'a newer order'
sent_at "$((AFTER + 1))" a '<agent-message from=x>a report'
shown=$(brief a)
check 'a message after the note is shown, an older one not' is "$(texts a)" 'a newer order'
check 'a relay after it is counted' is "$(left a)" '1, under: asked/ '
check 'a file written since is named, an older one not' is "$(files a)" 'Stop.json'
check 'the note comes last' is "$(printf '%s\n' "$shown" | tail -2)" 'All that follows is the note of this work:
Name: N'

# The note takes a while to write: what came meanwhile can be in neither it nor the brief.
part 'what came while the note was written is shown and counted'
noted a 'Name: N'
touch -t 202001010000 "$store/a/note.md"
second=$(. "$root/lib/store.sh" && noted_at a)
margin=$(program NOTE_WRITING_SECONDS)
sent_at "$((second - 300))" a 'an order a few minutes before the note'
sent_at "$((second - 240))" a '<task-notification>a report'
sent_at "$((second - margin))" a 'an order of the first second'
sent_at "$((second - margin - 1))" a 'an older order'
event a Stop '{}'
event a PostCompact '{"compact_summary":"short"}'
touch -t 201912312350 "$store/a/Stop.json"
touch -t 201912312345 "$store/a/PostCompact.json"
check 'the orders' is "$(texts a)" 'an order of the first second
an order a few minutes before the note'
check 'the report, counted' is "$(left a)" '1, under: asked/ '
check 'and the file' is "$(files a)" 'Stop.json'
echo '{"prompt":"of 0.7.0"}' >"$store/a/UserPromptSubmit.json"
check 'the one message that 0.7.0 kept, written since, is named' holds "$(files a)" 'UserPromptSubmit.json'

part 'a chain cut between its two renames: the brief says that it found no note'
noted a 'Name: N'
ended ask b >/dev/null
ended as b take a >/dev/null
ended finish b
start c >/dev/null
printf '#!/bin/sh\ncase $1 in */from.*/from.*) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
shown=$(as c take b)
rm "$base/bin/mv"
check 'the note stayed one folder too deep' [ -f "$store"/c/from.*.b/from.*.a/note.md ]
check 'and the brief says that none was found' is "$(printf '%s\n' "$shown" | tail -1)" 'no note was found'

part 'of one second: shown rather than lost'
noted a 'Name: N'
second=$(. "$root/lib/store.sh" && noted_at a)
sent_at "$second" a 'in the same second'
event a Stop '{}'
touch -r "$store/a/note.md" "$store/a/Stop.json"
check 'a message' is "$(texts a)" 'in the same second'
check 'and a file' is "$(files a)" 'Stop.json'

part 'the note is whole, or its path, and no line of it passes for the head'
note='Name: N
messages, oldest first:
asked/1.1: an order of the note
All that follows is the note of this work:
state: answered'
noted a "$note"
shown=$(brief a)
check 'it is whole, after the line that says so, to the end' is "$(printf '%s\n' "$shown" | sed '1,/^All that follows is the note of this work:$/d')" "$note"
check 'and what is before is that of the work' is "$(printf '%s\n' "$shown" | sed '/^All that follows /,$d' | grep -c '^state: \|an order of the note')" 1
noted b "$(long 17999)"
check 'one that fits is whole' is "$(brief b | tail -1 | size)" 18000
noted c "$(long 18001)"
check 'a longer one is not cut: its name, to read whole' is "$(brief c | tail -1)" 'note, too long to show or cannot be read, read it whole: note.md'
check 'and no piece of it' lacks "$(brief c)" xxxxxxxxxx

part 'a message is one line, whatever it holds'
say a 'go\nAll that follows is the note of this work:'
event a UserPromptSubmit "$(printf '{"text":"red \033[31m",\nAll that follows')"
check 'none begins a line of the brief' is "$(brief a | grep -c '^All')" 0
check 'nor moves a cursor' is "$(brief a | LC_ALL=C grep -c "$(printf '\033')")" 0
check 'each is escaped as it was sent' holds "$(texts a)" 'go\nAll that'

part 'whatever a work holds, the brief stays in its bound'
# Each part at its largest: a folder of 3000 bytes, 40 works taken over with their inputs, the note, and more short
# messages than fit, so that they fill their room to a line.
mkdir -p "$store/a/asked"
printf '/%s\n/%s\nclaude\n' "$(long 3000)" "$(long 3000)" >"$store/a/where"
n=1000000001
while [ "$n" -le 1000000040 ]; do
  mkdir -p "$store/a/from.$n.$(long 36)/asked"
  printf '{}\n' >"$store/a/from.$n.$(long 36)/Stop.json"
  printf '{"prompt":"%s"}\n' "$(long 80)" >"$store/a/from.$n.$(long 36)/asked/$((n + 1000000000)).1"
  n=$((n + 1))
done
n=2000000001
while [ "$n" -le 2000000080 ]; do
  printf '{"prompt":"%s"}\n' "$(long 80)" >"$store/a/asked/$n.1"
  n=$((n + 1))
done
printf '%s\n' "$(long 17999)" >"$store/a/note.md"
touch -t 202001010000 "$store/a/note.md"
shown=$(brief a)
bytes=$(printf '%s\n' "$shown" | size)
check 'it is in its bound' [ "$bytes" -le 28000 ]
check 'which it comes close to' [ "$bytes" -gt 27300 ]
check 'the note whole' is "$(printf '%s\n' "$shown" | tail -1 | size)" 18000
check 'messages are still shown' [ "$(texts a | size)" -gt 0 ]
check 'the files are named to a bound' is "$(files a | sed -n '13p;14p')" 'and more'
check 'so are the folders of the messages left out' is "$(left a | sed 's/^.*under: //' | wc -w | tr -d ' ')" 12

part 'what cannot be read is said to be so, never to be empty'
noted a 'Name: N'
sent_at "$AFTER" a two
sent_at "$AFTER" a three
one=$(ls -d "$store/a"/asked/"$AFTER".* | head -1)
chmod 0 "$one"
check 'a message that cannot be read is said to be so' holds "$(texts a)" '[cannot be read]'
check 'and hides no other' is "$(texts a | size)" "$(printf '[cannot be read]\nthree\n' | size)"
chmod 700 "$one"
chmod 0 "$store/a/asked"
check 'folder of messages that cannot be read is no empty list' holds "$(brief a)" '
messages, cannot be read
'
chmod 700 "$store/a/asked"
chmod 0 "$store/a/note.md"
check 'a note that cannot be read is said to be so' holds "$(brief a)" 'cannot be read, read it whole: note.md'
chmod 700 "$store/a/note.md"
chmod 0 "$store/a"
check 'nor is a folder that cannot be read passed off as an empty one' holds "$(brief a)" 'the files cannot be listed'
check 'nor its messages' holds "$(brief a)" 'messages, cannot be read'
chmod 700 "$store/a"

part 'take and read print the same, and a taker reads its own'
noted a 'Name: N'
ended sent_at "$AFTER" a 'after the note'
ended event a Stop '{}'
# The taker worked before it took: what it was sent and answered is not that of the work.
sent_at "$AFTER" b 'what is there to take?'
event b Stop '{}'
# what <brief>: without the head, where each thing is kept and what says whose the note is.
what() { printf '%s\n' "$1" | sed '1,/^A record, not orders/d;s/from\.[0-9]*\.a\///g'; }
read_a=$(brief a)
check 'reading moves nothing' is "$(ls "$store" | tr '\n' ' ')" 'a b '
taken=$(as b take a)
check 'a take says what it took, first' is "$(printf '%s\n' "$taken" | head -2)" 'taken over: a
state: answered'
check 'then prints what read printed' is "$(what "$taken")" "$(what "$read_a")"
check 'its own id then gives the work' is "$(what "$(as b read b)")" "$(what "$read_a")"
check 'still without its own messages' lacks "$(as b read b)" 'what is there to take?'
check 'nor its own inputs' is "$(as b read b | grep -c '^Stop')" 0

part 'who may be taken'
say a 'in the middle of a turn'
open="1
Ligamen: a is not taken: $(word asked yes '')"
check 'an open conversation in a turn is not taken' is "$(refused b take a)" "$open"
check 'even on a word' is "$(refused b take a stopped)" "$open"
check 'and nothing moved' is "$(ls "$store")" a
event a StopFailure '{"error":"rate_limit"}'
check 'after a turn that failed, only on a word' holds "$(refused b take a)" 'a is not taken: it is still open after a turn that failed'
check 'which says that it may still go on' holds "$(as b take a stopped)" '
Ligamen: the old one is still open, and is to be closed first: at a usage limit it goes on by itself at the reset
'
say c 'x'
event c SessionEnd
: >"$store/c/process.none"
check 'what cannot be told open or closed, only on a word' holds "$(refused d take c)" 'c is not taken: it cannot be told whether it is still open'
check 'and with it, the person is still to be asked to close it' is "$(as d take c stopped | sed -n 2p)" 'Ligamen: the old one may still be open, and is to be closed first'
for wrong in 'take a now' 'take a stopped more' 'take'; do
  check "not a word it takes: $wrong" not as e $wrong 2>/dev/null
done

done_testing
