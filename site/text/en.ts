import { KEPT_DAYS, NEEDS, PAUSE, RELOAD, REOPEN } from "../program.ts";
import type { Words } from "./words.ts";

/** What one says for a new conversation to go on. */
const GO = "go on";
const quoted = (words: string) => `“${words}”`;

/** What is read in the film at the top of the README (build/film.ts), which is in English alone. */
export const FILM = {
  /** What its window says of it. */
  note: "made-up task, Ligamen's real words, sped up",
  /** What the header of the second conversation says of it. */
  opened: "new, same project",
  /** What the agent does between what was kept and the takeover. */
  check: "Check the files and git",
} as const;

export const en: Words = {
  language: "en",
  meta: {
    title: "Ligamen: your conversation stopped, its work goes on",
    description:
      "Ligamen keeps where each Claude Code conversation is. When one stops, a new one takes its work over. Free, on macOS and Linux.",
    imageAlt:
      "Ligamen. Conversations stop. Work goes on. Three conversations fit together like pieces, and a ball, the work, stands on the last one.",
  },
  nav: { how: "How it works", kept: "What is kept", where: "Where it works", install: "Install" },
  menu: "Sections",
  lights: { system: "Auto", day: "Light", night: "Dark" },
  copy: "Copy",
  copied: "Copied",
  player: { play: "Start the animation", pause: "Stop the animation" },
  quoted,
  hero: {
    title: "Your conversation\nstopped. Its *work*\ngoes on.",
    lead: "Keeps where your coding agent was, so that the next conversation takes over.",
    on: "For *Claude Code*, on macOS and Linux.",
  },
  how: {
    title: "Go on, break it.",
    lead: "An agent is at work: when it stops, a new conversation can take the work over.",
    act: "Stop the agent however you like.",
    ask: "Rebuild the checkout page",
    steps: [
      "Read the old page",
      "Write the new one",
      "Connect the cart",
      "Run the tests",
      "Remove the old one",
    ],
    stops: { limit: "Usage limit", close: "Close the window", pause: "Pause it" },
    ends: {
      limit: { sheet: "Why it stopped", text: "Usage limit reached" },
      close: { sheet: "Why it stopped", text: "Window closed" },
      pause: { sheet: "The agent’s note", text: "Goal, plan, next step" },
    },
    work: "Next step",
    open: "Open a new conversation",
    go: GO,
    finished: "All done.",
    again: "Start again",
    conversation: "Conversation",
    folder: "What is kept",
    sheets: { request: "Your request", answer: "Its last answer" },
    way: [
      ["It keeps", "At each exchange, your request and the agent’s answer go in a folder."],
      [
        "It stops",
        "A window closed mid-task, a crash, a limit: all your requests and the last answer are already in the folder.",
      ],
      ["It tells you", "A conversation opened in the same project says that work is unfinished."],
      [
        "It goes on",
        `Say ${quoted(GO)}. The agent reads, checks the files and git, and takes over once the old one is closed.`,
      ],
    ],
  },
  film: `Ligamen: a conversation of Claude Code is cut when its window is closed, its task part done. A new one in the same project says that work is unfinished. On ${quoted(GO)} it reads what was kept, checks the files and git, takes the work over and finishes it (${FILM.note}).`,
  kept: {
    title: "A note to read, not a novel.",
    lead: "Opening a long conversation again loads all that was said in it. With Ligamen, the next one reads what matters.",
    costs: [
      [
        "0 tokens",
        "to keep",
        "At each exchange, a small program writes in a folder, without the AI.",
      ],
      [
        "1 message",
        "to tell you",
        "The new conversation says that work is unfinished, to you and to its agent.",
      ],
      [
        "1 note",
        "to go on",
        "The goal, the plan, what was ruled out and what is next. Then your requests and the last answer.",
      ],
    ],
    long: "The whole conversation",
    short: "What the next one reads",
    note: {
      Goal: "Rebuild the checkout page.",
      "Plan and tasks": "✓ Write the new one\n✓ Connect the cart\n○ Run the tests",
      Git: "Branch checkout, all committed.",
      Rejected: "To keep both pages: twice the tests.",
      "Next step": "Run the tests of the cart.",
    },
    without: `The note is written when you type ${PAUSE}. If it is cut before that, the next one reads your requests, the last answer, and the summary if there is one.`,
  },
  where: {
    title: "Pause here, go on there.",
    lead: "The folder is the same everywhere on your machine.",
    act: "Choose where you stop, and where you go on.",
    from: "I stop in",
    to: "I go on in",
    reopen: {
      vscode: `Several unfinished conversations? ${REOPEN} opens a tab for each.`,
      terminal: `Several unfinished conversations? ${REOPEN} opens a window for each.`,
      jetbrains: `Several unfinished conversations? In its terminal, ${REOPEN} opens a window for each.`,
    },
    more: "Not on Windows yet, nor in web sessions, which cannot see your machine.",
  },
  install: {
    title: "Two lines, and it is ready.",
    lead: `Paste them in a terminal, then type ${RELOAD} in a conversation already open. It needs Claude Code ${NEEDS} or later, and nothing else.`,
    facts: [
      ["+1", "A plugin of Claude Code.", "One line updates it."],
      ["0", "Nothing runs in the background.", "Ligamen writes at each exchange, then stops."],
      [
        `${KEPT_DAYS}`,
        `Unfinished work waits ${KEPT_DAYS}\u00a0days.`,
        "After that, Ligamen deletes it.",
      ],
    ],
    remove: "To remove it:",
    guide: "Read the guide",
  },
  links: {
    here: "On this page",
    home: "Home page",
    docs: "Docs",
    project: "Project",
    guide: "Guide",
    recover: "Get your work back",
    made: "Architecture",
    releases: "Releases",
    licence: "License",
    security: "Security",
    legal: "Legal and privacy",
  },
  footer: "Free and open source. Not affiliated with Anthropic.",
  madeBy: "Made by",
};
