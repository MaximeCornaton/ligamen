# What each event of an agent does, told by its name, which the hook line gives. Nothing here may fail an agent: the facade sees to it.
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, and what was tried and rejected. If this conversation was paused or took work over with Ligamen, also that the command ligamen forget ends that once the work is finished."

# has_key <input> <text>: whether the input holds that text as JSON. A quote inside a string is
# escaped, so a text that starts with a key is never one that somebody wrote. Assumed, since no page
# says it: an agent writes its inputs without spaces, as every one that was looked at.
has_key() {
  case $1 in *"$2"*) return 0 ;; esac
  return 1
}

# keep <event> <input>
keep() {
  if "${AGENT}_wakes" "$2"; then wakes=yes; else wakes=no; fi
  state=$(state_after "$1" "$wakes")
  be_kept
  put "$ME" "$1.json" "$2"
  [ -z "$state" ] || put "$ME" state "$state"
}

one_left() { echo; }

# Said to the person, who alone decides, and to the agent, which does not know what "go on" means.
tell_what_was_left() {
  left=$(($(left_here one_left | wc -l)))
  [ "$left" -ne 0 ] || return 0
  said="Ligamen: work left in this project by earlier conversations: $left."
  printf '{"systemMessage":"%s Say: go on, or say that it is finished.","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s When the person says to go on, or that it is finished: skill ligamen:continue."}}\n' "$said" "$said"
}

tell_who_took_over() {
  holder_of "$ME"
  [ -z "$HOLDER" ] || printf 'Ligamen: conversation %s took over the earlier work of this one. Delete the scheduled jobs that moved there. When the person says to go on with that work here: skill ligamen:continue %s, which takes it back.\n' "$HOLDER" "$HOLDER"
}

# act_hook <agent> <event>
act_hook() {
  input=$(cat)
  use_agent "$1" "$input"
  # A subagent sends the same events, with its id.
  [ -n "$ME" ] && ! has_key "$input" '"agent_id":' || return
  case $2 in
    SessionStart)
      # Recorded before the sweep, which must not take one that comes back after a long time.
      look_at "$ME"
      record "$MY_FOLDER" "$PROJECT"
      record_process
      sweep
      if has_key "$input" '"source":"startup"' || has_key "$input" '"source":"clear"'; then tell_what_was_left; fi
      ;;
    UserPromptSubmit)
      tell_who_took_over
      keep "$2" "$input"
      ;;
    # The same conversation can be open in another process, which goes on.
    SessionEnd) drop "$ME" "process.$MY_PROCESS" ;;
    PreCompact) printf '%s\n' "$SUMMARY_RULE" ;;
    Stop | StopFailure | PostCompact) keep "$2" "$input" ;;
  esac
}
