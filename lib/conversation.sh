# What a conversation is: who it is, where it runs, and whether its work was left before the end.

# Past these days, work that was left is no longer offered. Its folder is still kept.
OFFERED_DAYS=7

# An id becomes a path: nothing but letters, digits and dashes.
is_id() {
  case $1 in
    '' | *[!A-Za-z0-9-]*) return 1 ;;
  esac
}

# The conversation that runs this, empty when it is none or when the person keeps no history.
ME=${CLAUDE_CODE_SESSION_ID:-}
if ! is_id "$ME" || [ -n "${CLAUDE_CODE_SKIP_PROMPT_HISTORY:-}" ]; then ME=; fi

# state_after <event> <state> <something will wake it: yes or no>: the life of a conversation. An
# agent pauses inside a turn, so the end of that turn leaves it paused.
state_after() {
  case $1:$2:$3 in
    UserPromptSubmit:*) echo asked ;;
    Stop:paused:* | StopFailure:paused:*) echo paused ;;
    Stop:*:yes) echo waiting ;;
    Stop:*) echo answered ;;
    StopFailure:*) echo failed ;;
  esac
}

# left_as <state> <running: yes, no or unknown> <promise: note, taken or none>: sets HOW the work
# was left before its end, empty when it was not. It starts no process.
# A promise follows the work, not the conversation. One that wrote a note said that the work is safe:
# whatever comes next, a message that no person sent included, it is left until another takes it.
# One that took work over holds it: it is left as soon as nothing says that it still runs.
# Without a promise, an answer is an end. With one, only the person knows: see act_forget.
left_as() {
  HOW=
  case $1:$2:$3 in
    paused:*) HOW='paused, with a note' ;;
    failed:*) HOW='stopped by an error' ;;
    *:note) HOW='went on after its pause' ;;
    asked:no:*) HOW='cut in the middle of a turn' ;;
    waiting:no:*) HOW='cut while a task or a scheduled job was to wake it' ;;
    *:yes:taken) ;;
    *:taken) HOW='ended with work it had taken over' ;;
  esac
}

# The project of a folder: the git directory its worktrees share, else the folder itself. What the
# person exports for cd or for git must not name another.
project_of() (
  unset CDPATH GIT_DIR GIT_COMMON_DIR GIT_WORK_TREE
  cd "$1" || exit
  if shared=$(git rev-parse --git-common-dir 2>/dev/null); then cd "$shared" || exit; fi
  pwd -P
)

# start_of <process>: the same text as long as it runs, empty when it has ended or the system does
# not say. Linux says it in a file, field 22, the 20th after the name in parentheses, and its ps
# can be missing or a second off. Elsewhere ps, in one time zone and one language.
start_of() (
  [ -n "$1" ] || exit
  if IFS= read -r stat 2>/dev/null <"/proc/$1/stat"; then
    set -f
    set -- ${stat##*)}
    printf '%s\n' "${20}"
  else
    TZ=UTC0 LC_ALL=C ps -o lstart= -p "$1" 2>/dev/null
  fi
)

# record <process> <start> <project> <folder>, of this conversation. The two paths last: a line
# break in a folder leaves the lines before it where they are.
record() {
  put "$ME" where "$1
$2
$3
$4"
}

record_me() {
  folder=${CLAUDE_PROJECT_DIR:-$PWD}
  record "${CLAUDE_PID:-}" "$(start_of "${CLAUDE_PID:-}")" "$(project_of "$folder")" "$folder"
}

# A conversation can end and leave its process to the next one: /clear does.
record_my_end() {
  look_at "$ME"
  record '' ended "$PROJECT" "$FOLDER"
}

read_where() {
  IFS= read -r PROCESS
  IFS= read -r START
  IFS= read -r PROJECT
  IFS= read -r FOLDER
}

read_state() {
  IFS= read -r STATE
}

# look_at <id>: sets PROCESS, START, PROJECT, FOLDER and STATE, empty when nothing says, and
# PROMISE. It starts no process: a new conversation waits for it to look at every one that is kept.
look_at() {
  PROCESS='' START='' PROJECT='' FOLDER='' STATE='' PROMISE=none
  from "$1" where read_where
  from "$1" state read_state
  if has "$1" note.md; then PROMISE=note; elif has_from "$1"; then PROMISE=taken; fi
}

# how_left: sets HOW for the conversation looked at. To ask whether it runs costs processes, so only
# when the answer changes something: what is left while it runs is left all the same.
how_left() {
  left_as "$STATE" yes "$PROMISE"
  [ -z "$HOW" ] || return 0
  left_as "$STATE" no "$PROMISE"
  [ -z "$HOW" ] || left_as "$STATE" "$(running)" "$PROMISE"
}

# Whether the process of the conversation looked at runs. A pid is given again to another
# process, so it counts only with the same start.
running() {
  if [ -z "$START" ]; then
    echo unknown
  elif [ "$(start_of "$PROCESS")" = "$START" ]; then
    echo yes
  else
    echo no
  fi
}

# left_here <act>: runs the act on every other conversation of this project whose work was left and
# that nobody took over, once it is looked at and HOW is set.
left_here() {
  look_at "$ME"
  mine=$PROJECT
  [ -n "$mine" ] || return 0
  ids_within "$OFFERED_DAYS" | while IFS= read -r id; do
    look_at "$id"
    [ "$PROJECT" = "$mine" ] && [ "$id" != "$ME" ] && ! has "$id" taken || continue
    how_left
    [ -z "$HOW" ] || "$1" "$id" </dev/null || return
  done
}
