# The repository: the only code that knows where things are kept, and that writes or removes there.
# One folder for each conversation, one file for each fact:
#   where         its process, the start of that process, its project, its folder, a line each
#   state         one word, see state_after
#   note.md       what its agent wrote when it paused
#   taken         the conversation that took its work over
#   <event>.json  the last input of that hook, as Claude Code sent it
umask 077
STORE=${HOME:?}/.ligamen
KEPT_DAYS=30

# put <id> <name> <text>: that file holds the text, whole or not at all. A hook runs it at each
# turn, so it starts one process and no more.
put() {
  is_kept "$1" || mkdir -p "$STORE/$1" || return
  part=$STORE/$1/.part.$$
  printf '%s\n' "$3" >"$part" && mv "$part" "$STORE/$1/$2" || {
    rm -f "$part"
    return 1
  }
}

# claim <id> <taker>: false when another took it. Of two at the same time, one wins.
claim() {
  (set -C && printf '%s\n' "$2" >"$STORE/$1/taken") 2>/dev/null || [ "$(line_of "$1" taken)" = "$2" ]
}

# release <id>: its work can be taken over again.
release() {
  rm -f "$STORE/$1/taken"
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

# dated <id>: where its files are, then each with the time it was written, the last one first.
dated() {
  printf '%s\n' "$STORE/$1"
  LC_ALL=C ls -lt "$STORE/$1"
}

# ids_within <days>: the conversations something was written about in these days.
ids_within() {
  find "$STORE"/* -prune -type d -mtime -"$1" | while IFS= read -r kept; do printf '%s\n' "${kept##*/}"; done
}

# Folders that nothing wrote to for KEPT_DAYS go.
sweep() {
  find "$STORE"/* -prune -type d -mtime +"$KEPT_DAYS" -exec rm -rf {} + 2>/dev/null
}
