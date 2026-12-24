---
description: Bring this conversation to a safe point and write its note, so that it can be closed and another can go on. Use only when the person asks to pause, or to make this conversation safe to close.
allowed-tools: Bash(ligamen pause*)
---

# Pause this conversation

1. Reach a safe point. Finish the current step if it is short, else undo it. Start nothing new. Commit only
   what you were already allowed to commit.
2. Copy each scheduled job, its schedule and its whole prompt, before you delete one or stop anything: once
   deleted, nothing holds them.
3. Stop the background commands and agents you started, unless the person wants one left running.
4. Write the note for an agent that knows nothing of this conversation. A heading for each, "none" when empty:
   - Name: the name of this conversation, so that the next one takes it.
   - Goal: what the person asked, in their terms, with what they added since.
   - Plan and tasks: each with its state.
   - Records: the files that record the work.
   - Git: branches, worktrees, what is not committed.
   - Background: what still runs, what you stopped and how to start it again.
   - Scheduled jobs: schedule and full prompt of each, written here and not where to find them, those deleted
     for this pause included.
   - Rejected: what was tried or refused, and why.
   - Next step.
   No secret, password or key in it.
5. Run `ligamen pause` with the note on its standard input:

       ligamen pause <<'NOTE'
       ...
       NOTE

6. Say the line it prints. If it fails, say why and that the conversation is not saved.
