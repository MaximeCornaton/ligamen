// What Ligamen's pages of text are made of (build/texts.ts). How Markdown becomes a page is the kit's, tested there.
import { describe, expect, test } from "bun:test";
import { existsSync } from "node:fs";
import { join } from "node:path";
import { fileAt, SITE } from "../addresses.ts";
import { textPageOf } from "../build/texts.ts";
import { fromShell, TEXT_KINDS } from "../pages.ts";
import { LANGUAGE_CODES } from "../text/words.ts";

const repository = join(import.meta.dir, "../..");
const headingsOf = async (path: string) => {
  const text = await Bun.file(join(repository, path)).text();
  return [...text.matchAll(/^## (.+)$/gm)].map(([, name = ""]) => name);
};
const guideTitles = () => textPageOf("docs", "")?.parts.map(({ title }) => title) ?? [];

describe("the pages of text", () => {
  test.each(["", ...LANGUAGE_CODES] as const)(
    "in the folder %j lead to its own pages, and to files that are there",
    (folder) => {
      const pages = TEXT_KINDS.map((kind) => textPageOf(kind, folder));
      const links = pages.flatMap((page) => {
        const html = `${page?.opening}${page?.parts.map((part) => part.html).join("")}`;
        return [...html.matchAll(/<a href="([^"]*)"/g)].map(([, link = ""]) => link);
      });
      const toPages = TEXT_KINDS.map((kind) => fromShell(kind, folder));
      const [files, folders] = [fileAt(""), "./"].map((start) =>
        links.filter((link) => link.startsWith(start)).map((link) => link.split("#")[0] ?? ""),
      );
      expect([files?.length, folders?.length]).not.toContain(0);
      for (const link of files ?? [])
        expect([link, existsSync(join(repository, link.slice(fileAt("").length)))]).toEqual([
          link,
          true,
        ]);
      for (const link of folders ?? []) expect(toPages).toContain(link);
    },
  );
  test("a link is marked as leaving when it leads out of the site, and only then", () => {
    const { parts } = textPageOf("legal", "") ?? { parts: [] };
    const links = parts
      .flatMap(({ html }) => [...html.matchAll(/<a [^>]*href="(https:[^"]*)"[^>]*>/g)])
      .map(([link, to = ""]) => ({
        inside: to.startsWith(SITE),
        marked: link.includes("external"),
      }));
    expect(links).toContainEqual({ inside: true, marked: false });
    expect(links).toContainEqual({ inside: false, marked: true });
    expect(links.filter(({ inside, marked }) => inside === marked)).toEqual([]);
  });
  test("the guide says all that its own file says", async () => {
    const headings = await headingsOf("docs/usage.md");
    expect(headings.length).toBeGreaterThan(3);
    for (const name of headings) expect(guideTitles()).toContain(name);
  });
  test("the guide leaves out of the README only what is not about the plugin", async () => {
    const titles = guideTitles();
    const left = (await headingsOf("README.md")).filter((name) => !titles.includes(name));
    expect(left).toEqual(["Read more", "Contributing", "Licence"]);
  });
});
