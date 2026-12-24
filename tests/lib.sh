# A throwaway home, invented inputs, and the few checks the tests need.
root=$(cd "$(dirname "$0")/.." && pwd -P)
SH=${SH:-sh}
# Odd on purpose: a space, a quote, a dollar, a glob.
base=$(mktemp -d "${TMPDIR:-/tmp}/ligamen test.XXXXXX") || exit 1
export HOME="$base/home o'ne \$x [y]"
mkdir -p "$HOME" "$base/bin" "$base/project"
base=$(cd "$base" && pwd -P)
store=$HOME/.ligamen
failures=0
checks=0
unset CLAUDE_CODE_SKIP_PROMPT_HISTORY
trap 'rm -rf "${base:?}"' EXIT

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
has() {
  case $1 in *"$2"*) return 0 ;; esac
  return 1
}

# run <id> <pid> <act...>: ligamen as that conversation, in the current project.
run() {
  id=$1 pid=$2
  shift 2
  CLAUDE_CODE_SESSION_ID=$id CLAUDE_PID=$pid CLAUDE_PROJECT_DIR=${PROJECT:-$base/project} \
    PATH="$base/bin:$PATH" "$SH" "$root/bin/ligamen" "$@"
}
# event <id> <pid> <event> [input]
event() {
  printf '%s' "${4:-{\}}" | run "$1" "$2" hook "$3"
}

# in_project <folder> <command...>: in a subshell, since an assignment before a function
# can outlive the call.
in_project() (
  PROJECT=$1
  shift
  "$@"
)

done_testing() {
  printf '%s checks, %s failures (%s)\n' "$checks" "$failures" "$SH"
  [ "$failures" -eq 0 ]
}
