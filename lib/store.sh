# The repository: the only code that knows where things are kept, and that writes, moves or removes there.
# One folder for each conversation. The folder is its work, and to take the work over is to move it:
#   where                its project, its folder, its agent, then each project or folder where it was before, a line
#                        each
#   process.<pid>        the start of a process that has it open, process.none when the agent names none
#   state                one word, see state_after
#   note.md              what its agent wrote when it paused
#   asked/<seconds>.<pid>  a message as the agent sent it
#   finished.<seconds>.<pid>/  what was asked/, once its work was said finished
#   <event>.json         the last input of that hook, as the agent sent it. Before 0.8.0, that of
#                        UserPromptSubmit was the one message kept: it is read as one of asked/
#   from.<seconds>.<id>  the folder of a conversation whose work it took over, and when
umask 077
STORE=${HOME:?}/.ligamen
unset TAKEN
FIRST_KEPT=
KEPT_DAYS=30
ASKED=asked
FINISHED=finished
ASKED_BEFORE=UserPromptSubmit.json
UNREAD='[cannot be read]'

# make <id>: its folder. Nothing else makes one, see record. Before, it sees whether anything is kept yet.
make() {
  holds_work || FIRST_KEPT=yes
  [ -d "$STORE/$1" ] || mkdir -p "$STORE/$1"
}

# put <id> <name> <text>: written beside the folders, then given its name, so a file is there whole or not at
# all, and a folder that is taken carries no half of one. The id is in the name beside: two containers that share a
# home give the same pid. False when another conversation has just taken the folder. The subshell has the file as
# its output: what a full disk refuses is not said elsewhere.
put() {
  part=$STORE/.part.${1:?}.$$
  [ -d "$STORE/$1" ] || return
  (printf '%s\n' "$3") >"$part" && mv -f "$part" "$STORE/$1/$2" && return
  rm -f "$part"
  return 1
}

# make_asked <id>: where its messages go. No -p: a folder that another just took is not made again.
make_asked() {
  held=${STORE:?}/${1:?}/$ASKED
  [ -d "$held" ] || mkdir "$held" 2>/dev/null || [ -d "$held" ]
}

# add <id> <text>: one message more. $$ is that of the hook: two of one second are two processes.
add() {
  make_asked "$1" || return
  put "$1" "$ASKED/$(date +%s).$$" "$2"
}

# asked <id>: the name of each message kept of that work and of those it took over, a path in its folder, the
# oldest first by its seconds: the one of before 0.8.0 has none and leads. False when a folder cannot be read.
asked() (
  cd "${STORE:?}/${1:?}" || exit
  names=$(find . \( -path "*/$ASKED/*" -o -path "*/$FINISHED.*/*" -o -name "$ASKED_BEFORE" \) -type f) || exit
  [ -z "$names" ] || printf '%s\n' "$names" |
    sed 's|.*/\(.*\)|\1/&|' | sort -t . -k 1,1n -k 2,2n | cut -d / -f 3-
)

# unfinished <id> [seconds]: those of `asked` that no `finish` set aside, of that second or after. The one of before
# 0.8.0 has no time: it counts as of 0.
unfinished() {
  names=$(asked "$1") || return
  [ -z "$names" ] || printf '%s\n' "$names" | grep -Ev "(^|/)$FINISHED\." |
    awk -v since="${2:-0}" '{ name = $0; sub(/.*\//, "", name) } name + 0 >= since + 0'
}

# asked_now <id>: the same, all of them, in the order that names a work: of what it took over
# first, the first taken first, then of its own. In each, that of before 0.8.0 comes last: a `forget` of 0.7.0 left it
# where it was, beside the messages of a later work.
asked_now() {
  names=$(unfinished "$1") || return
  [ -z "$names" ] || printf '%s\n' "$names" |
    awk -v before="$ASKED_BEFORE" '{
      own = 1
      taken = 0
      if ($0 ~ /^from\./) {
        own = 0
        split($0, part, ".")
        taken = part[2]
      }
      print own, taken, (index($0, before) > 0), NR, $0
    }' | sort -k 1,1n -k 2,2n -k 3,3n -k 4,4n | cut -d ' ' -f 5-
}

# told <id>: for each name of `asked` on stdin, one line: the name, ": " and the whole message, or that it cannot be
# read. xargs, since a command refuses a long list. getline, since an awk that is given a file it cannot open may stop.
told() (
  # shellcheck disable=SC2016 # awk reads it, not the shell
  cd "${STORE:?}/${1:?}" && LC_ALL=C xargs awk -v unread="$UNREAD" -v ORS= '
    BEGIN {
      for (at = 1; at < ARGC; at++) {
        print ARGV[at] ":"
        for (lines = 0; (getline text <ARGV[at]) > 0; lines++) print " " text
        print (lines ? "" : " " unread) "\n"
        close(ARGV[at])
      }
    }'
)

# drop <id> <name>
drop() {
  rm -f "${STORE:?}/${1:?}/${2:?}"
}

# finish <id>: its work is over. Its own messages stay, and their place says that they are of a finished work: one
# rename, so a message that comes meanwhile is before it or in a new asked/. Its note and what it took over go, last:
# refused at any step, it is false and what is left is still offered, so that a second one ends the work.
finish() {
  unset TAKEN
  work=${STORE:?}/${1:?}
  # The one of before 0.8.0 goes with them.
  [ ! -f "$work/$ASKED_BEFORE" ] || { make_asked "$1" && mv "$work/$ASKED_BEFORE" "$work/$ASKED/"; } || return
  [ ! -d "$work/$ASKED" ] || mv "$work/$ASKED" "$work/$FINISHED.$(date +%s).$$" || return
  rm -rf "$work/note.md" "$work"/from.*
}

# drop_all <id>: with the half files of its writes. Its folder goes last: while it is there, a second one can end this.
drop_all() {
  unset TAKEN
  rm -rf "${STORE:?}/.part.${1:?}".* && rm -rf "${STORE:?}/$1"
}

# hand_over <id> <taker>: false when the folder is no longer there. One rename: of two takers one wins,
# and a full disk changes nothing. What that conversation had taken goes up beside it, or a long line
# of them would make a path that no system accepts.
hand_over() {
  unset TAKEN
  moved=$STORE/$2/from.$(date +%s).$1
  mv "$STORE/$1" "$moved" 2>/dev/null || return
  mv "$moved"/from.* "$STORE/$2/" 2>/dev/null || :
}

# Sets TAKEN, the folder of every work that was taken, a path in the store on each line. Listed once by a
# process: a look at every conversation asks for them for each one, and each listing reads the whole store. What
# moves or removes such a folder unsets it, also when another conversation was first.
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
  # Most were never taken: they do not go through the whole list.
  case $TAKEN in
    *".$1
"*) ;;
    *) return 0 ;;
  esac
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

# The later of two that hold it: the place <holder>/from.<seconds>.<id>. Its own folder is not one.
look_at_holder() {
  case $1 in
    */from.*) when=${1#*/from.} ;;
    *) return 0 ;;
  esac
  when=${when%%.*}
  [ "$when" -ge "$last" ] || return 0
  last=$when
  HOLDER=${1%%/*}
}

# holder_of <id>: sets HOLDER, the last conversation that took its work over, empty when none did or
# when the work came back. It starts no process.
holder_of() {
  HOLDER='' last=0
  each_folder "$1" look_at_holder
  [ "$HOLDER" != "$1" ] || HOLDER=
}

# Where it all is, as a person writes it.
shown_store() {
  printf '%s/%s\n' '~' "${STORE##*/}"
}

# Asked before anything is read: what cannot be read would look the same as nothing kept. It starts no process.
can_be_read() {
  [ ! -e "$STORE" ] || { [ -d "$STORE" ] && [ -r "$STORE" ] && [ -x "$STORE" ]; } || fail "$(shown_store) cannot be read"
}

# Whether any conversation is kept with the place of its work. It starts no process.
holds_work() {
  for one in "$STORE"/*/where; do
    [ ! -f "$one" ] || return 0
  done
  return 1
}

# Whether nothing was kept when this process first had to make a folder. Those that start at once can all find it so.
was_first() {
  [ -n "$FIRST_KEPT" ]
}

is_kept() {
  [ -d "$STORE/$1" ]
}

# Whether it holds messages of its own that no `finish` set aside.
has_messages() {
  [ -d "$STORE/$1/$ASKED" ] || has "$1" "$ASKED_BEFORE"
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

# kept_in <id>: says where its files are.
kept_in() {
  printf 'kept in: %s\n' "$STORE/$1"
}

# second_of <file>: the second it was last written.
second_of() {
  LC_ALL=C date -r "$1" +%s
}

# noted_at <id>: the second its note was written.
noted_at() {
  second_of "$STORE/$1/note.md"
}

# kept_files <id> <second>: the name of each note and hook input of its work written in that second or after it, the
# last written first, in its folder and in those it took over. False when its folder cannot be read.
kept_files() (
  cd "${STORE:?}/${1:?}" || exit
  since=$2
  set --
  for one in note.md *.json from.*/note.md from.*/*.json; do
    [ ! -f "$one" ] || [ "$(second_of "$one")" -lt "$since" ] || set -- "$@" "$one"
  done
  [ "$#" -eq 0 ] || LC_ALL=C ls -t "$@"
)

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

# What nothing wrote to for KEPT_DAYS goes: a folder, or the half file of a write that died.
sweep() {
  unset TAKEN
  (cd "$STORE" 2>/dev/null && find . ! -name . -prune -mtime +"$KEPT_DAYS" -exec rm -rf {} +)
}
