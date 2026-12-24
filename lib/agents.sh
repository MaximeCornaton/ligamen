# The port "agent": one file of lib/agents for each coding agent, and the file is its name. It defines
#   <name>_here              whether the shell that runs this is that agent's
#   <name>_me [hook input]   sets ME, MY_PROCESS and MY_FOLDER
#   <name>_wakes <input>     whether something will wake the conversation
#   <name>_call <skill> <arg>  what a person types to call a skill
AGENTS=
for file in "$LIB"/agents/*.sh; do
  . "$file"
  file=${file##*/}
  AGENTS="$AGENTS ${file%.sh}"
done

# use_agent <name> [hook input]: sets AGENT, and ME, empty when this is no conversation that is kept.
use_agent() {
  AGENT=$1 ME='' MY_PROCESS=none MY_FOLDER=$PWD
  [ -z "$AGENT" ] || "${AGENT}_me" "${2:-}"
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
  use_agent "$found"
}
