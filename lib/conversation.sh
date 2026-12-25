# What a conversation is: where it runs, and whether its work was left before the end.

# The process of an agent that names none.
NO_PROCESS=none

# An id becomes a path: nothing but letters, digits and dashes.
is_id() {
  case $1 in
    '' | *[!A-Za-z0-9-]*) return 1 ;;
  esac
}

# state_after <event> <something will wake it: yes or no>: what happened last, in one word. Empty for
# an event that changes nothing.
state_after() {
  case $1:$2 in
    UserPromptSubmit:*) echo asked ;;
    Stop:yes) echo waiting ;;
    Stop:no) echo answered ;;
    StopFailure:*) echo failed ;;
  esac
}

# left_as <state> <runs: yes, no or unknown> <promise: note, taken or none>: sets HOW the work was left
# before its end, empty when it was not. It starts no process.
# Without a promise, an answer is an end. A note says that the work is safe: it is left until another
# conversation takes it or the person says to forget it, whatever comes next, since a message that no
# person sent looks like any other. Work that was taken over is left once its conversation has ended.
# Unknown is offered too, and said as such: hidden, the work of an agent that died would be lost. Whatever
# is left with unknown is left with no, so how_left asks processes only about what no leaves.
left_as() {
  case $1:$2:$3 in
    failed:*) HOW='stopped by an error' ;;
    asked:no:*) HOW='cut in the middle of a turn' ;;
    waiting:no:*) HOW='cut while a task or a scheduled job was to wake it' ;;
    *:note) HOW='paused' ;;
    asked:unknown:* | waiting:unknown:*) HOW='cut, or still at work' ;;
    *:no:taken) HOW='ended with work it had taken over' ;;
    *:unknown:taken) HOW='holds work it had taken over, and may still be at it' ;;
    *) HOW= ;;
  esac
}

# The project of a folder: the git directory its worktrees share, else the folder itself. What the
# person exports for cd or for git must not name another. Nothing when the folder is gone.
project_of() (
  unset CDPATH GIT_DIR GIT_COMMON_DIR GIT_WORK_TREE
  cd "$1" 2>/dev/null || exit
  if shared=$(git rev-parse --git-common-dir 2>/dev/null); then cd "$shared" || exit; fi
  pwd -P
)

# start_of <process>: the same text as long as it runs, empty when it has ended. Linux says it in a
# file, field 22, the 20th after the name in parentheses, and its ps can be missing or a second off.
# Elsewhere ps, in one time zone and one language.
start_of() (
  if IFS= read -r stat 2>/dev/null <"/proc/$1/stat"; then
    set -f
    # shellcheck disable=SC2086 # cut into its fields on purpose
    set -- ${stat##*)}
    printf '%s\n' "${20}"
  else
    TZ=UTC0 LC_ALL=C ps -o lstart= -p "$1" 2>/dev/null
  fi
)

# record <folder> <project known before>: where this conversation is, in PROJECT and FOLDER too. The
# folder can be gone since, a worktree that was merged: its project is still the one known before.
# Only here is a folder made, so none is without the place of its work, which nobody would be offered.
record() {
  PROJECT=$(project_of "$1")
  PROJECT=${PROJECT:-$2}
  FOLDER=$1
  make "$ME" && put "$ME" where "$PROJECT
$FOLDER"
}

# A pid is given again to another process: kept with its start.
record_process() {
  put "$ME" "process.$MY_PROCESS" "$(start_of "$MY_PROCESS")"
}

# Before something is written for this conversation: another can have taken its folder at any time.
be_kept() {
  has "$ME" where || record "$MY_FOLDER" ''
  has "$ME" "process.$MY_PROCESS" || record_process
}

read_where() {
  IFS= read -r PROJECT
  IFS= read -r FOLDER
}

read_state() {
  IFS= read -r STATE
}

read_start() {
  IFS= read -r START
}

# look_at_part <folder of the store>
look_at_part() {
  PROJECT='' FOLDER=''
  from "$1" where read_where
  PLACES="$PLACES
$PROJECT
$FOLDER
"
  ! has "$1" note.md || NOTED=$1
}

look_at_taken() {
  PROMISE=taken
  look_at_part "$1/$2"
}

# look_at <id>: sets STATE, PROJECT, FOLDER and PROMISE, and of its work with all it took over, NOTED,
# where the last note is, and PLACES, every project and folder, a line each. It starts no process: a new
# conversation waits for it to look at every one that is kept.
look_at() {
  STATE='' PROMISE=none NOTED='' PLACES=''
  each "$1" from look_at_taken
  look_at_part "$1"
  [ "$NOTED" != "$1" ] || PROMISE=note
  from "$1" state read_state
}

# process_runs <id> <name>: whether the process of that file still runs, its pid and its start.
process_runs() {
  START=
  from "$1" "$2" read_start
  kill -0 "${2#*.}" 2>/dev/null && [ "$(start_of "${2#*.}")" = "$START" ]
}

# No process to ask about says that the conversation is open and nothing more.
look_at_process() {
  if [ "$2" = "process.$NO_PROCESS" ]; then
    [ "$RUNS" = yes ] || RUNS=unknown
    return
  fi
  if process_runs "$1" "$2"; then RUNS=yes; fi
}

look_at_processes() {
  each "$1" process look_at_process
}

# is_running <id>: sets RUNS, yes when a process that has it open still runs, unknown when it is open
# with none to ask about, else no. Its work can have been taken while it stayed open.
is_running() {
  RUNS=no
  each_folder "$1" look_at_processes
}

look_elsewhere() {
  [ "$2" = "process.$MY_PROCESS" ] || look_at_process "$1" "$2"
}

# drop_covered_if_alone <id>: what a summary or a forgetting covers, unless another window has this
# conversation open: what that one was told is in no summary of this one. Sets RUNS.
drop_covered_if_alone() {
  RUNS=no
  each "$1" process look_elsewhere
  [ "$RUNS" = yes ] || drop_covered "$1"
}

agent_of() {
  [ "$2" = "process.$NO_PROCESS" ] || ! process_runs "$1" "$2" || printf '%s\n' "${2#*.}"
}

held_agents() {
  each "$1/$2" process agent_of
}

# The pid of every agent process that runs, a line each: this one, and each that any conversation or work
# taken over is recorded with.
live_agents() {
  printf '%s\n' "$MY_PROCESS"
  ids | while IFS= read -r id; do
    each "$id" process agent_of
    each "$id" from held_agents
  done
}

# how_left <id>: sets HOW and RUNS for the conversation looked at. To ask whether it runs costs
# processes, so only for one that would be left if it did not.
how_left() {
  left_as "$STATE" no "$PROMISE"
  [ -n "$HOW" ] || return 0
  is_running "$1"
  left_as "$STATE" "$RUNS" "$PROMISE"
}

# is_place <project or folder>: whether some of the work looked at was done there.
is_place() {
  [ -n "$1" ] || return
  case $PLACES in
    *"
$1
"*) return 0 ;;
  esac
  return 1
}

# left_here <act>: runs the act on every other conversation whose work was left, all or a part of it in
# this project or in this folder, once it is looked at and HOW and RUNS are set. The act is given its id
# and this folder, as recorded: the agent can stand in another one.
left_here() {
  look_at "$ME"
  project=$PROJECT
  folder=$FOLDER
  # This conversation may have sent no hook: it is where it stands.
  [ -n "$folder" ] || {
    folder=$MY_FOLDER
    project=$(project_of "$folder")
  }
  ids | while IFS= read -r id; do
    [ "$id" != "$ME" ] || continue
    look_at "$id"
    is_place "$project" || is_place "$folder" || continue
    how_left "$id"
    [ -z "$HOW" ] || "$1" "$id" "$folder" </dev/null || return
  done
}
