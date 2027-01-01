# Resume Claude Code after a usage limit or a crash

How to recover a Claude Code session and its files after a usage limit, a closed window or a crash, with what Claude
Code and git already keep. Read in order, and stop once you have your work back. Checked on 26 December 2026 in the
documentation that each part links to.

## After a usage limit

Keep the conversation open. In a terminal, with a claude.ai subscription, Claude Code (2.1.234 or later) waits for the
reset, then goes on by itself. `Esc` on an empty prompt ends that wait, and so does closing the conversation: open it
again as below, and send a message after the reset. If your computer was asleep at the reset, press `Enter` when Claude
Code says that the limit has reset.

With another account to go on with, and [Ligamen](#next-time-with-ligamen) installed before the limit, you need not
wait.

- `/usage` shows your limits and when each resets.
- `/rate-limit-options` shows how to go on: wait, buy more usage, or take a larger plan. When the reset is more than 24
  hours away, Claude Code does not wait by itself: ask for it here.
- `/model` is enough when only the Opus or the Sonnet limit is reached: choose a model of another family.

Documentation:
[waiting for the reset](https://code.claude.com/docs/en/interactive-mode#wait-for-a-usage-limit-to-reset),
[the limits](https://code.claude.com/docs/en/errors#youve-hit-your-session-limit).

## After a closed window or a crash

Claude Code saves each conversation as it goes, and by default deletes one that was not used for 30 days, except those
of the desktop app. It does so after a conversation starts: to keep an old one, first raise `cleanupPeriodDays` in
`~/.claude/settings.json`. Then, in the folder where you worked:

- `claude --continue` opens the last conversation again.
- `claude --resume` shows a list to choose from. There, `Ctrl+W` adds the other worktrees of the repository, and
  `Ctrl+A` every project of the machine.
- `/resume` shows the same list inside a conversation. It also finds the one you left with `/clear`.
- In VS Code, the **Session history** button lists those of the open folder. After 14 days without activity, they are
  under **Archived sessions**.

Commands that ran in the background do not start again with the conversation.

Documentation: [sessions](https://code.claude.com/docs/en/sessions#resume-a-session),
[VS Code](https://code.claude.com/docs/en/vs-code-guide#find-a-missing-session),
[how long they are kept](https://code.claude.com/docs/en/settings-reference#cleanupperioddays).

## Go back to an earlier point

`/rewind`, or `Esc` twice when nothing is typed, lists your messages. Choose one, then what to bring back to that point:
the code, the conversation, or both. It still works after `--continue` or `--resume`.

- First commit or copy what you changed yourself: bringing the code back can undo it, in a file that Claude edited too.
- A file that only commands changed stays as it is, and usually so does one that only a subagent edited. For those, use
  git.

Documentation: [checkpoints](https://code.claude.com/docs/en/checkpointing#rewind-and-summarize),
[their limits](https://code.claude.com/docs/en/checkpointing#limitations).

## Find the files with git

The files are on your disk, not in the conversation. If one is not as you expect, look in this order:

- `git status`: what is changed or new in this folder, and not committed.
- `git worktree list`: the other folders of the repository. The work may be in one of them.
- `git stash list`: what was set aside. `git stash apply` puts the last one back, and keeps it in the list.
- `git reflog`, in the folder where the work was done: the commits you were on there, even those that no branch holds
  any more. `git branch <name> <commit>` gives one a branch again.

What was never added, stashed or committed is not in git.

Documentation: [status](https://git-scm.com/docs/git-status), [worktree](https://git-scm.com/docs/git-worktree),
[stash](https://git-scm.com/docs/git-stash), [reflog](https://git-scm.com/docs/git-reflog).

## Next time, with Ligamen

This page is written by the author of Ligamen, a free plugin of Claude Code. It opens again the conversations left
unfinished, or lets a new one take the work over without loading all of it again. At a limit, that helps only from
another account: sign in to it, quit VS Code or close the conversations, once for all projects, open it again, type
`/ligamen:reopen new`, as [told here](usage.md#after-a-change-of-account). It knows only the conversations that ran with
it, so it cannot bring back one from before you [installed it](../README.md#install).
