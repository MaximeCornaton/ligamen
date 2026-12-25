import { afterAll, beforeAll, describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import * as addresses from "../addresses.ts";
import { build } from "../build.ts";

const PAGES = ["index.html", "en/index.html", "fr/index.html"];
const FILES = `${addresses.SOURCE}/blob/main/`;
const repository = join(import.meta.dir, "../..");

describe("what is published", () => {
  let out = "";
  beforeAll(async () => {
    out = mkdtempSync(join(tmpdir(), "ligamen-site-"));
    await build(out);
  });
  afterAll(() => rmSync(out, { recursive: true, force: true }));

  test.each(PAGES)("%s leads only to files that are there", async (page) => {
    const html = await Bun.file(join(out, page)).text();
    const links = [...html.matchAll(/(?:href|src)="(\.[^"#]*)"/g)].map(([, link = ""]) => link);
    expect(links.length).toBeGreaterThan(3);
    for (const link of links)
      expect([link, existsSync(join(out, dirname(page), link))]).toEqual([link, true]);
  });
  test.each(PAGES)("%s says what matters to who runs nothing", async (page) => {
    const html = await Bun.file(join(out, page)).text();
    expect(html).toMatch(/<noscript><h1>.+<pre>claude plugin marketplace add /);
  });
  test("every address of the head and of the map is one of its pages, or a file of it", async () => {
    for (const file of [...PAGES, "sitemap.xml"]) {
      const text = await Bun.file(join(out, file)).text();
      const paths = text.split(addresses.SITE).slice(1);
      expect(paths.length).toBeGreaterThan(3);
      for (const rest of paths)
        expect(existsSync(join(out, rest.split(/["<]/)[0] ?? ""))).toBe(true);
    }
  });
});

test("the README leads to the address where the page is served", async () => {
  expect(await Bun.file(join(repository, "README.md")).text()).toContain(`"${addresses.SITE}"`);
});

test("each file of the repository that the page leads to is there", () => {
  const files = Object.values(addresses).filter((address) => address.startsWith(FILES));
  expect(files.length).toBeGreaterThan(3);
  for (const file of files)
    expect([file, existsSync(join(repository, file.slice(FILES.length)))]).toEqual([file, true]);
});
