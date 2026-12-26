import { afterAll, beforeAll, describe, expect, test } from "bun:test";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { SIDE } from "menisk/site/kit/block.ts";
import { ink } from "menisk/site/kit/svg.ts";
import { drawLine, fitting, hueOf, STEP, widthOf } from "../draw/piece.ts";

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

describe("a line of pieces", () => {
  beforeAll(() => GlobalRegistrator.register());
  afterAll(() => GlobalRegistrator.unregister());

  // The depth of a piece drawn over the face of the next one cuts the tab that fits there.
  test("has every edge under every face, and each piece over the one before it", () => {
    const { drawing } = drawLine(["1", "2", "3"], SIDE);
    const names = [...drawing.querySelectorAll(".edge, .face")].map((one) =>
      one.getAttribute("class"),
    );
    expect(names.lastIndexOf("edge")).toBeLessThan(names.indexOf("face"));
    expect([...drawing.querySelectorAll("text")].map((one) => one.textContent)).toEqual([
      "1",
      "2",
      "3",
    ]);
  });
  test("what is asked of a piece is done to its edge and to its face", () => {
    const { drawing, pieces } = drawLine(["1", "2"], SIDE);
    pieces[1]?.set({ transform: "translate(7 0)" });
    pieces[1]?.live(false);
    const both = [...drawing.children].map((layer) => layer.lastElementChild);
    expect(both).toHaveLength(2);
    for (const [at, one] of both.entries()) {
      expect(one?.getAttribute("transform")).toBe("translate(7 0)");
      expect(one?.getAttribute("class")).toBe("piece stopped");
      expect(one?.getAttribute("style")).toContain(`--piece-edge: ${ink(`${hueOf(1)}-edge`)}`);
      expect(one?.firstElementChild === pieces[1]?.bodies[at]).toBe(true);
    }
  });
  test("a piece that stops is pale, its edge with it, and one that is gone leaves nothing", () => {
    const { drawing, pieces } = drawLine(["1", "2"], SIDE);
    pieces[0]?.live(false);
    expect(drawing.querySelectorAll(".stopped")).toHaveLength(2);
    pieces[0]?.remove();
    expect(drawing.querySelectorAll(".piece")).toHaveLength(2);
  });
});
