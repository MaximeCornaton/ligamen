# The repository: the only code that knows where things are kept, and that writes, moves or removes there.
# One folder for each conversation. The folder is its work, and to take the work over is to move it:
#   where                its project, then its folder, a line each
#   process.<pid>        the start of a process that has it open, process.none when the agent names none
#   state                one word, see state_after
#   note.md              what its agent wrote when it paused
#   asked/<seconds>.<pid>  a message as the agent sent it, or the line of a `forget`
#   <event>.json         the last input of that hook, as the agent sent it. Before 0.8.0, that of
#                        UserPromptSubmit was the one message kept: it is read as one of asked/
#   from.<seconds>.<id>  the folder of a conversation whose work it took over, and when
umask 077
STORE=${HOME:?}/.ligamen
unset TAKEN
KEPT_DAYS=30
ASKED=asked
ASKED_BEFORE=UserPromptSubmit.json

# make <id>: its folder. Nothing else makes one, see record.
make() {
  [ -d "$STORE/$1" ] || mkdir -p "$STORE/$1"
}

# put <id> <name> <text>: written beside, then given its name, so a file is there whole or not at all.
# False when another conversation has just taken the folder. The subshell has the file as its output:
# what a full disk refuses is not said elsewhere.
put() {
  into=${STORE:?}/${1:?}
  part=$into/.part.$$
  [ -d "$into" ] || return
  (printf '%s\n' "$3") >"$part" && mv -f "$part" "$into/$2" && return
  rm -f "${STORE:?}/${1:?}/.part.$$"
  return 1
}

# add <id> <text>: one message more. $$ is that of the hook: two of one second are two processes.
add() {
  held=${STORE:?}/${1:?}/$ASKED
  # No -p: a folder that another just took is not made again.
  [ -d "$held" ] || mkdir "$held" 2>/dev/null || [ -d "$held" ] || return
  put "$1" "$ASKED/$(date +%s).$$" "$2"
}

# asked <id>: each message kept of that work and of those it took over, a path in its folder, the oldest first by
# the seconds in its name: the one of before 0.8.0 has none and leads. They are never the arguments of a
# command, which refuses a long list. False when a folder cannot be read.
asked() (
  cd "${STORE:?}/${1:?}" || exit
  names=$(find . \( -path "*/$ASKED/*" -o -name "$ASKED_BEFORE" \) -type f) || exit
  [ -z "$names" ] || printf '%s\n' "$names" |
    sed 's|.*/\(.*\)|\1/&|' | sort -t . -k 1,1n -k 2,2n | cut -d / -f 3-
)

# inside <id> <command...>: runs it in its folder, where what `asked` prints is a path.
inside() (
  cd "${STORE:?}/${1:?}" && shift && "$@"
)

# drop <id> <name>
drop() {
  rm -f "${STORE:?}/${1:?}/${2:?}"
}

# drop_promise <id>: its note and what it took over. What it does now stays.
drop_promise() {
  rm -rf "${STORE:?}/${1:?}/note.md" "${STORE:?}/${1:?}"/from.*
}

# drop_all <id>
drop_all() {
  rm -rf "${STORE:?}/${1:?}"
}

# hand_over <id> <taker>: false when the folder is no longer there. One rename: of two takers one wins,
# and a full disk changes nothing. What that conversation had taken goes up beside it, or a long line
# of them would make a path that no system accepts.
hand_over() {
  moved=$STORE/$2/from.$(date +%s).$1
  mv "$STORE/$1" "$moved" 2>/dev/null || return
  mv "$moved"/from.* "$STORE/$2/" 2>/dev/null || :
}

# holder_of <id>: sets HOLDER, the last conversation that took its work over, empty when none did or
# when the work came back. It starts no process.
holder_of() {
  HOLDER='' last=0
  for one in "$STORE"/*/from.*."$1"; do
    [ -d "$one" ] || continue
    when=${one##*/from.}
    when=${when%%.*}
    [ "$when" -ge "$last" ] || continue
    last=$when
    HOLDER=${one%/*}
    HOLDER=${HOLDER##*/}
  done
  [ "$HOLDER" != "$1" ] || HOLDER=
}

# Sets TAKEN, the folder of every work that was taken, a path in the store on each line. Listed once by a
# process: a look at every conversation asks for them for each one, and each listing reads the whole store.
list_taken() {
  [ -z "${TAKEN+listed}" ] || return 0
  TAKEN='
'
  for one in "$STORE"/*/from.*; do
    [ ! -d "$one" ] || TAKEN="$TAKEN${one#"$STORE"/}
"
  done
}

# each_folder <id> <act>: runs the act on every place that holds files of that conversation: its folder, and
# each that another took. The place is named as an id is: a path in the store.
each_folder() {
  "$2" "$1"
  list_taken
  set -f
  IFS='
'
  # Neither the id nor the act, which stay first, ends as a folder it looks for.
  # shellcheck disable=SC2086 # cut at its lines on purpose, once for all
  set -- "$1" "$2" $TAKEN
  unset IFS
  set +f
  for place; do
    case $place in *".$1") "$2" "$place" ;; esac
  done
}

is_kept() {
  [ -d "$STORE/$1" ]
}

has() {
  [ -f "$STORE/$1/$2" ]
}

# from <id> <name> <reader...>: runs the reader on that file, not at all without it. A reader that
# is a function sets its variables here, and starts no process.
from() {
  kept=$STORE/$1/$2
  shift 2
  [ ! -f "$kept" ] || "$@" <"$kept"
}

# each <id> <kind> <act>: runs the act on the id and the name of every <kind>.*, the oldest first.
each() {
  for one in "$STORE/$1/$2".*; do
    [ ! -e "$one" ] || "$3" "$1" "${one##*/}"
  done
}

# dated <id>: where its files are, then each with the time it was written, the last one first, in its
# folder and in each it took over. asked/ is one line: the messages have their own act.
dated() {
  work=$STORE/$1
  printf '%s\n' "$work"
  set -- "$work" "$work"/from.*
  # A pattern that matched nothing stays as written.
  [ -e "$2" ] || set -- "$work"
  LC_ALL=C ls -lt "$@"
}

# written <id>: when its work was last written, by the time of its state, else of its folder, which a look
# moves too.
written() {
  last=$STORE/$1/state
  [ -f "$last" ] || last=$STORE/$1
  LC_ALL=C date -r "$last" '+%d %b %H:%M'
}

# Every conversation, the last one written first.
ids() {
  ls -t "$STORE" 2>/dev/null
}

# Folders that nothing wrote to for KEPT_DAYS go.
sweep() (
  cd "$STORE" 2>/dev/null && find . ! -name . -prune -type d -mtime +"$KEPT_DAYS" -exec rm -rf {} +
)
