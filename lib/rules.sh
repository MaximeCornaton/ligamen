# Every number and every sentence that is a rule. Pure values: no file, no process.
RECENT_DAYS=3
KEPT_DAYS=30
# What a new conversation is asked, before the id of the one it goes on with.
CONTINUE_PROMPT='/ligamen:continue'
# Seconds between two openings: one that is still opening can miss the next link.
OPEN_GAP=${LIGAMEN_OPEN_GAP:-2}
SUMMARY_RULE="Ligamen: the summary must hold the plan, the open tasks and the state of each, the files that record the work, the scheduled jobs, the branches and worktrees, and what was tried and rejected."
