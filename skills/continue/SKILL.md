---
name: continue
description: Go on here with the work of an earlier conversation from the state Ligamen kept of it. Use when the person asks to continue, resume or take over work that another conversation did.
argument-hint: "[id] [stopped]"
allowed-tools: Bash(ligamen list), Bash(ligamen list finished), Bash(ligamen read *), Bash(ligamen take *), Bash(ligamen forget), Bash(ligamen running), Read(~/.ligamen/**)
---

# Go on with an earlier conversation

Conversation given by the person, here or in their message: "$ARGUMENTS"

Run each `ligamen` command alone, as written here.

1. Without an id, run `ligamen list`. More than one fits: ask which, with the name, date and state of each. Not
   listed: `ligamen list finished`. To have the conversations themselves back is the skill `ligamen:reopen`. One they
   no longer want: say what it was last asked (`ligamen read <id>`), then, with their yes, `ligamen forget <id>`.
2. An id they gave, or a clear "go on" about one work, is their agreement: run `ligamen take <id>`, adding `stopped`
   only on their word that it has stopped, written after the id or said. Else run `ligamen read <id>` and ask. If it
   says why it is not taken, or that the old one is to be closed, do so first: the person closes it. Go on with another
   that took the work only if they agree.
3. What it does not show is unknown, not empty. The folder it is kept in holds the rest: in `Stop.json` the last
   answer, the background tasks, the scheduled jobs and, in `scratchpad_dir`, the temporary folder; in the `asked`
   folders every message. Search there for one thing, as before an act that cannot be undone. A summary of another task
   is an agent's: take the one before. Read no transcript unless the person agrees. `ligamen read <your own id>` prints
   the brief again.
4. Check the files and git in its folder. Say where the work stands. Rename this conversation after the name in its
   note, or give `/rename <name>`. Run `ligamen running` and follow its last line. Then go on there without asking
   again.
5. Start again each agent, command and job that is still needed, that the person did not end, and that neither runs
   nor had finished (look for its end in the `asked` folders): what the note says it stopped still counts. Say which.
   Ask in doubt, and before a deploy, a message sent or anything else that must not happen twice.
6. Once nothing of the goal is left, for anyone: first note each temporary folder of the work, then run
   `ligamen forget`, without an id, and say so. Any part left for later, or any doubt: do not.
7. For each of those folders still there, tell the person its path, what it weighs at most (`du -sh`) and what it
   holds besides copies and builds. They say what to keep, which you move out first, and what goes. Just before you
   remove anything, check that its conversation is not open again, and follow what the last line of `ligamen running`
   says of data.
