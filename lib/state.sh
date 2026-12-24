# What a kept conversation is, told from its files. The one home of "paused", "stopped" and "cut".

# look_at <folder>: sets PID and RUNS (see process_of), WHY, empty when there is nothing to take
# up, and RANK, the order in which conversations are shown: paused, stopped, the others.
# A paused mark is the note its agent wrote, with no prompt since. A failure mark is a turn that ended on an error of the API, a usage limit among them.
# A turn still open in a process that has ended was cut.
look_at() {
  process_of "$1"
  WHY= RANK=1
  if [ -f "$1/paused" ]; then
    WHY="paused by its agent, with a note" RANK=0
  elif [ -f "$1/StopFailure.json" ]; then
    error=$(sed -n 's/.*"error" *: *"\([a-z_]*\)".*/\1/p' "$1/StopFailure.json")
    WHY="stopped on an API error (${error:-unnamed})"
  elif [ -f "$1/turn" ] && [ "$RUNS" = no ]; then
    WHY="cut in the middle of a turn"
  elif [ "$RUNS" = no ] && task_ran "$1"; then
    WHY="cut while a background task ran"
  else
    RANK=2
  fi
}

# The last answer left a background task running. A quote inside a text of the input is
# escaped, so only a key matches.
task_ran() {
  grep -q '"status" *: *"running"' "$1/Stop.json" 2>/dev/null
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

# ordered <project or empty> <function>: as each_kept, for a function that prints one line led
# by its RANK and a tab: the lines come out in that order, without it.
ordered() {
  each_kept "$@" | sort -t "$(printf '\t')" -k1,1n | cut -f2-
}

process_words() {
  case $RUNS in
    yes) printf 'its process still runs' ;;
    no) printf 'its process has ended' ;;
    *) printf 'its process is unknown' ;;
  esac
}

# One line of a listing: id, state, process, folder of the work. Led by the rank for ordered.
row() {
  first_line "$1/folder"
  printf '%s\t%s\t%s\t%s\t%s\n' "$RANK" "${1##*/}" "$2" "$(process_words)" "$LINE"
}
