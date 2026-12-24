# Ligamen

Links one Claude Code conversation to the next. When a conversation stops before the end, at a usage limit or
because its process died, a new one opened in the same project tells you so, and goes on from where it was when you say
"go on".

It is for a conversation that you closed, that was cut, or that you left for another account: at a usage limit,
Claude Code goes on by itself in one that stays open.

## Install

It needs Claude Code 2.1.214 or later.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

From a copy of this folder, which is then used where it is: `claude plugin marketplace add /path/to/ligamen`.

A conversation already open takes it up after `/reload-plugins`. Only what ran with Ligamen is known to it. To
try it: `/ligamen:pause`, then open a new conversation and say "go on". Its skills allow their own commands, but only
until your next message, so Claude Code can ask you for the last one, `ligamen forget`. With `Bash(ligamen *)` in
`permissions.allow` of your settings, it does not. To undo:

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    rm -rf ~/.ligamen

## Use

| You type | What happens |
| :- | :- |
| `/ligamen:pause` | The agent brings the work to a safe point and writes a note: the goal, the plan, what comes next. You can close the conversation. |
| `/ligamen:continue` | A new conversation reads what was kept of an earlier one, checks it, and takes the work over. Only one can, and each goes on with one work. When it is finished, it is no longer offered. |
| `/ligamen:reopen` | Every conversation of the project that was paused or stopped opens again, its prompt already written. You press Enter in each. |

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all |
| :- | :- | :- |
| VS Code | yes | a tab for each |
| a terminal, that of a JetBrains IDE included | yes | a window for each, on macOS and Linux, once you have sent a message there |
| the desktop app, on your machine | yes by the documentation of Claude Code, not tried yet | no link opens one: the agent gives you the prompts to paste |
| the web, in a cloud session | no: it does not see what is kept on your machine | no |

What is kept is the same everywhere on one machine: pause in one place, go on in another. Windows is not
supported yet, and Linux has not been tried: it is written for it, and its tests have only run on macOS.

## What it keeps

In `~/.ligamen`, a folder for each conversation: your last request, the last answer, error and summary, the note
of a pause, where the conversation runs, and the folders of the work it took over. It is as sensitive as your
transcripts: only your user can read it, and nothing leaves your machine. Work that was left is offered as long as
its folder is there: one that nothing wrote to for 30 days goes, whatever `cleanupPeriodDays` you set for the
transcripts. When Claude Code sums a conversation up, Ligamen asks the summary to hold the plan, the jobs and the
branches, since it can be all that is kept. To keep nothing of a conversation, start it with `CLAUDE_CODE_SKIP_PROMPT_HISTORY` set:
Ligamen does not see `--no-session-persistence`.

## What it does not do

- It never signs you in, changes accounts, or moves work by itself.
- It does not close a conversation, and it does not press Enter for you.
- It keeps the last turn that ended, not what happened after: the agent that goes on checks the files and git.
- A turn you interrupted, then closed, reads as cut.
- It cannot tell that work was finished: once paused or taken over, it is offered until an agent or you say so.
- A folder that is in no git repository is its own project. If your home folder is a repository, all those under it
  are one project.
- A conversation that you move to the background goes on under another id, so the first one can read as cut.

How it is made: [docs/architecture.md](docs/architecture.md).
