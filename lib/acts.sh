# What a person asks for through a skill: pause, list, reopen, read, take over.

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

reopenable() {
  look_at "$1"
  if [ -n "$WHY" ] && recent "$1"; then printf '%s\t%s\n' "$RANK" "${1##*/}"; fi
}

# folder_of <id>: where that conversation worked, or here when that folder is gone (a worktree
# removed since).
folder_of() {
  first_line "$STORE/$1/folder"
  if [ -d "$LINE" ]; then printf '%s\n' "$LINE"; else here; fi
}

# act_reopen <surface>: opens there each conversation of this project that was paused or stopped.
# A second call opens them again, which is safe: only one can take the work over (see act_take).
act_reopen() {
  surface=${1:-}
  link_on "$surface" '' '' >/dev/null || {
    fail "say where to open them: $SURFACES"
    return 1
  }
  ordered "$(project_of "$(here)")" reopenable | {
    count=0
    while IFS= read -r id; do
      link=$(link_on "$surface" "$CONTINUE_PROMPT $id" "$(folder_of "$id")")
      open_link "$link" </dev/null || {
        fail "$id could not be opened"
        exit 1
      }
      printf 'opened: %s\n' "$id"
      count=$((count + 1))
      sleep "$OPEN_GAP"
    done
    [ "$count" -gt 0 ] || fail "nothing was paused or stopped in this project"
  }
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
