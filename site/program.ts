/** What Ligamen prints, what one types to it and how long it keeps: site/tests/program.test.ts reads each in the program,
    save INSTALLED, which Claude Code prints. */
export const MARKETPLACE = "MaximeCornaton/ligamen";
const PLUGIN = "ligamen@ligamen";
export const INSTALL: readonly string[] = [
  `claude plugin marketplace add ${MARKETPLACE}`,
  `claude plugin install ${PLUGIN}`,
];
/** The first version of Claude Code that runs it, and what a conversation already open needs. */
export const NEEDS = "2.1.214";
export const RELOAD = "/reload-plugins";
export const UNINSTALL: readonly string[] = [
  `claude plugin uninstall ${PLUGIN}`,
  "claude plugin marketplace remove ligamen",
  "rm -rf ~/.ligamen",
  "rm -rf ~/.claude/plugins/cache/ligamen",
];
/** What a person types to see what is kept, and so that it works. */
export const CHECK = "ls ~/.ligamen";
/** The days that a work waits. */
export const KEPT_DAYS = 30;

export const PAUSE = "/ligamen:pause";
export const REOPEN = "/ligamen:reopen";
export const PAUSED = "paused, safe to close";
export const takenOver = (id: string) => `taken over: ${id}`;
export const LEFT = "Ligamen: unfinished work of earlier conversations in this project: 1.";
export const OFFER = "Say: go on, or say that it is finished.";
/** What Claude Code 2.1 prints once each line of INSTALL has run. */
export const INSTALLED: readonly string[] = [
  "✔ Successfully added marketplace: ligamen (declared in user settings)",
  `✔ Successfully installed plugin: ${PLUGIN} (scope: user)`,
];
/** The parts of a note that the page shows, by the names that the skill of the pause gives them. */
export const NOTE_PARTS = ["Goal", "Plan and tasks", "Git", "Rejected", "Next step"] as const;
export type NotePart = (typeof NOTE_PARTS)[number];
