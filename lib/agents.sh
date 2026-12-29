# The port "agent": one file of lib/agents for each coding agent, and the file is its name. It defines
#   <name>_here              whether the shell that runs this is that agent's
#   <name>_me shell          sets ME, from what its shell holds, and what it knows of MY_PROCESS and MY_FOLDER
#   <name>_me hook <input>   the same in a hook, which is given an input
#   <name>_marks <id>        the entry of the environment that the programs of that conversation inherit.
#                            False when that cannot be told.
#   <name>_wakes <input>     whether something will wake the conversation
#   <name>_relayed           how a message begins that was not typed, but sent by an agent, another session or a
#                            finished task: words, each followed by a space. A guess by shape, none when none is known.
#   <name>_call <skill> <arg>  what a person types to call a skill
#   <name>_typed_all <input>  whether that input is of a command that was typed, the pause with all
#   <name>_typed_by_a_person  whether, in that hook, a person typed it in a window of their own: false when in doubt
#   <name>_child_mark        the variable that it gives the programs it starts, by which they are told apart
#   <name>_watch <path>      the member of what SessionStart prints that has the file watched. False when the
#                            agent watches none, and its conversations cannot be woken.
#   <name>_link <surface> <prompt> <folder>  the link that opens a new conversation there, its prompt
#                            written and not sent. False for a surface that no documented link opens.
AGENTS=
for file in "$LIB"/agents/*.sh; do
  . "$file"
  file=${file##*/}
  AGENTS="$AGENTS ${file%.sh}"
done

is_agent() {
  case "$AGENTS " in
    *" $1 "*) return 0 ;;
  esac
  return 1
}

# Of every agent: a message does not say which one it was sent to, and what is kept is read from any shell.
relayed() {
  for one in $AGENTS; do "${one}_relayed"; done
}

# started_by_no_agent <pid>: whether that program is seen to have been given the mark of no agent.
started_by_no_agent() {
  given_none "$1" "$(for one in $AGENTS; do "${one}_child_mark"; done)"
}

# encoded <text>: every byte percent-encoded, which any part of a link accepts.
encoded() {
  printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g'
}

# use_agent <name, or nothing> <shell, or hook and its input>: sets AGENT, and ME, empty when this is no
# conversation that is kept. What the agent does not know of its process and folder stays as set here.
use_agent() {
  AGENT=$1 ME='' MY_PROCESS=$NO_PROCESS MY_FOLDER=$PWD
  shift
  [ -z "$AGENT" ] || "${AGENT}_me" "$@"
  is_id "$ME" || ME=
}

# The agent whose shell this is, for a command that a skill runs. None is no conversation. Two, one
# started from the other, inherit both: refused, since a guess could write for the wrong one.
find_agent() {
  found=
  for one in $AGENTS; do
    "${one}_here" || continue
    [ -z "$found" ] || fail "this shell is that of two agents, $found and $one: start one from a shell of its own" || return
    found=$one
  done
  use_agent "$found" shell
}
