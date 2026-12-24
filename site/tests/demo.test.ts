import { describe, expect, test } from "bun:test";
import * as demo from "../demo.ts";

const [first, second] = [demo.idAt(0), demo.idAt(1)];

describe("the demo", () => {
  const stopped = demo.stop(demo.work(demo.begin()), "pause");
  const told = demo.open(stopped);
  const taken = demo.take(told);

  test("the last answer is kept while the work goes on", () => {
    expect(demo.kept(demo.begin())).toEqual({ answer: 0, end: undefined });
    expect(demo.kept(demo.work(demo.begin()))).toEqual({ answer: 1, end: undefined });
  });
  test("what stopped is kept with how it stopped, until the work is taken over", () => {
    const cut = demo.stop(demo.begin(), "limit");
    expect(demo.kept(cut)?.end).toBe("limit");
    expect(demo.kept(demo.open(cut))?.end).toBe("limit");
    expect(demo.kept(demo.take(demo.open(cut)))?.end).toBeUndefined();
  });
  test("the note of a pause stays with the work that was taken over", () => {
    expect([stopped, told, taken].map((talks) => demo.kept(talks)?.end)).toEqual([
      "pause",
      "pause",
      "pause",
    ]);
  });
  test("each step is done once, by the conversation that had the work, and nothing is kept at the end", () => {
    let talks = taken;
    for (let step = 0; step < demo.STEPS * 2; step++) talks = demo.work(talks);
    expect(demo.done(talks)).toEqual([first, first, ...Array(demo.STEPS - 2).fill(second)]);
    expect(demo.current(talks).state).toBe("finished");
    expect(demo.kept(talks)).toBeUndefined();
  });
  test("an act out of its moment changes nothing", () => {
    for (const act of [demo.take, demo.open]) expect(act(demo.begin())).toEqual(demo.begin());
    expect(demo.work(stopped)).toBe(stopped);
    expect(demo.stop(stopped, "limit")).toBe(stopped);
  });
  test("left alone, it goes through each moment to the end, then begins again", () => {
    const seen: demo.Talks[] = [demo.begin()];
    const last = () => seen[seen.length - 1] ?? [];
    while (demo.current(last()).state !== "finished" && seen.length < 100)
      seen.push(demo.play(last()));
    expect(demo.current(last()).state).toBe("finished");
    const stops = last()
      .map(({ state }) => state)
      .filter(demo.isStop);
    expect(stops).toEqual(["limit", "close"]);
    expect([...new Set(seen.map(demo.moment))].sort()).toEqual([0, 1, 2, 3]);
    expect(demo.play(last())).toEqual(demo.begin());
  });
});
