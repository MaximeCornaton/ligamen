/**
 * Builds the site into site/dist: the home page, again under /en/ and /fr/ to be shared in one language, and the text.
 * The words of every page are written into its HTML.
 */
import { rmSync } from "node:fs";
import { join } from "node:path";
import { licenceFiles } from "menisk/site/kit/fonts.ts";
import { written } from "./build/drawn.ts";
import frame from "./build/frame.ts";
import { allPages, IMAGE, pageIn, sitemap, TEXTS } from "./build/head.ts";
import { readingPage } from "./build/reading.ts";

const HOME = "index.html";
const READING = "reading.html";

export async function build(out: string): Promise<void> {
  rmSync(out, { recursive: true, force: true });
  await Bun.build({
    entrypoints: [HOME, READING].map((name) => join(import.meta.dir, name)),
    outdir: out,
    minify: true,
    plugins: [frame],
    throw: true,
  });
  const home = await Bun.file(join(out, HOME)).text();
  const reading = await Bun.file(join(out, READING)).text();
  rmSync(join(out, READING));
  for (const { kind, language } of allPages()) {
    const text = TEXTS.get(kind);
    const page = pageIn(text ? readingPage(reading, kind, text) : home, kind, language);
    const html = await written(page.html, page.url);
    await Bun.write(join(out, page.file), html);
  }
  await Bun.write(join(out, IMAGE.file), Bun.file(join(import.meta.dir, IMAGE.file)));
  for (const { name, from } of licenceFiles()) await Bun.write(join(out, name), Bun.file(from));
  await Bun.write(join(out, "sitemap.xml"), sitemap());
}

if (import.meta.main) await build(join(import.meta.dir, "dist"));
