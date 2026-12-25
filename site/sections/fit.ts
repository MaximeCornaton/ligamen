import { poseOf, SIDE } from "menisk/site/kit/block.ts";
import { find } from "menisk/site/kit/dom.ts";
import { page } from "menisk/site/kit/lifetime.ts";
import { set } from "menisk/site/kit/svg.ts";
import { drawStanding, workOn } from "../draw/piece.ts";
import { drawSeam } from "../draw/seam.ts";

const EVERY = 200;
/** Where conversations stand, in parts of the width: in the hollow there. The last one has the work. */
const STANDING = [0.1, 0.72, 0.9];
const WORK = 22;

/** The end of the page fits into the rest of it, and the last conversations are already in their place. */
export function drawFit(): void {
  const seam = drawSeam(find("fit"), EVERY, page.life);
  const pieces = STANDING.map((at, place) => {
    const piece = drawStanding(seam.above);
    const last = place === STANDING.length - 1;
    piece.live(last);
    if (last) workOn(piece.node, 0, WORK);
    return { at, piece };
  });
  seam.onPlaced((middles) => {
    for (const { at, piece } of pieces) {
      const x = middles[Math.min(middles.length - 1, Math.floor(at * middles.length))] ?? 0;
      set(piece.node, { transform: poseOf({ x, y: -SIDE / 2, side: SIDE }) });
    }
  });
}
