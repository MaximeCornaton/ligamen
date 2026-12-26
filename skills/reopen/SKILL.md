---
name: reopen
description: Open again every conversation of this project whose work is not finished, each in its own tab or window. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal | app]"
allowed-tools: Bash(ligamen list), Bash(ligamen prompts), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them, here or in their message: "$ARGUMENTS"

1. Choose where: what the person said, else where you run. Claude Code: `vscode` when your instructions say that
   you run in its VS Code extension, `terminal` in a terminal. Codex: `app` in the ChatGPT desktop app. No link
   opens a conversation anywhere else: there, run `ligamen prompts`, give the person each name with the line under
   it, to paste in a new conversation, and stop here.
2. Run `ligamen list` and say how many there are, those that are still open included, and of each its name,
   when it was last written, how it was left. None: stop here. More than ten: ask first. Then run `ligamen reopen <where>`: it opens each, with the prompt that goes on with it
   already written, one every two seconds, and prints its id.
3. Say how many opened, and that the person presses Enter in each: a link writes the prompt and does not send
   it. Ask them to close the old ones first. Take none of them over yourself.
