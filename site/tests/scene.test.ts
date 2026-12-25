import { afterEach, beforeEach, describe, expect, spyOn, test } from "bun:test";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { OPENS_AT, TOUCHES } from "../sections/moment.ts";
import { drawScene } from "../sections/scene.ts";

const FRAME = 1000 / 60;
/** A screen this slow draws a few frames of the opening, each longer than what one frame is let to count. */
const SLOW_FRAME = 200;
const OPENING = TOUCHES - OPENS_AT;

/** The clock and the frames are in the test's hands, and what is watched is on the screen. */
let now = 0;
let asked: FrameRequestCallback | undefined;
let clock: { mockRestore: () => void };

beforeEach(() => {
  GlobalRegistrator.register();
  now = 0;
  asked = undefined;
  clock = spyOn(performance, "now").mockImplementation(() => now);
  Object.assign(globalThis, {
    requestAnimationFrame: (frame: FrameRequestCallback) => {
      asked = frame;
      return 1;
    },
    IntersectionObserver: class {
      #told: (entries: { isIntersecting: boolean }[]) => void;
      constructor(told: (entries: { isIntersecting: boolean }[]) => void) {
        this.#told = told;
      }
      observe() {
        this.#told([{ isIntersecting: true }]);
      }
      disconnect() {}
    },
  });
});
afterEach(async () => {
  clock.mockRestore();
  await GlobalRegistrator.unregister();
});

/** Lets `ms` go by, with a frame drawn every `frame`. */
function elapse(ms: number, frame: number): void {
  for (const end = now + ms; now < end; ) {
    now = Math.min(end, now + frame);
    const due = asked;
    asked = undefined;
    due?.(now);
  }
}
/** A scene of its own, and what it shows. */
function sceneOf() {
  const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  const { arrival, button } = drawScene(svg);
  const life = new AbortController();
  return {
    shown: () => svg.innerHTML,
    button,
    /** The opening starts; its end is the test's to call. */
    open: () => void arrival.play(life.signal).catch(() => {}),
    end: () => {
      life.abort();
      arrival.end();
    },
  };
}
/** What an opening shows after `ms`, with a frame every `frame`. */
function openingAfter(ms: number, frame: number): string {
  const scene = sceneOf();
  scene.open();
  elapse(ms, frame);
  const shown = scene.shown();
  scene.end();
  return shown;
}

describe("the opening of the scene", () => {
  test.each([0.3, 0.6, 0.9])(
    "is where the clock is at %d of it, however few frames are drawn",
    (part) => {
      const smooth = openingAfter(OPENING * part, FRAME);
      expect(openingAfter(OPENING * part, SLOW_FRAME)).toBe(smooth);
      expect(smooth).not.toBe(openingAfter(0, FRAME));
    },
  );

  test("has nothing left to jump over when it ends", () => {
    const scene = sceneOf();
    scene.open();
    elapse(OPENING, SLOW_FRAME);
    const last = scene.shown();
    scene.end();
    expect(scene.shown()).toBe(last);
  });

  test("shows the line whole, and leaves it there, once the reader stops it", () => {
    const scene = sceneOf();
    const atRest = scene.shown();
    scene.open();
    elapse(OPENING / 2, FRAME);
    expect(scene.shown()).not.toBe(atRest);
    scene.button.click();
    elapse(FRAME, FRAME);
    expect(scene.shown()).toBe(atRest);
    elapse(OPENING, FRAME);
    scene.end();
    expect(scene.shown()).toBe(atRest);
  });
});

test("the scene goes on by itself, and stands still while the reader stops it", () => {
  const scene = sceneOf();
  const start = scene.shown();
  scene.button.click();
  elapse(TOUCHES, FRAME);
  expect(scene.shown()).toBe(start);
  scene.button.click();
  elapse(TOUCHES, FRAME);
  expect(scene.shown()).not.toBe(start);
});

test("a piece of the scene comes in by its size, and is never seen through", () => {
  const scene = sceneOf();
  scene.open();
  const sizes = new Set<string>();
  while (now < OPENING + 2 * TOUCHES) {
    elapse(FRAME, FRAME);
    expect(scene.shown()).not.toContain("opacity");
    for (const [size] of scene.shown().matchAll(/scale\([^)]+\)/g)) sizes.add(size);
  }
  expect(sizes.size).toBeGreaterThan(10);
  scene.end();
});
