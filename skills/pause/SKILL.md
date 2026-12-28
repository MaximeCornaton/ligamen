---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen forget), Bash(ligamen running)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step below.

1. Reach a safe point. Finish the current step if it is short, else undo it. Start nothing new. Commit only
   what you were already allowed to commit.
2. No other conversation can reach the jobs, agents and commands of this one. So copy first: of each
   scheduled job, its schedule and its whole prompt; of each agent that has not finished, its task as a brief
   for a new one, and where it stands. Then delete the jobs and stop the agents and commands you started,
   unless the person wants one left running. Then run `ligamen running`, for the programs that outlive them,
   such as a test database, and follow the last line it prints. It can miss some: that line holds for those you
   know you started too.
3. Your temporary folder can stay on the disk for weeks. Of the copies of repositories, packages and builds that you
   or your agents made in it, remove those that the next conversation does not need. First look, in each: nothing
   works there, and it holds no change nor commit that is nowhere else. A worktree goes by `git worktree remove`. In
   doubt, keep it. The note names what you keep, and why.
4. Run this command yourself, with the note in it. The note replaces every earlier one of this work,
   those it took over included: copy what still holds. It is for an agent that knows nothing of this conversation: "none" where there is nothing, and no secret, password or key. No line of it may be
   `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <the name of this conversation, else a few words that name the work>
       Goal: <what the person asked, in their terms, with what they added since>
       Plan and tasks: <each with its state>
       Records: <the files that record the work, those of your temporary folder too>
       Git: <branches, worktrees, what is not committed>
       Agents: <the brief of each, and where it stands>
       Commands: <what still runs; what you stopped, programs too, and how to start each again>
       Scheduled jobs: <the schedule and whole prompt of each>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

5. The conversation is paused only once this command has printed `paused, safe to close`: say that line. If it
   printed anything else, say what, and that the conversation is not saved.
6. If the person goes on here instead, and nothing of the goal is left to do, by anyone: `ligamen forget`, without an
   id. Until then it is offered to every new conversation of this project.
