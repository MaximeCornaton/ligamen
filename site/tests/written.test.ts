import { describe, expect, test } from "bun:test";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { headingsOf, htmlOf } from "../build/markdown.ts";
import { readingPage } from "../build/reading.ts";
import { stampOf } from "../build/translation.ts";
import { type Ways, type WrittenPage, writtenPages } from "../build/written.ts";
import { WRITTEN, type WrittenKind } from "../pages.ts";

const repository = join(import.meta.dir, "../..");
const USAGE = "docs/usage.md";
type Said = Record<string, (text: string) => string>;

/** The repository, with some of its files said otherwise. */
const waysWith = (changed: Said = {}): Ways => ({
  read: async (path) => {
    const text = await Bun.file(join(repository, path)).text();
    return changed[path]?.(text) ?? text;
  },
  page: (kind) => `page:${kind}`,
  file: (path) => `file:${path}`,
});
async function pageOf(kind: WrittenKind, changed?: Said): Promise<WrittenPage> {
  const page = (await writtenPages(waysWith(changed), "en")).get(kind);
  if (!page) throw new Error(`no page ${kind}`);
  return page;
}
const linksOf = (html: string) =>
  [...html.matchAll(/<a href="([^"]*)"/g)].map(([, link = ""]) => link);

describe("a page made from Markdown", () => {
  test("leads only to pages and files that are there", async () => {
    const pages = await writtenPages(waysWith(), "en");
    expect([...pages.keys()]).toEqual([...WRITTEN]);
    const links = [...pages.values()].flatMap(({ opening, parts }) =>
      linksOf(opening + parts.map(({ html }) => html).join("")),
    );
    expect(links.length).toBeGreaterThan(5);
    for (const link of links) {
      const [to = "", path = ""] = link.split("#")[0]?.split(":") ?? [];
      if (to === "file") expect([link, existsSync(join(repository, path))]).toEqual([link, true]);
      if (to === "page")
        expect([link, WRITTEN.some((kind) => kind === path)]).toEqual([link, true]);
    }
  });
  test("the guide says all that its own file says", async () => {
    const { parts } = await pageOf("docs");
    const text = await waysWith().read(USAGE);
    const headings = [...text.matchAll(/^## (.+)$/gm)].map(([, name = ""]) => name);
    expect(headings.length).toBeGreaterThan(3);
    const titles = parts.map(({ title }) => title);
    for (const name of headings) expect(titles).toContain(name);
  });
  test("the guide leaves out of the README only what is not about the plugin", async () => {
    const { parts } = await pageOf("docs");
    const text = await waysWith().read("README.md");
    const left = [...text.matchAll(/^## (.+)$/gm)]
      .map(([, name = ""]) => name)
      .filter((name) => !parts.some(({ title }) => title === name));
    expect(left).toEqual(["Read more", "Contributing", "Licence"]);
  });
  test.each(["Install", "Docs", "Nav"])("two elements named as %s stop the build", async (name) => {
    const shell = await Bun.file(join(import.meta.dir, "../reading.html")).text();
    const page = await pageOf("docs", { [USAGE]: (text) => `${text}\n### ${name}\n` });
    const build = () =>
      readingPage(shell.replace("<frame-top>", '<nav id="nav">'), "docs", "", page);
    expect(build).toThrow(`two elements named ${name.toLowerCase()}`);
  });
  test("is titled and described by its file, with no markup", async () => {
    const opening = "# A `b`\n\nTo *c*\n[d](#permissions). Then more.\n";
    const page = await pageOf("docs", {
      [USAGE]: (text) => text.replace(/^.*?(?=\n## )/s, opening),
    });
    expect([page.title, page.description]).toEqual(["A b", "To c d."]);
    expect(page.opening).toStartWith("<h1");
  });
  test("a link goes to the part, the page or the file that has what it names", async () => {
    const said = {
      "#permissions": "#permissions",
      "../README.md#use": "#use",
      "../README.md#licence": "file:README.md#licence",
      "architecture.md": "page:architecture",
      "architecture.md#tests": "page:architecture#tests",
      "../LICENSE": "file:LICENSE",
      "https://example.com/#h": "https://example.com/#h",
    };
    const line = Object.keys(said).map((link) => `[a](${link})`);
    const page = await pageOf("docs", { [USAGE]: (text) => `${text}\n${line.join(" ")}\n` });
    const last = page.parts.find(({ id }) => id === "what-it-does-not-do")?.html ?? "";
    expect(linksOf(last)).toEqual(Object.values(said));
  });
  test("a list whose things are all named in bold is drawn as facts, any other as a list", async () => {
    const lists = [
      "- **One `a`.** Its [text](#permissions),\n  on two lines.\n- **Two.** Its **own** text.",
      "- **One.** Its text.\n- Two, that has no name.",
      "- **One**, that goes on.",
    ];
    const page = await pageOf("docs", {
      [USAGE]: (text) => [text, ...lists].join("\n\nThen:\n\n"),
    });
    const last = page.parts.find(({ id }) => id === "what-it-does-not-do")?.html ?? "";
    expect(last).toContain(
      '<dl class="facts">\n<div><dt>One <code>a</code></dt><dd>Its <a href="#permissions">text</a>,\non two lines.</dd></div>\n<div><dt>Two</dt><dd>Its <strong>own</strong> text.</dd></div>\n</dl>',
    );
    expect(last.match(/<dl/g)).toHaveLength(1);
    expect(last).toContain("<li>Two, that has no name.</li>");
    expect(last).toContain("<li><strong>One</strong>, that goes on.</li>");
  });
  test("a line of code is no heading", async () => {
    const code = "\n```\n## Not a heading\n```\n";
    const { parts } = await pageOf("architecture", {
      "docs/architecture.md": (text) => text + code,
    });
    expect(parts.at(-1)?.html).toContain("## Not a heading");
  });
  test("a part that is gone, and a file with no title, stop the build", async () => {
    const gone = pageOf("docs", { [USAGE]: (text) => text.replace("## Permissions", "## Rights") });
    await expect(gone).rejects.toThrow("docs/usage.md has no part permissions");
    const bare = pageOf("docs", { [USAGE]: (text) => text.replace(/^# .*\n\n/, "") });
    await expect(bare).rejects.toThrow("does not begin with a title and a text");
  });
});

describe("a page in another language", () => {
  const FRENCH = "docs/usage.fr.md";
  const inFrench = (changed?: Said) => writtenPages(waysWith(changed), "fr");
  /** The first file and its translation, both changed, the second made from the first. */
  const both = (one: (text: string) => string, other: (text: string) => string): Said => ({
    [USAGE]: one,
    [FRENCH]: (text) => {
      const [body = "", first = ""] = [
        text.replace(/\n<!-- .*\n$/, ""),
        readFileSync(join(repository, USAGE), "utf8"),
      ];
      return `${other(body)}\n${stampOf(USAGE, one(first))}\n`;
    },
  });
  const same = (text: string) => text;

  test("is the file beside the first, each part and each link named as there", async () => {
    const legal = (await inFrench()).get("legal");
    const first = await pageOf("legal");
    expect(legal?.title).toBe("Mentions légales et confidentialité");
    expect(legal?.parts.map(({ id }) => id)).toEqual(first.parts.map(({ id }) => id));
    const links = (page?: WrittenPage) => page?.parts.flatMap(({ html }) => linksOf(html));
    expect(links(legal)).toEqual(links(first));
    expect(links(legal)).toContain("page:docs#what-is-kept");
  });
  test("one that is behind the first stops the build, and is told what to end with", async () => {
    const more = (text: string) => `${text}\nMore.\n`;
    const text = more(await waysWith().read(USAGE));
    await expect(inFrench({ [USAGE]: more })).rejects.toThrow(
      `${FRENCH} is behind ${USAGE}: once it says the same, it ends with ${stampOf(USAGE, text)}`,
    );
  });
  /** A text that is changed where it must be: a change that finds nothing would test nothing. */
  const swap = (from: string, to: string) => (text: string) => {
    expect(text).toContain(from);
    return text.replace(from, to);
  };
  test.each([
    [
      "a paragraph more",
      (text: string) => `${text}\nEncore.\n`,
      "is p [], that of the first is nothing",
    ],
    ["another command", swap("`/hooks`", "`/hook`"), "/hook]"],
    ["another link", swap("#installer", "#utiliser"), "../README.md#use]"],
    ["another number", swap("30 jours", "3 jours"), "that of the first is li [30"],
    [
      "a paragraph more in the middle",
      swap("## Permissions\n", "## Permissions\n\nAvant.\n"),
      "is p []",
    ],
  ])("%s than the first has stops the build, which says where", async (_, changed, said) => {
    const built = inFrench(both(same, changed));
    await expect(built).rejects.toThrow(`${FRENCH} is not made as ${USAGE}: its block `);
    await expect(built).rejects.toThrow(said);
  });
  test("a number is the same with the comma of the French", async () => {
    const [one, other] = ["\nIt takes 1.5 s.\n", "\nElle prend 1,5 s.\n"];
    await inFrench(
      both(
        (text) => text + one,
        (text) => text + other,
      ),
    );
  });
  test("a link to a file that has a translation goes to it, and not to the other language", async () => {
    const changed = both(same, swap("../README.fr.md#installer", "../README.md#install"));
    await expect(inFrench(changed)).rejects.toThrow(
      `${FRENCH} leads to README.md, which is in another language`,
    );
  });
});

test("a heading is named as GitHub names it: its accents kept, its marks gone, one of a name that is taken numbered", () => {
  const html = htmlOf("## L’été & `<id>`\n\n## Même\n\n## Même\n");
  expect(headingsOf(html).map(({ name }) => name)).toEqual(["lété--id", "même", "même-1"]);
});
