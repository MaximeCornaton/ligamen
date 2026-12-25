import { poseOf, SIDE } from "menisk/site/kit/block.ts";
import { comeIn } from "menisk/site/kit/coming.ts";
import { page } from "menisk/site/kit/lifetime.ts";
import { set } from "menisk/site/kit/svg.ts";
import { drawStanding, hueOf, workOn } from "../draw/piece.ts";
import { drawSeam } from "../draw/seam.ts";

const EVERY = 200;
const WORK = 22;

/**
 * What `box` holds fits into what is above it. Conversations are already in their place there, each in the hollow at
 * that part of the width, the first ones stopped: the last one has the work.
 */
export function drawFit(box: Element, standing: readonly number[]): void {
  const seam = drawSeam(box, EVERY, page.life);
  const pieces = standing.map((at, place) => {
    const piece = drawStanding(hueOf(place), seam.above);
    const last = place === standing.length - 1;
    piece.live(last);
    if (last) workOn(piece.node, 0, WORK);
    return { at, piece };
  });
  comeIn(
    page,
    box,
    pieces.map(({ piece }) => [piece.node, "above"]),
  );
  seam.onPlaced((middles) => {
    for (const { at, piece } of pieces) {
      const x = middles[Math.min(middles.length - 1, Math.floor(at * middles.length))] ?? 0;
      set(piece.node, { transform: poseOf({ x, y: -SIDE / 2, side: SIDE }) });
    }
  });
}
