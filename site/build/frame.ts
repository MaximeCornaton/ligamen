import { framing } from "menisk/site/kit/frame.ts";

/** The header and the footer of every page, as a plugin of Bun: for the build, and for `bun run dev` (bunfig.toml). */
export default framing({ name: "ligamen", logo: "./logo.svg" }, (path) => Bun.file(path).text());
