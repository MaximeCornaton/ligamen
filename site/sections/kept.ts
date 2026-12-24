import { find, heading, make } from "menisk/site/kit/dom.ts";
import { workAlone } from "../draw/piece.ts";
import type { Words } from "../text/words.ts";
import { english } from "./english.ts";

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

/** What is kept, what it costs, and the note that the next conversation reads instead of all the rest. */
export function showKept(words: Words): void {
  const { title, lead, costs, long, short, note, without } = words.kept;
  const talk = make(
    "div.long",
    ...TALK.map((lines, place) =>
      make(
        place % 2 ? "div.answer" : "div.request",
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
    ...Object.entries(note).flatMap(([name, text]) => [
      english(make("dt", name)),
      make("dd", text),
    ]),
  );
  find("kept").replaceChildren(
    make(
      "div.page",
      heading(title, lead),
      make(
        "div.beside",
        make(
          "div.papers",
          talk,
          make("div.short", page, workAlone(WORK)),
          make("p.small", long),
          make("p.small", short),
        ),
        make(
          "ul.costs",
          ...costs.map(([figure, what, text]) =>
            make("li", make("b.figure", figure), make("h3", what), make("p", text)),
          ),
        ),
      ),
      make("p.small.note", without),
    ),
  );
}
