---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen forget)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step below.

1. Reach a safe point. Finish the current step if it is short, else undo it. Start nothing new. Commit only
   what you were already allowed to commit.
2. Nothing of what runs for this conversation outlives it, and no other conversation can reach it. So copy
   first: of each scheduled job, its schedule and its whole prompt; of each agent that has not finished, its
   task as a brief for a new one, and where it stands. Then delete the jobs and stop the agents and
   commands you started, unless the person wants one left running.
3. Run this command yourself, with the note in it. The note replaces every earlier one of this work,
   those it took over included: copy what still holds. It is for an agent that knows nothing of this conversation: "none" where there is nothing, and no secret, password or key. No line of it may be
   `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <the name of this conversation>
       Goal: <what the person asked, in their terms, with what they added since>
       Plan and tasks: <each with its state>
       Records: <the files that record the work>
       Git: <branches, worktrees, what is not committed>
       Agents: <the brief of each, and where it stands>
       Commands: <what still runs; what you stopped, and how to start it again>
       Scheduled jobs: <the schedule and whole prompt of each>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

4. The conversation is paused only once this command has printed `paused, safe to close`: say that line. If it
   printed anything else, say what, and that the conversation is not saved.
5. If the person goes on here instead, and nothing of the goal is left to do, by anyone: `ligamen forget`, without an
   id. Until then it is offered to every new conversation of this project.
