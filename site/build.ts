/** Builds the page into site/dist: one page, whose text the browser chooses. */
import { rmSync } from "node:fs";
import { join } from "node:path";

const OUT = join(import.meta.dir, "dist");
rmSync(OUT, { recursive: true, force: true });
const { success, logs, outputs } = await Bun.build({
  entrypoints: [join(import.meta.dir, "index.html")],
  outdir: OUT,
  minify: true,
});
if (!success) {
  for (const log of logs) console.error(log);
  process.exit(1);
}
console.log(outputs.map(({ path }) => path.slice(OUT.length + 1)).join("\n"));
