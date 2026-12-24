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

# left_as <state> <running: yes, no or unknown> <it wrote a note: yes or no>: how the work was left
# before its end. Empty when it was not. A note promised that the work is safe, and Claude Code
# sends an event of its own as it sends a request of the person: so what follows a pause never hides
# it, only a takeover does.
left_as() {
  case $1:$2:$3 in
    paused:*) echo 'paused, with a note' ;;
    failed:*) echo 'stopped by an error' ;;
    asked:no:*) echo 'cut in the middle of a turn' ;;
    waiting:no:*) echo 'cut while a task or a scheduled job was to wake it' ;;
    answered:*:yes | waiting:*:yes) echo 'went on after its pause' ;;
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

# The two paths last: a line break in a folder cannot move the lines before it.
record_me() {
  folder=${CLAUDE_PROJECT_DIR:-$PWD}
  put "$ME" where "${CLAUDE_PID:-}
$(start_of "${CLAUDE_PID:-}")
$(project_of "$folder")
$folder"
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

# look_at <id>: sets PROCESS, START, PROJECT, FOLDER and STATE, empty when nothing says. It starts
# no process: a new conversation waits for it to look at every one that is kept.
look_at() {
  PROCESS='' START='' PROJECT='' FOLDER='' STATE=''
  from "$1" where read_where
  from "$1" state read_state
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

# Every other conversation of this project whose work was left and that nobody took over, a line
# each: id, how it was left, whether its process runs, first line of its note.
left_here() {
  look_at "$ME"
  mine=$PROJECT
  [ -n "$mine" ] || return 0
  ids_within "$OFFERED_DAYS" | while IFS= read -r id; do
    look_at "$id"
    [ "$PROJECT" = "$mine" ] && [ "$id" != "$ME" ] && ! has "$id" taken || continue
    if has "$id" note.md; then noted=yes; else noted=no; fi
    # Finished, whether it runs or not: most are, and to ask about a process costs one.
    [ "$STATE:$noted" != answered:no ] || continue
    runs=$(running)
    how=$(left_as "$STATE" "$runs" "$noted")
    [ -z "$how" ] || printf '%s\t%s\tstill open: %s\t%s\n' "$id" "$how" "$runs" "$(line_of "$id" note.md)"
  done
}
