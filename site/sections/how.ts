import { animate, appear, finished } from "menisk/site/kit/arrival.ts";
import { comeIn } from "menisk/site/kit/coming.ts";
import { find, make, whileSeen } from "menisk/site/kit/dom.ts";
import { onEnd, page, type Rendering } from "menisk/site/kit/lifetime.ts";
import { easeOf } from "menisk/site/kit/motion.ts";
import * as demo from "../demo.ts";
import { drawLine, fitting, hueOf, topOf, wear, workAlone } from "../draw/piece.ts";
import { drawSeam } from "../draw/seam.ts";
import { LEFT, OFFER, PAUSED, takenOver } from "../program.ts";
import type { Words } from "../text/words.ts";
import { english } from "./english.ts";
import { drawFolder, type Folder } from "./folder.ts";
import { opening } from "./opening.ts";
import { newPlayer } from "./player.ts";
import type { Tone } from "./tone.ts";

/** Milliseconds between two moments of the demo. */
const BEAT = 1900;
/** In pixels: the side of a piece above the conversation, and that of the work. */
const PIECE = 80;
const WORK = 46;
/** Pixels from a hollow to the next, in the seam of the stage. */
const SEAM_EVERY = 230;
/** How a new conversation fits into the line, in milliseconds: it grows, and never fades, since its edge would show
    through its face. */
const FITS = [{ offset: 0, scale: "0", translate: "40px -60px" }];
const FITS_TIME = 600;

/** What stays on the page while the demo goes on. */
interface Stage {
  words: Words;
  life: AbortSignal;
  play: HTMLElement;
  chain: HTMLElement;
  line: ReturnType<typeof drawLine>;
  name: HTMLElement;
  lines: HTMLElement;
  acts: HTMLElement;
  folder: Folder;
  work: SVGSVGElement;
  way: HTMLElement[];
  status: HTMLElement;
}

let talks = demo.begin();
let stage: Stage;
/** The width there is for the pieces, in pixels, as the screen last said it: the line shows the last ones that hold. */
let room = 0;
let since = 0;
/** The demo plays by itself. Once the reader acts it is theirs, each step included, until they start it again. */
const player = newPlayer();
/** A button that somebody is about to press must stay that button. */
const aimedAt = (acts: HTMLElement) => acts.matches(":hover, :focus-within");

export function showHow(words: Words, rendering: Rendering): void {
  const { way } = words.how;
  const chain = make("div.chain");
  const [name, lines, acts] = [make("div"), make("div.lines"), make("div.acts.scripted")];
  const bar = make("div.bar", name, player.button);
  const folder = drawFolder(words);
  const work = workAlone(WORK);
  const play = make(
    "div.play",
    make("div.talk", chain, make("div.terminal", bar, lines, acts)),
    folder.box,
  );
  player.say(words.player);
  const half = make("div.half");
  const status = make("p.heard");
  status.setAttribute("role", "status");
  const moment = (tone: Tone, [name, text]: (typeof way)[number]) =>
    make(`li.${tone}`, make("h3", name), make("p", text));
  const [keeps, stops, tells, goes] = way;
  const moments = [
    moment("asks", keeps),
    moment("stops", stops),
    moment("tells", tells),
    moment("works", goes),
  ];
  const opened = opening(words.how);
  const demonstration = make("div.stage", half, play);
  const list = make("ol.moments", ...moments);
  find("how").replaceChildren(make("div.page", opened, demonstration, list, status));
  comeIn(rendering, opened);
  comeIn(rendering, demonstration);
  comeIn(
    rendering,
    list,
    moments.map((moment) => [moment, "right"]),
  );
  drawSeam(half, SEAM_EVERY, rendering.life);
  stage = {
    words,
    life: rendering.life,
    play,
    chain,
    line: drawLine([], PIECE),
    name,
    lines,
    acts,
    folder,
    work,
    way: moments,
    status,
  };
  drawn.clear();
  // Drawn at once: the rest of the page is measured right after. The screen is read once it is laid out.
  refresh();
  const sized = new ResizeObserver(fit);
  sized.observe(play);
  onEnd(rendering.life, () => sized.disconnect());
}

/** The line shows what the width of its window allows. */
function fit(): void {
  const { chain, play, work } = stage;
  room = chain.clientWidth - Number.parseFloat(getComputedStyle(chain).paddingLeft);
  refresh();
  placeWork();
  // It has no place before the page is laid out: it is there once it has one, and goes on from it.
  if (!work.isConnected) play.append(work);
}

whileSeen(
  find("how"),
  (elapsed) => {
    if (!player.playing() || aimedAt(stage.acts)) return;
    since += elapsed;
    if (since < BEAT) return;
    since = 0;
    become(demo.play(talks));
  },
  page.life,
);

function become(next: demo.Talks): void {
  if (next === talks) return;
  const opens = next.length !== talks.length;
  talks = next;
  refresh();
  placeWork();
  if (opens) fitIn();
}

/** The last conversation of the line, which has just opened, fits into the one before it. */
function fitIn(): void {
  const bodies = stage.line.pieces.at(-1)?.bodies ?? [];
  const how = { duration: FITS_TIME, easing: easeOf("--rise-ease") };
  const play = (signal: AbortSignal) =>
    finished(bodies.map((body) => animate(body, FITS, how, signal)));
  appear({ play, end() {} }, stage.life);
}

/** What each part was drawn for: it is drawn again only when that changes, so what is under the finger or
    has the focus stays there. */
const drawn = new Map<HTMLElement, string>();
function show(part: HTMLElement, of: unknown, content: () => Node[]): void {
  const key = JSON.stringify(of);
  if (drawn.get(part) === key) return;
  drawn.set(part, key);
  part.replaceChildren(...content());
}

function refresh(): void {
  const { words, chain, name, lines, acts, folder, way } = stage;
  const last = demo.current(talks);
  const line = talks.slice(-fitting(room, PIECE));
  show(
    chain,
    line.map(({ id }) => id),
    () => {
      stage.line = drawLine(
        line.map(({ id }) => id),
        PIECE,
        talks.length - line.length,
      );
      return [stage.line.drawing];
    },
  );
  line.forEach(({ state }, place) => {
    stage.line.pieces[place]?.live(!demo.isStop(state));
  });
  show(name, last.id, () => [make("b", words.how.conversation), whoIs(talks.length - 1)]);
  show(lines, talks, said);
  show(acts, last.state, offered);
  folder.show(demo.kept(talks));
  const moment = demo.moment(talks);
  way.forEach((each, index) => {
    each.classList.toggle("past", index < moment);
    if (index === moment) each.setAttribute("aria-current", "step");
    else each.removeAttribute("aria-current");
  });
}

/** The name of a conversation, in the hue it has in the line. */
function whoIs(place: number): HTMLElement {
  const name = make("span.who", demo.idAt(place));
  wear(name, hueOf(place));
  return name;
}

/** The work stands on the conversation that does it; when that one stops, it goes into the folder. */
function placeWork(): void {
  const { play, work, folder, line } = stage;
  const { state } = demo.current(talks);
  const kept = demo.isStop(state) || state === "told";
  const mouth = folder.mouth.getBoundingClientRect();
  const { x, y } = kept ? mouth : topOf(line.drawing, line.pieces.length - 1);
  const from = play.getBoundingClientRect();
  work.style.translate = `${x - from.x - WORK / 2}px ${y - from.y - WORK}px`;
}

/** What is on the screen of the conversation. */
function said(): Node[] {
  const { how } = stage.words;
  const last = demo.current(talks);
  if (last.state === "told") return [english(make("p.told.tells", LEFT, make("br"), OFFER))];
  const lines: Node[] =
    talks.length === 1
      ? [make("p.asked", `> ${how.ask}`)]
      : [
          make("p.asked", `> ${how.go}`),
          english(make("p.quiet", takenOver(talks.at(-2)?.id ?? ""))),
        ];
  const by = demo.done(talks);
  const steps = how.steps.map((step, index) => {
    const place = by[index];
    const did = place !== undefined;
    const now = index === by.length && last.state === "working";
    const [kind, mark] = did ? ["li.did.done", "✓"] : now ? ["li.now.works", "●"] : ["li", "○"];
    const row = make(kind, make("span.mark", mark), ` ${step}`);
    if (did) row.append(whoIs(place));
    return row;
  });
  lines.push(make("ul", ...steps));
  if (demo.isStop(last.state))
    lines.push(
      last.state === "pause"
        ? english(make("p.ends.stops", PAUSED))
        : make("p.ends.stops", how.ends[last.state].text),
    );
  if (last.state === "finished") lines.push(make("p.asked", how.finished));
  return lines;
}

/** What an act of the reader came to, for who does not see it: the moment, or the end, then the last answer that is
    kept. */
function heard(): string {
  const { how } = stage.words;
  const [moment = ""] = how.way[demo.moment(talks)] ?? [];
  const now = demo.current(talks).state === "finished" ? how.finished : `${moment}.`;
  return `${now} ${how.steps[demo.kept(talks).answer] ?? ""}.`;
}

/** What the reader can do to the conversation now. */
function offered(): Node[] {
  const { how } = stage.words;
  const { state } = demo.current(talks);
  const act = (
    label: string,
    change: (now: demo.Talks) => demo.Talks,
    kind: Tone | "main" = "main",
  ) => {
    const button = make(`button.${kind}`, label);
    button.setAttribute("type", "button");
    button.addEventListener("click", () => {
      player.play(false);
      become(change(talks));
      stage.status.textContent = heard();
      stage.acts.querySelector("button")?.focus({ preventScroll: true });
    });
    return button;
  };
  if (state === "working")
    return [
      act(how.work, demo.work, "works"),
      ...demo.STOPS.map((stop) => act(how.stops[stop], (now) => demo.stop(now, stop), "stops")),
    ];
  if (state === "told") return [act(stage.words.quoted(how.go), demo.take)];
  if (state === "finished") return [act(how.again, demo.begin)];
  return [act(how.open, demo.open)];
}
