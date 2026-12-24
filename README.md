# Ligamen

Links one Claude Code conversation to the next. When a conversation stops before the end, at a usage limit
or because its process died, a new conversation opened in the same project is told so and can go on from
where it was. You say "go on".

## Install

From a copy of this folder:

    claude plugin marketplace add /path/to/ligamen
    claude plugin install ligamen@ligamen

The folder is used where it is, so keep it there. A conversation that is already open takes it up after
`/reload-plugins`. To try it for one session only: `claude --plugin-dir /path/to/ligamen`.

To undo:

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    rm -rf ~/.ligamen

## Pause

`/ligamen:pause` in a conversation: its agent brings the work to a safe point, writes what was asked, the plan
and what comes next, and says "paused, safe to close". A paused conversation is named first.

## Reopen

`/ligamen:reopen` in any conversation of the project: every conversation that was paused or stopped comes back,
the prompt that goes on with it already written. Press Enter in each, and close the old ones.

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all at once |
| :- | :- | :- |
| VS Code | yes | a tab for each |
| a terminal, that of a JetBrains IDE included | yes | a terminal window for each |
| the desktop app, a local session | yes by the documentation, not tried yet | no link is documented: paste the prompts it gives you |
| the web, a cloud session | no: it does not see what is kept on your machine | no |

What is kept is the same everywhere on one machine: pause in one place, go on in another.

## What it keeps

`~/.ligamen`, one folder per conversation: the last input of the UserPromptSubmit, Stop,
StopFailure and PostCompact hooks as
Claude Code sent them, the note of a pause, and where the conversation runs. It is as sensitive as your transcripts. Only your
user can read it, and a folder that nothing wrote to for 30 days goes. With `CLAUDE_CODE_SKIP_PROMPT_HISTORY`
set, nothing is written.

## What it does not do

- It never signs you in, changes accounts or moves work by itself.
- It does not close a conversation, and it does not press Enter for you.
- It keeps the last turn that ended, not what happened after it: check the files and git.
- A turn you interrupted, then closed without another prompt, reads as cut.

## Tests

    sh tests/hooks.test.sh
    SH=dash sh tests/hooks.test.sh
