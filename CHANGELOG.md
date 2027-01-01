# Changelog

## Unreleased

- The note of 0.14.0 says too much. `/ligamen:reopen new` names two open conversations under `Not opened`, not under
  `Still open`: one whose earlier work another one took, when its last turn since then failed, with who took it and the
  line for what it did since; and one of Codex, since Ligamen cannot tell that it is open.

## 0.14.0

- `/ligamen:reopen new` now names, under `Still open`, each open conversation with unfinished work that it does not move,
  a paused one too: close one of the old account, then run it again. It said that no other conversation had unfinished
  work, or gave a paused one a line that was refused. At a change of account, first quit VS Code or close the
  conversations, once for all projects.
- `ligamen list` and `/ligamen:reopen` now say that no closed conversation has unfinished work. They said that no other
  had, while an open one could be at work.
- A message that begins with a long paste names its work by the first words pasted, not by `<pasted_content id="…">`.
- The note of a pause keeps the questions put to you that you have not answered yet, and the agent that goes on puts them
  to you first, one at a time.
- The three skills are shorter: 1,198 words in place of 1,586, their headers included.

## 0.13.2

- What VS Code writes before a message, as for the file it shows, the lines selected there or a connected browser, is no
  longer read as words of the person. A work without a note is named by what was typed, one kept before this version
  too. A lone `/ligamen:reopen` typed from this version on holds no work there either. The message stays kept as sent.

## 0.13.1

- A conversation in which only `/ligamen:reopen` was typed holds no work: it is neither offered nor listed, and no longer
  takes, among those that ended with an answer, the place of one that does. Nor does that command name a work any more:
  the next message does. This holds for what is typed from this version on, and not where VS Code writes the file it
  shows before the message.

## 0.13.0

- With more than one unfinished work, a new conversation also names `/ligamen:reopen`, with `new` after a change of
  account.
- `ligamen reopen` is shorter: what its lines have alike is said once, then each conversation is its name and one line to
  paste, which goes to its folder first, quoted for any folder. With `new`, the line that opens the same one is no longer
  offered.
- `ligamen reopen` ends by naming the conversations that ended with an answer, the 5 last written, each with what to type to
  go on with it.
- A surface that no agent has a link for, as `chrome`, is refused. It was read as a terminal.
- The usage line shows `pause < note`.
- The pages say how to [change account at a usage limit](docs/usage.md#after-a-change-of-account), the sign-in first.
- A version that reaches main is released by the workflow, with its section of this file.

## 0.12.2

- `ligamen list` and `ligamen reopen` are faster when conversations have no note: a list of 30 took 1.0 s in place of
  2.3 on a busy Mac.

## 0.12.1

- When its folder cannot be read, every command says so. They answered as if nothing was kept.
- `/ligamen:continue` goes on with the conversation that took a work over only when the one asked for is not taken for
  that reason.

## 0.12.0

- `ligamen reopen [surface] new`, for [after a change of account](docs/usage.md#after-a-change-of-account), when Claude
  Code does not go on with the old conversations: each unfinished one opens as a new one, with
  `/ligamen:continue <id> stopped` written and not sent, and in a terminal its line starts one, which works at once. One
  that may still be open is opened too, and you are told to close it. One that is open is not, unless its last turn
  failed, nor one whose earlier work another conversation took. A conversation of Codex gets its line only.
- `/ligamen:reopen` adds `new` when you say that you changed account or that the windows are refused.
- `/ligamen:continue <id> stopped` takes the work on your word that the conversation has stopped.
- `ligamen take <id> stopped` tells you to close a conversation that may still be open.

## 0.11.0

- `ligamen take <id>` takes the work and prints its brief in the same act, of 28 KB at most: the note, last and whole or
  by its name when it does not fit, and what came since 10 minutes before it. `ligamen read <id>` prints the same and
  moves nothing, also with one's own id after a take. The command `asked` is gone. A conversation that is still open
  with the older skill gets the usage line for `asked`: `read` holds what it looked for. See [What is
  kept](docs/usage.md#what-is-kept).
- A conversation that is open is no longer taken over. Where it cannot be told whether it is, or after a turn that
  failed, `ligamen take <id> stopped` takes it on your word that it has stopped.
- `/ligamen:continue` is shorter, and no longer asks `claude agents`.
- The guide says what to do [after a change of account](docs/usage.md#after-a-change-of-account).

## 0.10.1

- A conversation that you resume from another folder is offered in both projects. It was no longer offered in the first.
- For a conversation whose earlier work another one took over, the command of `/ligamen:reopen` no longer sends
  `go on`: the old conversation would have taken the work back.
- `/ligamen:reopen` says to use the command only if the tab did not open, also when the wait that follows fails.

## 0.10.0

- `/ligamen:reopen` opens again the same conversations, by their id, no longer new ones that take their work over. It
  says of each the command that opens it in a terminal, `claude --resume <id>`, and opens a VS Code tab only for one
  that is closed and of the folder of the window. A terminal gets the commands only: no documented link opens a
  conversation there. See [Opening them again](docs/usage.md#opening-them-again).
- A conversation opened again that sends 150,000 tokens or more with each request is said to you to be large, with the
  way to go on in a new one.
- The command that gave prompts to paste is gone.
- Where processes cannot be seen, as in some sandboxes, a conversation is no longer read as closed: it is said that
  it may still be open, and it is not opened.
- Under one that is open, or may be, it says to close it first. One that a link opens is said to be asked to open, and
  its command to be only for when it did not.
- A folder is shown without control characters, and what the store holds that no id names is left alone.

## 0.9.1

- A conversation that you closed after its answer is still not offered, and `ligamen list` now says how many there are.
  `ligamen list finished` shows the twenty last written, and `/ligamen:continue` takes one like any other: see
  [What is offered](docs/usage.md#what-is-offered).
- A work without a note is listed by the first words of the first of its messages that no relay sent. A job's prompt can
  be that message. A work that took another over is named by what it took.
- While Ligamen has kept nothing on a machine, a conversation that starts says that it is on, to you only: the model reads
  nothing of it. Windows opened at the same instant may each say it.
- The pages say that messages are kept in clear, a password in them too, and how to remove the copy of the plugin that
  Claude Code keeps after an uninstall.
- A cut work that was to be woken now reads `cut while it waited for a task or a scheduled job`.
- `/ligamen:continue` says what another work was last asked before you forget it.
- `/ligamen:pause` writes the note before it ends anything, and ends nothing if the note could not be kept. It waits for a
  command that would do harm cut halfway, as a migration.
- `/ligamen:continue` has one rule for the agents, commands and scheduled jobs it starts again, those that ended with
  their window as those that a pause stopped, and asks before one that would do harm done twice, as a deploy.

## 0.9.0

- When not all the messages of a work fit in what an agent that takes it over is shown, those that do not begin as a
  message of an agent, of another session or of a finished task does come first, so that your orders are not crowded out
  by reports. It is a guess by the shape of a message: see [What is kept](docs/usage.md#what-is-kept).
- A message that cannot be read is said to be so in its place, and no longer hides all the others.
- `/ligamen:continue` reads, where a note was written, the summaries made after it or else the newest, and searches the
  older ones when it needs to. Without a note, it names the background tasks and scheduled jobs that ran, and starts
  again only those still needed that neither ended nor run.

## 0.8.1

- `/ligamen:pause` has the agent remove, from its own temporary folder, the copies and builds that the next conversation
  does not need. Once a work is finished, the agent that took it over offers to remove what the earlier conversations
  left in theirs: see [Temporary folders](docs/usage.md#temporary-folders).

## 0.8.0

- A conversation that takes work over reads what was sent to it, by you, agents and jobs, no longer the last message
  only: the newest, up to 60 KB, and where the older ones are.
- Nothing sent to a conversation is removed before its folder, a password in it too: see
  [What is kept](docs/usage.md#what-is-kept). `ligamen forget` in a conversation marks its work finished: the note and
  the folders of the work it took over go, with their messages, and its own messages stay. `ligamen forget <id>` removes
  all that is kept of another, except the work that was taken over from it.
- `ligamen asked` and `ligamen forget`, as `ligamen read` did, name the conversation that took over the earlier work of
  the one you name.
- A summary of Claude Code is asked to keep your orders and prohibitions, in your words.
- The list of unfinished work says when each was last written, and `/ligamen:reopen` names each work before the prompt
  to paste.
- The list finds the work even from a conversation of which nothing is recorded yet.
- The note of a conversation that has no name gets a few words that name its work.
- A page says how to [get your work back](docs/recover.md) with Claude Code and git alone.

## 0.7.0

- `ligamen running` shows the programs that this work left running, such as a test database, and when to stop one.
  It stops none itself.
- `/ligamen:pause` and `/ligamen:continue` run it, so that the agent stops what is no longer needed.

## 0.6.1

- `/ligamen:continue` with nothing to go on with says so: the list of unfinished work was empty and silent.

## 0.6.0

- Ligamen no longer depends on one agent: what is particular to an agent or to a software is in one file of its own.
- Codex comes second, not yet tried on a real one: by its documentation, what you do there is kept, and Claude Code
  goes on with it. Going on inside Codex is not shown to work.
- Work of a conversation that cannot be told open or closed is offered as `cut, or still at work`.
- A new conversation is told of unfinished work, no longer of work that was left, and `/ligamen:continue` asks you to
  close a conversation that is open before it takes its work, or, where Ligamen cannot tell, whether it is closed.
- In a Claude Code started from a shell of Codex, the commands that need to know who runs are refused: start it from a
  shell of its own.
- What 0.5.0 kept is read as it is: there is nothing to move.
- `ligamen` called with nothing or with a word it does not know exits 1, no longer 2, which blocks an agent.
- With a copy used where it is, a conversation that is open while you update it keeps nothing until you type
  `/reload-plugins` in it, and says so.

## 0.5.0

- `/ligamen:reopen` works in a terminal too: a window for each conversation, in the folder of its work.
- A new conversation is told in one line how many were left, no longer in one long line for each.
- Work that was left is offered for 30 days instead of 3, as long as it is kept.
- A pause keeps the name of the conversation, the prompts of the scheduled jobs and the briefs of the agents,
  which nothing else holds once it is closed.
- A new conversation tells you too, not only its agent, that work was left.
- Whatever follows a pause, its work is offered until another conversation takes it over, or until an agent or you
  say that it is finished. When the one that took it over stops in turn, it is offered with the same note.
- To take work over moves its folder: nothing is copied, and what the old conversation does later is new work.
- A conversation goes on with one work: a second one needs its own conversation.
- To go on with a conversation starts again what its pause stopped, without a second question.
- `ligamen read` says when each thing was written.
- A conversation that closes while a scheduled job was to wake it is offered too.
- Rewritten: the folder of a conversation is its work, one module touches the disk. Hooks are faster.
- What 0.4.0 and earlier kept has another form: move `~/.ligamen` aside when you install this version, and pause
  again what you want to go on with.
