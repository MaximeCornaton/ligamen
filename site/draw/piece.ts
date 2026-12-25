import { BLOCK_LABELS, type Hue, onHue, type Pose, poseOf, SIDE } from "menisk/site/kit/block.ts";
import { labeller } from "menisk/site/kit/label.ts";
import { type Attributes, draw, ink, set } from "menisk/site/kit/svg.ts";

const drawLabel = labeller<typeof BLOCK_LABELS.cube>();

/** The hues of the conversations, each in its turn. Orange is none of them: it is that of the work. Nor is yellow, whose
    pale self is a brown at night. */
const HUES = ["violet", "pink", "green"] as const satisfies readonly Hue[];
export const hueOf = (place: number): Hue => HUES[place % HUES.length] ?? HUES[0];

/** From the centre of a piece to the centre of the next one, once they fit: a side, and the gap that shows two pieces. */
export const STEP = SIDE + 2;

/** A face of 100: a tab on its right or under it and, on its left, the hollow for the tab of the one before. */
const TAB = "V-13C50-8 53-7 56-10A15 15 0 1 1 56 10C53 7 50 8 50 13V22";
const TAB_UNDER = "H13C8 50 7 53 10 56A15 15 0 1 1-10 56C-7 53-8 50-13 50H-22";
const HOLLOW = "V18C-50 13-49 12-46 14A18 18 0 1 0-46-14C-49-12-50-13-50-18V-22";
const face = (right: string, under: string, left: string) =>
  `M-22-50H22A28 28 0 0 1 50-22${right}A28 28 0 0 1 22 50${under}A28 28 0 0 1-50 22${left}A28 28 0 0 1-22-50Z`;
const FIRST = face(TAB, "H-22", "V-22");
const NEXT = face(TAB, "H-22", HOLLOW);
const STANDING = face("V22", TAB_UNDER, "V-22");

/** Where the name goes once the tab of the one before has taken its room on the left: its middle, and the width left,
    which is that of every name, so that all of a line are of one size. */
const BESIDE_TAB = { x: 15, face: 64 };

/** The edge goes down and a little to the right, as that of every block of the family: the face again, at each step. */
const EDGE = { x: 6, y: 15, steps: 6 };

/** Where pieces that fit are drawn: every edge under every face. A tab in its hollow hides the depth of both, and each
    piece lies over the one before it. */
export interface Layers {
  edges: SVGGElement;
  faces: SVGGElement;
}
export const layersIn = (parent: Element): Layers => ({
  edges: draw("g", {}, parent),
  faces: draw("g", {}, parent),
});

/** The edge and the face of a conversation: what is asked of one is done to both. */
export interface Piece {
  set: (attributes: Attributes) => void;
  /** Says whether the conversation still runs: one that stopped is pale. */
  live: (runs: boolean) => void;
  remove: () => void;
}

/** Gives an element the hue of a conversation: a piece, or what tells of it (piece.css). */
export function wear(element: ElementCSSInlineStyle, hue: Hue): void {
  for (const part of ["", "-edge", "-shine"])
    element.style.setProperty(`--piece${part}`, ink(`${hue}${part}`));
}

/** The one factory of the pieces: a face with its reflection, and its edge in the layer under. */
function drawBody(
  d: string,
  hue: Hue,
  pose: Pose,
  { edges, faces }: Layers,
): Piece & { top: SVGGElement } {
  const placed = { transform: poseOf(pose), class: "piece" };
  const both = [draw("g", placed, edges), draw("g", placed, faces)] as const;
  for (const node of both) wear(node, hue);
  // What a stylesheet moves is inside what has the place: it turns and grows around the middle of the piece.
  const [under, top] = [
    draw("g", { class: "body" }, both[0]),
    draw("g", { class: "body" }, both[1]),
  ];
  for (let step = EDGE.steps; step > 0; step--) {
    const part = step / EDGE.steps;
    const moved = `translate(${EDGE.x * part} ${EDGE.y * part})`;
    draw("path", { d, class: "edge", transform: moved }, under);
  }
  draw("path", { d, class: "face" }, top);
  const shine = { fill: "none", "stroke-linecap": "round", class: "shine" };
  draw("path", { d: "M-38-20Q-38-38-20-38H-8", "stroke-width": 6.5, ...shine }, top);
  return {
    top,
    set(attributes) {
      for (const node of both) set(node, attributes);
    },
    live(runs) {
      for (const node of both) node.classList.toggle("stopped", !runs);
    },
    remove() {
      for (const node of both) node.remove();
    },
  };
}

/** A conversation: a block that fits the next one, with a name or without. The first of a line has nothing to fit into. */
export function drawPiece(
  { hue, hollow, label }: { hue: Hue; hollow: boolean; label?: string },
  pose: Pose,
  layers: Layers,
): Piece {
  const piece = drawBody(hollow ? NEXT : FIRST, hue, pose, layers);
  if (label === undefined) return piece;
  drawLabel(
    piece.top,
    BLOCK_LABELS.cube,
    {
      x: hollow ? BESIDE_TAB.x : 0,
      "text-anchor": "middle",
      fill: onHue(hue),
      letters: Math.max(label.length, 3),
      face: BESIDE_TAB.face,
    },
    label,
  );
  return piece;
}

/** A conversation that stands on an edge, its tab in it (draw/seam.ts). */
export function drawStanding(hue: Hue, parent: Element): { node: SVGGElement; piece: Piece } {
  const node = draw("g", {}, parent);
  return { node, piece: drawBody(STANDING, hue, { x: 0, y: 0, side: SIDE }, layersIn(node)) };
}

/** Where something stands on a piece of a line, on the screen: the middle of its top once it rests in its place, even
    while it still falls there. */
export const topOf = (line: SVGSVGElement, place: number): DOMPoint =>
  new DOMPoint(place * STEP, -SIDE / 2).matrixTransform(line.getScreenCTM() ?? undefined);

/** Past the last side of a line: its tab, its edge. Over and under: its height with the edge. */
const LINE = { past: 30, height: 116 };
export const widthOf = (count: number) => STEP * (count - 1) + SIDE + LINE.past;
/** How many pieces of this side a line of this width shows whole, one at least. */
export const fitting = (width: number, side: number): number =>
  Math.max(1, Math.floor(((width * SIDE) / side - widthOf(1)) / STEP) + 1);

/** Pieces that fit, alone in their drawing: the drawing, and the pieces in their order. `before` conversations came
    before the first one that is drawn. */
export function drawLine(labels: readonly string[], side: number, before = 0) {
  const width = widthOf(labels.length);
  const drawing = draw("svg", {
    viewBox: `${-SIDE / 2} ${-SIDE / 2} ${width} ${LINE.height}`,
    width: (width * side) / SIDE,
    height: (LINE.height * side) / SIDE,
    "aria-hidden": "true",
  });
  const layers = layersIn(drawing);
  const pieces = labels.map((label, place) =>
    drawPiece(
      { hue: hueOf(before + place), hollow: place > 0, label },
      { x: place * STEP, y: 0, side: SIDE },
      layers,
    ),
  );
  return { drawing, pieces };
}

/** The work alone in its drawing, `side` pixels wide. */
export function workAlone(side: number): SVGSVGElement {
  const own = draw("svg", {
    viewBox: "-50 -50 105 112",
    width: side,
    "aria-hidden": "true",
    class: "work",
  });
  drawWork(50, own);
  return own;
}

/** The work, at rest on one of these pieces. */
export function workOn(pieces: Element, place: number, radius: number): SVGGElement {
  const { node } = drawWork(radius, pieces);
  node.setAttribute("transform", `translate(${place * STEP} ${-SIDE / 2 - radius - 1})`);
  return node;
}

/** The work: a ball, which goes from one conversation to the next. */
export function drawWork(
  radius: number,
  parent: Element,
): { node: SVGGElement; turn: SVGGElement } {
  const node = draw("g", {}, parent);
  draw(
    "circle",
    { cx: radius * 0.1, cy: radius * 0.24, r: radius, fill: ink("orange-edge") },
    node,
  );
  draw("circle", { r: radius, fill: ink("orange") }, node);
  const turn = draw("g", {}, node);
  const line = { fill: "none", "stroke-linecap": "round", "stroke-linejoin": "round" };
  draw(
    "path",
    {
      d: `M${-radius * 0.42} ${radius * 0.04}L${-radius * 0.1} ${radius * 0.36}L${radius * 0.44} ${-radius * 0.32}`,
      stroke: ink("on-cube"),
      "stroke-width": radius * 0.24,
      ...line,
    },
    turn,
  );
  draw(
    "path",
    {
      d: `M${-radius * 0.72} ${-radius * 0.12}A${radius * 0.73} ${radius * 0.73} 0 0 1 ${-radius * 0.12} ${-radius * 0.72}`,
      stroke: ink("orange-shine"),
      "stroke-width": radius * 0.15,
      ...line,
    },
    node,
  );
  return { node, turn };
}
