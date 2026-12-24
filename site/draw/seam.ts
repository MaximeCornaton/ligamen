import { onEnd } from "menisk/site/kit/lifetime.ts";
import { draw, set } from "menisk/site/kit/svg.ts";

/** The hollow for the tab of a piece of 100 that stands on a straight edge, its middle at x. */
const hollowAt = (x: number) =>
  `H${x - 15}C${x - 10} 0 ${x - 9} 4 ${x - 11.5} 6.2A16 16 0 1 0 ${x + 11.5} 6.2C${x + 9} 4 ${x + 10} 0 ${x + 15} 0`;
/** How far above the edge something may stand on it. */
const ROOM = 160;

export interface Seam {
  /** What stands on the edge: drawn here, it is seen above the edge and in the hollows, and nowhere else. */
  above: SVGGElement;
  /** Calls `place` with the middle of each hollow, now and whenever the box changes its width. */
  onPlaced: (place: (middles: number[]) => void) => void;
}

/** The top of a box fits into what is above it: a hollow each `every` pixels or so, in the colour of what is above. */
export function drawSeam(box: Element, every: number, life: AbortSignal): Seam {
  const id = `seam-${box.id || box.className}`;
  const svg = draw("svg", { "aria-hidden": "true", class: "seam" });
  const line = draw("path", { class: "hollows" }, svg);
  const window = draw("path", {}, draw("clipPath", { id }, svg));
  const above = draw("g", { "clip-path": `url(#${id})` }, svg);
  box.prepend(svg);
  const places: ((middles: number[]) => void)[] = [];
  let middles: number[] = [];
  const sized = new ResizeObserver(() => {
    const width = box.clientWidth;
    const count = Math.max(2, Math.round(width / every));
    middles = Array.from({ length: count }, (_, place) => (width / count) * (place + 0.5));
    const edge = `M0 0${middles.map(hollowAt).join("")}H${width}`;
    set(line, { d: `${edge}V-2H0Z` });
    set(window, { d: `${edge}V${-ROOM}H0Z` });
    for (const place of places) place(middles);
  });
  sized.observe(box);
  onEnd(life, () => sized.disconnect());
  return {
    above,
    onPlaced(place) {
      places.push(place);
      if (middles.length > 0) place(middles);
    },
  };
}
