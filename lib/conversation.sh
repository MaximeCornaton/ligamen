# What a conversation is: where it runs, and whether its work was left before the end.

# The process of an agent that names none.
NO_PROCESS=none
# Set once, see sees_processes.
SEES=

# An id becomes a path: nothing but letters, digits and dashes.
is_id() {
  case $1 in
    '' | *[!A-Za-z0-9-]*) return 1 ;;
  esac
}

# What the text of a message follows in the input of the hook.
PROMPT_FIELD='"prompt":"'

# only_opens <input of a message> <the command that opens others again> <what says the tags of an editor>: whether what
# was typed is that command, with one word for the place and new at most. Anything more, or written otherwise, is work.
only_opens() {
  case $1 in *"$PROMPT_FIELD"*"$2"*) ;; *) return 1 ;; esac
  rest=$(typed_in "$1" "$PROMPT_FIELD" "$("$3")")
  case $rest in "$2"*) ;; *) return 1 ;; esac
  rest=${rest#"$2"}
  # A menu that completes a command leaves a space after it.
  rest=${rest% }
  case ${rest% new} in
    '') return 0 ;;
    ' '*[!a-z]*) return 1 ;;
    ' '?*) return 0 ;;
  esac
  return 1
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
    waiting:no:*) HOW='cut while it waited for a task or a scheduled job' ;;
    *:note) HOW='paused' ;;
    asked:unknown:* | waiting:unknown:*) HOW='cut, or still at work' ;;
    *:no:taken) HOW='ended with work it had taken over' ;;
    *:unknown:taken) HOW='holds work it had taken over, and may still be at it' ;;
    *) HOW= ;;
  esac
}

# paused_at_rest <state> <second its own note was written> <second of that state> <its messages of the second of the
# note or after>: whether the note is the last thing the person asked for and the turn that wrote it is over. Within one
# second the order is not known: it is not.
paused_at_rest() {
  [ "$1" = answered ] && [ "$3" -gt "$2" ] && [ -z "$4" ]
}

# may_take <state> <runs: yes, no or unknown> <stopped, on the word of the person, or nothing> <yes when paused at rest,
# else nothing>: whether that work can be taken over. Sets WORD: why not, or what still has to be said of one that can,
# else empty. On that word an open one is taken when its turn failed, or when it is paused at rest, the one rest that
# can be told: an answer does not, since a message typed during the turn can still be to play.
may_take() {
  WORD=
  case $2:$1:$4 in
    no:*) return 0 ;;
    unknown:*)
      said='the old one may still be open, and is to be closed first'
      why='it cannot be told whether it is still open: ask the person, and on their word that it is closed or stopped' ;;
    yes:failed:*) after='a turn that failed' risk='at a usage limit it goes on by itself at the reset' ;;
    yes:*:yes) after='its pause' risk='what is typed there starts it again' ;;
    *)
      WORD='it is still open: close it first, or if it stays open after a /clear, close the window where that was typed, and go on from another'
      return 1 ;;
  esac
  [ "$2" = unknown ] || {
    said="the old one is still open, and is to be closed first: $risk"
    why="it is still open after $after, and $risk: ask the person to close it, or on their word that it has stopped"
  }
  [ "$3" != stopped ] || { WORD=$said && return 0; }
  WORD="$why, add stopped after the id"
  return 1
}

# may_open <same or new> <state> <runs: yes, no or unknown> <who took its earlier work over, or nothing> <yes when paused
# at rest, else nothing>: whether it is opened, as that conversation or as a new one that takes its work. Sets FATE, why
# not, and WORD, what may_take has to say of the work, each else empty. Two windows on one conversation can lose messages,
# so that one opens only when known to be closed. Who asks for new ones says that the old go on no more: may_take has the
# rest.
may_open() {
  FATE='' WORD=''
  case $4:$1:$3 in
    :same:no) return 0 ;;
    :same:yes) FATE='still open' ;;
    :same:unknown) FATE='not opened: it may still be open' ;;
    :new:*)
      ! may_take "$2" "$3" stopped "$5" || return 0
      FATE='not opened'
      ;;
    :*) FATE='not opened' ;;
    *) FATE="not opened: its earlier work was taken over by $4" ;;
  esac
  return 1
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

# is_place <project or folder> <places, a line each>: whether it is one of them. An empty one is not known: it is none.
is_place() {
  [ -n "$1" ] || return
  case "
$2
" in
    *"
$1
"*) return 0 ;;
  esac
  return 1
}

# add_earlier <project or folder>: one more line of EARLIER, unless the conversation is there now or was there before.
add_earlier() {
  [ -z "$1" ] || is_place "$1" "$PROJECT
$FOLDER$EARLIER" || EARLIER="$EARLIER
$1"
}

# record <folder>: where this conversation is, in PROJECT and FOLDER too, whose it is, and every place where it was: it
# can be resumed from any folder, and its work is of each. The folder can be gone since, a worktree that was merged: its
# project is still the one known before.
# Only here is a folder made, so none is without the place of its work, which nobody would be offered.
record() {
  forget_where
  from "$ME" where read_where
  known=$PROJECT
  last=$FOLDER
  PROJECT=$(project_of "$1")
  PROJECT=${PROJECT:-$known}
  FOLDER=$1
  add_earlier "$known"
  add_earlier "$last"
  make "$ME" && put "$ME" where "$PROJECT
$FOLDER
$AGENT$EARLIER"
}

# A pid is given again to another process: kept with its start.
record_process() {
  put "$ME" "process.$MY_PROCESS" "$(start_of "$MY_PROCESS")"
}

# Before something is written for this conversation: another can have taken its folder at any time.
be_kept() {
  has "$ME" where || record "$MY_FOLDER"
  has "$ME" "process.$MY_PROCESS" || record_process
}

# write_kept <write...>: a write for this conversation, made once more when another took its folder just then.
write_kept() {
  be_kept
  "$@" || { be_kept && "$@"; }
}

forget_where() {
  PROJECT='' FOLDER='' OWNER='' EARLIER=''
}

read_where() {
  IFS= read -r PROJECT
  IFS= read -r FOLDER
  IFS= read -r OWNER
  while IFS= read -r place; do add_earlier "$place"; done
}

read_state() {
  IFS= read -r STATE
}

read_start() {
  IFS= read -r START
}

# look_at_part <folder of the store>
look_at_part() {
  forget_where
  from "$1" where read_where
  PLACES="$PLACES
$PROJECT
$FOLDER$EARLIER"
  ! has "$1" note.md || NOTED=$1
}

look_at_taken() {
  PROMISE=taken
  look_at_part "$1/$2"
}

# look_at <id>: sets STATE, PROJECT, FOLDER, OWNER, its agent, and PROMISE, and of its work with all it took over, NOTED,
# where the last note is, and PLACES, every project and folder it was in, a line each. It starts no process: a new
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
  kill -0 "${2#*.}" 2>/dev/null || return
  # Kept without a start, as where it could not be read: START stays empty, and only its number is in use.
  [ -z "$START" ] || [ "$(start_of "${2#*.}")" = "$START" ]
}

# Whether this shell is told of the processes of the agents. It is not where it cannot read the start of that of the
# agent that asks, or of its own where none is named, as in a sandbox that refuses ps or hides the other processes.
# Asked once: it can cost a process.
sees_processes() {
  if [ -z "$SEES" ]; then
    witness=${MY_PROCESS:-$NO_PROCESS}
    [ "$witness" != "$NO_PROCESS" ] || witness=$$
    if [ -n "$(start_of "$witness")" ]; then SEES=yes; else SEES=no; fi
  fi
  [ "$SEES" = yes ]
}

# What cannot be told is unknown, never no nor yes: the conversation of an agent that names no process, one whose process
# cannot be seen, and one kept without its start while its number is in use, maybe by another program by now.
look_at_process() {
  if [ "$2" != "process.$NO_PROCESS" ]; then
    if process_runs "$1" "$2"; then
      [ -z "$START" ] || { RUNS=yes && return; }
    elif sees_processes; then
      return 0
    fi
  fi
  [ "$RUNS" = yes ] || RUNS=unknown
}

look_at_processes() {
  each "$1" process look_at_process
}

# is_running <id>: sets RUNS, yes when a process that has it open still runs, unknown when that cannot be told,
# else no. Its work can have been taken while it stayed open.
is_running() {
  RUNS=no
  each_folder "$1" look_at_processes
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

# look_at_rest <id>: sets REST, yes when the conversation looked at is paused at rest, else empty. What cannot be read
# proves nothing.
look_at_rest() {
  REST=
  [ "$PROMISE" = note ] || return 0
  noted=$(noted_at "$1") && stated=$(stated_at "$1") && since=$(unfinished "$1" "$noted") || return 0
  ! paused_at_rest "$STATE" "$noted" "$stated" "$since" || REST=yes
}

# here <filter: was_left, to_reopen or was_finished> <act>: looks at every other conversation whose work, all or a part
# of it, was done in this project or in this folder. For each that the filter keeps, told its id, which leaves HOW set
# (empty: see to_reopen), and RUNS for one that was left, the act is given its id and this folder, as recorded: the agent
# can stand in another one.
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
    is_id "$id" || continue
    look_at "$id"
    is_place "$project" "$PLACES" || is_place "$folder" "$PLACES" || continue
    "$1" "$id" || continue
    "$2" "$id" "$folder" </dev/null || return
  done
}

# Whether the conversation looked at only opened others again: it holds no message of work, no note and nothing taken
# over, and waits for nothing.
only_opened() {
  has "$1" "$OPENER" && ! has_messages "$1" && [ "$PROMISE" = none ] && [ "$STATE" != waiting ]
}

was_left() {
  how_left "$1"
  [ -n "$HOW" ] && ! only_opened "$1"
}

# Ended with an answer: not left even once closed, by the same rule, so never offered. One whose work another holds
# cannot be taken, so it is not one of them. It starts no process: whether it is still open is asked by who shows it.
was_finished() {
  left_as "$STATE" no "$PROMISE"
  [ -z "$HOW" ] && [ "$STATE" = answered ] && has_messages "$1" || return
  holder_of "$1"
  [ -z "$HOLDER" ] && HOW=answered
}

# The id it is given, a line: to count conversations, or to list them.
one_id() {
  printf '%s\n' "$1"
}
