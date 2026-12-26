/**
 * Builds the site into site/dist: each page, again under /en/ and /fr/ to be shared in one language. The words of every
 * page are written into its HTML.
 */
import { rmSync } from "node:fs";
import { join } from "node:path";
import { scriptOf } from "menisk/site/kit/build/written.ts";
import { licenceFiles } from "menisk/site/kit/fonts.ts";
import { written } from "./build/drawn.ts";
import frame from "./build/frame.ts";
import { IMAGE, sitemap } from "./build/head.ts";
import { PUBLISHED } from "./build/pages.ts";

export async function build(out: string): Promise<void> {
  const shells = [...new Set(PUBLISHED.map(({ shell }) => shell))];
  rmSync(out, { recursive: true, force: true });
  await Bun.build({
    entrypoints: shells.map((name) => join(import.meta.dir, name)),
    outdir: out,
    minify: true,
    plugins: [frame],
    throw: true,
  });
  for (const name of shells) {
    // The bundled shell stands where its pages may go.
    const bundled = Bun.file(join(out, name));
    const shell = await bundled.text();
    await bundled.delete();
    const script = await scriptOf(join(import.meta.dir, name));
    // No page waits for another: each is written in a process of its own.
    await Promise.all(
      PUBLISHED.filter((page) => page.shell === name).map(async ({ file, url, from }) =>
        Bun.write(join(out, file), await written({ html: from(shell), url, script })),
      ),
    );
  }
  await Bun.write(join(out, IMAGE.file), Bun.file(join(import.meta.dir, IMAGE.file)));
  for (const { name, from } of licenceFiles()) await Bun.write(join(out, name), Bun.file(from));
  await Bun.write(join(out, "sitemap.xml"), sitemap());
}

if (import.meta.main) await build(join(import.meta.dir, "dist"));
