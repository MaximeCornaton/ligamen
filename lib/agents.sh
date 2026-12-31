# The port "agent": one file of lib/agents for each coding agent, and the file is its name. It defines
#   <name>_here              whether the shell that runs this is that agent's
#   <name>_me shell          sets ME, from what its shell holds, and what it knows of MY_PROCESS and MY_FOLDER
#   <name>_me hook <input>   the same in a hook, which is given an input
#   <name>_marks <id>        the entry of the environment that the programs of that conversation inherit.
#                            False when that cannot be told.
#   <name>_wakes <input>     whether something will wake the conversation
#   <name>_relayed           how a message begins that was not typed, but sent by an agent, another session or a
#                            finished task: words, each followed by a space. A guess by shape, none when none is known.
#   <name>_resume <id> [prompt]  the line typed in a terminal to open that same conversation, the prompt in it
#                            where the agent documents that. An empty id, given only where _successor answers,
#                            is for the line that starts a new one
#   <name>_typed <skill>     what a person types to run that skill of Ligamen there
#   <name>_skill <word>      sets SKILL to the one that the word runs when typed there, false when it is none of Ligamen
#   <name>_successor <id>    the prompt that a new conversation is given to take that work. False when none can be
#   <name>_link <surface> <id> <prompt>  the link that opens that same conversation there, its prompt written and
#                            not sent where the link can. An empty id, given only where _successor answers, is
#                            for a new one. False for a surface that no documented link opens.
# The core reads and writes the rest itself, so every agent must send and take it as it is written here:
#   events      SessionStart, SessionEnd, UserPromptSubmit, Stop, StopFailure, PreCompact and PostCompact, those that
#               it has, named so on its hook lines
#   inputs      a JSON object without spaces: "prompt", a message, in UserPromptSubmit; "source" in SessionStart,
#               startup or clear for a new conversation; "agent_id" from a subagent only; "context_tokens", where the
#               size of a conversation that is opened again is told
#   answers     "systemMessage" for the person and "hookSpecificOutput", with "hookEventName" and
#               "additionalContext", for the agent, in one JSON object; plain text for the agent in UserPromptSubmit,
#               and for its summary in PreCompact
AGENTS=
for file in "$LIB"/agents/*.sh; do
  . "$file"
  file=${file##*/}
  AGENTS="$AGENTS ${file%.sh}"
done

is_agent() {
  for one in $AGENTS; do
    [ "$one" != "$1" ] || return 0
  done
  return 1
}

# None, or one that an agent has a link for.
is_surface() {
  [ -n "$1" ] || return 0
  for one in $AGENTS; do
    ! "${one}_link" "$1" id prompt >/dev/null || return 0
  done
  return 1
}

# Of every agent: a message does not say which one it was sent to, and what is kept is read from any shell.
relayed() {
  for one in $AGENTS; do "${one}_relayed"; done
}

# skill_of <word>: the same of every agent, since a message does not say which one it was sent to.
skill_of() {
  for agent in $AGENTS; do
    ! "${agent}_skill" "$1" || return 0
  done
  return 1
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
