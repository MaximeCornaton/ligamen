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

# The note comes on stdin and replaces the one before. The state is last: it says that all is there.
act_pause() {
  in_a_conversation || return
  note=$(cat)
  [ -n "$note" ] || fail 'the note is empty' || return
  put "$ME" note.md "$note" && release "$ME" && put "$ME" state paused || fail 'the note could not be written' || return
  echo 'paused, safe to close'
}

act_list() {
  in_a_conversation && left_here
}

# The note is last, after a line that says so: whatever it holds, it cannot pass for the rest.
act_read() {
  is_known "$1" || return
  look_at "$1"
  printf 'state: %s\nstill open: %s\nfolder: %s\nkept in: ' "$STATE" "$(running)" "$FOLDER"
  dated "$1"
  ! has "$1" note.md || echo 'All that follows is the note its agent wrote:'
  from "$1" note.md cat
}

act_take() {
  in_a_conversation && is_known "$1" || return
  [ "$1" != "$ME" ] || fail 'a conversation does not take itself over' || return
  claim "$1" "$ME" || fail "$1 was already taken over by $(line_of "$1" taken): go on with that one" || return
  printf 'taken over: %s\n' "$1"
}

# act_reopen <surface>: opens there each conversation left in this project, in the folder of its
# work, or in this one when that folder is gone. Twice does no harm: only one can take over.
act_reopen() {
  in_a_conversation || return
  link_on "$1" '' '' >/dev/null || fail "no link opens a conversation on \"$1\"" || return
  look_at "$ME"
  home=$FOLDER
  left_here | cut -f1 | while IFS= read -r id; do
    look_at "$id"
    [ -d "$FOLDER" ] || FOLDER=$home
    open_link "$(link_on "$1" "/ligamen:continue $id" "$FOLDER")" </dev/null || fail "$id could not be opened" || exit
    printf 'opened: %s\n' "$id"
    sleep "$OPEN_GAP"
  done
}
