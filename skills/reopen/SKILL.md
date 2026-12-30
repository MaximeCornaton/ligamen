---
name: reopen
description: Open again every conversation of this project whose work is not finished, the same ones, by their id. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal | app]"
allowed-tools: Bash(ligamen list), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them, here or in their message: "$ARGUMENTS"

1. Run `ligamen list`. None: give them what it said, of those that ended with an answer too, and stop. More than
   ten: ask first.
2. Run `ligamen reopen <where>`, with what the person said, else where you run: `vscode` in the VS Code extension
   of Claude Code, `app` in the ChatGPT desktop app, else `terminal`, where no link opens one. A link opens in the
   window in front: before `vscode` or `app`, ask them to stay in this window until it has ended.
3. Give the person all that it printed. Where a link was sent, they send `go on`, written already where the link
   can. A tab that shows no earlier message is a new one: send nothing there, close it and use the line. Each
   other one, they open by its line, once it is closed. Take none over: the skill `ligamen:continue` is only for one
   too large to read again, or refused.
