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
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY CLAUDE_CODE_SESSION_ID CLAUDE_PID CLAUDE_PROJECT_DIR CLAUDE_CODE_CHILD_SESSION CLAUDE_CODE_ENTRYPOINT CODEX_THREAD_ID CODEX_SESSION_ID PLUGIN_ROOT
failures=0
checks=0

check() {
  checks=$((checks + 1))
  what=$1
  shift
  "$@" || {
    failures=$((failures + 1))
    printf 'FAIL: %s\n' "$what"
  }
}
not() { ! "$@"; }
is() { [ "$1" = "$2" ] || { printf '  got: %s\n' "$1"; return 1; }; }
holds() {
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

# start_raw <id> [source]: what a conversation is told when it starts. start: the same without the file that it is
# told to watch, which every one is told.
start_raw() { event "$1" SessionStart "{\"source\":\"${2:-startup}\"}"; }
start() {
  start_raw "$@" | sed 's/,\{0,1\}"watchPaths":\["[^"]*request"\]//; s/,\{0,1\}"hookSpecificOutput":{"hookEventName":"SessionStart"}//; /^{}$/d'
}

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

# say <id> <text>: a message sent to it. heard <id>: what `asked` then shows, the text of each, a line each.
say() { event "$1" UserPromptSubmit "{\"prompt\":\"$2\"}" >/dev/null; }
# placed <id>: the same after the folder each is in, without its times.
heard() { as new asked "$1" 2>/dev/null | sed '1,2d; s/^[^:]*: //'; }
placed() { as new asked "$1" 2>/dev/null | sed '1,2d; s/\.[0-9][0-9]*//g; s|/[0-9]*: |: |'; }

# ask <id>: a turn that runs. finish, fail_at: how it ends. pause <id> <name>: inside a turn.
ask() { event "$1" UserPromptSubmit; }
finish() { event "$1" Stop >/dev/null; }
fail_at() { ask "$1" >/dev/null && event "$1" StopFailure '{"error":"rate_limit"}'; }
pause() { ask "$1" >/dev/null && printf 'Name: %s\nthe goal\n' "$2" | as "$1" pause && finish "$1"; }
# offered [in folder]: what a new conversation finds there: the id, how it was left and the name, a line each.
offered() {
  within "${1:-$base/project}" start new >/dev/null
  within "${1:-$base/project}" as new list 2>/dev/null | cut -f1,3,5 | tr '\t' '|' | sort
  rm -r "$store/new"
}
afresh() { rm -rf "${store:?}"; }

done_testing() {
  printf '%s: %s checks, %s failures (%s)\n' "${0##*/}" "$checks" "$failures" "$SH"
  [ "$failures" -eq 0 ]
}

# A window is a process that was given no mark of an agent. macOS shows the environment of no program of its own, and a
# copy of one never runs there, so for `ps -E` a ps of ours says what a window was given. Linux reads it from /proc.
windows=
given_to_windows() {
  mkdir "$base/given" && real_ps=$(command -v ps) || exit 1
  cat >"$base/bin/ps" <<SHIM
#!/bin/sh
for pid; do :; done
[ "\$1" = -E ] && [ -f "$base/given/\$pid" ] || exec "$real_ps" "\$@"
alone=\$("$real_ps" -ww -o command= -p "\$pid") && printf '%s %s\\n' "\$alone" "\$(cat "$base/given/\$pid")"
SHIM
  chmod +x "$base/bin/ps"
}
# open_window <name> [var=value]: sets <name> to the process of a window that was given that.
open_window() {
  name=$1
  shift
  env "$@" sleep 900 >/dev/null 2>&1 &
  echo "TERM=dumb $*" >"$base/given/$!"
  eval "$name=\$!"
  windows="$windows $!"
}
