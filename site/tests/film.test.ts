import { describe, expect, test } from "bun:test";
import { join } from "node:path";
import { DEMO, demoFilm } from "../build/film.ts";
import { saidBy } from "../build/film-program.ts";
import { idAt } from "../demo.ts";
import { LEFT, OFFER, takenOver } from "../program.ts";
import { en } from "../text/en.ts";
import { ALT, FILM } from "../text/film.ts";

// The film at the top of the README is committed: it is what would be made now, and it tells its story.

const read = (file: string) => Bun.file(join(import.meta.dir, "../..", file)).text();
const film = await read(DEMO);
/** What a reader who asks for less movement sees: all but what the last frame has not. */
const still = film.replace(/<g class="moves f\d+ off">[\s\S]*?<\/g>/g, "");
/** The words of a picture, in the order one reads them. */
const wordsOf = (svg: string) =>
  [...svg.matchAll(/<text[^>]* x="([\d.]+)" y="([\d.]+)"[^>]*>([^<]*)<\/text>/g)]
    .map(([, x, y, word = ""]) => ({ x: Number(x), y: Number(y), word }))
    .sort((a, b) => a.y - b.y || a.x - b.x)
    .map(({ word }) => word)
    .join(" ")
    .replaceAll("&gt;", ">")
    .replaceAll("&apos;", "'");

describe("the film of the README", () => {
  test("is the one `bun run film` would write now", async () => {
    expect(await demoFilm()).toBe(film);
  });

  test("is small, lasts 15 to 20 seconds and loads nothing", () => {
    expect(Buffer.byteLength(film)).toBeLessThan(30_000);
    const length = Number(/--length:(\d+)ms/.exec(film)?.[1]);
    expect(length).toBeGreaterThan(15_000);
    expect(length).toBeLessThan(20_000);
    expect(film).not.toMatch(/<script|<foreignObject|<image|href=|url\(|@import/);
  });

  test("ends, still, on where the work stopped, on its takeover and on its end", () => {
    const inOrder = [
      `> ${en.how.ask}`,
      en.how.ends.close.text,
      `${LEFT} ${OFFER}`,
      `> ${en.how.go}`,
      `ligamen read ${idAt(0)}`,
      FILM.check,
      `ligamen take ${idAt(0)}`,
      takenOver(idAt(0)),
      en.how.finished,
    ];
    const shown = wordsOf(still);
    const places = inOrder.map((words) => shown.indexOf(words));
    expect(places).not.toContain(-1);
    expect(places).toEqual([...places].sort((a, b) => a - b));
  });

  test("tells a work that the closed window cut, and that no process holds", () => {
    const { read } = saidBy(idAt(0), idAt(1), en.how.ask, en.how.go);
    expect(read.output).toStartWith("state: asked\nstill open: no\n");
  });

  test("shows the person nothing that only the agent is told", () => {
    expect(wordsOf(film)).not.toContain("skill");
  });

  // Each alt text has its home in text/film.ts, which the README must hold as written: that the French one says what
  // the English one says is for whoever writes it, no program reads it.
  test.each([
    ["README.md", ALT.en],
    ["README.fr.md", ALT.fr],
  ])("is shown by %s, with its text", async (readme, alt) => {
    const shown = `<img src="${DEMO}" width="600" alt="${alt}">`;
    expect(await read(readme)).toContain(shown);
  });
});
