/**
 * Builds the site into site/dist: each page, again under /en/ and /fr/ to be shared in one language. The words of every
 * page are written into its HTML.
 */
import { rmSync } from "node:fs";
import { join } from "node:path";
import { licenceFiles } from "menisk/site/kit/fonts.ts";
import { written } from "./build/drawn.ts";
import frame from "./build/frame.ts";
import { allPages, IMAGE, pageIn, sitemap, writtenIn } from "./build/head.ts";
import { withOthers } from "./build/plain.ts";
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
  // No page waits for another: each is written in a process of its own.
  await Promise.all(
    allPages().map(async ({ kind, language }) => {
      const text = writtenIn(kind, language);
      const shell = text ? readingPage(reading, kind, language, text) : home;
      const page = pageIn(withOthers(shell, kind, language), kind, language);
      await Bun.write(join(out, page.file), await written(page.html, page.url));
    }),
  );
  await Bun.write(join(out, IMAGE.file), Bun.file(join(import.meta.dir, IMAGE.file)));
  for (const { name, from } of licenceFiles()) await Bun.write(join(out, name), Bun.file(from));
  await Bun.write(join(out, "sitemap.xml"), sitemap());
}

if (import.meta.main) await build(join(import.meta.dir, "dist"));
