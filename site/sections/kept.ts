import { comeIn } from "menisk/site/kit/coming.ts";
import { find, heading, make } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { workAlone } from "../draw/piece.ts";
import { NOTE_PARTS, type NotePart } from "../program.ts";
import type { Words } from "../text/words.ts";
import { english } from "./english.ts";
import type { Tone } from "./tone.ts";

/** The lengths of the lines of the long conversation, in hundredths of its width: who asks, then who answers. */
const TALK: readonly (readonly number[])[] = [
  [62],
  [92, 84, 70],
  [48],
  [88, 95, 76, 40],
  [70, 34],
  [90, 82],
  [55],
  [94, 86, 91, 62],
  [44],
  [89, 73],
];
const WORK = 58;
/** What each cost tells of: nothing is spent, Ligamen speaks, the next one is asked to read. */
const COSTS = ["done", "tells", "asks"] as const satisfies readonly Tone[];
/** What each part of the note tells of. */
const NOTE: Record<NotePart, Tone> = {
  Goal: "asks",
  "Plan and tasks": "done",
  Git: "tells",
  Rejected: "stops",
  "Next step": "works",
};

/** What is kept, what it costs, and the note that the next conversation reads instead of all the rest. */
export function showKept(words: Words, rendering: Rendering): void {
  const { title, lead, costs, long, short, note, without } = words.kept;
  const talk = make(
    "div.long",
    ...TALK.map((lines, place) =>
      make(
        place % 2 ? "div.answer" : "div.request.asks",
        ...lines.map((width) => {
          const line = make("i");
          line.style.setProperty("--length", `${width}%`);
          return line;
        }),
      ),
    ),
  );
  talk.setAttribute("aria-hidden", "true");
  const page = make(
    "dl.sheet-of-note",
    ...NOTE_PARTS.flatMap((part) => [
      english(make(`dt.${NOTE[part]}`, part)),
      make("dd", note[part]),
    ]),
  );
  const opening = heading(title, lead);
  const read = make("div.short", page, workAlone(WORK));
  const papers = make("div.papers", talk, read, make("p.small", long), make("p.small", short));
  const prices = costs.map(([figure, what, text], place) =>
    make(
      `li.${COSTS[place] ?? COSTS[0]}`,
      make("b.figure", figure),
      make("h3", what),
      make("p", text),
    ),
  );
  const list = make("ul.costs", ...prices);
  const last = make("p.small.note", without);
  find("kept").replaceChildren(make("div.page", opening, make("div.beside", papers, list), last));
  comeIn(rendering, opening);
  // The note first, with the work on it; then the long conversation, turn by turn.
  const turns = [...talk.children].map(
    (turn, place) => [turn, place % 2 ? "left" : "right"] as const,
  );
  comeIn(rendering, papers, [[read, "above"], ...turns]);
  comeIn(
    rendering,
    list,
    prices.map((price) => [price, "right"]),
  );
  comeIn(rendering, last);
}
