#!/bin/sh
# What a conversation left running, with programs that this test starts. Each ends by itself once the
# throwaway home is gone, however the test ends.
. "$(dirname "$0")/lib.sh"
. "$root/lib/programs.sh"
trap 'exit 1' INT TERM

# by <pid> <function...>: as a conversation whose agent is that process.
by() (
  PID=$1
  shift
  "$@"
)

# The log of a run says which system was read.
if has_proc; then echo 'environments read from /proc'; else echo 'environments read from ps'; fi

# Ids of this run only: another run of this test, at the same time, has its own.
me=me-$$ old=old-$$ older=older-$$ other=other-$$ window=window-$$

# A program that stays. shape: detached, as a test database; attached to the shell that started it; a tree
# of two, detached; detached with a child on a terminal of its own. Ready, it writes its pid and that of its
# child in a file.
cat >"$base/program" <<'PYTHON'
import os, pty, sys, time
base, ready, shape = sys.argv[1:4]

def stay():
    end = time.time() + 600
    while os.path.isdir(base) and time.time() < end:
        time.sleep(0.05)
    os._exit(0)

def say(top, child):
    with open(ready + ".part", "w") as file:
        file.write("%d %d\n" % (top, child))
    os.rename(ready + ".part", ready)

if shape != "attached":
    starter = os.getpid()
    if os.fork():
        os._exit(0)
    os.setsid()
    while os.getppid() == starter:
        time.sleep(0.01)
if shape in ("tree", "terminal"):
    child = pty.fork()[0] if shape == "terminal" else os.fork()
    if child == 0:
        say(os.getppid(), os.getpid())
else:
    say(os.getpid(), 0)
stay()
PYTHON

# run <id it carries> <folder> <shape> [argument...]: sets TOP and CHILD once it is ready.
runs=0
run() {
  runs=$((runs + 1))
  ready=$base/ready.$runs
  id=$1 folder=$2 shape=$3
  shift 3
  mkdir -p "$folder"
  (
    cd "$folder" || exit
    export CLAUDE_CODE_SESSION_ID="$id" PGPASSWORD=from-the-environment
    exec python3 "$base/program" "$base" "$ready" "$shape" "$@" >/dev/null 2>&1
  ) &
  waits=0
  while [ ! -f "$ready" ]; do
    waits=$((waits + 1))
    [ "$waits" -lt 300 ] || { echo "a program of the test did not start" && exit 1; }
    sleep 0.1
  done
  read -r TOP CHILD <"$ready"
}

# listed <id>: the pids that it is shown, in order, without the rule.
listed() { as "$1" running 2>/dev/null | sed '$d' | cut -f1 | tr '\n' ' '; }
# pids <pid...>: the same, of these.
pids() { printf '%s\n' "$@" | sort -n | tr '\n' ' '; }

check 'an empty list says so, in one line' is "$(as "$me" running 2>&1)" 'Ligamen: no program that this work left is running'

odd="$base/project/db o'ne \$x [y]"
run "$me" "$odd" detached --password from-the-arguments
database=$TOP
run "$other" "$base/project" detached
others=$TOP
run "$other" "$base/project" detached "CLAUDE_CODE_SESSION_ID=$me"
run "$me" "$base/project" attached
said=$(as "$me" running 2>&1)
check 'what detached itself is listed, not what another started, nor an argument, nor a child of the agent' is "$(listed "$me")" "$(pids "$database")"
line=$(printf '%s\n' "$said" | head -n 1)
check 'by its pid, age, name and folder' holds "$(printf '%s\n' "$line" | awk -F '\t' '{ print NF, $1, ($2 ~ /^[0-9:-]+$/), tolower(substr($3, 1, 6)), $4 }')" "4 $database 1 python $odd"
check 'then the rule for stopping, in one line' holds "$(printf '%s\n' "$said" | sed 1d)" 'Ligamen stops none. Stop one only if'
check 'and nothing else' is "$(printf '%s\n' "$said" | wc -l | tr -d ' ')" 2
check 'no password comes out' not holds "$said" from-the >/dev/null

run "$me" "$base/project" tree
tree=$TOP
check 'of a tree, its root only' is "$(listed "$me")" "$(pids "$database" "$tree")"
run "$me" "$base/project" terminal
check 'a tree with a terminal is the person'\''s' is "$(listed "$me")" "$(pids "$database" "$tree")"

# The system can give a folder with whatever is in its name: here the one command that says it does.
if has_proc; then says=readlink prefix=; else says=lsof prefix=n; fi
printf '#!/bin/sh\nprintf "%s/a\\033[31m\\tb\\n"\n' "$prefix" >"$base/bin/$says" && chmod +x "$base/bin/$says"
check 'a folder moves no cursor and makes no column' is "$(as "$me" running | sed '$d' | cut -f4- | sort -u)" '/a[31mb'
rm "$base/bin/$says"

# An agent that is detached itself, as one that runs in the background: what it holds is not left.
run "$other" "$base/project" tree
agent=$TOP held=$CHILD
check 'a parent that is 1 says nothing: its child is listed while nothing says it is an agent' is "$(listed "$other" | grep -cw "$agent")" 1
by "$agent" start "$window" >/dev/null
check 'what a live agent holds is not left' is "$(listed "$other" | grep -cw -e "$agent" -e "$held")" 0
echo 'another start' >"$store/$window/process.$agent"
check 'a pid given again is no agent' is "$(listed "$other" | grep -cw "$agent")" 1

run "$other" "$base/project" tree
wrapper=$TOP
check 'a tree is listed' is "$(listed "$other" | grep -cw "$wrapper")" 1
by "$CHILD" start "$window" >/dev/null
check 'not once it holds a live agent' is "$(listed "$other" | grep -cw "$wrapper")" 0

# Work taken over, two deep: what each left is that of the one that holds the work.
rm -r "$store"
run "$older" "$base/project" detached
first=$TOP
run "$old" "$base/project" tree
run "$old" "$base/project" detached
second=$TOP
by "$agent" pause "$older" FIRST >/dev/null
as "$old" take "$older" >/dev/null
pause "$old" SECOND >/dev/null
as "$me" take "$old" >/dev/null
check 'the work that was taken over, and that before it' is "$(listed "$me" | tr ' ' '\n' | grep -cxE "$first|$second|$database")" 3
check 'none of it from one that holds no work' is "$(listed "$window" | grep -cw -e "$first" -e "$second")" 0
run "$me" "$base/project" tree
agent=$TOP held=$CHILD
by "$agent" pause "$window" OPEN >/dev/null
as taker-$$ take "$window" >/dev/null
check 'an agent is still one once its work is taken' is "$(listed "$me" | grep -cw -e "$agent" -e "$held")" 0

# cannot <why>: not an empty list.
cannot() {
  out=$(as "$me" running 2>"$base/why") && return 1
  is "$out|$(cat "$base/why")" "|Ligamen: $1"
}
refused='what still runs cannot be told: the system does not show it'
printf '#!/bin/sh\nexit 1\n' >"$base/bin/ps" && chmod +x "$base/bin/ps"
check 'ps refused' cannot "$refused"
printf '#!/bin/sh\ncase $* in *ppid=*) exit 1 ;; esac\nexec /bin/ps "$@"\n' >"$base/bin/ps"
check 'nor the list of programs' cannot "$refused"
rm "$base/bin/ps"
# Where the system hides environments: Linux reads them with grep, elsewhere ps says them.
if has_proc; then
  printf '#!/bin/sh\nexit 2\n' >"$base/bin/grep" && chmod +x "$base/bin/grep"
  check 'environments hidden' cannot "$refused"
  rm "$base/bin/grep"
else
  printf '#!/bin/sh\nfor a; do shift; [ "$a" = -E ] || set -- "$@" "$a"; done\nexec /bin/ps "$@"\n' >"$base/bin/ps" && chmod +x "$base/bin/ps"
  check 'environments hidden' cannot "$refused"
  rm "$base/bin/ps"
fi
check 'nor without the process of the agent' is "$(CLAUDE_CODE_SESSION_ID=$me "$SH" "$root/bin/ligamen" running 2>&1)" 'Ligamen: what this agent leaves running cannot be told'
check 'what Codex leaves cannot be told' is "$(CODEX_SESSION_ID=$me CODEX_THREAD_ID=$me "$SH" "$root/bin/ligamen" running 2>&1)" 'Ligamen: what this agent leaves running cannot be told'
check 'no environment reaches a file' is "$(grep -rl from-the-environment "$store" "$base/project")" ''
done_testing
