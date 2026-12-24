import { expect, test } from "bun:test";
import { join } from "node:path";
import { Glob } from "bun";

const site = join(import.meta.dir, "..");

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
  expect(found).toEqual([]);
});
