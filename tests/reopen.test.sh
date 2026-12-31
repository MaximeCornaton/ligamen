#!/bin/sh
# The same conversations opened again, by their id.
. "$(dirname "$0")/lib.sh"

gaps_counted
# The headings, as reopen says them once over those that ask for the same.
paste='Paste each line in its own terminal'
asked_head='Asked to open: send "go on" in each tab; only where no tab opened, paste its line in a terminal:'
here_not='Not opened here: it belongs to another folder; paste each line in its own terminal:'
# link <id>: what opens it in a tab of VS Code.
link() { printf 'vscode://anthropic.claude-code/open?session=%s&prompt=%%67%%6f%%20%%6f%%6e' "$1"; }
# reopened [surface]: what reopen says, without the times.
reopened() { as d reopen "${1:-vscode}" 2>/dev/null | sed 's/, last written [^)]*//'; }
# into <folder>: what a line begins with, written by another hand than the program's.
into() { printf "cd '%s' && " "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }
# line <id>: what is pasted to open a work of the project, under its name.
line() { printf '    %sclaude --resume %s "go on"' "$(into "$base/project")" "$1"; }

part 'two that were paused'
add_worktree "$base/tree"
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
start d >/dev/null
touch -t "$(days_ago 1)" "$store/a"
check 'the last one written is the first of the list' is "$(as d list 2>/dev/null | cut -f1)" 'p
a'
both="$asked_head
  Name: NEWS (paused)
$(line p)
  Name: POEMS (paused)
$(line a)"
check 'reopen says once what it did, then of each its name and the line that opens it' is "$(reopened)" "$both"
check 'a tab of VS Code for each, the same conversation' is "$(opened)" "$(link p)
$(link a)"
check 'with time between them' is "$(wc -l <"$base/gaps" | tr -d ' ')" 2
mkdir "$base/nogap" && printf '#!/bin/sh\nexit 1\n' >"$base/nogap/sleep" && chmod +x "$base/nogap/sleep"
check 'a gap that cannot be waited takes back nothing of what was asked' is "$(PATH=$base/nogap:$PATH && reopened)" "$both"
rm "$base/links"
rm -r "$store/p"
# The window that was opened tells its start: from then on it is open, to a second reopen as to the list.
start a resume >/dev/null
closed_first="once it is closed, paste each line in its own terminal:
  Name: POEMS (paused)
$(line a)"
check 'one that is open is not opened again' is "$(reopened)$(opened)" "Still open; $closed_first"
event a SessionEnd
check 'closed at once, it is opened again' is "$(reopened >/dev/null && opened)" "$(link a)"
echo 'no process' >"$store/a/process.none"
check 'nor is one that may still be open' is "$(reopened)$(opened)" "Not opened: it may still be open; $closed_first"
rm "$store/a/process.none"
start a resume >/dev/null
ask a
finish a
event a SessionEnd
check 'a note stays true once its conversation has gone on' is "$(reopened)" "$asked_head
  Name: POEMS (paused)
$(line a)"
rm "$base/links"
check 'in a terminal, the line is all' is "$(reopened terminal)$(opened)" "$paste:
  Name: POEMS (paused)
$(line a)"
check 'and so with no surface' holds "$(as d reopen 2>/dev/null)" "$(line a)"
mv "$base/bin/$opener" "$base/$opener"
printf '#!/bin/sh\nexit 1\n' >"$base/bin/$opener"
chmod +x "$base/bin/$opener"
check 'what does not open is not said to be' holds "$(reopened)" 'Could not be opened; paste each line'
mv "$base/$opener" "$base/bin/$opener"
check 'where no link opens one, that is the reason, whatever the folder' holds "$(within "$base/tree" as t reopen app 2>/dev/null)" 'Not opened: no link opens it here'
check 'a line for another folder than that of the window goes there first' holds "$(within "$base/tree" as t reopen terminal 2>/dev/null)" "    $(into "$base/project")claude --resume a \"go on\""
check 'a link opens only what is of the folder of the window' is "$(within "$base/tree" start t >/dev/null; within "$base/tree" as t reopen vscode 2>/dev/null | sed 's/, last written [^)]*//')$(opened)" "$here_not
  Name: POEMS (paused)
    $(into "$base/project")claude --resume a \"go on\""
within "$base/tree" ended pause u TREE >/dev/null
check 'one not asked to open says nothing of a link, after one that was' is "$(within "$base/tree" as t reopen vscode 2>/dev/null | sed 's/, last written [^)]*//')$(opened)" "$asked_head
  Name: TREE (paused)
    $(into "$base/tree")claude --resume u \"go on\"
$here_not
  Name: POEMS (paused)
    $(into "$base/project")claude --resume a \"go on\"$(link u)"
rm -r "$store/u"
sed -i.bak '2s/$/ gone/' "$store/a/where" && rm "$store/a/where.bak"
check 'one whose folder is gone is pasted where the person stands' is "$(reopened)" "$here_not
  Name: POEMS (paused)
    claude --resume a \"go on\""
# Taken over, then used again: what it held is elsewhere.
as d take a >/dev/null
fail_at a
check 'one whose earlier work was taken over is not opened' holds "$(within "$base/tree" as t reopen vscode 2>/dev/null)" 'stopped by an error, last written '
check 'and says by whom' holds "$(within "$base/tree" as t reopen vscode 2>/dev/null)" 'Not opened: its earlier work was taken over by d;'
check 'and its line does not ask it to go on, which would take the work back' is "$(within "$base/tree" as t reopen vscode 2>/dev/null | tail -1)" "    $(into "$base/project")claude --resume a"
check 'and nothing opens' is "$(opened)" ''

part 'a conversation cut, opened again, cut again, then answered'
ended ask c >/dev/null
start d >/dev/null
check 'one that was cut is opened' holds "$(reopened)" 'cut in the middle of a turn)'
rm "$base/links"
ended start c resume >/dev/null
check 'closed before a word, it is still cut' holds "$(reopened)" 'cut in the middle of a turn)'
start c resume >/dev/null
ask c
check 'at work again, it is not offered' is "$(reopened)" ''
: >"$store/c/process.999999"
rm "$store/c/process.$$"
check 'cut again, it is offered again' holds "$(reopened)" 'cut in the middle of a turn)'
start c resume >/dev/null
finish c
event c SessionEnd
check 'and once it has answered, it is only named' is "$(reopened)" 'Ligamen: ended with an answer, not opened. To go on with one, close it if it is still open, then type in a new window:
  no name
    /ligamen:continue c'
rm -f "$base/links"

part 'what cannot be told of a process is unknown, never ended: who asks does not see its own agent, as in a sandbox'
ended ask c >/dev/null
unseeing() (PID=999999 && as d "$@" 2>/dev/null)
check 'one that may still be at work is not said to be cut' holds "$(unseeing reopen vscode)" '(cut, or still at work, last written '
check 'and is not opened' holds "$(unseeing reopen vscode)" 'Not opened: it may still be open;'
check 'its line is to be pasted once it is closed' holds "$(unseeing reopen vscode)" 'once it is closed, paste each line'
check 'and nothing opens' is "$(opened)" ''
check 'nor is it read as closed' holds "$(unseeing read c)" 'still open: unknown'
ask c >/dev/null
echo >"$store/c/process.$$"
check 'a start that could not be written proves nothing: the number can be of another program' is "$(offered)" 'c|cut, or still at work|'
check 'and is read as such' is "$(as d read c | sed -n 's/^still open: //p')" unknown

part 'one that is opened while the others are: the second has started when its turn comes'
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
touch -t "$(days_ago 1)" "$store/a"
start d >/dev/null
cp "$base/bin/$opener" "$base/$opener"
printf '#!/bin/sh\nprintf "{}" | CLAUDE_CODE_SESSION_ID=a CLAUDE_PID=%s "$SH" "$ROOT/bin/ligamen" hook claude SessionStart\n' "$$" >"$base/bin/$opener"
check 'is not opened then' holds "$(export SH ROOT="$root" && reopened)" 'Still open; once it is closed, paste each line'
mv "$base/$opener" "$base/bin/$opener"

part 'the folder of the window stays its own, whatever was listed before'
within "$base/tree" ended pause a POEMS >/dev/null
within "$base/tree" ended pause p NEWS >/dev/null
start d >/dev/null
check 'two works of another folder: a tab for neither' is "$(reopened >/dev/null && opened)" ''

part 'after a change of account: each opens as a new one that takes its work'
# successor <id>: the line that starts it. percent <text>: as a link holds it, written by another hand than the program's.
successor() { printf '    %sclaude "/ligamen:continue %s stopped"' "$(into "$base/project")" "$1"; }
percent() { python3 -c 'import sys; print("".join("%%%02x" % byte for byte in sys.argv[1].encode()))' "$1"; }
tab() { printf 'vscode://anthropic.claude-code/open?prompt=%s' "$(percent "/ligamen:continue $1 stopped")"; }
anew() { as d reopen "$@" 2>/dev/null | sed 's/, last written [^)]*//'; }
at_once='where it starts work at once'
maybe='the old one may still be open, and is to be closed first'
tabbed="Asked to open: press Enter in each tab; only where no tab opened, paste its line in a terminal, $at_once:"
pasted="$paste, $at_once:"
# The same after what says why.
then_pasted="paste each line in its own terminal, $at_once:"
ended pause a POEMS >/dev/null
start d >/dev/null
check 'one that is closed opens as a new one' is "$(anew vscode new)" "$tabbed
  Name: POEMS (paused)
$(successor a)"
check 'by a tab that names no conversation, what is written encoded' is "$(opened)" "$(tab a)"
check 'in a terminal, its name and the one line, never the same conversation' is "$(anew terminal new)$(opened)" "$pasted
  Name: POEMS (paused)
$(successor a)"
check 'and so with no surface' is "$(anew new)" "$(anew terminal new)"
echo 'no process' >"$store/a/process.none"
check 'one that may still be open is opened on the word of the person, who is told to close it' is "$(anew vscode new)" "Asked to open: press Enter in each tab: $maybe; only where no tab opened, paste its line in a terminal, $at_once:
  Name: POEMS (paused)
$(successor a)"
check 'by a tab that names no conversation' is "$(opened)" "$(tab a)"
ended pause p NEWS >/dev/null
echo 'no process' >"$store/p/process.none"
touch -t "$(days_ago 1)" "$store/a"
check 'and so is it told where no tab opens, once for all that share it' is "$(anew new)$(opened)" "The old one may still be open, and is to be closed first; $then_pasted
  Name: NEWS (paused)
$(successor p)
  Name: POEMS (paused)
$(successor a)"
rm -r "$store/p" "$store/a/process.none"
start a resume >/dev/null
# The one line of those that are open and not moved, over their names.
later='Still open, so not moved. One of the old account: close it, then run this again:'
check 'one that is paused and open is only named' is "$(anew vscode new)$(opened)" "$later
  Name: POEMS"
fail_at a
check 'one that is open after a turn that failed is opened, and said to be open' is "$(anew vscode new)" "Asked to open: press Enter in each tab: the old one is still open, and is to be closed first: at a usage limit it goes on by itself at the reset; only where no tab opened, paste its line in a terminal, $at_once:
  Name: POEMS (stopped by an error)
$(successor a)"
check 'as a new one, never by its id' is "$(opened)" "$(tab a)"
afresh
odd="$base/tree o'ne \$x"
git -C "$base/project" worktree add -q --detach "$odd"
within "$odd" ended pause u TREE >/dev/null
start d >/dev/null
check 'a new one takes a work of any folder of the project, a quote and a space in its path' is "$(anew terminal new)" "$pasted
  Name: TREE (paused)
    $(into "$odd")claude \"/ligamen:continue u stopped\""
check 'and pasted, that line leads there' is "$(printf '#!/bin/sh\npwd -P\nprintf "%%s\\n" "$1"\n' >"$base/bin/claude" && chmod +x "$base/bin/claude" && anew terminal new | tail -1 | sh)" "$odd
/ligamen:continue u stopped"
rm "$base/bin/claude"
ended ask e >/dev/null
as e take u >/dev/null
fail_at u
check 'one whose earlier work was taken over has no line for a terminal' is "$(anew vscode new | sed -n '/taken over/,+2p')" 'Not opened: its earlier work was taken over by e; for what it did since, type in a new window:
  no name (stopped by an error)
    /ligamen:continue u'
check 'nor any tab of its own' lacks "$(opened)" "$(tab u)"
for words in 'new vscode' 'new new' 'vscode x:new' 'vscode terminal' 'vscode new more' 'chrome' 'chrome new'; do
  # shellcheck disable=SC2086 # cut into its words on purpose
  check "a surface then new is all it takes, not: $words" is "$(as d reopen $words 2>&1)$(opened)" 'Ligamen: ligamen reopen takes a surface, then new'
done

part 'what ended with an answer is not opened, and reopen ends by naming it'
turn() { say "$1" "$2" >/dev/null && finish "$1"; }
answered() { ended turn "$1" "$2" && touch -t "$(days_ago "$3")" "$store/$1"; }
ended pause a POEMS >/dev/null
start d >/dev/null
heading='Ligamen: ended with an answer, not opened. To go on with one, close it if it is still open, then type in a new window:'
check 'none, nothing is said' lacks "$(anew new)" 'ended with an answer'
answered b 'Step one done' 2
check 'one is named after what is opened, by its name and its id' is "$(anew new)" "$pasted
  Name: POEMS (paused)
$(successor a)
$heading
  first words: Step one done
    /ligamen:continue b"
check 'and nothing of it opens' lacks "$(anew vscode new >/dev/null; opened)" "$(tab b)"
rm -r "$store/a"
check 'named too when nothing has unfinished work, and said to be data' is "$(as d reopen new 2>&1)" "$(program NONE_LEFT)
$heading
  first words: Step one done
    /ligamen:continue b
$(program NAME_RULE)"
n=3
for id in c e f g h i; do
  answered "$id" "work $id" "$n"
  n=$((n + 1))
done
check 'the newest few, and how many more there are' is "$(anew new)" "$heading
  first words: Step one done
    /ligamen:continue b
  first words: work c
    /ligamen:continue c
  first words: work e
    /ligamen:continue e
  first words: work f
    /ligamen:continue f
  first words: work g
    /ligamen:continue g
  and 2 more: ask to list them"
as d take b >/dev/null
check 'one whose work another holds is not named' lacks "$(as z reopen new 2>/dev/null)" 'continue b'

part 'with new, what is open and would be left once closed is named, though it cannot be taken'
start d >/dev/null
say d 'the one that asks'
say a 'refactor the cart'
check 'one at its turn' is "$(anew vscode new)$(opened)" "$later
  first words: refactor the cart"
check 'not without new' is "$(anew)" ''
check 'where it is not said that nothing is unfinished, only of those that are closed' is "$(as d reopen 2>&1)|$(as d list 2>&1)" "$(program NONE_LEFT)|$(program NONE_LEFT)"
check 'in those words' holds "$(program NONE_LEFT)" 'no closed conversation'
event a Stop '{"session_crons":[{"id":"1"}]}'
check 'one that waits for a job' is "$(anew new)" "$later
  first words: refactor the cart"
finish a
check 'not one that only answered, which is named with those' lacks "$(anew new)" "$later"
afresh
say a /ligamen:reopen
check 'nor one that was only asked to open others' is "$(anew new)" ''

part 'a second reopen with new, while the new ones work'
ended pause a POEMS >/dev/null
ended fail_at b
start d >/dev/null
anew vscode new >/dev/null
rm "$base/links"
# Each tab: its Enter pressed, and the work taken.
ask s >/dev/null
as s take a stopped >/dev/null
ask t >/dev/null
as t take b stopped >/dev/null
second() { anew vscode new | LC_ALL=C sort; }
both=$(printf '%s\n  Name: POEMS\n  no name\n' "$later" | LC_ALL=C sort)
check 'at work, they are named as open and nothing else is said of them' is "$(second)" "$both"
check 'and nothing opens' is "$(opened)" ''
finish s
finish t
check 'nor once they have answered' is "$(second)$(opened)" "$both"
pause s VERSES >/dev/null
check 'nor after a pause, which gives no line to paste' is "$(second | grep -c 'claude')$(opened)" 0

done_testing
