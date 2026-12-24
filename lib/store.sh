# The repository: the only code that knows where things are kept, and that writes or removes there.
# One folder for each conversation, one file for each fact:
#   where         its folder, its project, its process and the start of that process, a line each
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

kept_ids() {
  for kept in "$STORE"/*; do [ ! -d "$kept" ] || printf '%s\n' "${kept##*/}"; done
}

is_kept() {
  [ -d "$STORE/$1" ]
}

has() {
  [ -f "$STORE/$1/$2" ]
}

# text_of <id> <name>: empty without that file.
text_of() {
  ! has "$1" "$2" || cat "$STORE/$1/$2"
}

line_of() {
  has "$1" "$2" || return 0
  IFS= read -r line <"$STORE/$1/$2"
  printf '%s\n' "$line"
}

# inputs_of <id>: the files that hold the inputs of the hooks.
inputs_of() {
  for input in "$STORE/$1"/*.json; do [ ! -f "$input" ] || printf '%s\n' "$input"; done
}

# touched_within <id> <days>
touched_within() {
  [ -n "$(find "$STORE/$1" -prune -mtime -"$2")" ]
}

# Folders that nothing wrote to for KEPT_DAYS go.
sweep() {
  find "$STORE"/* -prune -type d -mtime +"$KEPT_DAYS" -exec rm -rf {} + 2>/dev/null
}
