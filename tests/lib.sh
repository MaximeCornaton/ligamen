# A throwaway home, invented conversations, and the few checks the tests need.
root=$(cd "$(dirname "$0")/.." && pwd -P)
SH=${SH:-sh}
# Odd on purpose: a space, a quote, a dollar, a glob.
base=$(mktemp -d "${TMPDIR:-/tmp}/ligamen test.XXXXXX") || exit 1
base=$(cd "$base" && pwd -P)
trap 'rm -rf "${base:?}"' EXIT
export HOME="$base/home o'ne \$x [y]"
mkdir -p "$HOME" "$base/bin" "$base/project"
store=$HOME/.ligamen
export PATH="$base/bin:$PATH"
# The tests may run inside an agent.
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY CLAUDE_CODE_SESSION_ID CLAUDE_PID CLAUDE_PROJECT_DIR CODEX_THREAD_ID CODEX_SESSION_ID PLUGIN_ROOT
# No test opens a real link: opener, the program by which this system opens one, only writes it down.
if [ "$(uname)" = Darwin ]; then opener=open; else opener=xdg-open; fi
printf '#!/bin/sh\ncat >/dev/null\nprintf "%%s\\n" "$1" >>"%s"\n' "$base/links" >"$base/bin/$opener"
chmod +x "$base/bin/$opener"
# opened: the links since the last look.
opened() { cat "$base/links" 2>/dev/null; rm -f "$base/links"; }
failures=0
checks=0

check() {
  checks=$((checks + 1))
  what=$1
  shift
  "$@" || {
    failures=$((failures + 1))
    printf 'FAIL: %s%s\n' "${PART:+$PART: }" "$what"
  }
}
not() { ! "$@"; }
is() { [ "$1" = "$2" ] || { printf '  got: %s\n' "$1"; return 1; }; }
holds() {
  [ -n "$2" ] || { echo '  nothing to look for'; return 1; }
  case $1 in *"$2"*) return 0 ;; esac
  printf '  got: %s\n' "$1"
  return 1
}

# lacks <text> <part>: not holds, which would say what it got when all is well.
lacks() {
  case $1 in *"$2"*) printf '  got: %s\n' "$1"; return 1 ;; esac
}

# as <id> <act...>: ligamen as that conversation, in the process PID, by an agent that stands in PROJECT,
# or elsewhere when it is gone. As in Claude Code, only a hook is told the project.
as() (
  export CLAUDE_CODE_SESSION_ID="$1" CLAUDE_PID="${PID:-$$}"
  shift
  if [ "$1" = hook ]; then export CLAUDE_PROJECT_DIR="${PROJECT:-$base/project}"; else unset CLAUDE_PROJECT_DIR; fi
  cd "${PROJECT:-$base/project}" 2>/dev/null || cd "$base" || exit
  exec "$SH" "$root/bin/ligamen" "$@"
)
# event <id> <event> [input]
event() { printf '%s' "${3:-{\}}" | as "$1" hook claude "$2"; }

# start <id> [source]: what a conversation is told when it starts.
start() { event "$1" SessionStart "{\"source\":\"${2:-startup}\"}"; }

# within <folder> <function...>: runs it as if Claude Code was opened there. A variable written before a
# function can outlive it, so it is set in a subshell.
within() (
  PROJECT=$1
  shift
  "$@"
)

# ended <function...>: runs it as a process that has ended when it returns.
ended() {
  sleep 60 >/dev/null 2>&1 &
  PID=$!
  "$@"
  kill "$PID"
  wait "$PID" 2>/dev/null
  unset PID
}

# say <id> <text>: a message sent to it.
say() { event "$1" UserPromptSubmit "{\"prompt\":\"$2\"}" >/dev/null; }
# took <id> take <id>: the first line of what a take prints, the rest being the brief.
took() { as "$@" | sed -n 1p; }
# kept <id>: every message that the store keeps of that work, "name: {input}", the oldest first. heard: the text of
# each. placed: the same after the folder each is in, without its times.
kept() ( . "$root/lib/store.sh" && names=$(asked "$1") && { [ -z "$names" ] || printf '%s\n' "$names" | told "$1"; } )
heard() { kept "$1" | sed 's/^[^:]*: {"prompt":"//; s/"}$//'; }
placed() { kept "$1" | sed 's/{"prompt":"//; s/"}$//; s/\.[0-9][0-9]*//g; s|/[0-9]*: |: |'; }

# ask <id>: a turn that runs. finish, fail_at: how it ends. pause <id> <name>: inside a turn.
ask() { event "$1" UserPromptSubmit; }
finish() { event "$1" Stop >/dev/null; }
fail_at() { ask "$1" >/dev/null && event "$1" StopFailure '{"error":"rate_limit"}'; }
pause() { ask "$1" >/dev/null && printf 'Name: %s\nthe goal\n' "$2" | as "$1" pause && finish "$1"; }
# rested <id> <name>: paused, then its turn over, each in a second of its own, as a real pause is: within one second
# the order is not known. /bin/sleep, since a test may count the gaps of the one on the path.
rested() {
  ask "$1" >/dev/null && /bin/sleep 1 && printf 'Name: %s\nthe goal\n' "$2" | as "$1" pause && /bin/sleep 1 && finish "$1"
}
# offered [in folder]: what a new conversation finds there: the id, how it was left and the name, a line each.
offered() {
  within "${1:-$base/project}" start new >/dev/null
  within "${1:-$base/project}" as new list 2>/dev/null | cut -f1,3,5 | tr '\t' '|' | sort
  rm -r "$store/new"
}
afresh() { rm -rf "${store:?}"; }
# part <what it holds>: begins a part of a test, with nothing kept, so that none leans on the one before it. A failure
# says its name.
part() {
  PART=$1
  afresh
}

# add_worktree <folder>: a second worktree of the project, which is given a repository and a commit for it.
add_worktree() {
  git -C "$base/project" init -q &&
    git -C "$base/project" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m one &&
    git -C "$base/project" worktree add -q "$1"
}

# days_ago <days>: that day at midnight, as `touch -t` takes it. What is old is swept: a day written out would in
# time pass that bound.
days_ago() { date -v-"$1"d +%Y%m%d0000 2>/dev/null || date -d "$1 days ago" +%Y%m%d0000; }

# refused <act...>: of an act that fails, its status and what it says.
refused() { as "$@" 2>"$base/said" || echo "$?"; grep '^Ligamen' "$base/said"; }

# stepped_clock: from then on each look at the clock is a second after the one before, or the time that `at` says:
# inside one second the order is that of process ids, which start again from the lowest at any moment.
stepped_clock() {
  printf '#!/bin/sh
[ "$1" = +%%s ] || exec /bin/date "$@"
cat "%s" 2>/dev/null && exit
echo >>"%s"
echo $((1500000000 + $(wc -l <"%s")))\n' "$base/now" "$base/ticks" "$base/ticks" >"$base/bin/date" && chmod +x "$base/bin/date"
}
# at <seconds> <function...>
at() {
  echo "$1" >"$base/now"
  shift
  "$@"
  rm "$base/now"
}
# sent_at <seconds> <id> <text>: a message sent at that second of a stepped clock.
sent_at() { at "$1" say "$2" "$3"; }

# gaps_counted: from then on the gap between two openings is only counted: `ended` still waits for real.
gaps_counted() {
  printf '#!/bin/sh\n[ "$1" = 60 ] && exec /bin/sleep 60\necho gap >>"%s"\n' "$base/gaps" >"$base/bin/sleep"
  chmod +x "$base/bin/sleep"
}

# program <NAME>: the sentence that the program holds under that name, never to be copied in a test.
program() (
  for part in basics store hooks acts; do . "$root/lib/$part.sh"; done
  eval "printf '%s' \"\${$1:-the program holds no $1}\""
)

done_testing() {
  printf '%s: %s checks, %s failures (%s)\n' "${0##*/}" "$checks" "$failures" "$SH"
  [ "$failures" -eq 0 ]
}
