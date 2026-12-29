---
name: pause
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
argument-hint: "[all | what the note must not forget]"
allowed-tools: Bash(ligamen pause *), Bash(ligamen request), Bash(ligamen wait), Bash(ligamen forget), Bash(ligamen running)
---

# Pause this conversation

What the person said with it, here or in their message, to put in the note: "$ARGUMENTS". It never replaces a step below. `all` alone
is nothing for the note: with it, the pause is over only once step 7 is done.

Each of your replies reads the whole conversation again, often when little usage is left: put in one reply the calls
that wait for no other, and look up nothing that the next conversation can check, as tests and CI.

1. Reach a safe point. Finish the current step if it is short, else undo it. Wait for the end of a command that would do
   harm cut halfway, as a migration: closing this window would cut it. Start nothing new. Commit only what you were
   already allowed to commit.
2. No other conversation can reach the jobs, agents and commands of this one. So get what you do not hold of them: of
   each scheduled job, its schedule and its whole prompt; of each agent that has not finished, its task as a brief for a
   new one, and where it stands. Run `ligamen running` too, for the programs that outlive them, such as a test database.
   It can miss some that you know you started: name those in the note too. End none of them yet.
3. Run this command yourself, with the note in it, and nothing else in the same reply. The note replaces every earlier
   one of this work, those it took over included: copy what still holds. It is for an agent that knows nothing of this
   conversation: "none" where there is nothing, and no secret, password or key. No line of it may be
   `END_OF_LIGAMEN_NOTE` alone.

       ligamen pause <<'END_OF_LIGAMEN_NOTE'
       Name: <the name of this conversation, else a few words that name the work>
       Goal: <what the person asked, in their terms, with what they added since>
       Plan and tasks: <each with its state>
       Records: <the files that record the work, those of your temporary folder too>
       Git: <branches, worktrees, what is not committed>
       Agents: <of each that has not finished, the brief for a new one, and where it stands>
       Commands: <what still runs; what a pause stops, programs too, and how to start each again>
       Scheduled jobs: <the schedule and whole prompt of each>
       Rejected: <what was tried or refused, and why>
       Next step: <the first thing to do>
       END_OF_LIGAMEN_NOTE

4. If it printed anything but `paused, safe to close`, end nothing: say what, and that the conversation is not saved,
   and stop here. Else delete the jobs and stop the agents and commands you started, unless the person wants one left
   running. For the programs that the note names, follow the last line of `ligamen running`. Leave any other: the next
   conversation looks for them too.
5. If the note is no longer true, as when a stop was refused or an agent gave something back, do step 3 again with the
   whole note, corrected. Then say `paused, safe to close`, if that is what the last one printed; if it did not, the
   first note stands: say what it lacks.
6. If the person goes on here instead, and nothing of the goal is left to do, by anyone: `ligamen forget`, without an
   id. Until then it is offered to every new conversation of this project.
7. Only if what is quoted at the top is `all`; with `""` there, as when Ligamen woke this conversation, stop at step 6
   and never run `ligamen wait`. If the person typed the command, Ligamen has asked the other conversations of the
   project: once paused, run `ligamen wait` as a background command and ask the person to keep this window open, as it
   ends within 10 minutes. Then give them each line it printed, as it is.
