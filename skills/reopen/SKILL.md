---
name: reopen
description: Open again every conversation of this project whose work is not finished, the same ones by their id, or after a change of account as new ones that take their work over. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal | app] [new]"
allowed-tools: Bash(ligamen list), Bash(ligamen list finished), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them, here or in their message: "$ARGUMENTS"

1. Run `ligamen list`. None: say so, with how many ended with an answer, which you show with `ligamen list finished`
   if they want, and stop. More than ten: ask first.
2. Run `ligamen reopen <where>`, always with a place: the one the person said, else where you run: `vscode` in the VS
   Code extension of Claude Code, `app` in the ChatGPT desktop app, else `terminal`, where no link opens one. Add
   `new` after it when they typed it, or say that they changed account or that the windows are refused, never by
   yourself. A link opens in the window in front: before `vscode` or `app`, tell them to stay in this window until it
   has ended.
3. Give the person all that it printed but its last line, a rule for you. In one asked to open, they send `go on`,
   written already where the link can, or with `new` they close the old one and press Enter on what is written. Without
   `new`, a tab that shows no earlier message is a new one: send nothing there, close it and use its command. Each other
   one, they open by its command, once it is closed: where it has two, by the first, which starts work at once. Take
   none over yourself: with `new`, each new conversation takes its own, else the skill `ligamen:continue` is only for
   one too large to read again, or refused.
