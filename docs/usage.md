# Using Ligamen

When a conversation of a coding agent stops, Ligamen lets a new one take its work over. Here is how to
[install](../README.md#install) and [use](../README.md#use) it, what it keeps and for how long, what it asks of you, and
what it does not do.

## What is kept

In `~/.ligamen`, a folder for each conversation: what was sent to it, by you as by agents and jobs, the last answer,
error and summary, the note of a pause, where the conversation runs, and the folders of the work it took over.

- With Codex, only your messages and the last answer are kept, with the note of a pause.
- Each message is kept as sent, a password in it too, until its folder goes: 30 days after its last write. So in a
  conversation used every day, a password stays as long as the conversation is used. The transcript of Claude Code holds
  the same text on the same disk. A message that cannot be written, on a full disk for example, is not kept, and the
  conversation goes on.
- The list of unfinished work names a work by its note, else by the first words of the first of its messages that no
  relay sent, among its first twenty, as sent, on one line of 60 bytes: a password written there shows in the list
  too. Of a work that took others over, what it took names it, the first taken first. A name can be older than
  the last message: before you forget another work, the agent tells you what it was last asked.
- `ligamen forget` in a conversation marks its work finished: the note and the folders of the work it took over go, with
  their messages, and its own messages stay. `ligamen forget <id>` removes all that is kept of another, except the work
  that was taken over from it: that stays with each conversation that took some, and the command names the last one. To
  remove a message now, delete the folder, or `~/.ligamen`.
- An agent that takes work over is shown up to 60 KB of messages, both ends of a long one. Room goes first to those that
  do not have the shape of a relay: a text that begins with a tag that Claude Code writes for an agent, another session
  or a finished task. The others are shown only once all of those are, the newest first in both. It is a guess: a
  message that you paste with such a tag at its start ranks with them. Those not shown stay on the disk, and their
  number is given. What is shown comes oldest first, and one that Ligamen 0.7.0 kept comes before the others. Two
  messages of one second may change places, and so may any once the clock of the machine was set back.
- It is as sensitive as your transcripts: only your user can read it, and Ligamen sends it nowhere. What an agent reads
  there goes to its model, as with any file it opens.
- Work that was left is offered as long as its folder is there. When a conversation starts, Ligamen deletes the folders
  that nothing wrote to for 30 days, whatever `cleanupPeriodDays` you set for the transcripts. Once you uninstall it,
  they stay until you remove them.
- When Claude Code sums a conversation up, Ligamen asks the summary to hold the plan, the jobs, the branches and your
  orders and prohibitions that still hold, since it can be all that is kept.
- To keep nothing of a conversation, start it with `CLAUDE_CODE_SKIP_PROMPT_HISTORY` set. Ligamen does not see
  `--no-session-persistence`. Ligamen has no such switch for Codex.

## What is offered

A new conversation of the same project is told of the work that was left: cut before its answer, stopped by an error,
waiting for a task or a scheduled job, paused, or taken over and not ended.

A conversation closed after its answer is read as finished and is not offered, or every one you ever closed would be.
Pause it before you close it. If you did not, ask the new one to continue it: `ligamen list` says how many ended with
an answer, `ligamen list finished` shows the twenty last written and says how many more there are, and
`/ligamen:continue <id>` takes one. A conversation that was never sent a message is in neither list, and one whose
work another conversation took is not among the finished.

## One work, one conversation

Only one conversation can take a work over, and each goes on with one work: a second one needs its own conversation.

## Pause all

Type `/ligamen:pause all` in a window of Claude Code: a terminal, the VS Code extension or the desktop app. Every other
open conversation of the project that was sent a message is woken, and each writes its note and pauses, at the same
time. Only what you type asks: asked in words, under `-p`, or typed by a script that an agent runs, it pauses that
conversation alone and says that nobody was asked. So does it where another window already asks.

The one you typed it in pauses first, then waits for the others, some 10 minutes at most: keep it open. It then gives a
line for each of the others, with its name and id:

| Line | What it means |
| :- | :- |
| `paused, safe to close` | The turn that wrote its note has ended, and nothing happened since. |
| `not paused` | It is not there: busy, waiting on your answer, sent more after its pause, to be woken by a task or a job, or never asked, as one that opened after you typed. |
| `closed before it paused` | It was closed first. |
| `open in several windows, not asked: close all but one, then pause it there` | Two notes would replace each other. A pause typed there says that it is not safe to close. |
| `cannot be asked: pause it in its own window, if it is still open` | A Codex conversation that did not pause: Codex names no process, and wakes none. |

The last line is `Ligamen: all can be closed` when the conversation you typed it in has its note, is open in one window
and was sent nothing since, and every line is `paused, safe to close`. Else it is `Ligamen: not all can be closed`: go
to each of the others and pause it there. `Ligamen: this conversation is not paused` is about the one you typed it in.
Where the system does not show which programs run, as in some sandboxes, it says that it cannot tell.

- A conversation that Ligamen keeps nothing of has no line: look at your other windows once.
- A window that was open before you installed or updated Ligamen is not woken until Claude Code is started again in it.
  Another plugin that watches files can replace Ligamen's watch, with the same effect.
- In the default permission mode, a conversation that is woken can ask you before it goes on, and does not pause until
  you answer. `Bash(ligamen *)` and `Skill(ligamen:pause)` in `permissions.allow` of your settings allow its own steps.
- A Stop hook of another plugin can send a conversation on after its turn, as a loop does: until that next turn ends, it
  reads as paused.
- Codex names no process, so a Codex conversation that is open in two windows cannot be told: close one first.

## What still runs

A program such as a test database can outlive the conversation that started it. `ligamen running` lists, for the
agent that pauses or takes work over, the programs that carry the id of this conversation, or of a work it took over
whose conversation is known to be closed: process id, age, name and folder, never a command line. Of a tree it shows
the top only. Ligamen stops none: the line that ends its answer, whatever the answer, says when the agent does.

Not listed: what the agent still holds, a program that has a terminal or has one below it, and a program that has
below it an agent that Ligamen knows to be open.

The list can miss some:

- what runs in a container;
- a program that hides its environment, as Apple's own `/bin/sh` and `/bin/sleep`, or renames itself, as a Node
  program can, a Next server perhaps;
- anything of Codex: what it leaves running cannot be told yet.

Where the system does not show other programs or the process of the agent, as in some sandboxes, it says that it
cannot tell.

It can also list what is no leftover:

- an agent that Ligamen never recorded, once it is detached: one started without its history, a Codex started from a
  shell of Claude Code, or an agent without the plugin;
- an editor or a browser that the agent opened, which may carry the id: not tried;
- a program that another one uses: one started in a second window of the same conversation, or, in a conversation
  that stays open after its work was taken, one that the conversation which took it has come to use;
- on macOS, a program whose environment only holds the text ` CLAUDE_CODE_SESSION_ID=<id>` inside another value.

## Temporary folders

Claude Code can give a conversation a temporary folder, and what agents copy or build there can weigh several GB. It
stays [as long as the transcript](https://code.claude.com/docs/en/claude-directory), 30 days by default, or until the
system clears it. A pause removes none of it. Once the work is finished, the agent that took it over tells you where
those left are, what they weigh and hold, and removes what you agree to. What a conversation leaves when it finishes its
own work, or when you run `ligamen forget <id>`, stays until Claude Code or the system clears it. The command `ligamen`
itself removes none.

## Permissions

In Claude Code, the skills allow their own commands, but only until your next message, so Claude Code can ask you for
the last one, `ligamen forget`. With `Bash(ligamen *)` in `permissions.allow` of your settings, it does not.

Codex asks before a command writes outside the workspace, as `~/.ligamen` is.

## From a copy

To use a copy of Ligamen's repository where it is, give its path in place of `MaximeCornaton/ligamen` in the first of the two
install commands.

## With Codex

Not yet tried on a real Codex: this is what its documentation says.

    codex plugin marketplace add MaximeCornaton/ligamen
    codex plugin add ligamen@ligamen

No page of Codex writes out the second command: the form `ligamen@ligamen` comes from its source. Nor does one say that
its command line reads the list of plugins that the repository of Ligamen holds: its pages say it of its desktop app.

Then type `/hooks` in Codex and trust the hooks of Ligamen: until you do, Codex skips them.

| From | To | Expected |
| :- | :- | :- |
| Codex | Claude Code | yes: your messages and the last answer are kept, and a new conversation finds the work |
| Codex | Codex | a new conversation is told that work is unfinished; going on there is not shown to work |
| Claude Code | Codex | not shown to work |

Going on inside Codex, by `$ligamen:pause`, `$ligamen:continue` or `$ligamen:reopen`, rests on three things that no page
of Codex says: that the command of a plugin is found, that it learns which conversation runs it, and that a skill of a
plugin is called by that form. Codex names no process, so Ligamen cannot tell whether one of its conversations is still
open, nor that a turn failed.

To remove it there:

    codex plugin remove ligamen@ligamen
    codex plugin marketplace remove ligamen

## What it does not do

- It never signs you in, changes accounts, or moves work by itself.
- It does not close a conversation, and it does not press Enter for you.
- It keeps the last turn that ended, not what happened after: the agent that goes on checks the files and git.
- It does not know your messages from those of agents and jobs: it only guesses by how they begin what to show first.
- A message taken back with the up arrow is kept: its hook had run. What is typed after `/compact`, on its line, is not.
- Before Claude Code 2.1.323, the summary that is kept can be that of an agent.
- A message queued behind `/clear` can be kept with the conversation before: seen with Claude Code 2.1.290, not with
  2.1.355.
- A fork does not have the messages of the conversation it comes from.
- A window that dies during the turn of a queued message leaves its work reading as answered, so it is not offered.
  `ligamen list finished` shows it.
- A conversation closed after a turn you interrupted reads as cut.
- It cannot tell that work was finished: once paused or taken over, it is offered until an agent or
  you say so, or its folder is deleted.
- A folder that is in no git repository is its own project. If your home folder is a repository, all those under it are
  one project.
- Codex names no process: Ligamen cannot tell whether one of its conversations is still open until Codex ends it,
  which it does when it closes, when the conversation is archived or deleted, or once it has been idle and open nowhere
  for 30 minutes. Until then its work is offered as `cut, or still at work`: close Codex before you go on elsewhere.
- In a Codex started from a shell of Claude Code, or a Claude Code started from a shell of Codex, the commands of
  Ligamen that need to know who runs are refused: start the second from a shell of its own.
- A `/clear` typed between an update and `/reload-plugins` leaves the conversation before it reading as open until its
  window closes.
- Ligamen 0.5.0 on the same machine reads an open Codex conversation as closed: update both.
- A conversation that you move to the background goes on under another id, so the first one can read as cut.
