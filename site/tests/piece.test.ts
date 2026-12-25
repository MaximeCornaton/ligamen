import { describe, expect, test } from "bun:test";
import { SIDE } from "menisk/site/kit/block.ts";
import { fitting, hueOf, STEP, widthOf } from "../draw/piece.ts";

describe("the pieces that a width shows whole", () => {
  test.each([1, 2, 5])("%i stand in the width they take, and not in a pixel less", (count) => {
    const side = SIDE / 2;
    const width = widthOf(count) / 2;
    expect(fitting(width, side)).toBe(count);
    expect(fitting(width - 1, side)).toBe(Math.max(1, count - 1));
    expect(fitting(width + STEP / 2 - 1, side)).toBe(count);
  });
  test("one is always shown", () => expect(fitting(0, SIDE)).toBe(1));
});

// Orange is the work's: on a conversation, it would no longer be found at a glance. Yellow turns brown at night.
test("no conversation wears the hue of the work, and two that touch never share one", () => {
  const places = Array.from({ length: 12 }, (_, place) => place);
  for (const place of places) {
    expect(["orange", "yellow"]).not.toContain(hueOf(place));
    expect(hueOf(place)).not.toBe(hueOf(place + 1));
  }
});
