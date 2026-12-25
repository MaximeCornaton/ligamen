import { describe, expect, test } from "bun:test";
import { SIDE } from "menisk/site/kit/block.ts";
import { fitting, STEP, widthOf } from "../draw/piece.ts";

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
