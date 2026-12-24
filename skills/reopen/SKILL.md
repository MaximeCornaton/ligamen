---
description: Open again every conversation of this project that was paused or stopped, each in its own tab or window. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal]"
allowed-tools: Bash(ligamen list), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them: "$ARGUMENTS"

1. Choose where: what the person said, else where you run. `vscode` when your instructions say that you run in the
   VS Code extension, `terminal` when you run in a terminal. In the desktop app no link opens a local conversation:
   run `ligamen list`, give the person one line `/ligamen:continue <id>` for each that was paused, stopped or cut,
   to paste each in a new conversation, and stop here.
2. Run `ligamen reopen <where>`. It opens each conversation that was paused or stopped, with the prompt that goes
   on with it already written.
3. Say how many opened, and that the person presses Enter in each one: a link can write the prompt, not send it.
   Ask them to close the old ones.
4. Do not take any of them over yourself.
