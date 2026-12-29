---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen forget), Bash(ligamen running)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step below.

Each reply reads the whole conversation again, often as the usage limit is near: make steps 1 to 4 one reply each, in
order, with every call that waits for no other. Look up nothing that you hold or that the next conversation can check,
as tests and CI.

1. Look. Start nothing new. Finish the current step only if one short call ends it, else leave it; undo only what would
   do harm left as it is. Leave running a command that would do harm cut halfway, as a migration: tell the person, and
   note it. Commit only what you were already allowed to commit. Get what the note needs and you do not hold, as job
   prompts, agent briefs, where each agent stands and what is not committed; and run `ligamen running`, for what outlives agents,
   such as a test database. Load the tools that stop and delete. Stop and delete nothing before step 3.
2. Write the note, alone in its reply: calls of one reply can run on when one fails. Run this command yourself. The note
   replaces every earlier one of this work, those it took over included: copy what still holds. It is for an agent that
   knows nothing of this conversation: "none" where there is nothing, and no secret, password or key. No line of it may
   be `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <the name of this conversation, else a few words that name the work>
       Goal: <what the person asked, in their terms, with what they added since>
       Plan and tasks: <each with its state>
       Records: <the files that record the work, those of your temporary folder too>
       Git: <branches, worktrees, what is not committed>
       Agents: <of each that has not finished its task, the brief for a new one, and where it stands>
       Commands: <what still runs; what this pause stops and an earlier one did, programs too, how to start each again>
       Scheduled jobs: <the schedule and whole prompt of each, those an earlier pause deleted too>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

   If it prints anything but `paused, safe to close`, end nothing: try once more, then give the person the note and say
   that the conversation is not saved.
3. End. Delete the jobs and stop the agents and commands you started, save what the person wants left running and what
   step 1 left. Programs go by the last line of `ligamen running` alone, its check in the same call as the stop. Remove
   from your temporary folder the copies and builds of yours that the next conversation does not need, by what that line
   says of data; in doubt, keep them. Last, run `ligamen running` again: a command that you held can have hidden a
   program.
4. Say. If an answer of step 3 adds to the note or belies it, as what an agent gave back, a refusal or a program first
   shown, write the note again as in step 2 before you act on it. Then say `paused, safe to close`, and what still runs.
5. If the person goes on here instead, and nothing of the goal is left to do, by anyone: `ligamen forget`, without an
   id. Until then it is offered to every new conversation of this project.
