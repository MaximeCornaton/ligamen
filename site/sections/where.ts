import { comeIn } from "menisk/site/kit/coming.ts";
import { find, heading, make, offer, seen, terminal, writeText } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { idAt } from "../demo.ts";
import { drawLine, workOn } from "../draw/piece.ts";
import { PLACE_IDS, PLACES, type Place } from "../places.ts";
import { PAUSE, PAUSED, takenOver } from "../program.ts";
import type { Words } from "../text/words.ts";
import { english } from "./english.ts";

const PIECE = 92;
const WORK = 20;
/** The work goes over once the bridge is half on the screen. */
const GOES_WHEN_SEEN = { threshold: 0.5 };
/** Where the reader stops, and where the work goes on: they stay as chosen when the language changes. */
const chosen: Record<"from" | "to", Place> = { from: "terminal", to: "vscode" };

export function showWhere(words: Words, rendering: Rendering): void {
  const { title, lead, reopen, more, from, to } = words.where;
  const bridge = make("div.bridge");
  const several = make("p");
  const paint = () => {
    const old = [make("p.asked", `> ${PAUSE}`), english(make("p.quiet", PAUSED))];
    const next = [
      make("p.asked", `> ${words.how.go}`),
      english(make("p.quiet", takenOver(idAt(0)))),
    ];
    bridge.replaceChildren(window(chosen.from, 0, old), joint(), window(chosen.to, 1, next));
    writeText(several, reopen[chosen.to]);
  };
  const pick = (label: string, side: keyof typeof chosen) => {
    const box = make("div.choice");
    box.setAttribute("role", "group");
    box.setAttribute("aria-label", label);
    const names = PLACE_IDS.map((place) => PLACES[place].name);
    offer(box, names, PLACE_IDS.indexOf(chosen[side]), (index) => {
      chosen[side] = PLACE_IDS[index] ?? chosen[side];
      paint();
    });
    return make("div.pick", make("p.small", label), box);
  };
  const opening = heading(title, lead);
  const picks = make("div.picks", pick(from, "from"), pick(to, "to"));
  const last = make("div.small.note", several, make("p", more));
  find("where").replaceChildren(make("div.page", opening, picks, bridge, last));
  paint();
  for (const part of [opening, picks, last]) comeIn(rendering, part);
  // The two windows come from their sides, and the conversations that join them from above.
  const [left, joined, right] = bridge.children;
  if (left && joined && right)
    comeIn(rendering, bridge, [
      [left, "left"],
      [right, "right"],
      [joined, "above"],
    ]);
  seen(bridge, rendering.life, GOES_WHEN_SEEN).then(
    () => bridge.classList.add("seen"),
    // The page speaks another language before the reader came here: that one waits in turn.
    () => {},
  );
}

function window(place: Place, talk: number, lines: Node[]): HTMLElement {
  const { name, dark } = PLACES[place];
  const box = terminal(name, idAt(talk), ...lines);
  box.classList.toggle("dark", dark);
  return box;
}

/** Between the two windows: two conversations that fit, and the work, which goes from one to the other. */
function joint(): HTMLElement {
  const { drawing, pieces } = drawLine(["1", "2"], PIECE);
  pieces[0]?.live(false);
  workOn(drawing, 0, WORK).classList.add("passes");
  return make("div.joint", drawing);
}
