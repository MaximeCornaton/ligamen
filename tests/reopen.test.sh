#!/bin/sh
# The same conversations opened again, by their id.
. "$(dirname "$0")/lib.sh"

gaps_counted
# closing <id>: the same of one that is not known to be closed.
closing() { printf '  once it is closed, in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }
# asked <id>: the same of one that was asked to open, which two windows would open twice.
asked() { printf '  only if nothing opened, in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }
# link <id>: what opens it in a tab of VS Code.
link() { printf 'vscode://anthropic.claude-code/open?session=%s&prompt=%%67%%6f%%20%%6f%%6e' "$1"; }
# reopened [surface]: what reopen says, without the times.
reopened() { as d reopen "${1:-vscode}" 2>/dev/null | sed 's/, last written [^)]*//'; }
# line <id>: what is typed to open it, under what is said of it.
line() { printf '  in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }

part 'two that were paused'
add_worktree "$base/tree"
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
start d >/dev/null
touch -t "$(days_ago 1)" "$store/a"
check 'the last one written is the first of the list' is "$(as d list 2>/dev/null | cut -f1)" 'p
a'
both="Name: NEWS (paused): asked to open: send \"go on\" there
$(asked p)
Name: POEMS (paused): asked to open: send \"go on\" there
$(asked a)"
check 'reopen says what it did of each, and the line that opens it' is "$(reopened)" "$both"
check 'a tab of VS Code for each, the same conversation' is "$(opened)" "$(link p)
$(link a)"
check 'with time between them' is "$(wc -l <"$base/gaps" | tr -d ' ')" 2
mkdir "$base/nogap" && printf '#!/bin/sh\nexit 1\n' >"$base/nogap/sleep" && chmod +x "$base/nogap/sleep"
check 'a gap that cannot be waited takes back nothing of what was asked' is "$(PATH=$base/nogap:$PATH && reopened)" "$both"
rm "$base/links"
rm -r "$store/p"
# The window that was opened tells its start: from then on it is open, to a second reopen as to the list.
start a resume >/dev/null
check 'one that is open is not opened again' is "$(reopened)$(opened)" "Name: POEMS (paused): still open
$(closing a)"
event a SessionEnd
check 'closed at once, it is opened again' is "$(reopened >/dev/null && opened)" "$(link a)"
echo 'no process' >"$store/a/process.none"
check 'nor is one that may still be open' is "$(reopened)$(opened)" "Name: POEMS (paused): not opened: it may still be open
$(closing a)"
rm "$store/a/process.none"
start a resume >/dev/null
ask a
finish a
event a SessionEnd
check 'a note stays true once its conversation has gone on' is "$(reopened)" "Name: POEMS (paused): asked to open: send \"go on\" there
$(asked a)"
rm "$base/links"
check 'where no link opens one, the line is all' is "$(reopened terminal)$(opened)" "Name: POEMS (paused): not opened: no link opens it here
$(line a)"
check 'and so with no surface' holds "$(as d reopen 2>/dev/null)" "$(line a)"
mv "$base/bin/$opener" "$base/$opener"
printf '#!/bin/sh\nexit 1\n' >"$base/bin/$opener"
chmod +x "$base/bin/$opener"
check 'what does not open is not said to be' holds "$(reopened)" 'POEMS (paused): could not be opened'
mv "$base/$opener" "$base/bin/$opener"
check 'where no link opens one, that is the reason, whatever the folder' holds "$(within "$base/tree" as t reopen terminal 2>/dev/null)" 'not opened: no link opens it here'
check 'a link opens only what is of the folder of the window' is "$(within "$base/tree" start t >/dev/null; within "$base/tree" as t reopen vscode 2>/dev/null | sed 's/, last written [^)]*//')$(opened)" "Name: POEMS (paused): not opened here: it belongs to another folder
$(line a)"
within "$base/tree" ended pause u TREE >/dev/null
check 'one not asked to open says nothing of a link, after one that was' is "$(within "$base/tree" as t reopen vscode 2>/dev/null | sed 's/, last written [^)]*//')$(opened)" "Name: TREE (paused): asked to open: send \"go on\" there
  only if nothing opened, in a terminal, from $base/tree:
    claude --resume u \"go on\"
Name: POEMS (paused): not opened here: it belongs to another folder
$(line a)$(link u)"
rm -r "$store/u"
sed -i.bak '2s/$/ gone/' "$store/a/where" && rm "$store/a/where.bak"
check 'the line of one whose folder is gone says so' is "$(reopened)" 'Name: POEMS (paused): not opened here: it belongs to another folder
  in a terminal, from any folder, its own is gone:
    claude --resume a "go on"'
# Taken over, then used again: what it held is elsewhere.
as d take a >/dev/null
fail_at a
check 'one whose earlier work was taken over is not opened' holds "$(within "$base/tree" as t reopen vscode 2>/dev/null)" 'stopped by an error, last written '
check 'and says by whom' holds "$(within "$base/tree" as t reopen vscode 2>/dev/null)" '): not opened: its earlier work was taken over by d'
check 'and its line does not ask it to go on, which would take the work back' is "$(within "$base/tree" as t reopen vscode 2>/dev/null | tail -1)" '    claude --resume a'
check 'and nothing opens' is "$(opened)" ''

part 'a conversation cut, opened again, cut again, then answered'
ended ask c >/dev/null
start d >/dev/null
check 'one that was cut is opened' holds "$(reopened)" 'cut in the middle of a turn): asked to open'
rm "$base/links"
ended start c resume >/dev/null
check 'closed before a word, it is still cut' holds "$(reopened)" 'cut in the middle of a turn): asked to open'
start c resume >/dev/null
ask c
check 'at work again, it is not offered' is "$(reopened)" ''
: >"$store/c/process.999999"
rm "$store/c/process.$$"
check 'cut again, it is offered again' holds "$(reopened)" 'cut in the middle of a turn): asked to open'
start c resume >/dev/null
finish c
event c SessionEnd
check 'and once it has answered, no more' is "$(reopened)" ''
rm -f "$base/links"

part 'what cannot be told of a process is unknown, never ended: who asks does not see its own agent, as in a sandbox'
ended ask c >/dev/null
unseeing() (PID=999999 && as d "$@" 2>/dev/null)
check 'one that may still be at work is not said to be cut' holds "$(unseeing reopen vscode)" '(cut, or still at work, last written '
check 'and is not opened' holds "$(unseeing reopen vscode)" '): not opened: it may still be open'
check 'its line is to be typed once it is closed' holds "$(unseeing reopen vscode)" "$(closing c)"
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
check 'is not opened then' holds "$(export SH ROOT="$root" && reopened)" 'Name: POEMS (paused): still open'
mv "$base/$opener" "$base/bin/$opener"

part 'after a change of account: each opens as a new one that takes its work'
# successor <id>: the line that starts it. percent <text>: as a link holds it, written by another hand than the program's.
successor() { printf '    claude "/ligamen:continue %s stopped"\n  or%s the same one:\n    claude --resume %s' "$1" "${2:-}" "$1"; }
# The label of that line in a terminal, after what says when to type it.
at_once='where the new one starts work at once'
closed=', once it is closed,'
maybe='the old one may still be open, and is to be closed first'
percent() { python3 -c 'import sys; print("".join("%%%02x" % byte for byte in sys.argv[1].encode()))' "$1"; }
tab() { printf 'vscode://anthropic.claude-code/open?prompt=%s' "$(percent "/ligamen:continue $1 stopped")"; }
anew() { as d reopen "$@" 2>/dev/null | sed 's/, last written [^)]*//'; }
asked_anew() { printf 'Name: %s: asked to open: press Enter there%s\n  only if nothing opened,%s in a terminal, from %s, %s:\n%s' "$1" "${3:-}" "${4#,}" "$base/project" "$at_once" "$(successor "$2" "${4:-}")"; }
ended pause a POEMS >/dev/null
start d >/dev/null
check 'one that is closed opens as a new one' is "$(anew vscode new)" "$(asked_anew 'POEMS (paused)' a)"
check 'by a tab that names no conversation, what is written encoded' is "$(opened)" "$(tab a)"
check 'with no surface, its lines are all' is "$(anew new)$(opened)" "Name: POEMS (paused): not opened: no link opens it here
  in a terminal, from $base/project, $at_once:
$(successor a)"
check 'and so in a terminal' is "$(anew terminal new)$(opened)" "$(anew new)"
echo 'no process' >"$store/a/process.none"
check 'one that may still be open is opened on the word of the person, who is told to close it' is "$(anew vscode new)" "$(asked_anew 'POEMS (paused)' a ": $maybe" "$closed")"
check 'by a tab that names no conversation' is "$(opened)" "$(tab a)"
check 'and so is it told where no tab opens' is "$(anew new)$(opened)" "Name: POEMS (paused): not opened: no link opens it here: $maybe
  once it is closed, in a terminal, from $base/project, $at_once:
$(successor a "$closed")"
check 'but never the same one' is "$(reopened)$(opened)" "Name: POEMS (paused): not opened: it may still be open
$(closing a)"
rm "$store/a/process.none"
start a resume >/dev/null
check 'one that is open and waits for the person is named' is "$(anew vscode new)$(opened)" "Name: POEMS (paused): not opened: it is still open: close it first, or if it stays open after a /clear, close the window where that was typed, and go on from another
  once it is closed, in a terminal, from $base/project, $at_once:
$(successor a "$closed")"
fail_at a
check 'one that is open after a turn that failed is opened, and said to be open' is "$(anew vscode new)" "$(asked_anew 'POEMS (stopped by an error)' a ': the old one is still open, and is to be closed first: at a usage limit it goes on by itself at the reset' "$closed")"
check 'as a new one, never by its id' is "$(opened)" "$(tab a)"
afresh
within "$base/tree" ended pause u TREE >/dev/null
start d >/dev/null
check 'a new one takes a work of any folder of the project, a space in its path' is "$(anew vscode new)$(opened)" "Name: TREE (paused): asked to open: press Enter there
  only if nothing opened, in a terminal, from $base/tree, $at_once:
$(successor u)$(tab u)"
ended ask e >/dev/null
as e take u >/dev/null
fail_at u
check 'one whose earlier work was taken over has no new one' holds "$(anew vscode new)" "(stopped by an error): not opened: its earlier work was taken over by e
  once it is closed, in a terminal, from $base/project:
    claude --resume u"
check 'nor any tab of its own' lacks "$(opened)" "$(tab u)"
for words in 'new vscode' 'new new' 'vscode x:new' 'vscode terminal' 'vscode new more'; do
  # shellcheck disable=SC2086 # cut into its words on purpose
  check "a surface then new is all it takes, not: $words" is "$(as d reopen $words 2>&1)$(opened)" 'Ligamen: ligamen reopen takes a surface, then new'
done

done_testing
