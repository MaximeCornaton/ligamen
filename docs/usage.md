# Using Ligamen

When a conversation of a coding agent stops, Ligamen opens it again, or lets a new one take its work over. Here is how
to [install](../README.md#install) and [use](../README.md#use) it, what it keeps and for how long, what it asks of you,
and what it does not do.

## What is kept

In `~/.ligamen`, a folder for each conversation: what was sent to it, by you as by agents and jobs, the last answer,
error and summary, the note of a pause, where the conversation runs, and the folders of the work it took over.

- With Codex, only your messages and the last answer are kept, with the note of a pause.
- Each message is kept as sent, a password in it too, until its folder goes: 30 days after its last write. So in a
  conversation used every day, a password stays as long as the conversation is used. The transcript of Claude Code holds
  the same text on the same disk. A message that cannot be written, on a full disk for example, is not kept, and the
  conversation goes on.
- The list of unfinished work names a work by its note, else by the first words of the first of its messages that no
  relay sent, among its first 20, as sent, on one line of 60 bytes: a password written there shows in the list too.
  What VS Code writes before a message, as for the file it shows or the lines selected there, is left out of the name,
  and so are up to 5 lines that are only an opening tag: of a message that begins with a long paste, the name is the
  first words pasted. Of a work that took others over, what it took names it, the first taken first. A name can be older
  than the last message: before you forget another work, the agent tells you what it was last asked.
- To mark the work of a conversation finished, ask its agent to run `ligamen forget`: the note and the folders of the
  work it took over go, with their messages, and its own messages stay. Ask the agent to run `ligamen forget <id>` to
  remove all that is kept of another, except the work that was taken over from it: that stays with each conversation
  that took some, and the command names the last one. To remove a message now, delete the folder, or `~/.ligamen`.
- An agent that takes work over is given, in the same act, a brief of 28 KB at most: how the work was left; what was
  sent to it since 10 minutes before its note, the time it takes to write one, up to 7 KB of messages, the newest that
  fit, both ends of a long one; the names of the summary and of the hook inputs written since then; and, last, the note,
  whole up to 18 KB. Without a note, the newest messages, the last summary and the last end of a turn. With a note or
  without, what a message asks can be done already: the agent is told to check before it acts on one, and, where doing
  it twice would do harm, to ask you first. A note is never cut: past its bound, the brief gives its name, to be read
  whole. A message with the shape of a relay, a text that begins with a tag that Claude Code writes for an agent,
  another session or a finished task, is not shown, only counted with those that did not fit. It is a guess: a message
  that you paste with such a tag at its start is counted too. All of them stay on the disk, with the last answer, the
  background tasks and the scheduled jobs. `ligamen read <id>` prints the same brief and moves nothing, and after a take
  it answers to your own id. One message that Ligamen 0.7.0 kept counts as written before the others. Two messages of
  one second may change places, and so may any once the clock of the machine was set back. The time of a note is that of
  its file: copy `~/.ligamen` in a way that keeps the times, as `cp -pR`.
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
waiting for a task or a scheduled job, paused, or taken over and not ended. With more than one, it also names
`/ligamen:reopen`. A conversation that you resume from another folder is offered in both projects.

A conversation that ended with an answer is read as finished and is not offered, or every one you ever closed would be.
Pause it before you close it. If you did not, ask the new one to continue it: asked to, its agent runs
`ligamen list finished`, which shows the 20 last written and says how many more there are, and
`/ligamen:continue <id>` takes one. A conversation that was never sent a message is in neither list, nor is one that
was sent nothing but `/ligamen:reopen`, and one whose work another conversation took is not among the finished.

## Opening them again

`/ligamen:reopen` opens again the same conversations, by their id. Of each it gives its name and the line to paste in a
terminal, `claude --resume <id> "go on"`, after a `cd` to its folder. In VS Code it also
opens a tab, with `go on` written, for one that is closed and of the folder of the window. The line needs the `claude`
command, which the VS Code extension does not add: see [its setup](https://code.claude.com/docs/en/setup). It ends by
naming the conversations that ended with an answer, the 5 last written, each with what to type to go on with it.
`/ligamen:continue` is for one too large to read again, or refused. [After a change of
account](#after-a-change-of-account), the unfinished ones open as new ones instead.

- The same conversation is not opened while it is open, or may be: two windows on one can lose messages. Close it
  before you type its line.
- One whose earlier work another took over is not opened: that other is named. Its line comes without `go on`, which
  would take the work back.
- A tab opens in the window in front: stay in it until all are there. One that shows no earlier message is a new
  conversation: send nothing there, close it and use the line.
- A tab needs version 2.1.72 of the VS Code extension. Where the conversation is gone, as after Claude Code deletes it
  at 30 days, a new one starts in its place, which it says from 2.1.336.
- In the ChatGPT desktop app, a chat of Codex opens with nothing written. A conversation is opened by its own agent
  only.
- A conversation opened again that sends 150,000 tokens or more with each request is said to you to be large. It needs
  Claude Code 2.1.251.

## One work, one conversation

Only one conversation can take a work over, and each goes on with one work: a second one needs its own conversation.

A conversation that is open is not taken over: close it first, or, if it stays open after a `/clear`, close that window
too and go on from another. On your word that it has stopped, the agent takes the work of an open one in two cases only:
its last turn failed, or it is paused at rest, that is, the turn that wrote its note is over, no task or job is to wake
it and nothing was typed there since. An answer alone is not enough: a message typed during a turn can still be waiting.
Close the old one all the same: what is typed there starts it again, one at a usage limit goes on by itself at the reset,
and a message queued before the note was written can be played after it. Where it cannot be told whether a conversation
is open, the agent also takes the work on your word.

## After a change of account

After a change of account, Claude Code may not go on with a conversation of the old one: it stops and asks how, or says
that it cannot. Ligamen keeps nothing of accounts, so you say it, with `new`. Sign in to the other account first, with
`/login`, or "Switch account" in the `/` menu of VS Code. Then, for each project (in VS Code, "Close All Editors" closes
the tabs of a window at once):

1. Close the old windows.
2. Open one new window on your project.
3. Type `/ligamen:reopen new` there.
4. Press Enter in each tab that opens.

Each tab is a new conversation that is to take over the work of an unfinished one: `/ligamen:continue <id> stopped` is
written there and not sent, and your Enter is your word that the old one goes on no more. Where no tab opens, paste the
line given for it in a terminal, `claude "/ligamen:continue <id> stopped"`, which starts work at once. Conversations
that ended with an answer are not opened: the reply ends by naming them, the newest first, each with what to type in a
new window once it is closed.

- One that may still be open, as Ligamen cannot tell, or that is open after a turn that failed or paused at rest, is
  opened too, and said so: close it before you press Enter. What is typed there starts it again, and at a usage limit it
  goes on by itself at the reset.
- Any other one that is open and holds unfinished work has no tab. A paused one is given its line: close it, then use the
  line. One without a note that is at work, or waits for a task or a scheduled job, is named as `Still open`: close it,
  then type `/ligamen:reopen new` again.
- One whose earlier work another conversation took has no new one: that other is named. For what the first did since,
  type `/ligamen:continue` with its own id in a new window.
- A conversation of Codex gets its own line only.

For one conversation whose whole history matters, "Continue in a copy" of Claude Code is another way: then run
`/ligamen:continue <old id>` in the copy, or forget the old one.

With a configuration folder of Claude Code for each account (`CLAUDE_CONFIG_DIR`), install Ligamen in each: both then
read the same `~/.ligamen`.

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
system clears it. So `/ligamen:pause` has the agent remove from its own what the next conversation does not need, and
once the work is finished, the agent that took it over tells you where those left are, what they weigh and hold, and
removes what you agree to. The command `ligamen` itself removes none.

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
- It does not know your messages from those of agents and jobs: it only guesses by how they begin which to count only.
- A message taken back with the up arrow is kept: its hook had run. What is typed after `/compact`, on its line, is not.
- Before Claude Code 2.1.323, the summary that is kept can be that of an agent.
- A message queued behind `/clear` can be kept with the conversation before: seen with Claude Code 2.1.290, not with
  2.1.355.
- A fork does not have the messages of the conversation it comes from.
- A window that dies during the turn of a queued message leaves its work reading as answered, so it is not offered.
  Ask an agent to run `ligamen list finished` to see it.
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
