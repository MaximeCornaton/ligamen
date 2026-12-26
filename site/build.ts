/**
 * Builds the site into site/dist: each page, again under /en/ and /fr/ to be shared in one language. The way is the
 * kit's (menisk/site/kit/build/site.ts); here is what is Ligamen's.
 */
import { join } from "node:path";
import { buildSite } from "menisk/site/kit/build/site.ts";
import { written } from "./build/drawn.ts";
import frame from "./build/frame.ts";
import { IMAGE, sitemap } from "./build/head.ts";
import { PUBLISHED } from "./build/pages.ts";

export const build = (out: string): Promise<void> =>
  buildSite({
    folder: import.meta.dir,
    out,
    pages: PUBLISHED,
    plugins: [frame],
    written,
    card: IMAGE.file,
    sitemap: sitemap(),
  });

if (import.meta.main) await build(join(import.meta.dir, "dist"));
