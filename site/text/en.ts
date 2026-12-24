import type { Words } from "./words.ts";

export const en: Words = {
  language: "en",
  meta: {
    title: "Ligamen: your conversation stopped, its work goes on",
    description:
      "Ligamen keeps where each Claude Code conversation is. When one stops at a usage limit, crashes or is closed, a new one takes its work over. Free, macOS and Linux.",
    imageAlt:
      "Three conversations fit together like pieces, and a ball, the work, rolls from one to the next.",
  },
  nav: { how: "How it works", kept: "What is kept", where: "Where it works", install: "Install" },
  lights: { system: "Auto", day: "Light", night: "Dark" },
  copy: "Copy",
  copied: "Copied",
  quoted: (words) => `“${words}”`,
  hero: {
    title: "Your conversation\nstopped. Its *work*\ngoes on.",
    lead: "A usage limit, a crash, a closed window: Ligamen keeps where your agent was. Open a new conversation, say *, and it takes the work over.",
    stops: ["usage limit", "window closed", "paused", "crash"],
    on: "For *Claude Code*, on macOS and Linux.",
    once: "Everything is kept in a folder on your machine.",
  },
  how: {
    title: "Go on, break it.",
    lead: "An agent is at work. Stop it however you like: the work moves to the next conversation.",
    ask: "Move the shop to the new checkout",
    steps: [
      "Read the old checkout",
      "Write the new one",
      "Move the cart",
      "Run the tests",
      "Remove the old one",
    ],
    stops: { limit: "Usage limit", close: "Close the window", pause: "Pause it" },
    ends: {
      limit: { sheet: "Why it stopped", text: "Usage limit reached" },
      close: { sheet: "Why it stopped", text: "Window closed" },
      pause: { sheet: "The agent’s note", text: "The goal, the plan, what is next" },
    },
    open: "Open a new conversation",
    go: "go on",
    finished: "All done.",
    again: "Start again",
    conversation: "Conversation",
    folder: "What is kept",
    sheets: { request: "Your request", answer: "Its last answer" },
    way: [
      ["It keeps", "At each exchange, your request and the agent’s answer go in a folder."],
      ["It stops", "A usage limit, an error, a closed window: the work is already safe."],
      ["It tells you", "A conversation opened in the same project says that work was left."],
      ["It goes on", "Say “go on”. The agent reads, checks the files and git, and takes over."],
    ],
  },
  kept: {
    title: "A note to read, not a novel.",
    lead: "Opening a long conversation again loads all that was said in it. With Ligamen, the next one reads what matters.",
    costs: [
      ["0 tokens", "to keep", "A small program writes in a folder. No AI takes part in it."],
      ["1 sentence", "to tell you", "The new conversation says that work was left. That is all."],
      [
        "1 note",
        "to go on",
        "The goal, the plan, what was ruled out and what is next. Then the last exchange.",
      ],
    ],
    long: "The whole conversation",
    short: "What the next one reads",
    note: {
      Goal: "Move the shop to the new checkout.",
      "Plan and tasks": "✓ Write the new one\n✓ Move the cart\n○ Run the tests",
      Git: "Branch checkout, all committed.",
      Rejected: "To keep both: twice the tests.",
      "Next step": "Run the tests of the cart.",
    },
    without:
      "The note is written when you type /ligamen:pause. If it is cut before that, the next one reads your last request, the last answer, and the summary if there is one.",
  },
  where: {
    title: "Pause here, go on there.",
    lead: "The folder is the same everywhere on your machine. Choose where you stop, and where you go on.",
    from: "I stop in",
    to: "I go on in",
    places: [
      {
        name: "VS Code",
        reopen: "Several conversations left? /ligamen:reopen opens a tab for each.",
      },
      {
        name: "Terminal",
        reopen: "Several conversations left? /ligamen:reopen opens a window for each.",
      },
      {
        name: "JetBrains",
        reopen:
          "Several conversations left? In its terminal, /ligamen:reopen opens a window for each.",
      },
    ],
    more: "Not on Windows yet, nor in web sessions, which cannot see your machine.",
  },
  install: {
    title: "Two lines, and it is ready.",
    lead: "Paste them in a terminal. It needs Claude Code, and nothing else.",
    facts: [
      ["A plugin of Claude Code.", "One line updates it, another removes it."],
      ["Nothing runs in the background.", "Ligamen writes at each exchange, then stops."],
      ["Work that was left waits 30\u00a0days.", "After that, it is deleted."],
    ],
    remove: "To remove it:",
    guide: "Read the guide",
  },
  links: {
    here: "On this page",
    docs: "Docs",
    project: "Project",
    guide: "Guide",
    made: "Architecture",
    releases: "Releases",
    licence: "License",
    security: "Security",
  },
  footer: "Free and open source. By the authors of Menisk, not affiliated with Anthropic.",
};
