# What each event of Claude Code does. Nothing here may fail an agent: the facade sees to it.
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, and what was tried and rejected."

# has_key <input> <text>: whether the input holds that text as JSON. Claude Code writes its inputs
# without spaces, and a quote inside a string is escaped: so a text that starts with a key is never
# one that somebody wrote.
has_key() {
  case $1 in *"$2"*) return 0 ;; esac
  return 1
}

# keep <event> <input>
keep() {
  put "$ME" "$1.json" "$2"
  if has_key "$2" '"background_tasks":[{' || has_key "$2" '"session_crons":[{'; then wakes=yes; else wakes=no; fi
  state=$(state_after "$1" "$(line_of "$ME" state)" "$wakes")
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
  # A subagent sends the same events, with its id.
  [ -n "$ME" ] && ! has_key "$input" '"agent_id":' || return
  case $1 in
    SessionStart)
      sweep
      record_me
      if has_key "$input" '"source":"startup"' || has_key "$input" '"source":"clear"'; then tell_what_was_left; fi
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
