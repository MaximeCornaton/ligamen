#!/bin/sh
# The same conversations opened again, by their id.
. "$(dirname "$0")/lib.sh"

if [ "$(uname)" = Darwin ]; then opener=open; else opener=xdg-open; fi
printf '#!/bin/sh\ncat >/dev/null\nprintf "%%s\\n" "$1" >>"%s"\n' "$base/links" >"$base/bin/$opener"
# The gap between two openings is only counted. `ended` still waits for real.
printf '#!/bin/sh\n[ "$1" = 60 ] && exec /bin/sleep 60\necho gap >>"%s"\n' "$base/gaps" >"$base/bin/sleep"
chmod +x "$base/bin/"*
opened() { cat "$base/links" 2>/dev/null; rm -f "$base/links"; }
# closing <id>: the same of one that is not known to be closed.
closing() { printf '  once it is closed, in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }
# asked <id>: the same of one that was asked to open, which two windows would open twice.
asked() { printf '  only if it did not open, in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }
# link <id>: what opens it in a tab of VS Code.
link() { printf 'vscode://anthropic.claude-code/open?session=%s&prompt=%%67%%6f%%20%%6f%%6e' "$1"; }
# reopened [surface]: what reopen says, without the times.
reopened() { as d reopen "${1:-vscode}" 2>/dev/null | sed 's/, last written [^)]*//'; }
# line <id>: what is typed to open it, under what is said of it.
line() { printf '  in a terminal, from %s:\n    claude --resume %s "go on"' "$base/project" "$1"; }

afresh
git -C "$base/project" init -q
git -C "$base/project" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m one
git -C "$base/project" worktree add -q "$base/tree"
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
start d >/dev/null
touch -t 202612010000 "$store/a"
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
  only if it did not open, in a terminal, from $base/tree:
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

# A conversation cut, opened again, cut again, then answered.
afresh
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

# What cannot be told of a process is unknown, never ended: who asks does not see its own agent, as in a sandbox.
afresh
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

# One that is opened while the others are: the second has started when its turn comes.
afresh
ended pause a POEMS >/dev/null
ended pause p NEWS >/dev/null
touch -t 202612010000 "$store/a"
start d >/dev/null
cp "$base/bin/$opener" "$base/$opener"
printf '#!/bin/sh\nprintf "{}" | CLAUDE_CODE_SESSION_ID=a CLAUDE_PID=%s "$SH" "$ROOT/bin/ligamen" hook claude SessionStart\n' "$$" >"$base/bin/$opener"
check 'is not opened then' holds "$(export SH ROOT="$root" && reopened)" 'Name: POEMS (paused): still open'
mv "$base/$opener" "$base/bin/$opener"

done_testing
