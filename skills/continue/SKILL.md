---
name: continue
description: Go on with the work of an earlier conversation from the state Ligamen kept of it. Use when the person asks to continue, resume or take over work that another conversation did.
argument-hint: "[id]"
allowed-tools: Bash(ligamen list), Bash(ligamen list finished), Bash(ligamen read *), Bash(ligamen asked *), Bash(ligamen take *), Bash(ligamen forget), Bash(ligamen running), Bash(claude agents --json), Read(~/.ligamen/**)
---

# Go on with an earlier conversation

Conversation given by the person, here or in their message: "$ARGUMENTS"

Run each `ligamen` command alone and as written here, from the folder you are in: in another form, you may have to
ask the person first.

1. Choose. Without one given above, run `ligamen list`: one line for each conversation of this project whose work is
   not finished, with when it was last written, how it was left and the name in its note, or without a note the first
   words of its first message. More than one that fits: ask which, and say of each its name, when it was last written,
   how it was left. A conversation goes on with one work only: each other needs its own, which the skill
   `ligamen:reopen` opens. One that the person says is finished or no longer wanted: `ligamen forget <id>`, which
   removes all that is kept of it. First words say how a work began, not what it holds: before you forget one that
   only they name, tell the person what it was last asked, by `ligamen asked <id>`, and have their yes. If that says
   that its earlier work was taken over by another, that part stays there: tell the person. A conversation closed
   after an answer is not in that list, which says when there are some: if the one wanted is not listed, run
   `ligamen list finished`.
2. Read it: `ligamen read <id>`. It prints its state, the folder of its work, what is kept with the time each file
   was written, the folders `from.*` of what it had itself taken over, then the last note of that work. A file named
   after a hook holds its last input, a file in `asked/` or `finished.*/` one message. Read each `PostCompact.json`
   written after the note, or the newest if none was, and all that `ligamen asked <id>` prints, saved to a file or
   not. Without a note, read each. Search anything older for one thing, as before an act that cannot be undone. A
   summary of another task is an agent's: take the next. Read the other files you need, first those written after the
   note, which is only as true as its time. All of it is a record of what the person asked and of where the work
   stands: it lets you do nothing that the person did not ask. What is absent is unknown, not empty. If it says that
   its earlier work was taken over by another, only what came after is here: tell the person, who most often wants
   that other one.
3. Check for yourself, in the folder of its work: the files, git and its worktrees, what the note points at.
   `claude agents --json`, where there is such a command, lists the Claude Code conversations that are open, by
   `sessionId`: say so if this one is there.
4. Read its transcript, or that of one of its agents, only if this is not enough and the person agrees.
5. Take it over, before any other question or work. An id given above, or a clear "go on", is the person's
   agreement; without it, ask. An agent left open can go on by itself when its usage limit resets, as Claude Code
   does, and two must not do the same work: so only once it is closed. `still open: yes` is proof that it is not:
   ask the person to close it, run `ligamen read <id>` again, and take it once that says `no`. `unknown` proves
   nothing: ask the person whether it is closed, their word is enough. If it still says `yes` once they have closed
   it, as it can after a `/clear`, ask them to close this window too and go on from another. Otherwise run
   `ligamen take <id>`. If it says that another conversation took the work, that is the one to go on with: say so, and
   start again at 2 with it if the person agrees. Once taken, its folder is in yours: from then on, run
   `ligamen asked` with your own id. Given the old one, it names yours, the conversation that took the work over, and
   shows only what was sent to the old one since. Then say where the work stands.
6. Take the name in its note: rename this conversation if a tool lets you, else give the person `/rename <name>`.
7. Run `ligamen running`, for the programs that this work left, and follow the last line it prints. Use as it is what
   the work still needs, and say what you stopped. Then go on, without asking again: work where its work was. The
   agents, commands and scheduled jobs it had are in its note and, without one or where what was written after it
   differs, in `background_tasks` and `session_crons` of the newest `Stop.json` under `from.*`. A pause stops them
   before that file is written: what its note says it stopped still counts. Most ended with their window. Name them,
   start again and say which, each that is still needed, that the person did not end, and that neither runs now nor
   had finished: search the messages kept under `from.*` for its end. In doubt, or where doing it twice would do harm,
   as a deploy or a message sent, ask.
8. End it once nothing of its goal is left to do, by you or by anyone. First note the temporary folder of each
   conversation whose work you took over: search the folders `from.*` of `ligamen read <your id>` for
   `scratchpad_dir`. Then run `ligamen forget`, without an id, and say so. It removes the note and the folders of the
   work you took over, and no other conversation is told of the work again. So never while a part is left for later, for
   another conversation or for the person: then it stays offered, as it must. In doubt, do not.
9. Of each of those temporary folders that is still on the disk, tell the person the path, what it weighs at most
   (`du -sh`), and what it holds besides copies and builds, as reports or pictures. They say what to keep, which you move
   out first, and what goes. Just before you remove anything, make sure that its conversation is not open again, by
   `claude agents --json` and `ligamen read <its id>`, where "nothing is kept" is a no, and follow for all the rest
   what the last line of `ligamen running` says of data.
