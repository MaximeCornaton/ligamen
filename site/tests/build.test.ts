import { afterAll, beforeAll, describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, join } from "node:path";
import { Glob } from "bun";
import { AUTHOR } from "menisk/site/kit/author.ts";
import { shownAgain } from "menisk/site/kit/css.ts";
import { FONT_LICENCES } from "menisk/site/kit/fonts.ts";
import * as addresses from "../addresses.ts";
import { textOf } from "../build/head.ts";
import { build } from "../build.ts";
import { INSTALL } from "../program.ts";
import { WORDS } from "../text/words.ts";

/** Each file that is served, what it is and the language it speaks. */
const SERVED = [
  ["index.html", "home", "en"],
  ["en/index.html", "home", "en"],
  ["fr/index.html", "home", "fr"],
  ["docs/index.html", "docs", "en"],
  ["docs/architecture/index.html", "architecture", "en"],
  ["legal/index.html", "legal", "en"],
] as const;
const PAGES = SERVED.map(([file]) => file);
const HOMES = SERVED.filter(([, kind]) => kind === "home").map(([file]) => file);
const TEXTS = PAGES.filter((file) => !HOMES.includes(file));
const FILES = addresses.fileAt("");
/** Links that are followed by a reader or read by a crawler: a browser asks nothing of them. */
const FOLLOWED =
  /<a [^>]*>|<meta [^>]*>|<link [^>]*rel="(?:canonical|alternate)"[^>]*>|<script type="application\/ld\+json">.*?<\/script>/gs;
/** Addresses in a program, a page or a stylesheet that ask nothing: the name of SVG, and where the links of the site
    lead, each with what stands under it. A program puts the address of the repository together as it runs, so it holds
    that one with its path still to come. */
const PUT_TOGETHER = `${new URL(addresses.SOURCE).origin}/\${`;
const KNOWN = ["http://www.w3.org/2000/svg", addresses.SOURCE, addresses.MENISK, AUTHOR.url];
const known = (address: string) =>
  address.startsWith(PUT_TOGETHER) ||
  KNOWN.some((one) => address === one || address.startsWith(one.endsWith("/") ? one : `${one}/`));
/** The folder the site is served in: a link written whole starts with it. */
const BASE = new URL(addresses.SITE).pathname;
const TOLD = /document\.cookie|sendBeacon/;
const repository = join(import.meta.dir, "../..");

/** The text of each element of `html` that `selector` matches, as written, read by a parser. */
function textsOf(html: string, selector: string): string[] {
  const texts: string[] = [];
  new HTMLRewriter()
    .on(selector, {
      element() {
        texts.push("");
      },
      text({ text }) {
        texts.push(texts.pop() + text);
      },
    })
    .transform(html);
  return texts;
}

describe("what is published", () => {
  let out = "";
  const read = (file: string) => Bun.file(join(out, file)).text();
  beforeAll(async () => {
    out = mkdtempSync(join(tmpdir(), "ligamen-site-"));
    await build(out);
  });
  afterAll(() => rmSync(out, { recursive: true, force: true }));

  test.each(PAGES)("%s leads only to files that are there", async (page) => {
    const html = await read(page);
    const found = [...html.matchAll(/(?:href|src)="([^":]*)"/g)].map(([, link = ""]) => link);
    expect(found.length).toBeGreaterThan(3);
    for (const link of found) {
      const [path = "", id] = link.split("#");
      const whole = path.startsWith("/");
      if (whole) expect([link, path.startsWith(BASE)]).toEqual([link, true]);
      const way = whole ? path.slice(BASE.length) || "./" : path || basename(page);
      const file = way.endsWith("/") ? `${way}index.html` : way;
      const there = join(whole ? "." : dirname(page), file);
      expect([link, existsSync(join(out, there))]).toEqual([link, true]);
      if (id) expect([link, (await read(there)).includes(` id="${id}"`)]).toEqual([link, true]);
    }
  });
  test("every page is there, and no other", () => {
    const files = [...new Glob("**/*.html").scanSync(out)];
    expect(files.toSorted()).toEqual(PAGES.toSorted());
  });
  test.each(SERVED)(
    "%s carries the words of %s in %s, for who runs nothing",
    async (file, kind, language) => {
      const html = await read(file);
      const { title, description } = textOf(kind, language);
      expect(html).toContain(`<html lang="${language}">`);
      expect(html).toContain(`<title>${Bun.escapeHTML(title)}</title>`);
      expect(html).toContain(`<meta name="description" content="${Bun.escapeHTML(description)}">`);
    },
  );
  test.each(HOMES)("%s holds its words: each heading once, and how to install", async (page) => {
    const html = await read(page);
    const words = WORDS[page.startsWith("fr/") ? "fr" : "en"];
    const plain = (text: string) => Bun.escapeHTML(text.replaceAll("*", "").replaceAll("\n", " "));
    expect(textsOf(html, "h1").map((text) => text.replace(/\s+/g, " "))).toEqual([
      plain(words.hero.title),
    ]);
    const { how, kept, where, install } = words;
    expect(textsOf(html, "h2")).toEqual(
      [how, kept, where, install].map(({ title }) => plain(title)),
    );
    // A command may hold breaks between its words.
    const commands = textsOf(html, "code").join("\n");
    for (const line of INSTALL) expect(commands).toContain(line);
    expect(html).not.toContain("<noscript");
    expect(html).toContain(`>${AUTHOR.name}</a>`);
  });
  test("what is hidden with no script is not shown again by another rule", async () => {
    const kit = dirname(Bun.resolveSync("menisk/site/kit/base.css", import.meta.dir));
    const found = [join(import.meta.dir, ".."), kit].flatMap((folder) =>
      [...new Glob("*.css").scanSync(folder)].map((name) => join(folder, name)),
    );
    expect(found.length).toBeGreaterThan(5);
    const sheets = found.map(async (name) => ({ name, source: await Bun.file(name).text() }));
    expect(shownAgain(await Promise.all(sheets))).toEqual([]);
  });
  test("the legal page names the author as the publisher", async () => {
    expect(await read("legal/index.html")).toContain(`<strong>Publisher.</strong> ${AUTHOR.name},`);
  });
  test.each(TEXTS)("%s holds its whole text, one title, and leads home", async (page) => {
    const html = await read(page);
    expect(html.match(/<h1/g)).toHaveLength(1);
    expect(html.match(/<section class="part prose" id="[^"]+"><h2>/g)?.length).toBeGreaterThan(2);
    expect(html).not.toContain("%%");
    expect(html).toMatch(/<nav id="docs-rail" aria-label="[^"]+">/);
    const home = "../".repeat(page.split("/").length - 1);
    expect(html).toContain(`data-home="${home}"`);
    expect(html).toContain(`<a class="brand" href="${home}">`);
  });
  test("each page has its own styles, and those of what it draws", async () => {
    for (const [page, own] of [
      ["index.html", "#scene"],
      ["legal/index.html", "#docs-band"],
    ] as const) {
      const [, sheet = ""] =
        (await read(page)).match(/<link rel="stylesheet"[^>]* href="([^"]+)"/) ?? [];
      const css = await read(join(dirname(page), sheet));
      for (const name of [own, ".seam", ".piece"])
        expect([page, css.includes(name)]).toEqual([page, true]);
    }
  });
  test("the licence of each font goes with it, and the legal page leads there", async () => {
    const legal = await read("legal/index.html");
    for (const name of Object.values(FONT_LICENCES)) {
      expect(await read(name)).toContain("SIL OPEN FONT LICENSE");
      expect(legal).toContain(`href="${addresses.SITE}${name}"`);
    }
  });
  test("the guide and the architecture lead to each other, and say which one is read", async () => {
    const ways = async (page: string) =>
      [...(await read(page)).matchAll(/<nav id="docs-switch"[^>]*>(.*?)<\/nav>/gs)][0]?.[1];
    const [guide, made, legal] = await Promise.all(TEXTS.map(ways));
    const current = ' aria-current="page"';
    expect(guide).toBe(
      `<a href="../docs/"${current}>Guide</a><a href="../docs/architecture/">Architecture</a>`,
    );
    expect(made).toBe(
      `<a href="../../docs/">Guide</a><a href="../../docs/architecture/"${current}>Architecture</a>`,
    );
    expect(legal).toBe("");
  });
  test("it asks nothing of another server, and tells none of its reader", async () => {
    const files = [...new Glob("**/*.{html,css,js}").scanSync(out)];
    expect(files.length).toBeGreaterThan(PAGES.length + 2);
    for (const file of files) {
      const text = (await read(file)).replace(FOLLOWED, "");
      const asked = [...text.matchAll(/(?:https?:)?\/\/[a-z0-9-]+\.[^\s"'`)<]+/g)]
        .map(([address]) => address)
        .filter((address) => !known(address));
      expect([file, asked, TOLD.test(text)]).toEqual([file, [], false]);
    }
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
  const files = Object.values(addresses)
    .filter((address) => typeof address === "string")
    .filter((address) => address.startsWith(FILES));
  expect(files.length).toBeGreaterThan(1);
  for (const file of files)
    expect([file, existsSync(join(repository, file.slice(FILES.length)))]).toEqual([file, true]);
});
