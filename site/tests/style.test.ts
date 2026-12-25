import { expect, test } from "bun:test";
import { join } from "node:path";
import { Glob } from "bun";
import { stuckHovers } from "menisk/site/kit/css.ts";
import { TONES } from "../sections/tone.ts";

const site = join(import.meta.dir, "..");
/** Words that a browser takes for a colour, and that name none. */
const OF_NO_HUE = ["transparent", "currentColor"];

test("a colour is written in theme.css and nowhere else", async () => {
  const files = [...new Glob("**/*.{css,ts}").scanSync(site)].filter(
    (file) => file !== "theme.css" && !/^(node_modules|dist|tests)\//.test(file),
  );
  expect(files.length).toBeGreaterThan(10);
  const found = [];
  for (const file of files) {
    // #000 is no colour in a mask: it is what stays seen.
    const text = (await Bun.file(join(site, file)).text()).replace(/mask-image:[^;]*;/g, "");
    for (const [colour] of text.matchAll(
      /#[0-9a-f]{3,8}\b(?=[\s;,)"'])|\brgba?\(|\b(?:hsla?|hwb|(?:ok)?(?:lab|lch)|color)\(/gi,
    ))
      found.push(`${file}: ${colour}`);
  }
  for (const file of files.filter((each) => each.endsWith(".css"))) {
    const text = await Bun.file(join(site, file)).text();
    for (const [, value = ""] of text.replace(/\/\*.*?\*\//gs, "").matchAll(/:([^;{}]+);/g))
      for (const [word] of value.matchAll(/(?<![\w-])[a-z]+(?![\w(-])/gi))
        if (!OF_NO_HUE.includes(word) && Bun.color(word, "css")) found.push(`${file}: ${word}`);
  }
  expect(found).toEqual([]);
});

test("nothing keeps answering a finger that is gone", async () => {
  const files = [...new Glob("*.css").scanSync(site)];
  expect(files.length).toBeGreaterThan(3);
  for (const file of files)
    expect([file, stuckHovers(await Bun.file(join(site, file)).text())]).toEqual([file, []]);
});

test("what a finger aims at has one side, and the bar keeps it without its button", async () => {
  const css = await Bun.file(join(site, "page.css")).text();
  expect(css.match(/\b44px\b/g)).toHaveLength(1);
  expect(css).toMatch(/\.talk \.bar \{[^}]*grid-template-rows: var\(--target\);/);
});

test("the demo is as high with one button as with four, where its window is narrow", async () => {
  const css = await Bun.file(join(site, "page.css")).text();
  expect(css).toMatch(/\.talk \{[^}]*container-type: inline-size;/);
  const narrow = css.match(/@container \([^)]*\) \{(.*?)\n\}/s)?.[1] ?? "";
  expect(narrow).toMatch(/\.acts \{[^}]*grid-template: repeat\(2, var\(--target\)\) /);
  expect(css).not.toMatch(/\.acts \{[^}]*flex-wrap/);
});

test("a tab says it is the current one by the line that aiming at it draws, never by a second line", async () => {
  const css = await Bun.file(join(site, "reading.css")).text();
  const current = css.match(/#docs-switch a\[aria-current\] \{([^}]*)\}/)?.[1] ?? "";
  expect(current).toContain("background-size:");
  expect(current).not.toMatch(/box-shadow|border|text-decoration|outline/);
});

test("each thing a part tells of has its colour, and no two the same", async () => {
  const css = await Bun.file(join(site, "page.css")).text();
  const hues = TONES.map(
    (tone) => css.match(new RegExp(`^\\.${tone} \\{\\s*--tone: (var\\([^)]+\\));`, "m"))?.[1],
  );
  expect(hues).not.toContain(undefined);
  expect(new Set(hues).size).toBe(TONES.length);
});

test("the last piece of the demo comes in by its size, edge and face together", async () => {
  const css = await Bun.file(join(site, "page.css")).text();
  expect(css).toMatch(/\n {2}\.chain \.piece:last-child > \.body \{\s*animation: fits /);
  const [, way = ""] = css.match(/@keyframes fits \{(.*?)\n\}/s) ?? [];
  expect(way).toContain("scale: 0;");
  expect(way).not.toContain("opacity");
});

test("nothing of the page goes from a place to another for who asked for less movement", async () => {
  const css = await Bun.file(join(site, "page.css")).text();
  const moving = /@media \(prefers-reduced-motion: no-preference\) \{.*?\n\}/s;
  const moves = /^ *(?:animation: |transition: .*\btranslate\b)/gm;
  expect(css.match(moving)?.[0].match(moves)?.length).toBeGreaterThan(2);
  expect(css.replace(moving, "").match(moves)).toBeNull();
});
