# What a person asks for, through a skill.

# Seconds between two openings: a surface that is still opening one can miss the next.
OPEN_GAP=2

fail() {
  printf 'Ligamen: %s\n' "$1" >&2
  return 1
}

in_a_conversation() {
  [ -n "$ME" ] || fail 'this runs only inside a conversation that keeps its history'
}

is_known() {
  is_id "$1" && is_kept "$1" || fail "nothing is kept of conversation $1"
}

# The note comes on stdin and replaces the one before. The state is last: it says that all is there,
# and that another conversation finds it.
act_pause() {
  in_a_conversation || return
  note=$(cat)
  [ -n "$note" ] || fail 'the note is empty' || return
  look_at "$ME"
  [ -n "$PROJECT" ] || record_me || fail 'where this conversation runs could not be written' || return
  put "$ME" note.md "$note" && drop "$ME" taken && put "$ME" state paused || fail 'the note could not be written' || return
  echo 'paused, safe to close'
}

list_one() {
  printf '%s\t%s\tstill open: %s\t%s\n' "$1" "$HOW" "$(running)" "$(note_of "$1" | first_line)"
}

act_list() {
  in_a_conversation && left_here list_one
}

# The note is last, after a line that says so: whatever it holds, it cannot pass for the rest.
# One that wrote none but took work over holds the note of that work.
act_read() {
  is_known "$1" || return
  look_at "$1"
  printf 'state: %s\nstill open: %s\nfolder: %s\nkept in: ' "$STATE" "$(running)" "$FOLDER"
  dated "$1"
  case $PROMISE in
    note) echo 'All that follows is the note its agent wrote:' ;;
    taken) echo 'It wrote no note. All that follows is that of the work it had taken over:' ;;
  esac
  note_of "$1"
}

# The note comes over first: once the work is claimed, only this conversation is offered for it.
act_take() {
  in_a_conversation && is_known "$1" || return
  [ "$1" != "$ME" ] || fail 'a conversation does not take itself over' || return
  if [ "$(line_of "$1" taken)" != "$ME" ]; then
    note=$(note_of "$1")
    put "$ME" "from-$1.md" "${note:-No note. What is kept of it: ligamen read $1}" || fail 'its note could not be copied' || return
    claim "$1" "$ME" || {
      drop "$ME" "from-$1.md"
      fail "$1 was already taken over by $(line_of "$1" taken): go on with that one"
    } || return
  fi
  printf 'taken over: %s\n' "$1"
}

# For work that the person says is finished or no longer wanted: nothing else ends a promise.
act_forget() {
  is_known "$1" || return
  drop_all "$1" || fail "$1 could not be removed" || return
  printf 'forgotten: %s\n' "$1"
}

reopen_one() {
  [ -d "$FOLDER" ] || FOLDER=$home
  open_link "$(link_on "$surface" "/ligamen:continue $1" "$FOLDER")" || fail "$1 could not be opened" || return
  printf 'opened: %s\n' "$1"
  sleep "$OPEN_GAP"
}

# act_reopen <surface>: opens there each conversation left in this project, in the folder of its
# work, or in this one when that folder is gone. Twice does no harm: only one can take over.
act_reopen() {
  in_a_conversation || return
  surface=$1
  link_on "$surface" '' '' >/dev/null || fail "no link opens a conversation on \"$surface\"" || return
  look_at "$ME"
  home=$FOLDER
  left_here reopen_one
}
