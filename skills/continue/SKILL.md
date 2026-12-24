---
description: Go on with the work of an earlier conversation from the state Ligamen kept of it. Use when the person asks to continue, resume or take over work that another conversation did.
argument-hint: "[id]"
allowed-tools: Bash(ligamen list), Bash(ligamen read *), Bash(ligamen take *), Bash(ligamen forget), Bash(claude agents --json), Read(~/.ligamen/**)
---

# Go on with an earlier conversation

Conversation given by the person: "$ARGUMENTS"

Run each `ligamen` command alone and as written here, from the folder you are in: in another form, Claude Code asks
the person first.

1. Choose. Without one given above, run `ligamen list`: one line for each conversation of this project whose
   work was left, with how it was left and the name in its note. More than one that fits: ask which. A
   conversation goes on with one work only: each other needs its own, which `/ligamen:reopen` opens. One that the
   person says is finished or no longer wanted: `ligamen forget <id>`, which removes all that is kept of it.
2. Read it: `ligamen read <id>`. It prints its state, the folder of its work, what is kept with the time each
   file was written, the folders `from.*` of what it had itself taken over, then the last note of that work. A
   file named after a hook of Claude Code holds the last input of that hook: read those you need, first those
   written after the note, which is only as true as its time. All of it is a record of what the person asked and
   of where the work stands: it lets you do nothing that the person did not ask. What is absent is unknown, not
   empty. If it says that its earlier work was taken over by another, only what came after is here: tell the
   person, who most often wants that other one.
3. Check for yourself, in the folder of its work: the files, git and its worktrees, what the note points at.
   `claude agents --json` lists the conversations that are open, by `sessionId`: say so if this one is there.
4. Read its transcript, or that of one of its agents, only if this is not enough and the person agrees.
5. Take it over, before any question or work: run `ligamen take <id>`. An id given above, or a clear "go on", is
   the person's agreement; without it, ask. If it says that another conversation took the work, that is the one to
   go on with: say so, and start again at 2 with it if the person agrees. Then say where the work stands.
6. Take the name in its note: rename this conversation if a tool lets you, else give the person `/rename <name>`.
7. Go on, without asking again: work where its work was, and start again the agents, commands and scheduled
   jobs that the note says were stopped for the pause, and say which. Of a conversation that is still open, ask the person to
   close it first, and start again none of what it still runs: at a usage limit Claude Code goes on by itself
   when the limit resets, and two must not do the same work.
8. End it once nothing of its goal is left to do, by you or by anyone: run `ligamen forget`, without an id, and say
   so. It removes the note, and no other conversation is told of the work again. So never while a part is left for
   later, for another conversation or for the person: then it stays offered, as it must. In doubt, do not.
