import { animate, appear, arrive, onceSeen, type Part, sightOf } from "menisk/site/kit/arrival.ts";
import { comeIn } from "menisk/site/kit/coming.ts";
import { find, make, offer, terminal, writeText } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { timeOf } from "menisk/site/kit/motion.ts";
import { idAt } from "../demo.ts";
import { drawLine, workOn } from "../draw/piece.ts";
import { PLACE_IDS, PLACES, type Place } from "../places.ts";
import { PAUSE, PAUSED, takenOver } from "../program.ts";
import type { Words } from "../text/words.ts";
import { english } from "./english.ts";
import { opening } from "./opening.ts";

const PIECE = 92;
const WORK = 20;
/** The work goes over once the bridge is half on the screen, from the start of its way to where page.css has it. */
const GOES_WHEN_SEEN = { threshold: 0.5 };
const GOES = [{ offset: 0, offsetDistance: "0%" }];
const GOES_TIME = { duration: 2200, easing: "cubic-bezier(0.6, 0, 0.3, 1)" };
/** Where the reader stops, and where the work goes on: they stay as chosen when the language changes. */
const chosen: Record<"from" | "to", Place> = { from: "terminal", to: "vscode" };

export function showWhere(words: Words, rendering: Rendering): void {
  const { reopen, more, from, to } = words.where;
  const bridge = make("div.bridge");
  const several = make("p");
  const paint = () => {
    const old = [make("p.asked", `> ${PAUSE}`), english(make("p.quiet", PAUSED))];
    const next = [
      make("p.asked", `> ${words.how.go}`),
      english(make("p.quiet", takenOver(idAt(0)))),
    ];
    const { joined, work } = joint();
    const [left, right] = [window(chosen.from, 0, old), window(chosen.to, 1, next)];
    bridge.replaceChildren(left, joined, right);
    writeText(several, reopen[chosen.to]);
    return { left, joined, right, passing: goingOver(work, bridge) };
  };
  const pick = (label: string, side: keyof typeof chosen) => {
    const box = make("div.choice");
    box.setAttribute("role", "group");
    box.setAttribute("aria-label", label);
    const names = PLACE_IDS.map((place) => PLACES[place].name);
    offer(box, names, PLACE_IDS.indexOf(chosen[side]), (index) => {
      chosen[side] = PLACE_IDS[index] ?? chosen[side];
      appear(paint().passing, rendering.life);
    });
    return make("div.pick", make("p.small", label), box);
  };
  const opened = opening(words.where);
  const picks = make("div.picks.scripted", pick(from, "from"), pick(to, "to"));
  const last = make("div.small.note", several, make("p", more));
  find("where").replaceChildren(make("div.page", opened, picks, bridge, last));
  const { left, joined, right, passing } = paint();
  for (const part of [opened, picks, last]) comeIn(rendering, part);
  // The two windows come from their sides, and the conversations that join them from above.
  comeIn(rendering, bridge, [
    [left, "left"],
    [right, "right"],
    [joined, "above"],
  ]);
  arrive(passing, rendering, true);
}

/** The work goes from one window to the other, once the two have come in. */
const goingOver = (work: Element, bridge: Element): Part => ({
  play(signal) {
    const how = { ...GOES_TIME, delay: timeOf("--rise-time"), fill: "backwards" } as const;
    return onceSeen(sightOf(bridge), GOES_WHEN_SEEN, [animate(work, GOES, how, signal)], signal);
  },
  end() {},
});

function window(place: Place, talk: number, lines: Node[]): HTMLElement {
  const { name, dark } = PLACES[place];
  const box = terminal(name, idAt(talk), ...lines);
  box.classList.toggle("dark", dark);
  return box;
}

/** Between the two windows: two conversations that fit, and the work, which goes from one to the other. */
function joint(): { joined: HTMLElement; work: Element } {
  const { drawing, pieces } = drawLine(["1", "2"], PIECE);
  pieces[0]?.live(false);
  const work = workOn(drawing, 0, WORK);
  work.classList.add("passes");
  return { joined: make("div.joint", drawing), work };
}
