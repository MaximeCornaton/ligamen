---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen forget), Bash(ligamen running)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step below.

A pause often comes when the usage limit is near, and each of your replies reads the whole conversation again. So
make few: put in one reply every call that waits for no other, and look up nothing that you already hold or that the
next conversation can check for itself, as tests, builds and CI.

1. Reach a safe point. Start nothing new. Finish the current step only if one call ends it, else leave it as it is, for
   the note to say where it stands. Undo only what would do harm left so, as a change made just to try something. Commit
   only what you were already allowed to commit.
2. Look, all in one reply: load the tools that stop and delete, where they are not loaded; list the scheduled jobs whose
   ids you do not hold; run git for the worktrees of the work; run `ligamen running`, for the programs that outlive
   agents and commands, such as a test database, and follow the last line it prints. It can miss some: that line holds
   for those you know you started too.
3. Then end everything in one reply, in this order: the note first, by the command of step 4; after it, delete the jobs
   and stop the agents, commands and programs you started, unless the person wants one left running; and remove from your
   temporary folder, which can stay on the disk for weeks, the copies of repositories, packages and builds that you or
   your agents made there and that the next conversation does not need, by what the last line of `ligamen running` says of
   data. In doubt, keep it. So a pause that is cut has ended nothing that it did not write down.
4. Run this command yourself, with the note in it. No other conversation can reach the jobs, agents and commands of this
   one, so the note holds of each job its schedule and whole prompt, and of each agent that has not finished its task, as
   a brief for a new one, and where it stands: what you no longer hold of them, get with one command. The note replaces
   every earlier one of this work, those it took over included: copy what still holds. It is for an agent that knows
   nothing of this conversation: "none" where there is nothing, and no secret, password or key. No line of it may be
   `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <the name of this conversation, else a few words that name the work>
       Goal: <what the person asked, in their terms, with what they added since>
       Plan and tasks: <each with its state>
       Records: <the files that record the work, those of your temporary folder too>
       Git: <branches, worktrees, what is not committed>
       Agents: <the brief of each, and where it stands>
       Commands: <what still runs; what you stop for this pause, programs too, and how to start each again>
       Scheduled jobs: <the schedule and whole prompt of each>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

5. The conversation is paused only once this command has printed `paused, safe to close`: say that line once the calls
   after it are done. If it printed anything else, say what, and that the conversation is not saved.
6. If the person goes on here instead, and nothing of the goal is left to do, by anyone: `ligamen forget`, without an
   id. Until then it is offered to every new conversation of this project.
