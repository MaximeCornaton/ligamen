import { poseOf, SIDE } from "menisk/site/kit/block.ts";
import { whileSeen } from "menisk/site/kit/dom.ts";
import { page } from "menisk/site/kit/lifetime.ts";
import { draw, set } from "menisk/site/kit/svg.ts";
import { drawPiece, drawWork, type Piece, STEP } from "../draw/piece.ts";
import type { Words } from "../text/words.ts";
import { newPlayer } from "./player.ts";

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
/** Where, along a conversation, the work waits for the next one. */
const WAITS_AT = 30;
/** The next one comes from up there. */
const FROM = { x: 60, y: -250, turn: 24 };
/** Against the edge of the one that stopped, the work rocks: how fast, how far, and how long, in milliseconds. */
const ROCKS = { beat: 95, reach: 5, fades: 420 };
/** The view follows the work: the milliseconds it takes to come nearer by two thirds. */
const FOLLOWS = 270;
/** The tag that says why it stopped grows in this time, this far under the conversation. */
const TAG = { grows: 260, under: 38 };
/** The conversations before the one that has the work that are still seen. */
const BEHIND = 2;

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

/** One conversation after the other: each stops, the next one fits into it, and the work goes on. */
export function drawScene(svg: Element) {
  const line = draw("g", {}, svg);
  const work = drawWork(RADIUS, line);
  let said: readonly string[] = [""];
  /** It opens on a line that already has a past. */
  let time = CYCLE * BEHIND;
  let camera = STEP * BEHIND - 20;
  const player = newPlayer();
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

  function paint(elapsed: number): void {
    const place = Math.floor(time / CYCLE);
    const since = time - place * CYCLE;
    const start = WAITS_AT - STEP;
    const crossed = Math.min(1, since / CROSSES);
    const eased = crossed < 0.5 ? 2 * crossed ** 2 : 1 - 2 * (1 - crossed) ** 2;
    const at = place * STEP + start + (WAITS_AT - start) * eased;
    const waited = Math.max(0, since - CROSSES);
    const rocks =
      waited > 0
        ? Math.sin(waited / ROCKS.beat) * ROCKS.reach * Math.exp(-waited / ROCKS.fades)
        : 0;
    camera += (at - camera) * (1 - Math.exp(-elapsed / FOLLOWS));
    set(line, {
      transform: `translate(${LINE.x} ${LINE.y}) rotate(${LINE.turn}) scale(${LINE.scale}) translate(${(-camera).toFixed(2)} 0)`,
    });
    const x = at + rocks;
    set(work.node, { transform: `translate(${x.toFixed(2)} ${-SIDE / 2 - RADIUS - 1})` });
    set(work.turn, { transform: `rotate(${((x / RADIUS) * (180 / Math.PI)).toFixed(1)})` });

    const falls = (since - CROSSES - STOPS) / FALLS;
    const last = falls > 0 ? place + 1 : place;
    for (let each = Math.max(0, place - BEHIND); each <= last; each++) {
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
      const over =
        each < place ? 1 : each === place ? Math.min(1, Math.max(0, waited / TAG.grows)) : 0;
      stop.piece.live(over === 0);
      const grown = over === 1 ? 1 : click(over);
      set(stop.tag, {
        transform: `translate(${each * STEP + 2} ${SIDE / 2 + TAG.under}) scale(${over ? grown.toFixed(3) : 0})`,
      });
    }
    for (const [each, { piece, tag }] of shown) {
      if (each >= place - BEHIND) continue;
      piece.node.parentElement?.remove();
      tag.remove();
      shown.delete(each);
    }
  }

  paint(0);
  whileSeen(
    svg,
    (elapsed) => {
      if (!player.playing()) return;
      time += elapsed;
      paint(elapsed);
    },
    page.life,
  );
  return {
    button: player.button,
    /** How each conversation stops, in the language of the page. */
    say({ hero, player: names }: Words) {
      said = hero.stops;
      player.say(names);
      for (const stop of shown.values()) write(stop);
    },
  };
}
