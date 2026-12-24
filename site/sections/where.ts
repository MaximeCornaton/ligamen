import { find, heading, make, offer, terminal, writeText } from "menisk/site/kit/dom.ts";
import { idAt } from "../demo.ts";
import { drawLine, workOn } from "../draw/piece.ts";
import { PAUSE, PAUSED, takenOver } from "../program.ts";
import type { Words } from "../text/words.ts";

const PIECE = 92;
const WORK = 20;
/** Where the reader stops, and where the work goes on: they stay as chosen when the language changes. */
const chosen = { from: 1, to: 0 };

export function showWhere(words: Words): void {
  const { title, lead, places, more, from, to } = words.where;
  const bridge = make("div.bridge");
  const reopen = make("p");
  const paint = () => {
    const old = [make("p.asked", `> ${PAUSE}`), make("p.quiet", PAUSED)];
    const next = [make("p.asked", `> ${words.how.go}`), make("p.quiet", takenOver(idAt(0)))];
    bridge.replaceChildren(window(chosen.from, 0, old), joint(), window(chosen.to, 1, next));
    writeText(reopen, places[chosen.to]?.reopen ?? "");
  };
  const window = (place: number, talk: number, lines: Node[]) => {
    const box = terminal(places[place]?.name ?? "", idAt(talk), ...lines);
    // VS Code is on paper here, the terminals are dark.
    box.classList.toggle("dark", place > 0);
    return box;
  };
  const pick = (label: string, side: keyof typeof chosen) => {
    const box = make("div.choice");
    box.setAttribute("role", "group");
    box.setAttribute("aria-label", label);
    const names = places.map(({ name }) => name);
    offer(box, names, chosen[side], (index) => {
      chosen[side] = index;
      paint();
    });
    return make("div.pick", make("p.small", label), box);
  };
  find("where").replaceChildren(
    make(
      "div.page",
      heading(title, lead),
      make("div.picks", pick(from, "from"), pick(to, "to")),
      bridge,
      make("div.small.note", reopen, make("p", more)),
    ),
  );
}

/** Between the two windows: two conversations that fit, and the work on its way. */
function joint(): HTMLElement {
  const { drawing, pieces } = drawLine(["1", "2"], PIECE);
  pieces[0]?.live(false);
  workOn(drawing, 0, WORK).classList.add("passes");
  return make("div.joint", drawing);
}
