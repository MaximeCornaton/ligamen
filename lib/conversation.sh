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

# state_after <event> <state>: the life of a conversation. An agent pauses inside a turn, so the
# end of that turn leaves it paused: only a new request ends a pause.
state_after() {
  case $1:$2 in
    UserPromptSubmit:*) echo asked ;;
    Stop:paused | StopFailure:paused) echo paused ;;
    Stop:*) echo answered ;;
    StopFailure:*) echo failed ;;
  esac
}

# left_as <state> <running: yes, no or unknown> <a task ran: yes or no>: how the work was left
# before its end. Empty when it was not.
left_as() {
  case $1:$2:$3 in
    paused:*) echo 'paused, with a note' ;;
    failed:*) echo 'stopped by an error' ;;
    asked:no:*) echo 'cut in the middle of a turn' ;;
    answered:no:yes) echo 'cut while a background task ran' ;;
  esac
}

# The project of a folder: the git directory its worktrees share, else the folder itself.
project_of() (
  cd "$1" || exit
  if shared=$(git rev-parse --git-common-dir 2>/dev/null); then cd "$shared" || exit; fi
  pwd -P
)

# The start of a process, empty when it has ended or the system does not say.
start_of() {
  LC_ALL=C ps -o lstart= -p "$1" 2>/dev/null
}

record_me() {
  folder=${CLAUDE_PROJECT_DIR:-$PWD}
  put "$ME" where "$folder
$(project_of "$folder")
${CLAUDE_PID:-}
$(start_of "${CLAUDE_PID:-}")"
}

# look_at <id>: sets FOLDER, PROJECT, PROCESS and START, empty when nothing says.
look_at() {
  {
    IFS= read -r FOLDER
    IFS= read -r PROJECT
    IFS= read -r PROCESS
    IFS= read -r START
  } <<WHERE
$(text_of "$1" where)
WHERE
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

# A quote inside a text of the input is escaped, so only a key matches.
task_ran() {
  if text_of "$1" Stop.json | grep -q '"status" *: *"running"'; then echo yes; else echo no; fi
}

# Every other conversation of this project whose work was left and that nobody took over, a line
# each: id, how it was left, whether its process runs, first line of its note.
left_here() {
  look_at "$ME"
  mine=$PROJECT
  [ -n "$mine" ] || return 0
  kept_ids | while IFS= read -r id; do
    look_at "$id"
    [ "$PROJECT" = "$mine" ] && [ "$id" != "$ME" ] && ! has "$id" taken && touched_within "$id" "$OFFERED_DAYS" || continue
    runs=$(running)
    how=$(left_as "$(line_of "$id" state)" "$runs" "$(task_ran "$id")")
    [ -z "$how" ] || printf '%s\t%s\tstill open: %s\t%s\n' "$id" "$how" "$runs" "$(line_of "$id" note.md)"
  done
}
