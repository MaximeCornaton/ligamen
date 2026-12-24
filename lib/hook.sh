# What each event of Claude Code does: events in, files and facts out.
# Nothing here may fail an agent: the entry turns every exit into 0.

# keep <event>: the input as Claude Code sent it, one file per event. A subagent sends the
# same events: its id is a key of the input, never text inside a string. False when not kept.
keep() {
  input=$(cat)
  case $input in
    *'"agent_id":'* | *'"agent_id" :'*) return 1 ;;
  esac
  printf '%s\n' "$input" | put "$STORE/$ID" "$1.json" && ensure_recorded "$STORE/$ID"
}

told_of() {
  recent "$1" || return 0
  look_at "$1"
  [ -n "$WHY" ] || return 0
  printf '%s\tLigamen: conversation %s of this project is %s and was not taken over; %s; its state is in %s\n' \
    "$RANK" "${1##*/}" "$WHY" "$(process_words)" "$1"
}

session_start() {
  input=$(cat)
  sweep
  if [ -n "$ID" ] && keeps_history; then
    record "$STORE/$ID"
    printf 'Ligamen keeps the last state of this conversation in %s, so that another conversation can go on with the work.\n' "$STORE/$ID"
  fi
  case $input in
    *'"source":"resume"'* | *'"source":"compact"'*) return 0 ;;
    *'"source":"fork"'*)
      printf 'Ligamen: this conversation is a copy. Background agents and shells of the original do not run here, and Claude Code does not say which conversation the original is.\n'
      ;;
  esac
  ordered "$(project_of "$(here)")" told_of
}

prompt() {
  if [ -f "$STORE/$ID/taken" ]; then
    first_line "$STORE/$ID/taken"
    printf 'Ligamen: the work of this conversation was taken over by conversation %s. Go on with it only if the person asks, and delete the scheduled jobs that moved there.\n' "$LINE"
  fi
  keeps_history || return 0
  # The last request received: the input cannot tell the person from a scheduled firing.
  keep UserPromptSubmit || return 0
  drop "$STORE/$ID" StopFailure.json
  drop "$STORE/$ID" paused
  : >"$STORE/$ID/turn"
}

# A turn that ended is no longer open. An answer also ends the failure before it, and a
# failure never replaces the last answer.
ended() {
  keep "$1" || return 0
  drop "$STORE/$ID" turn
  [ "$1" != Stop ] || drop "$STORE/$ID" StopFailure.json
}

hook() {
  ID=$(own_id)
  case $1 in
    SessionStart) session_start ;;
    PreCompact) printf '%s\n' "$SUMMARY_RULE" ;;
    UserPromptSubmit) [ -z "$ID" ] || prompt ;;
    Stop | StopFailure) [ -z "$ID" ] || ! keeps_history || ended "$1" ;;
    PostCompact) [ -z "$ID" ] || ! keeps_history || keep "$1" ;;
  esac
}
