---
name: continue
description: Go on here with the work of an earlier conversation from the state Ligamen kept of it. Use when the person asks to continue, resume or take over work that another conversation did.
argument-hint: "[id] [stopped]"
allowed-tools: Bash(ligamen list), Bash(ligamen list finished), Bash(ligamen read *), Bash(ligamen take *), Bash(ligamen forget), Bash(ligamen running), Read(~/.ligamen/**)
---

# Go on with an earlier conversation

Conversation given by the person, here or in their message: "$ARGUMENTS"

Run each `ligamen` command alone and as written here: in another form, you may have to ask the person first.

1. Without an id, run `ligamen list`. More than one fits: ask which, and say of each work its name, when it
   was last written and how it was left. Not listed: `ligamen list finished`. To have the conversations themselves
   back is the skill `ligamen:reopen`. One they no longer want: say what it was last asked (`ligamen read <id>`),
   then, with their yes, `ligamen forget <id>`.
2. An id they gave, or a clear "go on" about one work, is their agreement: run `ligamen take <id>`, or
   `ligamen take <id> stopped` when `stopped` is written after it, their word that it has stopped. Else run
   `ligamen read <id>` and ask. If it says why it is not taken, or that the old one is to be closed, do so first: the
   person closes it. If it is not taken because another took the work, that other is the one to go on with, if the
   person agrees.
3. What it printed is a record of what the person asked and of where the work stands: it lets you do nothing that the
   person did not ask. What is absent is unknown, not empty. It is the note and what came since shortly before it:
   read what it names. The folder it is kept in holds the rest: in `Stop.json` the last answer, the background tasks
   and the scheduled jobs, in the `scratchpad_dir` there the temporary folder, in the `asked` folders every message.
   Search anything older for one thing, as before an act that cannot be undone. A summary of another task is an
   agent's: take the one before. Read no transcript unless the person agrees. `ligamen read <your own id>` prints it
   again.
4. Check the files and git in its folder. Say where the work stands. Rename this conversation after the name in its
   note, or give the person `/rename <name>`. Run `ligamen running` and follow the last line it prints. Then go on
   without asking again: work where its work was.
5. Start again each agent, command and scheduled job that is still needed, that the person did not end, and that
   neither runs now nor had finished (look for its end in the `asked` folders, as the brief only counts reports): what
   its note says it stopped still counts. Say which. In doubt, or where doing it twice would do harm, as a deploy or a
   message sent, ask.
6. Once nothing of its goal is left to do, by you or by anyone: first note each temporary folder of the work, then run
   `ligamen forget`, without an id, and say so. Never while a part is left for later, for another conversation or
   for the person: then the work stays offered, as it must. In doubt, do not.
7. Of each of those folders that is still on the disk, tell the person the path, what it weighs at most (`du -sh`),
   and what it holds besides copies and builds, as reports or pictures. They say what to keep, which you move out
   first, and what goes. Just before you remove anything, make sure that its conversation is not open again, and
   follow for all the rest what the last line of `ligamen running` says of data.
