---
name: reopen
description: Open again every conversation of this project whose work is not finished, the same ones by their id, or after a change of account as new ones that take their work over. Use only when the person asks to reopen their conversations.
argument-hint: "[vscode | terminal | app] [new]"
allowed-tools: Bash(ligamen list), Bash(ligamen list finished), Bash(ligamen reopen *)
---

# Reopen the conversations of this project

Where the person asked to open them, here or in their message: "$ARGUMENTS"

1. Run `ligamen list`. More than ten: ask first. None: still go on.
2. Run `ligamen reopen <where>`, always with a place: the one they said, else where you run: `vscode` in the VS Code
   extension of Claude Code, `app` in the ChatGPT desktop app, else `terminal`. Add `new` only when they typed it, or
   say that they changed account or the windows are refused. Before `vscode` or `app`, tell them to stay in this
   window until it ends. After a change of account, one way: they quit VS Code or close the conversations, once for all
   projects, open it again and type `/ligamen:reopen new`.
3. Give the person all it printed except the rule on names, its lines as they are. Without `new`, a tab with no
   earlier message is a new one: send nothing there, close it, paste its line. Take no work over yourself.
