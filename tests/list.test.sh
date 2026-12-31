#!/bin/sh
# Where a work is offered, what the list says of it and how it is named.
. "$(dirname "$0")/lib.sh"

stepped_clock

# taking <id> <from>: it takes it over and goes on. The stepped clock tells the order of two takes.
taking() { event "$2" SessionEnd && as "$1" take "$2" >/dev/null; }
asked_first() {
  say "$1" "$2"
  finish "$1"
}
cut_first() {
  say "$1" "$2"
  event "$1" StopFailure
}
# named <id>: what the list says of that work, to another.
named() { as z list 2>/dev/null | grep "^$1" | cut -f5; }
work='first words: Fix the checkout page'

part 'where the work is'
pause a EARLY >/dev/null
fail_at e
git -C "$base/project" init -q
check 'work begun before git init is offered in the same folder' is "$(offered)" 'a|paused|Name: EARLY
e|stopped by an error|'
add_worktree "$base/tree"
pause a LATER >/dev/null
rm -r "$store/e"
check 'and paused after it, in every worktree' is "$(offered "$base/tree")" 'a|paused|Name: LATER'
(cd "$base" && CDPATH=.:$base GIT_DIR=$base/nowhere start d >/dev/null)
check 'whatever is exported for cd and git, with whose it is' is "$(cat "$store/d/where")" "$base/project/.git
$base/project
claude"
check 'a paused one is not offered to itself' is "$(as a list 2>/dev/null)" ''
none_left=$(program NONE_LEFT)
check 'and is told that there is no other' is "$(as a list 2>&1)|$(as a reopen vscode 2>&1)" "$none_left|$none_left"
chmod 300 "$store"
unread='1
Ligamen: ~/.ligamen cannot be read'
for act in list 'list finished' 'reopen vscode' 'read e' 'take e' 'forget e' 'forget a'; do
  # shellcheck disable=SC2086 # an act and its words
  check "$act: what cannot be read is not said to be nothing" is "$(refused a $act)" "$unread"
done
check 'nor is it paused there' is "$(pause a NOWHERE 2>&1)" "${unread#??}"
chmod 600 "$store"
check 'nor what can be read but not entered' is "$(refused a list)" "$unread"
chmod 700 "$store"
mv "$store" "$base/aside" && : >"$store" && chmod 700 "$store"
check 'nor a plain file in its place' is "$(refused a list)" "$unread"
rm "$store" && mv "$base/aside" "$store"
before=$(as a list 2>&1; offered)
printf '#!/bin/sh\n/bin/ls "$@"\n[ "$1" != -t ] || exit 1\n' >"$base/bin/ls" && chmod +x "$base/bin/ls"
check 'one that goes while they are listed takes nothing from the list' is "$(as a list 2>&1; offered)" "$before"
rm "$base/bin/ls"
mkdir "$base/other"
check 'another folder is another project' is "$(offered "$base/other")" ''
within "$base/other" ask f
event a SessionEnd
within "$base/other" as f take a >/dev/null
within "$base/other" fail_at f
check 'work taken from another project is offered in both' is "$(offered)
$(offered "$base/other")" 'f|stopped by an error|Name: LATER
f|stopped by an error|Name: LATER'
add_worktree "$base/gone"
within "$base/gone" start g >/dev/null
rm -r "$base/gone"
check 'a worktree that was removed can still be paused' is "$(within "$base/gone" pause g MERGED)" 'paused, safe to close'
check 'and is found from the others' holds "$(offered)" 'g|paused|Name: MERGED'

within "$base/gone" start h >/dev/null
check 'but not one whose project was never known' holds "$(within "$base/gone" pause h NOWHERE 2>&1)" 'is not known'
within "$base/gone" fail_at h
check 'nor is it offered to another that has none' is "$(offered "$base/nowhere")" ''

part 'Claude Code resumes a conversation from any folder, and then tells that one as its project. Its work is of each'
mkdir -p "$base/one/first" "$base/one/other" "$base/two/inner"
for project in one two; do git -C "$base/$project" init -q; done
# resumed <folder>: the conversation m, resumed there. place: where it is kept to be, now and before.
resumed() { within "$1" start m resume >/dev/null; }
place() { cat "$store/m/where"; }
within "$base/one/first" pause m MOVED >/dev/null
resumed "$base/two"
moved='m|paused|Name: MOVED'
check 'resumed from another folder, a work is still offered in all its project' is "$(offered "$base/one") $(offered "$base/one/other")" "$moved $moved"
check 'and in all the project where it runs now' is "$(offered "$base/two") $(offered "$base/two/inner")" "$moved $moved"
back_and_forth() { resumed "$base/one" && resumed "$base/two"; }
back_and_forth
once=$(place)
back_and_forth
check 'however often it comes back, no more is kept of its places' is "$(place)" "$once"
within "$base/two" pause m MOVED >/dev/null
check 'a pause forgets none' is "$(offered "$base/one")" "$moved"
event m SessionEnd
within "$base/two" ended as n take m >/dev/null
check 'nor does a conversation that takes the work' is "$(offered "$base/one")" 'n|ended with work it had taken over|Name: MOVED'
rm -rf "$base/one/.git"
check 'and its folder is known once it is no longer a repository' is "$(offered "$base/one/first")" 'n|ended with work it had taken over|Name: MOVED'
resumed "$base/nowhere"
check 'one that never was in a known project has none' is "$(sed -n 1p "$store/m/where")" ''
rm -r "$store/m"
resumed "$base/one"
resumed "$base/nowhere"
check 'a project that is known is not replaced by nothing' is "$(place)" "$base/one
$base/nowhere
claude"
two_lines="$base/new
line"
mkdir "$two_lines"
for time in 1 2 3; do resumed "$two_lines"; done
once=$(place)
resumed "$two_lines"
check 'nor is more kept each time of a folder with a line break in its name, after the first ones' is "$(place)" "$once"

part 'nothing that is not an id is one, and no folder moves the cursor of who reads it'
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
cp -R "$store/p" "$store/not an id"
check 'a folder of the store that no id names is left alone' is "$(offered | cut -d'|' -f1 | tr '\n' ' ')" 'a p '
odd=$base/$(printf 'od\033d')
mkdir "$odd"
git -C "$odd" init -q && mkdir "$odd/in"
within "$odd" ended pause o ODD >/dev/null
# What is shown of it is the name of another folder.
mkdir "$base/odd"
check 'a line goes to no folder whose name cannot be written as it is' is "$(within "$odd/in" as n reopen 2>/dev/null | tail -1)" '    claude --resume o "go on"'
check 'a folder is shown without what moves a cursor' holds "$(as n read o)" "folder: $base/odd"

part 'listed with when it was written, whatever a look did to its folder'
pause a POEMS >/dev/null
touch -t 202603050607 "$store/a/state"
start b >/dev/null
check 'a work says when it was last written' is "$(as b list 2>/dev/null | cut -f2)" 'last written 05 Mar 06:07'
rm "$store/a/state"
touch -t 202604080910 "$store/a"
check 'that of its folder when it has no state' is "$(as b list 2>/dev/null | cut -f2)" 'last written 08 Apr 09:10'
check 'reopen says when it was last written too' holds "$(as b reopen 2>/dev/null)" '  Name: POEMS (paused, last written 08 Apr 09:10)'
: >"$store/a/note.md"
check 'or after what says that it has none' holds "$(as b reopen 2>/dev/null)" 'no name (paused, last written '
check 'a conversation that sent no hook finds the work of where it stands' is "$(as never list 2>/dev/null | cut -f1)" a

part 'a conversation closed after its answer is not offered, and can still be found and taken'
say a 'three poems'
finish a
event a SessionEnd
pause p POEMS >/dev/null
start silent >/dev/null
say open 'still here'
finish open
start b >/dev/null
more=$(printf "$(program FINISHED_TOO)" 2)
check 'the list offers what was left only' is "$(as b list 2>/dev/null | cut -f1)" p
check 'and says how many more ended with an answer' holds "$(as b list 2>&1 >/dev/null)" "$more"
check 'which it shows when asked, open or not, and not one that was never sent anything' is "$(as b list finished 2>/dev/null | cut -f1,3,4 | sort)" 'a	answered	still open: no
open	answered	still open: yes'
check 'nothing else is taken for that word' not as b list all 2>/dev/null
as open forget >/dev/null
finish open
check 'one that was forgotten is in neither' is "$(as b list finished 2>/dev/null | cut -f1)" a
check 'one of them is taken like any other' is "$(took b take a)" 'taken over: a'
finish b
check 'nor is one that holds taken work, whatever it answered' lacks "$(as c list finished 2>/dev/null)" answered
check 'and there are no more' is "$(as c list finished 2>&1)" "$(program NONE_FINISHED)"
check 'nor a line that says so' lacks "$(as c list 2>&1)" 'ended with an answer'

part 'without a note, a work is named by the first words of what was first typed to it'
say a '<task-notification>a report</task-notification>'
say a '\n\n  Fix the \"checkout\" page: it\u001b fails\nand then the cart'
say a 'go on'
event a StopFailure '{"error":"rate_limit"}'
check 'the first words of the first message that no relay sent, on one line' is "$(offered)" 'a|stopped by an error|first words: Fix the "checkout" page: it\u001b fails'
say b 'one two three four five six seven eight nine ten eleven twelve thirteen fourteen'
event b StopFailure
check 'cut to a length' is "$(offered | grep '^b' | cut -d'|' -f3)" 'first words: one two three four five six seven eight nine ten eleven twel...'
say c '<agent-message from=x>a report</agent-message>'
event c StopFailure
event d StopFailure '{"error":"rate_limit"}'
check 'none without a message of that kind' is "$(offered | grep '^[cd]' | cut -d'|' -f3)" ''
event a SessionEnd
as e take a >/dev/null
event e SessionEnd
check 'a work taken over keeps the words it began with' is "$(offered | grep '^e' | cut -d'|' -f3)" 'first words: Fix the "checkout" page: it\u001b fails'
pause f POEMS >/dev/null
check 'and a note names it better' is "$(offered | grep '^f' | cut -d'|' -f3)" 'Name: POEMS'

check 'the list says what a name is' holds "$(as z list 2>&1 >/dev/null)" "$(program NAME_RULE)"
check 'and so does reopen' holds "$(as z reopen 2>&1 >/dev/null)" "$(program NAME_RULE)"
check 'which names each as the list does' holds "$(as z reopen 2>/dev/null)" 'first words: Fix the "checkout" page'

part 'a work is named by what it holds, never by what was said finished, its own nor what it took over'
say a 'Fix the checkout page'
finish a
as a forget >/dev/null
say a 'Now migrate the database'
event a StopFailure
now='first words: Now migrate the database'
check 'after a forget, the new work is named by its own words' is "$(as b list 2>/dev/null | cut -f5)" "$now"
finish a
check 'so is it once finished' is "$(as b list finished 2>/dev/null | cut -f5)" "$now"
event a SessionEnd
as b take a >/dev/null
event b SessionEnd
check 'and once taken over' is "$(as c list 2>/dev/null | cut -f5)" "$now"

part 'the name of a work never depends on the order its folders are read in, nor on what an id holds'
say a 'go on'
event a StopFailure
# brought <second> <id> <text>: a work taken over at that second, with one message, of the same second and pid for all.
brought() {
  mkdir -p "$store/a/from.$1.$2/asked" && printf '{"prompt":"%s"}\n' "$3" >"$store/a/from.$1.$2/asked/7.1"
}
for one in f b e c g d h; do brought 5 "$one" "words of $one"; done
# Read by name, then the other way round: no order of a file system, nor of awk, gives b twice by chance.
find=$(command -v find)
for order in '' -r; do
  printf '#!/bin/sh\n"%s" "$@" | LC_ALL=C sort %s\n' "$find" "$order" >"$base/bin/find" && chmod +x "$base/bin/find"
  check "of messages that nothing else tells apart, the first by its path names it (sort $order)" is "$(offered | cut -d'|' -f3)" 'first words: words of b'
done
rm "$base/bin/find"
brought 4 unfinished 'words of an id'
check 'an id that holds the word of what is finished sets nothing aside' is "$(offered | cut -d'|' -f3)" 'first words: words of an id'

part 'a name costs no program more for a message that is tried and names nothing'
say a 'Fix the checkout page'
event a StopFailure
for one in awk find sed; do
  printf '#!/bin/sh\necho >>"%s"\nexec "%s" "$@"\n' "$base/programs" "$(command -v "$one")" >"$base/bin/$one"
  chmod +x "$base/bin/$one"
done
# cost: the programs that one list starts, of those three.
cost() { rm -f "$base/programs" && as b list >/dev/null 2>&1 && echo "$(($(wc -l <"$base/programs")))"; }
one=$(cost)
for two in 1 2 3; do printf '{"prompt":"<task-notification>r</task-notification>"}\n' >"$store/a/asked/$two.1"; done
check 'three that name nothing before it' is "$(cost)" "$one"
check 'and it is the one that names' is "$(offered | cut -d'|' -f3)" 'first words: Fix the checkout page'
rm "$base/bin/awk" "$base/bin/find" "$base/bin/sed"

part 'as many messages are read for a name as the pages say, and no more'
say a 'Fix the checkout page'
event a StopFailure
mv "$store/a/asked"/* "$store/a/asked/20.1"
relays() {
  for one in $1; do printf '{"prompt":"<task-notification>a report</task-notification>"}\n' >"$store/a/asked/$one.1"; done
}
relays '1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19'
check 'the twentieth message can name a work' is "$(offered | cut -d'|' -f3)" 'first words: Fix the checkout page'
relays 0
check 'the one after it does not' is "$(offered | cut -d'|' -f3)" ''

part 'what a message begins with does not hide its words, and nothing in them turns a line around'
say a "$(printf '%70s' '')Fix it"
event a StopFailure
say b "$(printf 'one\177two\302\233three\342\200\256four\342\201\247five')"
event b StopFailure
say d "$(printf 'one\330\234two\342\200\216three\342\200\217four')"
event d StopFailure
say e "$(printf '%59s' '' | tr ' ' x)$(printf '\303\251')$(printf '%9s' '' | tr ' ' y)"
event e StopFailure
check 'nor a mark that says which way to read' is "$(as c list 2>/dev/null | grep '^d' | cut -f5)" 'first words: onetwothreefour'
check 'a cut leaves no half of a character' is "$(as c list 2>/dev/null | grep '^e' | cut -f5)" "first words: $(printf '%59s' '' | tr ' ' x)..."
check 'a long blank start is no name' is "$(as c list 2>/dev/null | grep '^a' | cut -f5)" 'first words: Fix it'
check 'no control character nor change of direction is in one' is "$(as c list 2>/dev/null | grep '^b' | cut -f5)" 'first words: onetwothreefourfive'

part 'a conversation that was only typed a command of Ligamen holds no work, however it was left'
say answered '/ligamen:reopen'
finish answered
ended say cut '/ligamen:reopen new'
say failed '/ligamen:continue gone stopped'
event failed StopFailure
say codex '$ligamen:reopen'
event codex StopFailure
say two '/ligamen:reopen vscode'
say two '/ligamen:continue gone'
finish two
check 'it is not offered' is "$(offered)" ''
check 'nor counted at a start' lacks "$(start z)" 'unfinished'
check 'nor among the finished' is "$(as z list finished 2>&1)" "$(program NONE_FINISHED)"
check 'nor named or opened by reopen' is "$(as z reopen 2>&1)" "$(program NONE_LEFT)"
event failed SessionEnd
check 'and can still be taken by who names it' is "$(took z take failed)" 'taken over: failed'

part 'with anything more, it is work, and a command does not name it'
say a '/ligamen:continue 8c0fbfa5-05bd-4a1e-9d55-2f6b7c1a9e10 stopped'
say a '/ligamen:reopen'
say a 'Fix the checkout page'
event a StopFailure
say b '/ligamen:reopen and fix the cart'
finish b
say p '/ligamen:pause'
event p StopFailure
pause n NOTED >/dev/null
say n '/ligamen:reopen'
finish n
say t '/ligamen:continue a stopped'
as t take a stopped >/dev/null
finish t
event t SessionEnd
check 'a pause, a note and work taken over are kept in sight' is "$(offered)" 'n|paused|Name: NOTED
p|stopped by an error|first words: /ligamen:pause
t|ended with work it had taken over|first words: Fix the checkout page'
check 'so is a command with more, under the words it was sent' is "$(as z list finished 2>/dev/null | cut -f1,5)" 'b	first words: /ligamen:reopen and fix the cart'

part 'once its work is finished, a command brings none back'
say a 'Fix the checkout page'
finish a
as a forget >/dev/null
say a '/ligamen:reopen'
finish a
check 'after a forget, it holds none' is "$(as z list finished 2>&1)" "$(program NONE_FINISHED)"

part 'in doubt it is work: no message kept, or one that cannot be read'
event a StopFailure >/dev/null
mkdir -p "$store/b/asked" && cp "$store/a/where" "$store/b/where" && echo answered >"$store/b/state"
say c '/ligamen:reopen'
event c StopFailure
chmod 000 "$store/c/asked"/*
check 'none kept' is "$(offered | cut -d'|' -f1 | tr '\n' ' ')" 'a c '
check 'nor among the finished' is "$(as z list finished 2>/dev/null | cut -f1)" b
chmod 600 "$store/c/asked"/*

part 'before 0.8.0 the one message kept was beside the others'
check 'a command there brings no work either' is "$(say a '/ligamen:reopen'; event a StopFailure; mv "$store/a/asked"/* "$store/a/UserPromptSubmit.json"; rmdir "$store/a/asked"; offered)" ''
afresh
say a 'old'
finish a
event a SessionEnd
mv "$store/a/asked"/* "$store/a/UserPromptSubmit.json" && rmdir "$store/a/asked"
check 'a finished conversation of before 0.8.0 is listed too' is "$(as b list finished 2>/dev/null | cut -f1,5)" 'a	first words: old'

part 'that one names nothing either once its work is finished, here or in the hands of another'
say a 'old'
mv "$store/a/asked"/* "$store/a/UserPromptSubmit.json" && rmdir "$store/a/asked"
as a forget >/dev/null
say a '<task-notification>a report</task-notification>'
event a StopFailure
check 'a work that only a relay began has no name' is "$(offered)" 'a|stopped by an error|'
say b 'My own question'
as b take a stopped >/dev/null
event b StopFailure
check 'nor does the old one name its taker' is "$(as c list 2>/dev/null | cut -f5)" 'first words: My own question'

part 'the finished ones are bounded'
for one in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22; do
  say "f$one" "work $one"
  finish "f$one"
done
many=$(as b list finished 2>/dev/null)
check 'the finished list says what a name is' holds "$(as b list finished 2>&1 >/dev/null)" "$(program NAME_RULE)"
check 'the twenty last written are shown' is "$(printf '%s\n' "$many" | grep -c '^f')" 20
check 'and how many are not is said' holds "$many" 'ended with an answer before these and not shown: 2'

part 'one conversation can hold an answered question and then another work: the name is that of what was taken'
asked_first b 'What is this repo?'
cut_first a 'Fix the checkout page'
taking b a
say b 'go on'
finish b
event b SessionEnd
check 'a taker that had only asked is named by the work it took' is "$(named b)" "$work"
asked_first c 'and another question'
taking c b
event c SessionEnd
check 'so it is once taken twice' is "$(named c)" "$work"
asked_first a 'back again'
taking a c
event a SessionEnd
check 'and once taken back' is "$(named a)" "$work"

afresh
asked_first a 'Fix the checkout page'
as a forget >/dev/null
cut_first a 'Now migrate the database'
asked_first b 'What is this repo?'
taking b a
event b SessionEnd
check 'what was forgotten before a take names nothing' is "$(named b)" 'first words: Now migrate the database'

part 'a forget of 0.7.0 left the one message of before beside the folders'
cut_first a 'Now migrate the database'
printf '{"prompt":"Fix the checkout page"}\n' >"$store/a/UserPromptSubmit.json"
check 'the message of before 0.8.0 comes after the others' is "$(named a)" 'first words: Now migrate the database'

part 'what was taken and answers again is not listed as finished: it cannot be taken'
cut_first a 'a work'
taking b a
asked_first a 'one more word'
event a SessionEnd
check 'a finished one whose work another holds is not listed' is "$(as c list finished 2>/dev/null)" ''
check 'nor counted' lacks "$(as c list 2>&1)" 'ended with an answer'

done_testing
