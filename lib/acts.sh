# What a person asks for through a skill: pause, list, read, take over.

fail() {
  printf 'Ligamen: %s\n' "$1" >&2
  return 1
}

# kept_of <id>: sets KEPT to its folder, or says why there is none.
kept_of() {
  is_id "$1" && [ -d "$STORE/$1" ] || {
    fail "nothing is kept of conversation $1"
    return 1
  }
  KEPT=$STORE/$1
}

# The note comes on stdin and replaces the one before.
act_pause() {
  me=$(own_id)
  [ -n "$me" ] || {
    fail "only a conversation can pause itself"
    return 1
  }
  keeps_history || {
    fail "no history is kept here, so no note is written"
    return 1
  }
  note=$(cat)
  [ -n "$note" ] || {
    fail "the note is empty"
    return 1
  }
  ensure_recorded "$STORE/$me" && printf '%s\n' "$note" | put "$STORE/$me" note.md && : >"$STORE/$me/paused" || {
    fail "the note could not be written"
    return 1
  }
  printf 'paused, safe to close\n'
}

listed() {
  look_at "$1"
  if [ -z "$WHY" ]; then
    WHY="finished its last turn"
    [ ! -f "$1/turn" ] || WHY="in a turn"
  fi
  row "$1" "$WHY"
}

act_list() {
  ordered "$(project_of "$(here)")" listed
}

act_read() {
  kept_of "${1:-}" || return 1
  process_of "$KEPT"
  if [ -f "$KEPT/note.md" ]; then
    printf 'note its agent wrote when it paused:\n'
    cat "$KEPT/note.md"
    printf 'end of the note\n'
  fi
  printf 'folder: %s\n' "$KEPT"
  printf 'process: %s (%s)\n' "${PID:-none}" "$(process_words)"
  for file in "$KEPT"/*; do
    [ ! -f "$file" ] || printf 'part: %s\n' "$file"
  done
}

act_take() {
  kept_of "${1:-}" || return 1
  me=$(own_id)
  [ -n "$me" ] && [ "$me" != "$1" ] || {
    fail "only another conversation can take over $1"
    return 1
  }
  if ! once "$KEPT/taken" "$me"; then
    first_line "$KEPT/taken"
    [ "$LINE" = "$me" ] || {
      fail "$1 was already taken over by $LINE"
      return 1
    }
  fi
  printf 'taken over: %s\n' "$1"
}
