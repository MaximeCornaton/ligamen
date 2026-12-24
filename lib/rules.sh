# Every number and every sentence that is a rule. Pure values: no file, no process.
RECENT_DAYS=3
KEPT_DAYS=30
# Opens a tab of Claude Code in the focused window of VS Code, its prompt filled in and not sent.
# What follows it is an id, which needs no encoding: "/ligamen:continue <id>".
TAB_LINK='vscode://anthropic.claude-code/open?prompt=%2Fligamen%3Acontinue%20'
# Seconds between two tabs: one that is still opening can miss the next link.
TAB_GAP=${LIGAMEN_TAB_GAP:-2}
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, and what was tried and rejected."
