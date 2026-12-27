import { describe, expect, test } from "bun:test";
import { join } from "node:path";
import { IMAGE, textOf } from "../build/head.ts";
import { textPageOf } from "../build/texts.ts";
import { PAGES } from "../pages.ts";

/** What a page of results shows before it cuts, in letters. */
const SEEN = { title: 60, description: 160 };

const written = PAGES.names.flatMap((kind) =>
  PAGES.languagesFor(kind).map((language) => [kind, language] as const),
);

describe.each(written)("a page of results, on %s in %s", (kind, language) => {
  test.each(["title", "description"] as const)("shows the %s whole", (part) => {
    const said = textOf(kind, language)[part];
    expect(said).not.toBe("");
    expect(said.length).toBeLessThanOrEqual(SEEN[part]);
  });
  test("names Ligamen in its title, once", () => {
    expect(textOf(kind, language).title.match(/Ligamen/g)).toHaveLength(1);
  });
});

test("no two pages have the same words", () => {
  const said = written.flatMap(([kind, language]) =>
    Object.values(textOf(kind, language)).slice(0, 2),
  );
  expect(new Set(said).size).toBe(said.length);
});

test("each page of text is there in each language, and the home page is none of them", () => {
  for (const [kind, language] of written)
    expect([kind, language, textPageOf(kind, language) === undefined]).toEqual([
      kind,
      language,
      kind === "home",
    ]);
});

test("the card of a shared link has the size that is said", async () => {
  // The width and the height of a PNG are at its bytes 16 and 20.
  const card = Bun.file(join(import.meta.dir, "..", IMAGE.file));
  const header = new DataView(await card.slice(0, 24).arrayBuffer());
  expect([header.getUint32(16), header.getUint32(20)]).toEqual([IMAGE.width, IMAGE.height]);
});
