# What a conversation is: where it runs, and whether its work was left before the end.

# The process of an agent that names none.
NO_PROCESS=none
# The seconds a request to pause stands: past them it asks nothing.
REQUEST_LASTS=600

# An id becomes a path: nothing but letters, digits and dashes.
is_id() {
  case $1 in
    '' | *[!A-Za-z0-9-]*) return 1 ;;
  esac
}

# state_after <event> <yes or no> <state before>: what happened last, in one word, empty for an event that changes
# nothing. Pause is the note written. yes: at a Stop, something will wake it; at a Pause, another window has it open.
# paused is said of one thing only: the turn that wrote the note has ended and nothing happened since.
state_after() {
  case $1:$2:$3 in
    UserPromptSubmit:* | Pause:yes:*) echo asked ;;
    Pause:*) echo noted ;;
    Stop:yes:noted) echo noted ;;
    Stop:no:noted) echo paused ;;
    Stop:yes:*) echo waiting ;;
    Stop:no:*) echo answered ;;
    StopFailure:*) echo failed ;;
  esac
}

# in_a_turn <state>: a message is being answered, or something will wake the one that wrote its note.
in_a_turn() {
  case $1 in
    asked | noted) ;;
    *) return 1 ;;
  esac
}

# set_state <event> <yes or no>: the only place that sets it. What cannot be written is removed: an old word could
# say paused of what went on since, and no state never does. False when it is not written.
set_state() {
  STATE=
  from "$ME" state read_state
  state=$(state_after "$1" "$2" "$STATE")
  [ -n "$state" ] || return 0
  write_kept put "$ME" state "$state" && return
  drop "$ME" state
  return 1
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
    waiting:no:*) HOW='cut while it waited for a task or a scheduled job' ;;
    *:note) HOW='paused' ;;
    asked:unknown:* | waiting:unknown:*) HOW='cut, or still at work' ;;
    *:no:taken) HOW='ended with work it had taken over' ;;
    *:unknown:taken) HOW='holds work it had taken over, and may still be at it' ;;
    *) HOW= ;;
  esac
}

# request_worth <when it was written> <now>, in seconds: stands, or old. One that is no number, or of a time
# to come, as after a clock was set back, is old: nobody is paused by what cannot be dated.
request_worth() {
  case $1 in
    '' | *[!0-9]*) echo old ;;
    *) if [ $(($2 - $1)) -ge 0 ] && [ $(($2 - $1)) -lt "$REQUEST_LASTS" ]; then echo stands; else echo old; fi ;;
  esac
}

SAFE='paused, safe to close'

# said_of <state> <runs> <several windows: yes or no> <request: none, stands or old>: sets SAID, what who asked all to
# pause is told of a conversation, and MAY, yes while that can still change. That no request is there proves nothing.
said_of() {
  case $3:$1:$2 in
    yes:*) SAID='open in several windows, not asked: close all but one, then pause it there' ;;
    *:paused:*) SAID=$SAFE ;;
    *:unknown) SAID='cannot be asked: pause it in its own window, if it is still open' ;;
    *:no) SAID='closed before it paused' ;;
    *) SAID='not paused' ;;
  esac
  MAY=no
  [ "$2:$3" = yes:no ] || return 0
  if in_a_turn "$1" || [ "$4" = stands ]; then MAY=yes; fi
}

# to_pause <id>: whether a pause of all is about the conversation looked at: one that was sent nothing has nothing to
# keep, save in a turn that still runs, as after a forget. Sets RUNS.
to_pause() {
  is_running "$1"
  has_messages "$1" || { [ "$RUNS" != no ] && in_a_turn "$STATE"; }
}

read_asked_at() {
  IFS= read -r ASKED_AT
}

# look_at_request <id>: sets ASKING: none, stands or old. It starts a process only when there is a request.
look_at_request() {
  ASKING=none
  has "$1" "$REQUEST" || return 0
  ASKED_AT=
  from "$1" "$REQUEST" read_asked_at
  ASKING=$(request_worth "$ASKED_AT" "$(date +%s)")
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

# write_kept <write...>: a write for this conversation, made once more when another took its folder just then.
write_kept() {
  be_kept
  "$@" || { be_kept && "$@"; }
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
  process_runs "$1" "$2" || return 0
  RUNS=yes
  # Folders that were taken hold the same process again.
  case $PIDS in
    *" ${2#*.} "*) ;;
    *) PIDS="$PIDS${2#*.} " ;;
  esac
}

look_at_processes() {
  each "$1" process look_at_process
}

# is_running <id>: sets RUNS, yes when a process that has it open still runs, unknown when it is open
# with none to ask about, else no. Its work can have been taken while it stayed open. PIDS holds those processes.
is_running() {
  RUNS=no PIDS=' '
  each_folder "$1" look_at_processes
}

# several_windows: whether more than one process has open the conversation that is_running looked at.
several_windows() {
  case $PIDS in
    ' '?*' '?*' ') echo yes ;;
    *) echo no ;;
  esac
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

# here <filter> <act>: looks at every other conversation whose work, all or a part of it, was done in this project or
# in this folder. For each that the filter keeps, told its id, the act is given its id and this folder, as recorded:
# the agent can stand in another one.
here() {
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
    "$1" "$id" || continue
    "$2" "$id" "$folder" </dev/null || return
  done
}

was_left() {
  how_left "$1"
  [ -n "$HOW" ]
}

# Ended with an answer: not left even once closed, by the same rule, so never offered. One whose work another holds
# cannot be taken, so it is not one of them. It starts no process: whether it is still open is asked by who shows it.
was_finished() {
  left_as "$STATE" no "$PROMISE"
  [ -z "$HOW" ] && [ "$STATE" = answered ] && has_messages "$1" || return
  holder_of "$1"
  [ -z "$HOLDER" ] && HOW=answered
}

# left_here <act>: on each whose work was left. finished_here <act>: on each that ended with an answer. Once it is
# looked at, HOW is set, and RUNS for one that was left.
left_here() {
  here was_left "$1"
}

finished_here() {
  here was_finished "$1"
}

# For counting: a line for each.
mark() {
  echo
}
