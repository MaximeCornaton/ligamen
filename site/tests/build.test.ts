import { afterAll, beforeAll, describe, expect, test } from "bun:test";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, join } from "node:path";
import { $, Glob } from "bun";
import { controlsOf } from "menisk/site/kit/build/controls.ts";
import { textsOf } from "menisk/site/kit/build/elements.ts";
import { picturesIn, shownOnGitHub } from "menisk/site/kit/build/markdown.ts";
import { scriptOf } from "menisk/site/kit/build/written.ts";
import { rulesOf, selectorsOf } from "menisk/site/kit/css.ts";
import { FONT_LICENCES } from "menisk/site/kit/fonts.ts";
import { SCRIPT_STATE, type ScriptState } from "menisk/site/kit/script.ts";
import * as addresses from "../addresses.ts";
import { written } from "../build/drawn.ts";
import { textOf } from "../build/head.ts";
import { PUBLISHED } from "../build/pages.ts";
import { build } from "../build.ts";
import { INSTALL } from "../program.ts";
import { WORDS } from "../text/words.ts";

/** Each file that is served, what it is and the language it speaks. */
const SERVED = [
  ["index.html", "home", "en"],
  ["en/index.html", "home", "en"],
  ["fr/index.html", "home", "fr"],
  ["docs/index.html", "docs", "en"],
  ["en/docs/index.html", "docs", "en"],
  ["fr/docs/index.html", "docs", "fr"],
  ["docs/recover/index.html", "recover", "en"],
  ["en/docs/recover/index.html", "recover", "en"],
  ["fr/docs/recover/index.html", "recover", "fr"],
  ["docs/architecture/index.html", "architecture", "en"],
  ["en/docs/architecture/index.html", "architecture", "en"],
  ["fr/docs/architecture/index.html", "architecture", "fr"],
  ["legal/index.html", "legal", "en"],
  ["en/legal/index.html", "legal", "en"],
  ["fr/legal/index.html", "legal", "fr"],
] as const;
const PAGES = SERVED.map(([file]) => file);
const HOMES = SERVED.filter(([, kind]) => kind === "home");
const TEXTS = SERVED.filter(([, kind]) => kind !== "home").map(([file]) => file);
const FILES = addresses.fileAt("");
/** Links that are followed by a reader or read by a crawler: a browser asks nothing of them. */
const FOLLOWED =
  /<a [^>]*>|<meta [^>]*>|<link [^>]*rel="(?:canonical|alternate)"[^>]*>|<script type="application\/ld\+json">.*?<\/script>/gs;
/** Addresses in a program, a page or a stylesheet that ask nothing: the name of SVG, and where the links of the site
    lead, each with what stands under it. A program puts the address of the repository together as it runs, so it holds
    that one with its path still to come. */
const PUT_TOGETHER = `${new URL(addresses.SOURCE).origin}/\${`;
const KNOWN = [
  "http://www.w3.org/2000/svg",
  addresses.SOURCE,
  addresses.MENISK,
  addresses.AUTHOR.url,
];
const known = (address: string) =>
  address.startsWith(PUT_TOGETHER) ||
  KNOWN.some((one) => address === one || address.startsWith(one.endsWith("/") ? one : `${one}/`));
/** The folder the site is served in: a link written whole starts with it. */
const BASE = new URL(addresses.SITE).pathname;
const TOLD = /document\.cookie|sendBeacon/;
const repository = join(import.meta.dir, "../..");

describe("what is published", () => {
  let out = "";
  const read = (file: string) => Bun.file(join(out, file)).text();
  /** The stylesheet that a page asks for. */
  const sheetOf = async (page: string) => {
    const [, sheet = ""] =
      (await read(page)).match(/<link rel="stylesheet"[^>]* href="([^"]+)"/) ?? [];
    return read(join(dirname(page), sheet));
  };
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
  test.each(HOMES)(
    "%s holds its words: each heading once, and how to install",
    async (page, _kind, language) => {
      const html = await read(page);
      const words = WORDS[language];
      const plain = (text: string) =>
        Bun.escapeHTML(text.replaceAll("*", "").replaceAll("\n", " "));
      expect(textsOf(html, "h1").map((text) => text.replace(/\s+/g, " "))).toEqual([
        plain(words.hero.title),
      ]);
      const { how, kept, where, install } = words;
      expect(textsOf(html, "h2")).toEqual(
        [how, kept, where, install].map(({ title }) => plain(title)),
      );
      // The drawing of the first screen is there too, with its line of conversations.
      expect(textsOf(html, "#scene .piece").length).toBeGreaterThan(2);
      // A command may hold breaks between its words.
      const commands = textsOf(html, "code").join("\n");
      for (const line of INSTALL) expect(commands).toContain(line);
      expect(html).toContain(`>${addresses.AUTHOR.name}</a>`);
    },
  );
  test.each(HOMES)("%s gives a program its source and its licence", async (page) => {
    const [data = ""] = textsOf(await read(page), 'script[type="application/ld+json"]');
    const software = JSON.parse(data);
    expect(software.sameAs).toBe(addresses.SOURCE);
    // The manifest names the licence, the page gives its text: they are of one version of one licence.
    const [, version] = software.license.match(/apache\.org\/licenses\/LICENSE-([\d.]+)$/) ?? [];
    const manifest = join(repository, ".claude-plugin/plugin.json");
    expect(`Apache-${version}`).toBe((await Bun.file(manifest).json()).license);
  });
  test("no control is shown until the script of its page ran: none came, it failed or it is late", async () => {
    const all = await Promise.all(
      PAGES.map(async (page) => ({ html: await read(page), css: await sheetOf(page) })),
    );
    const counted = (state?: ScriptState) =>
      all.map(({ html, css }) => controlsOf(html, css, state));
    const none = PAGES.map(() => 0);
    expect(counted().map(({ shown }) => shown)).toEqual(none);
    expect(counted("settled").map(({ shown }) => shown)).toEqual(none);
    const ran = counted("ran");
    expect(ran.map(({ shown }) => shown)).toEqual(ran.map(({ held }) => held));
    for (const [at, { held }] of ran.entries())
      if (SERVED[at]?.[1] === "home") expect(held).toBeGreaterThan(10);
  });
  test.each(HOMES)(
    "%s asks to use its controls only where they are shown",
    async (page, _kind, language) => {
      const { how, where } = WORDS[language];
      expect(textsOf(await read(page), ".lead > .scripted")).toEqual([how.act, where.act]);
    },
  );
  test.each(PAGES)("%s follows its script from its first line, once", async (page) => {
    expect((await read(page)).split(`setAttribute('${SCRIPT_STATE}','coming')`)).toHaveLength(2);
  });
  // The build refuses a page whose script draws a word that its HTML does not hold (the kit's build/written.ts). A box
  // drawn onto what it holds, instead of in its place, would say it twice.
  test.each(PUBLISHED)(
    "drawing $file again changes nothing of it",
    async ({ file, url, shell }) => {
      const html = await read(file);
      const script = await scriptOf(join(import.meta.dir, "..", shell));
      expect(await written({ html, url, script })).toBe(html);
    },
  );
  // What comes in is decided by the kit's arrival.ts: an animation that a stylesheet starts plays again under a reader
  // who has the page already, whenever its script draws it.
  test.each(["index.html", "legal/index.html"])(
    "the stylesheet of %s starts no animation but those of a change of page",
    async (page) => {
      const started = rulesOf(await sheetOf(page))
        .filter(({ declarations }) => declarations.some((one) => /^animation(-name)?:/.test(one)))
        .flatMap(({ selector }) => selectorsOf(selector));
      expect(started.length).toBeGreaterThan(0);
      expect(started.filter((one) => !one.includes("::view-transition-"))).toEqual([]);
    },
  );
  test.each(SERVED.filter(([, kind]) => kind === "legal"))(
    "%s names the author as the publisher",
    async (page) => {
      const [publisher = ""] = textsOf(await read(page), "#docs-text dd");
      expect(publisher).toStartWith(`${addresses.AUTHOR.name},`);
    },
  );
  test.each(SERVED)("%s leads to itself in each language, for who runs nothing", async (page) => {
    const [, box = ""] = (await read(page)).match(/<div id="languages"[^>]*>(.*?)<\/div>/s) ?? [];
    const ways = [...box.matchAll(/<a [^>]*href="([^"]+)"/g)].map(([, way = ""]) =>
      join(way.slice(BASE.length), "index.html"),
    );
    const [folder = ""] = page.match(/^(?:en|fr)\//) ?? [];
    const plain = page.slice(folder.length);
    expect(ways).toEqual([`en/${plain}`, `fr/${plain}`]);
  });
  test.each(TEXTS)("%s holds its whole text, one title, and leads home", async (page) => {
    const html = await read(page);
    expect(html.match(/<h1/g)).toHaveLength(1);
    expect(html.match(/<section class="part prose" id="[^"]+"><h2>/g)?.length).toBeGreaterThan(2);
    expect(html).not.toContain("%%");
    expect(html).toMatch(/<nav id="docs-rail" aria-label="[^"]+">/);
    const [folder = ""] = page.match(/^(?:en|fr)(?=\/)/) ?? [];
    const home = "../".repeat(page.split("/").length - (folder ? 2 : 1));
    expect(html).toContain(`data-home="${home}"`);
    expect(html).toContain(`<a class="brand" href="${home}">`);
  });
  test("each page has its own styles, and those of what it draws", async () => {
    for (const [page, own] of [
      ["index.html", "#scene"],
      ["legal/index.html", "#docs-band"],
    ] as const) {
      const css = await sheetOf(page);
      for (const name of [own, ".seam", ".piece"])
        expect([page, css.includes(name)]).toEqual([page, true]);
    }
  });
  test("the legal page is made of facts, and leads to the licence of each font, which is there", async () => {
    const legal = await read("legal/index.html");
    expect(legal.match(/<dl class="facts">/g)).toHaveLength(3);
    for (const name of Object.values(FONT_LICENCES)) {
      expect(await read(name)).toContain("SIL OPEN FONT LICENSE");
      expect(legal).toContain(`href="${addresses.SITE}${name}"`);
    }
  });
  test("a page is the same in each language: its parts, their addresses, its code", async () => {
    const shape = (html: string) => {
      const [text = ""] = html.match(/<article id="docs-text">.*<\/article>/s) ?? [];
      return [...text.matchAll(/ id="[^"]+"|<code>[^<]*|<(?:h\d|p|li|t[dh]|d[dt])\b/g)]
        .map(([one]) => one)
        .toSorted();
    };
    for (const page of ["docs", "docs/recover", "docs/architecture", "legal"]) {
      const [english, french] = await Promise.all(
        ["en", "fr"].map((language) => read(`${language}/${page}/index.html`)),
      );
      expect(shape(english ?? "").length).toBeGreaterThan(10);
      expect(shape(french ?? "")).toEqual(shape(english ?? ""));
      expect(french).not.toBe(english);
    }
  });
  test("the guide and the architecture lead to each other, and say which one is read", async () => {
    const ways = async (page: string) =>
      [...(await read(page)).matchAll(/<nav id="docs-switch"[^>]*>(.*?)<\/nav>/gs)][0]?.[1];
    const [guide, made, legal, french] = await Promise.all(
      [
        "docs/index.html",
        "docs/architecture/index.html",
        "legal/index.html",
        "fr/docs/index.html",
      ].map(ways),
    );
    const current = ' aria-current="page"';
    expect(guide).toBe(
      `<a href="../docs/"${current}>Guide</a><a href="../docs/architecture/">Architecture</a>`,
    );
    expect(made).toBe(
      `<a href="../../docs/">Guide</a><a href="../../docs/architecture/"${current}>Architecture</a>`,
    );
    expect(legal).toBe("");
    expect(french).toBe(
      `<a href="../../fr/docs/"${current}>Guide</a><a href="../../fr/docs/architecture/">Architecture</a>`,
    );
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

// A picture asked of another site is a broken one each time that site does not answer.
test("every picture of a page of the repository is a file of it", async () => {
  const listed = await $`git ls-files -co --exclude-standard "*.md"`.cwd(repository).text();
  const shown: string[] = [];
  for (const page of listed.trim().split("\n")) {
    const text = await Bun.file(join(repository, page)).text();
    for (const address of picturesIn(shownOnGitHub(text))) shown.push(join(dirname(page), address));
  }
  expect(shown).toContain("docs/demo.svg");
  expect(shown.filter((path) => !existsSync(join(repository, path)))).toEqual([]);
});

test("each file of the repository that the page leads to is there", () => {
  const files = Object.values(addresses)
    .filter((address) => typeof address === "string")
    .filter((address) => address.startsWith(FILES));
  expect(files.length).toBeGreaterThan(1);
  for (const file of files)
    expect([file, existsSync(join(repository, file.slice(FILES.length)))]).toEqual([file, true]);
});
