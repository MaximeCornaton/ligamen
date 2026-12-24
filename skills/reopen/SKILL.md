---
description: Open again every conversation of this project that was paused or stopped, each in its own tab or window. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal]"
allowed-tools: Bash(ligamen list), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them: "$ARGUMENTS"

1. Choose where: what the person said, else where you run. `vscode` when your instructions say that you run in
   the VS Code extension, `terminal` when you run in a terminal. No link opens a local conversation of the
   desktop app: there, run `ligamen list`, give the person one line `/ligamen:continue <id>` for each, to paste
   in a new conversation, and stop here.
2. Run `ligamen list` and say how many there are, those that are still open included. None: stop here. More than
   ten: ask first. Then run `ligamen reopen <where>`: it opens each, with the prompt that goes on with it
   already written, one every two seconds, and prints its id.
3. Say how many opened, and that the person presses Enter in each: a link writes the prompt and does not send
   it. Ask them to close the old ones. Take none of them over yourself.
