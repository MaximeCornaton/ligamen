# What each event of an agent does, told by its name, which the hook line gives. Nothing here may fail an agent: the facade sees to it.
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, what was tried and rejected, and, in their words, the orders and prohibitions of the person that still hold. If this conversation was paused or took work over with Ligamen, also that the command ligamen forget ends that once the work is finished."
# What a conversation re-sends with each request from which its size is said.
LARGE_TOKENS=150000

# tell_size <input>: to the person only. The field is in the input of an agent whose docs name it, when a conversation is
# opened again.
tell_size() {
  has_key "$1" '"context_tokens":' || return 0
  tokens=${1#*'"context_tokens":'}
  tokens=${tokens%%[!0-9]*}
  # A number too long for the shell is no size.
  [ "${tokens:-0}" -ge "$LARGE_TOKENS" ] 2>/dev/null || return 0
  printf '{"systemMessage":"Ligamen: %s tokens go with each request of this conversation. If that is too much, close it and in a new one: skill ligamen:continue %s."}\n' "$tokens" "$ME"
}

# keep <event> <input>
keep() {
  if "${AGENT}_wakes" "$2"; then wakes=yes; else wakes=no; fi
  state=$(state_after "$1" "$wakes")
  case $1 in
    UserPromptSubmit)
      if only_opens "$2" "$("${AGENT}_typed" reopen)" "${AGENT}_editor_tags"; then
        write_kept put "$ME" "$OPENER" "$2"
      else
        write_kept add "$ME" "$2"
      fi
      ;;
    *) write_kept put "$ME" "$1.json" "$2" ;;
  esac
  [ -z "$state" ] || write_kept put "$ME" state "$state"
}

drop_process() {
  drop "$1" "process.$MY_PROCESS"
}

# Said to the person, who alone decides, and to the agent, which does not know what "go on" means.
tell_what_was_left() {
  left=$(($(here was_left one_id | wc -l)))
  [ "$left" -ne 0 ] || return 0
  said="Ligamen: unfinished work of earlier conversations in this project: $left."
  offer="Say: $GO_ON, or say that it is finished."
  # "go on" takes one work: with more, the road for all of them is named too.
  if [ "$left" -gt 1 ]; then
    all=$("${AGENT}_typed" reopen)
    ! "${AGENT}_successor" any >/dev/null || all="$all, with new after a change of account"
    offer="Say: $GO_ON for one, or say that it is finished. For all: $all."
  fi
  printf '{"systemMessage":"%s %s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s When the person says to go on, or that it is finished: skill ligamen:continue."}}\n' "$said" "$offer" "$said"
}

tell_who_took_over() {
  holder_of "$ME"
  [ -z "$HOLDER" ] || printf 'Ligamen: conversation %s took over the earlier work of this one. Delete the scheduled jobs that moved there. When the person says to go on with that work here: skill ligamen:continue %s, which takes it back.\n' "$HOLDER" "$HOLDER"
}

# One that was resumed or compacted has its work.
is_new() {
  has_key "$1" '"source":"startup"' || has_key "$1" '"source":"clear"'
}

# The one sign that it works, said while nothing was kept before: to the person only, so the model reads nothing.
greet() {
  printf '{"systemMessage":"Ligamen is on: this conversation is kept in %s, on this machine."}\n' "$(shown_store)"
}

# act_hook <agent> <event>
act_hook() {
  input=$(cat)
  # Until an agent reads the hook lines of an update, it runs those of before, which name no agent.
  is_agent "$1" || {
    printf '{"systemMessage":"Ligamen was updated: type /reload-plugins"}\n'
    return
  }
  use_agent "$1" hook "$input"
  # A subagent sends the same events, with its id.
  [ -n "$ME" ] && ! has_key "$input" '"agent_id":' || return
  case $2 in
    SessionStart)
      # Recorded before the sweep, which must not take one that comes back after a long time.
      record "$MY_FOLDER"
      record_process
      sweep
      # A hook gives one object. Where nothing was kept, nothing was left: it is the greeting then.
      was_first || if is_new "$input"; then tell_what_was_left; else tell_size "$input"; fi
      ;;
    UserPromptSubmit)
      tell_who_took_over
      keep "$2" "$input"
      ;;
    # The same conversation can be open in another process, which goes on.
    SessionEnd) each_folder "$ME" drop_process ;;
    PreCompact) printf '%s\n' "$SUMMARY_RULE" ;;
    Stop | StopFailure | PostCompact) keep "$2" "$input" ;;
  esac
  ! was_first || ! has "$ME" where || greet
}
