# What a kept conversation is, told from its files. The one home of "stopped" and "cut".

# look_at <folder>: sets PID and RUNS (see process_of) and WHY, empty when it did not stop.
# A failure mark is a turn that ended on an error of the API, a usage limit among them.
# A turn still open in a process that has ended was cut.
look_at() {
  process_of "$1"
  WHY=
  if [ -f "$1/StopFailure.json" ]; then
    error=$(sed -n 's/.*"error" *: *"\([a-z_]*\)".*/\1/p' "$1/StopFailure.json")
    WHY="stopped on an API error (${error:-unnamed})"
  elif [ -f "$1/turn" ] && [ "$RUNS" = no ]; then
    WHY="cut in the middle of a turn"
  fi
}

recent() {
  [ -n "$(find "$1" -prune -mtime -"$RECENT_DAYS")" ]
}

# each_kept <project or empty> <function>: calls it with the folder of every other
# conversation of that project (of the machine when empty) that nobody took over.
each_kept() {
  me=$(own_id)
  for kept in "$STORE"/*; do
    [ -d "$kept" ] && [ "${kept##*/}" != "$me" ] && [ ! -f "$kept/taken" ] || continue
    if [ -n "$1" ]; then
      first_line "$kept/project"
      [ "$LINE" = "$1" ] || continue
    fi
    "$2" "$kept"
  done
}

process_words() {
  case $RUNS in
    yes) printf 'its process still runs' ;;
    no) printf 'its process has ended' ;;
    *) printf 'its process is unknown' ;;
  esac
}

# One line of a listing: id, state, process, folder of the work.
row() {
  first_line "$1/folder"
  printf '%s\t%s\t%s\t%s\n' "${1##*/}" "$2" "$(process_words)" "$LINE"
}
