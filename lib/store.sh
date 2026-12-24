# The repository: the only code that knows where things are kept, and that writes or removes there.
# One folder for each conversation, one file for each fact:
#   where         its process, the start of that process, its project, its folder, a line each; the
#                 process is empty once the conversation has ended
#   state         one word, see state_after
#   note.md       what its agent wrote when it paused
#   from-<id>.md  the note of a conversation whose work it took over
#   taken         the conversation that took its work over
#   <event>.json  the last input of that hook, as Claude Code sent it
umask 077
STORE=${HOME:?}/.ligamen
KEPT_DAYS=30

# written <id> <name> <text> <command...>: writes the text beside, then the command gives it its
# name. So a file is there whole or not at all, even when the disk is full.
written() {
  into=$STORE/$1
  name=$2
  text=$3
  shift 3
  [ -d "$into" ] || mkdir -p "$into" || return
  part=$into/.part.$$
  printf '%s\n' "$text" >"$part" && "$@" "$part" "$into/$name"
  code=$?
  [ ! -f "$part" ] || rm -f "$part"
  return "$code"
}

# put <id> <name> <text>: in the place of what was there. A hook runs it at each turn, so it starts
# one process and no more.
put() {
  written "$@" mv -f
}

# claim <id> <taker>: false when it was already taken. Of two at the same time, one wins.
claim() {
  written "$1" taken "$2" ln 2>/dev/null
}

# drop <id> <name>
drop() {
  rm -f "$STORE/$1/$2"
}

# drop_all <id>
drop_all() {
  rm -rf "${STORE:?}/${1:?}"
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

first_line() {
  IFS= read -r line
  printf '%s\n' "$line"
}

line_of() {
  from "$1" "$2" first_line
}

# has_from <id>: whether it took work over.
has_from() {
  for kept in "$STORE/$1"/from-*.md; do [ ! -f "$kept" ] || return 0; done
  return 1
}

# note_of <id>: the note it wrote, else those of the work it took over.
note_of() {
  if has "$1" note.md; then
    from "$1" note.md cat
  else
    for kept in "$STORE/$1"/from-*.md; do [ ! -f "$kept" ] || cat "$kept"; done
  fi
}

# dated <id>: where its files are, then each with the time it was written, the last one first.
dated() {
  printf '%s\n' "$STORE/$1"
  LC_ALL=C ls -lt "$STORE/$1"
}

# ids_within <days>: the conversations something was written about in these days.
ids_within() {
  folders -mtime -"$1" | while IFS= read -r kept; do printf '%s\n' "${kept#./}"; done
}

# folders <test...>: those of the conversations that pass a test of find.
folders() (
  cd "$STORE" 2>/dev/null && find . ! -name . -prune -type d "$@" 2>/dev/null
)

# Folders that nothing wrote to for KEPT_DAYS go.
sweep() {
  folders -mtime +"$KEPT_DAYS" -exec rm -rf {} +
}
