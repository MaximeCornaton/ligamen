# What each event of an agent does, told by its name, which the hook line gives. Nothing here may fail an agent: the facade sees to it.
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, what was tried and rejected, and, in their words, the orders and prohibitions of the person that still hold. If this conversation was paused or took work over with Ligamen, also that the command ligamen forget ends that once the work is finished."

# keep <event> <input>
keep() {
  if "${AGENT}_wakes" "$2"; then wakes=yes; else wakes=no; fi
  case $1 in
    UserPromptSubmit) write_kept add "$ME" "$2" ;;
    *) write_kept put "$ME" "$1.json" "$2" ;;
  esac
  set_state "$1" "$wakes"
}

drop_process() {
  drop "$1" "process.$MY_PROCESS"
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
greeting() {
  printf 'Ligamen is on: this conversation is kept in %s, on this machine.\n' "$(shown_store)"
}

greet() {
  printf '{"systemMessage":"%s"}\n' "$(greeting)"
}

# What wakes a conversation that was asked, in words of Ligamen alone: nothing of the store is in it. It can come
# late, when the request no longer stands.
wake_line() {
  printf 'Ligamen: the person typed %s in another conversation of this project. Run ligamen request. If it says that the request still stands, run the skill ligamen:pause now, giving it nothing, up to and including the command ligamen pause, even if this conversation was paused before and nothing changed since: only that command answers the request. Else do nothing.\n' "$("${AGENT}_call" pause all)"
}

# wake <input>: of a change to a watched file. Only that of its own request wakes, while it stands.
wake() {
  has_key "$1" "/$ME/$REQUEST\"" || return 0
  look_at_request "$ME"
  [ "$ASKING" = stands ] || return 0
  wake_line >&2
  HOOK_STATUS=2
}

# One with no process to show that it is open is not asked: its agent wakes none. Nor is one in two windows, whose
# two notes would replace each other.
is_to_ask() {
  to_pause "$1" && [ "$RUNS" = yes ] && [ "$(several_windows)" = no ]
}

# A line for each that was asked: one whose request cannot be written was not.
ask_one() {
  ! put "$1" "$REQUEST" "$(date +%s)" || echo
}

# Said to the agent with the typed command: the one home of what to do about the others once paused.
tell_asker() {
  printf '{"hookSpecificOutput":{"hookEventName":"UserPromptExpansion","additionalContext":"Ligamen: %s"}}\n' "$1"
}

tell_nobody_asked() {
  tell_asker "nobody was asked to pause: $1. Tell the person, and run no ligamen wait."
}

# Asks every other open conversation of the project to pause, when a person typed it in a window. Not where a request
# already stands: another window asks, and two that wait would wait for each other.
ask_others() {
  look_at_request "$ME"
  if [ "$ASKING" = stands ]; then
    tell_nobody_asked 'another window already asks all to pause, so this one only pauses'
  elif ! "${AGENT}_typed_by_a_person"; then
    tell_nobody_asked 'only a command that a person types in a window asks, and this one cannot be told to be that'
  else
    asked_now=$(($(here is_to_ask ask_one | wc -l)))
    if [ "$asked_now" -eq 0 ]; then
      tell_nobody_asked 'no other conversation of this project that can be asked is open, so look at your other windows'
    else
      tell_asker "other conversations of this project asked to pause: $asked_now. Once this one has printed $SAFE, run ligamen wait as a background command, ask the person to keep this window open until it ends, some 10 minutes at most, and give them each line it printed, as it is."
    fi
  fi
}

# start_of_session <input>: the one object that a SessionStart hook may print. Two are read as none, and the
# watch is lost in silence.
start_of_session() {
  said='' told=''
  if was_first; then
    ! has "$ME" where || said=$(greeting)
  elif is_new "$1"; then
    # Said to the person, who alone decides, and to the agent, which does not know what "go on" means.
    left=$(($(left_here mark | wc -l)))
    if [ "$left" -ne 0 ]; then
      said="Ligamen: unfinished work of earlier conversations in this project: $left."
      told="$said When the person says to go on, or that it is finished: skill ligamen:continue."
      said="$said Say: go on, or say that it is finished."
    fi
  fi
  # A request written before the watch gives no event: it is said here, or it is over.
  look_at_request "$ME"
  case $ASKING in
    stands) told="$told${told:+ }$(wake_line)" ;;
    old) drop "$ME" "$REQUEST" ;;
  esac
  members=
  [ -z "$told" ] || members="\"additionalContext\":\"$told\""
  if has "$ME" where && watch=$("${AGENT}_watch" "$(request_file "$ME")"); then
    members="$members${members:+,}$watch"
  fi
  object=
  [ -z "$said" ] || object="\"systemMessage\":\"$said\""
  [ -z "$members" ] || object="$object${object:+,}\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",$members}"
  [ -z "$object" ] || printf '{%s}\n' "$object"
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
      look_at "$ME"
      record "$MY_FOLDER" "$PROJECT"
      record_process
      sweep
      # It says the greeting itself, in its one object.
      start_of_session "$input"
      return
      ;;
    UserPromptExpansion) ! "${AGENT}_typed_all" "$input" || ask_others ;;
    FileChanged) wake "$input" ;;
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
