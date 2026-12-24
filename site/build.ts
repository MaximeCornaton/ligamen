/** Builds the page into site/dist, and again under /en/ and /fr/, so that a link is shared in one language. */
import { rmSync } from "node:fs";
import { join } from "node:path";
import { allPages, IMAGE, pageIn, robots, sitemap } from "./build/head.ts";

const PAGE = "index.html";
const OUT = join(import.meta.dir, "dist");
rmSync(OUT, { recursive: true, force: true });
const { success, logs } = await Bun.build({
  entrypoints: [join(import.meta.dir, PAGE)],
  outdir: OUT,
  minify: true,
});
if (!success) {
  for (const log of logs) console.error(log);
  process.exit(1);
}
const shell = await Bun.file(join(OUT, PAGE)).text();
for (const { kind, language } of allPages()) {
  const { file, html } = pageIn(shell, kind, language);
  await Bun.write(join(OUT, file), html);
}
await Bun.write(join(OUT, IMAGE.file), Bun.file(join(import.meta.dir, IMAGE.file)));
await Bun.write(join(OUT, "robots.txt"), robots());
await Bun.write(join(OUT, "sitemap.xml"), sitemap());
