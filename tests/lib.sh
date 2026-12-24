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
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY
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

# in_ended_process <function>: runs it as a process that has ended when it returns.
in_ended_process() {
  sleep 60 >/dev/null 2>&1 &
  PID=$!
  "$@"
  kill "$PID"
  wait "$PID" 2>/dev/null
  unset PID
}

done_testing() {
  printf '%s: %s checks, %s failures (%s)\n' "${0##*/}" "$checks" "$failures" "$SH"
  [ "$failures" -eq 0 ]
}
