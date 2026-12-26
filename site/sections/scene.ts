import type { Part } from "menisk/site/kit/arrival.ts";
import { poseOf, SIDE } from "menisk/site/kit/block.ts";
import { whileSeen } from "menisk/site/kit/dom.ts";
import { page, wait } from "menisk/site/kit/lifetime.ts";
import { draw, set } from "menisk/site/kit/svg.ts";
import { drawPiece, drawWork, hueOf, layersIn, type Piece, STEP } from "../draw/piece.ts";
import type { Words } from "../text/words.ts";
import { BEHIND, type Moment, momentAt, OPENS_AT, RESTS_AT, TOUCHES } from "./moment.ts";
import { newPlayer } from "./player.ts";

/** The line of conversations climbs from the lower left to the upper right: where the one that has the work stands. */
const LINE = { x: 236, y: 232, turn: -22, scale: 1.56 };
const RADIUS = 27;
/** One conversation after the other: each stops, the next one fits into it, and the work goes on. */
export function drawScene(svg: Element) {
  // In place of the one that the build wrote.
  svg.replaceChildren();
  const line = draw("g", {}, svg);
  const layers = layersIn(line);
  const work = drawWork(RADIUS, line);
  // The mark on the work stands upright, whatever the slope of the line.
  set(work.turn, { transform: `rotate(${-LINE.turn})` });
  const player = newPlayer();
  const shown = new Map<number, Piece>();

  function pieceAt(place: number): Piece {
    const known = shown.get(place);
    if (known) return known;
    const piece = drawPiece(
      { hue: hueOf(place), hollow: place > 0 },
      { x: 0, y: 0, side: SIDE },
      layers,
    );
    shown.set(place, piece);
    return piece;
  }

  function paint({ place, eye, work: ball, gives, piece: pieceOf }: Moment): void {
    set(line, {
      transform: `translate(${LINE.x} ${LINE.y}) rotate(${LINE.turn}) scale(${LINE.scale}) translate(${(-eye * STEP).toFixed(2)} ${gives.toFixed(2)})`,
    });
    const foot = -SIDE / 2 - ball.high;
    set(work.node, {
      transform: `translate(${(ball.at * STEP).toFixed(2)} ${foot.toFixed(2)}) scale(${(1 + ball.flat).toFixed(3)} ${(1 - ball.flat).toFixed(3)}) translate(0 ${-RADIUS - 1})`,
    });
    for (let each = Math.max(0, place - BEHIND); each <= place + 1; each++) {
      const { away, grown, runs } = pieceOf(each);
      const piece = pieceAt(each);
      piece.set({ transform: poseOf({ x: each * STEP + away, y: 0, side: SIDE * grown }) });
      piece.live(runs);
    }
    for (const [each, piece] of shown) {
      if (each >= place - BEHIND) continue;
      piece.remove();
      shown.delete(each);
    }
  }

  let time = RESTS_AT;
  let opened = 0;
  const goTo = (then: number) => {
    time = then;
    paint(momentAt(time));
  };
  goTo(RESTS_AT);
  whileSeen(
    svg,
    (elapsed) => {
      const opening = time < TOUCHES;
      if (player.playing())
        // The opening ends by the clock (its wait), so it is drawn by the clock: a slow frame does not leave it behind.
        goTo(opening ? Math.min(TOUCHES, OPENS_AT + performance.now() - opened) : time + elapsed);
      // Stopped while the line still comes in, it is shown whole.
      else if (opening) goTo(RESTS_AT);
    },
    page.life,
  );
  const arrival: Part = {
    play(signal) {
      opened = performance.now();
      goTo(OPENS_AT);
      return wait(TOUCHES - OPENS_AT, signal);
    },
    end: () => goTo(Math.max(time, TOUCHES)),
  };
  return { arrival, button: player.button, say: (words: Words) => player.say(words.player) };
}
