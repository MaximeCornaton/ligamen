import { describe, expect, test } from "bun:test";
import { BEHIND, momentAt, OPENS_AT, RESTS_AT, TOUCHES } from "../sections/moment.ts";

const FRAME = 1000 / 60;
/** Long enough to see the work go over more than once. */
const WATCHED = 12_000;
/** In places along the line, and in the units of the drawing: more than this in one frame is a jump cut. */
const LEAPS = { along: 0.12, high: 26 };

const frames = Array.from({ length: Math.ceil((TOUCHES + WATCHED - OPENS_AT) / FRAME) }, (_, at) =>
  momentAt(OPENS_AT + at * FRAME),
);

describe("the scene of the first screen", () => {
  test("opens on nothing, and ends its opening with the line whole", () => {
    const first = momentAt(OPENS_AT);
    const whole = momentAt(TOUCHES);
    for (let each = 0; each <= BEHIND; each++) {
      expect(first.piece(each).grown).toBe(0);
      expect(whole.piece(each)).toEqual({ away: 0, grown: 1, runs: each === BEHIND });
    }
    expect(whole.work.high).toBeCloseTo(0);
  });
  test("never cuts: the eye and the work go on from one frame to the next, the opening included", () => {
    frames.slice(1).forEach((now, before) => {
      const last = frames[before] ?? now;
      expect(Math.abs(now.eye - last.eye)).toBeLessThan(LEAPS.along);
      expect(Math.abs(now.work.at - last.work.at)).toBeLessThan(LEAPS.along);
      expect(Math.abs(now.work.high - last.work.high)).toBeLessThan(LEAPS.high);
    });
  });
  test("one conversation at most is at work beside the one that comes", () => {
    for (const { place, piece } of frames) {
      const working = [place - 2, place - 1, place].filter((each) => piece(each).runs);
      expect(working.length).toBeLessThanOrEqual(1);
    }
  });
  test("the work goes to the next conversation only once that one has fitted", () => {
    for (const { place, work, piece } of frames)
      if (work.at > place) expect(piece(place + 1).away).toBeCloseTo(0);
    expect(frames.at(-1)?.place).toBeGreaterThan(BEHIND + 1);
  });
  test("rests with the work in its place", () => {
    expect(momentAt(RESTS_AT)).toMatchObject({ place: BEHIND, work: { high: 0 } });
  });
});
