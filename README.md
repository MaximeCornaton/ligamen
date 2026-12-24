# Ligamen

Links one Claude Code conversation to the next. When a conversation stops before the end, at a usage limit or
because its process died, a new one opened in the same project is told so, and goes on from where it was.
You say "go on".

## Install

From a copy of this folder, which is used where it is:

    claude plugin marketplace add /path/to/ligamen
    claude plugin install ligamen@ligamen

A conversation already open takes it up after `/reload-plugins`. To undo:

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    rm -rf ~/.ligamen

## Use

| You type | What happens |
| :- | :- |
| `/ligamen:pause` | The agent brings the work to a safe point and writes a note: the goal, the plan, what comes next. You can close the conversation. |
| `/ligamen:continue` | A new conversation reads what was kept of an earlier one, checks it, and takes the work over. Only one can. |
| `/ligamen:reopen` | Every conversation of the project that was paused or stopped opens again, its prompt already written. You press Enter in each. |

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all |
| :- | :- | :- |
| VS Code | yes | a tab for each |
| a terminal, that of a JetBrains IDE included | yes | a window for each, on macOS and Linux, once Claude Code has run there |
| the desktop app, on your machine | yes by the documentation of Claude Code, not tried yet | no link opens one: the agent gives you the prompts to paste |
| the web, in a cloud session | no: it does not see what is kept on your machine | no |

What is kept is the same everywhere on one machine: pause in one place, go on in another. Windows is not
supported yet.

## What it keeps

In `~/.ligamen`, a folder for each conversation: the last input of the UserPromptSubmit, Stop, StopFailure and
PostCompact hooks as Claude Code sent them, the note of a pause, and where the conversation runs. It is as
sensitive as your transcripts: only your user can read it, and nothing leaves your machine. Work that was left
is offered for 7 days, and a folder that nothing wrote to for 30 days goes, whatever `cleanupPeriodDays` you set
for the transcripts. To keep nothing of a conversation, start it with `CLAUDE_CODE_SKIP_PROMPT_HISTORY` set:
Ligamen does not see `--no-session-persistence`.

## What it does not do

- It never signs you in, changes accounts, or moves work by itself.
- It does not close a conversation, and it does not press Enter for you.
- It keeps the last turn that ended, not what happened after: the agent that goes on checks the files and git.
- A turn you interrupted, then closed, reads as cut.
- A paused conversation that you go on with and finish is still offered, until another takes it over.

How it is made: [docs/architecture.md](docs/architecture.md).
