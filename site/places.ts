/** Where a conversation of Claude Code runs. The terminals are dark on the page, an editor is paper. */
export const PLACES = {
  vscode: { name: "VS Code", dark: false },
  terminal: { name: "Terminal", dark: true },
  jetbrains: { name: "JetBrains", dark: true },
} as const;
export type Place = keyof typeof PLACES;
export const PLACE_IDS = ["vscode", "terminal", "jetbrains"] as const satisfies readonly Place[];
