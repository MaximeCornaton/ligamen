/** What Ligamen prints and what one types to it, word for word: site/tests/program.test.ts reads them in the program. */
export const MARKETPLACE = "MaximeCornaton/ligamen";
const PLUGIN = "ligamen@ligamen";
export const INSTALL: readonly string[] = [
  `claude plugin marketplace add ${MARKETPLACE}`,
  `claude plugin install ${PLUGIN}`,
];
export const UNINSTALL = `claude plugin uninstall ${PLUGIN}`;

export const PAUSE = "/ligamen:pause";
export const PAUSED = "paused, safe to close";
export const takenOver = (id: string) => `taken over: ${id}`;
export const LEFT = "Ligamen: work left in this project by earlier conversations: 1.";
export const OFFER = "Say: go on, or say that it is finished.";
/** What Claude Code 2.1 prints once each line of INSTALL has run. */
export const INSTALLED: readonly string[] = [
  "✔ Successfully added marketplace: ligamen (declared in user settings)",
  `✔ Successfully installed plugin: ${PLUGIN} (scope: user)`,
];
/** The parts of a note that the page shows, by the names that the skill of the pause gives them. */
export const NOTE_PARTS = ["Goal", "Plan and tasks", "Git", "Rejected", "Next step"] as const;
export type NotePart = (typeof NOTE_PARTS)[number];
