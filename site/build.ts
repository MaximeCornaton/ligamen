/** Builds the page into site/dist, and again under /en/ and /fr/, so that a link is shared in one language. */
import { rmSync } from "node:fs";
import { join } from "node:path";
import { allPages, IMAGE, pageIn, plainIn, sitemap } from "./build/head.ts";

const PAGE = "index.html";
const PLAIN = "<noscript></noscript>";

export async function build(out: string): Promise<void> {
  rmSync(out, { recursive: true, force: true });
  await Bun.build({
    entrypoints: [join(import.meta.dir, PAGE)],
    outdir: out,
    minify: true,
    throw: true,
  });
  const shell = await Bun.file(join(out, PAGE)).text();
  if (!shell.includes(PLAIN)) throw new Error(`${PAGE} has no ${PLAIN}`);
  for (const { kind, language } of allPages()) {
    const { file, html } = pageIn(shell, kind, language);
    await Bun.write(
      join(out, file),
      html.replace(PLAIN, () => plainIn(language)),
    );
  }
  await Bun.write(join(out, IMAGE.file), Bun.file(join(import.meta.dir, IMAGE.file)));
  await Bun.write(join(out, "sitemap.xml"), sitemap());
}

if (import.meta.main) await build(join(import.meta.dir, "dist"));
