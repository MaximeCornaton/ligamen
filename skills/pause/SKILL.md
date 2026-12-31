---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen forget), Bash(ligamen running)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step
below.

Usage may be short: put in one reply the calls that wait for no other, and look up nothing that the next conversation
can check.

1. Reach a safe point: finish the current step if it is short, else undo it. Wait for the end of a command that would
   do harm cut halfway, as a migration. Start nothing new. Commit only what you were already allowed to commit.
2. The next conversation reaches none of your jobs, agents and commands: get the schedule and whole prompt of each
   job, and of each unfinished agent a brief for a new one and where it stands. Run `ligamen running` for the programs
   that outlive them, and name in the note those you know it missed. End none yet.
3. Run this yourself, alone in your reply. The note replaces every earlier one, taken-over work included: copy what
   still holds. It is for an agent that knows nothing of this one: "none" where there is nothing, no secret, password
   or key, and no line that is `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <that of this conversation, or a few words>
       Goal: <what the person asked, in their terms, additions too>
       Plan and tasks: <each with its state>
       Records: <files that record the work, temporary ones too>
       Git: <branches, worktrees, what is not committed>
       Agents: <brief and state of each unfinished one>
       Commands: <what still runs; what a pause stops, programs too, and how to start each again>
       Scheduled jobs: <schedule and whole prompt of each>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

4. Anything but `paused, safe to close`: end nothing, say what, say it is not saved, and stop. Else delete the jobs
   and stop the agents and commands you started, unless the person wants one left. Programs: follow the last line of
   `ligamen running`, for those the note names only.
5. From your temporary folder, remove the copies, packages and builds that you or your agents made there and that the
   next conversation does not need, by what the last line of `ligamen running` says of data. In doubt, keep.
6. If the note is no longer true, as when a stop was refused or an agent gave something back, run step 3 again with
   the whole note. Say `paused, safe to close` only if the last run printed it; else the first note stands: say what
   it lacks.
7. If the person goes on here and nothing of the goal is left for anyone: `ligamen forget`, without an id.
