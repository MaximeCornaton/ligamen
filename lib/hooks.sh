# What each event of Claude Code does. Nothing here may fail an agent: the facade sees to it.
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, and what was tried and rejected."

# keep <event> <input>
keep() {
  put "$ME" "$1.json" "$2"
  state=$(state_after "$1" "$(line_of "$ME" state)")
  [ -z "$state" ] || put "$ME" state "$state"
}

tell_what_was_left() {
  left=$(left_here | wc -l)
  [ "$left" -eq 0 ] || printf 'Ligamen: %d conversation(s) of this project stopped before the end. To go on with one when the person asks: skill ligamen:continue.\n' "$left"
}

tell_who_took_over() {
  taker=$(line_of "$ME" taken)
  [ -z "$taker" ] || printf 'Ligamen: conversation %s took over the work of this one. Go on with it only if the person asks, and delete the scheduled jobs that moved there.\n' "$taker"
}

act_hook() {
  input=$(cat)
  # A subagent sends the same events: its id is a key of the input, never text inside a string.
  case $input in
    *'"agent_id":'* | *'"agent_id" :'*) return ;;
  esac
  [ -n "$ME" ] || return
  case $1 in
    SessionStart)
      sweep
      record_me
      case $input in
        *'"source":"startup"'* | *'"source":"clear"'*) tell_what_was_left ;;
      esac
      ;;
    UserPromptSubmit)
      # A new process starts with SessionStart. Without it, Ligamen was loaded in an open conversation.
      has "$ME" where || record_me
      tell_who_took_over
      keep "$1" "$input"
      ;;
    PreCompact) printf '%s\n' "$SUMMARY_RULE" ;;
    Stop | StopFailure | PostCompact) keep "$1" "$input" ;;
  esac
}
