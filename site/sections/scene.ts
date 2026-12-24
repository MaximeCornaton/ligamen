import type { Part } from "menisk/site/kit/arrival.ts";
import { poseOf, SIDE } from "menisk/site/kit/block.ts";
import { whileSeen } from "menisk/site/kit/dom.ts";
import { page } from "menisk/site/kit/lifetime.ts";
import { draw, set } from "menisk/site/kit/svg.ts";
import { drawPiece, drawWork, type Piece, STEP } from "../draw/piece.ts";

/** The line of conversations climbs from the lower left to the upper right. */
const LINE = { x: 200, y: 208, turn: -15, scale: 1.34 };
const RADIUS = 25;
/** The width of a letter of a tag, on average. */
const LETTER = 5.7;
/** Milliseconds: the work crosses a conversation, which then stops; a moment later the next one falls in place. */
const CROSSES = 2300;
const STOPS = 700;
const FALLS = 620;
const CYCLE = CROSSES + STOPS + FALLS;
/** From where, along a conversation, the work goes, and where it waits for the next one. */
const WAITS_AT = 30;
/** The next one comes from up there. */
const FROM = { x: 60, y: -250, turn: 24 };

interface Stop {
  piece: Piece;
  tag: SVGGElement;
  words: SVGTextElement;
  back: SVGRectElement;
  place: number;
}

const settle = (part: number) => 1 - (1 - part) ** 3;
/** Goes a little too far, then comes back: what lands in its place. */
const click = (part: number) => 1 + 2.4 * (part - 1) ** 3 + 1.4 * (part - 1) ** 2;

export interface Scene {
  arrival: Part;
  /** How each conversation stops, in the language of the page. */
  say: (stops: readonly string[]) => void;
}

/** One conversation after the other: each stops, the next one fits into it, and the work goes on. */
export function drawScene(svg: Element): Scene {
  const line = draw("g", {}, svg);
  const work = drawWork(RADIUS, line);
  let said: readonly string[] = [""];
  let time = 0;
  let camera = 0;
  const shown = new Map<number, Stop>();

  function stopAt(place: number): Stop {
    const known = shown.get(place);
    if (known) return known;
    const holder = draw("g", {});
    line.prepend(holder);
    const piece = drawPiece(String((place % 9) + 1), { x: 0, y: 0, side: SIDE }, holder, place > 0);
    const tag = draw("g", { class: "tag" }, holder);
    const back = draw("rect", { height: 23, y: -11.5, rx: 11.5 }, tag);
    const words = draw("text", { "text-anchor": "middle", y: 4 }, tag);
    const stop = { piece, tag, words, back, place };
    shown.set(place, stop);
    write(stop);
    return stop;
  }

  function write({ words, back, place }: Stop): void {
    const text = said[place % said.length] ?? "";
    words.textContent = text;
    const width = text.length * LETTER + 20;
    set(back, { width, x: -width / 2 });
  }

  function paint(): void {
    const place = Math.floor(time / CYCLE);
    const since = time - place * CYCLE;
    const start = place === 0 ? -20 : WAITS_AT - STEP;
    const crossed = Math.min(1, since / CROSSES);
    const eased = crossed < 0.5 ? 2 * crossed ** 2 : 1 - 2 * (1 - crossed) ** 2;
    const at = place * STEP + start + (WAITS_AT - start) * eased;
    // Against the edge of the one that stopped, it rocks and waits.
    const waited = Math.max(0, since - CROSSES);
    const rocks = waited > 0 ? Math.sin(waited / 95) * 5 * Math.exp(-waited / 420) : 0;
    camera += (at - camera) * 0.06;
    set(line, {
      transform: `translate(${LINE.x} ${LINE.y}) rotate(${LINE.turn}) scale(${LINE.scale}) translate(${(-camera).toFixed(2)} 0)`,
    });
    const x = at + rocks;
    set(work.node, { transform: `translate(${x.toFixed(2)} ${-SIDE / 2 - RADIUS - 1})` });
    set(work.turn, { transform: `rotate(${((x / RADIUS) * (180 / Math.PI)).toFixed(1)})` });

    const falls = (since - CROSSES - STOPS) / FALLS;
    const last = falls > 0 ? place + 1 : place;
    for (let each = Math.max(0, place - 2); each <= last; each++) {
      const stop = stopAt(each);
      const coming = each > place ? settle(Math.min(1, falls)) : 1;
      const landed = each > place ? click(Math.min(1, falls)) : 1;
      const pose = {
        x: each * STEP + FROM.x * (1 - coming),
        y: FROM.y * (1 - landed),
        side: SIDE,
        turn: FROM.turn * (1 - coming),
      };
      set(stop.piece.node, { transform: poseOf(pose), opacity: Math.min(1, coming * 3) });
      const over = each < place ? 1 : each === place ? Math.min(1, Math.max(0, waited / 260)) : 0;
      stop.piece.live(over === 0);
      const grown = over === 1 ? 1 : click(over);
      set(stop.tag, {
        transform: `translate(${each * STEP + 2} ${SIDE / 2 + 38}) scale(${over ? grown.toFixed(3) : 0})`,
      });
    }
    for (const [each, { piece, tag }] of shown) {
      if (each >= place - 2) continue;
      piece.node.parentElement?.remove();
      tag.remove();
      shown.delete(each);
    }
  }

  // It opens on a line that already has a past.
  time = CYCLE * 2;
  camera = STEP * 2 - 20;
  paint();
  whileSeen(
    svg,
    (elapsed) => {
      time += elapsed;
      paint();
    },
    page.life,
  );
  return {
    arrival: { play: async () => {}, end: () => {} },
    say(stops) {
      said = stops;
      for (const stop of shown.values()) write(stop);
    },
  };
}
