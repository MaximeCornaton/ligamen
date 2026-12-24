import { describe, expect, test } from "bun:test";
import { join } from "node:path";
import { allPages, IMAGE, pageIn } from "../build/head.ts";
import { DEFAULT_LANGUAGE, WORDS } from "../text/words.ts";

/** What a page of results shows before it cuts, in letters. */
const SEEN = { title: 60, description: 160 };
const read = (path: string) => Bun.file(join(import.meta.dir, "..", path));

test("each address carries the words of its language, for who runs nothing", async () => {
  const shell = await read("index.html").text();
  const pages = allPages().map(({ kind, language }) => ({
    ...pageIn(shell, kind, language),
    words: WORDS[language || DEFAULT_LANGUAGE],
  }));
  expect(pages.map(({ file }) => file)).toEqual(["index.html", "en/index.html", "fr/index.html"]);
  for (const { html, words } of pages) {
    expect(html).toContain(`<html lang="${words.language}">`);
    expect(html).toContain(`<title>${words.meta.title}</title>`);
    expect(html).toContain(`<meta name="description" content="${words.meta.description}">`);
  }
});

describe.each(Object.values(WORDS))("a page of results, in $language", ({ meta }) => {
  test.each(["title", "description"] as const)("shows the %s whole", (part) => {
    expect(meta[part].length).toBeLessThanOrEqual(SEEN[part]);
  });
});

test("the card of a shared link has the size that is said", async () => {
  // The width and the height of a PNG are at its bytes 16 and 20.
  const header = new DataView(await read(IMAGE.file).slice(0, 24).arrayBuffer());
  expect([header.getUint32(16), header.getUint32(20)]).toEqual([IMAGE.width, IMAGE.height]);
});
