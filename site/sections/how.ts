import { find, heading, make, whileSeen } from "menisk/site/kit/dom.ts";
import { onEnd, page, type Rendering } from "menisk/site/kit/lifetime.ts";
import * as demo from "../demo.ts";
import { drawLine, topOf, workAlone } from "../draw/piece.ts";
import { drawSeam } from "../draw/seam.ts";
import { LEFT, OFFER, PAUSED, takenOver } from "../program.ts";
import type { Words } from "../text/words.ts";
import { drawFolder, type Folder } from "./folder.ts";

/** Milliseconds between two moments of the demo. */
const BEAT = 1900;
/** In pixels: the side of a piece above the conversation, and that of the work. */
const PIECE = 80;
const WORK = 46;
/** The line shows the last ones: it stays as wide as the conversation. */
const IN_LINE = 5;
/** Pixels from a hollow to the next, in the seam of the stage. */
const SEAM_EVERY = 230;

/** What stays on the page while the demo goes on. */
interface Stage {
  words: Words;
  play: HTMLElement;
  chain: HTMLElement;
  line: ReturnType<typeof drawLine>;
  bar: HTMLElement;
  lines: HTMLElement;
  acts: HTMLElement;
  folder: Folder;
  work: SVGSVGElement;
  way: HTMLElement[];
  status: HTMLElement;
}

let talks = demo.begin();
let stage: Stage;
let since = 0;
/** The demo plays by itself until the reader takes it in hand. */
let advance = demo.play;

export function showHow(words: Words, rendering: Rendering): void {
  const { title, lead, way } = words.how;
  const chain = make("div.chain");
  const [bar, lines, acts] = [make("div.bar"), make("div.lines"), make("div.acts")];
  const folder = drawFolder(words);
  const work = workAlone(WORK);
  const play = make(
    "div.play",
    make("div.talk", chain, make("div.terminal", bar, lines, acts)),
    folder.box,
    work,
  );
  const half = make("div.half");
  const status = make("p.heard");
  status.setAttribute("role", "status");
  const moments = way.map(([name, text]) => make("li", make("h3", name), make("p", text)));
  find("how").replaceChildren(
    make(
      "div.page",
      heading(title, lead),
      make("div.stage", half, play),
      make("ol.moments", ...moments),
      status,
    ),
  );
  drawSeam(half, SEAM_EVERY, rendering.life);
  stage = {
    words,
    play,
    chain,
    line: drawLine([], PIECE),
    bar,
    lines,
    acts,
    folder,
    work,
    way: moments,
    status,
  };
  drawn.clear();
  refresh();
  const sized = new ResizeObserver(placeWork);
  sized.observe(play);
  onEnd(rendering.life, () => sized.disconnect());
}

whileSeen(
  find("how"),
  (elapsed) => {
    since += elapsed;
    if (since < BEAT) return;
    since = 0;
    become(advance(talks));
  },
  page.life,
);

function become(next: demo.Talks): void {
  if (next === talks) return;
  talks = next;
  refresh();
}

/** What each part was drawn for: it is drawn again only when that changes, so a button under the finger or the focus
    stays the same button. */
const drawn = new Map<HTMLElement, string>();
function show(part: HTMLElement, of: unknown, content: () => Node[]): void {
  const key = JSON.stringify(of);
  if (drawn.get(part) === key) return;
  drawn.set(part, key);
  part.replaceChildren(...content());
}

function refresh(): void {
  const { words, chain, bar, lines, acts, folder, way, status } = stage;
  const last = demo.current(talks);
  const line = talks.slice(-IN_LINE);
  show(
    chain,
    line.map(({ id }) => id),
    () => {
      stage.line = drawLine(
        line.map(({ id }) => id),
        PIECE,
      );
      return [stage.line.drawing];
    },
  );
  line.forEach(({ state }, place) => {
    stage.line.pieces[place]?.live(!demo.isStop(state));
  });
  show(bar, last.id, () => [make("b", words.how.conversation), text(last.id)]);
  show(lines, talks, said);
  show(acts, last.state, offered);
  folder.show(demo.kept(talks));
  const moment = demo.moment(talks);
  way.forEach((each, index) => {
    each.classList.toggle("past", index < moment);
    if (index === moment) each.setAttribute("aria-current", "step");
    else each.removeAttribute("aria-current");
  });
  show(status, moment, () => [way[moment]?.querySelector("h3")?.textContent ?? ""].map(text));
  placeWork();
}
const text = (words: string) => document.createTextNode(words);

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
  if (last.state === "told") return [make("p.told", LEFT, make("br"), OFFER)];
  const lines: Node[] =
    talks.length === 1
      ? [make("p.asked", `> ${how.ask}`)]
      : [make("p.asked", `> ${how.go}`), make("p.quiet", takenOver(talks.at(-2)?.id ?? ""))];
  const by = demo.done(talks);
  const steps = how.steps.map((step, index) => {
    const id = by[index];
    const now = index === by.length && last.state === "working";
    const mark = id ? "✓" : now ? "●" : "○";
    const row = make(id ? "li.did" : now ? "li.now" : "li", `${mark} ${step}`);
    if (id) row.append(make("i", id));
    return row;
  });
  lines.push(make("ul", ...steps));
  if (demo.isStop(last.state))
    lines.push(make("p.ends", last.state === "pause" ? PAUSED : how.ends[last.state].text));
  if (last.state === "finished") lines.push(make("p.asked", how.finished));
  return lines;
}

/** What the reader can do to the conversation now. */
function offered(): Node[] {
  const { how } = stage.words;
  const { state } = demo.current(talks);
  const act = (label: string, change: (now: demo.Talks) => demo.Talks, main = false) => {
    const button = make(main ? "button.main" : "button", label);
    button.setAttribute("type", "button");
    button.addEventListener("click", () => {
      since = 0;
      advance = demo.work;
      become(change(talks));
      stage.acts.querySelector("button")?.focus({ preventScroll: true });
    });
    return button;
  };
  if (state === "working")
    return demo.STOPS.map((stop) => act(how.stops[stop], (now) => demo.stop(now, stop)));
  if (state === "told") return [act(stage.words.quoted(how.go), demo.take, true)];
  if (state === "finished") return [act(how.again, demo.begin, true)];
  return [act(how.open, demo.open, true)];
}
