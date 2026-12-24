import { arrive } from "menisk/site/kit/arrival.ts";
import { blockAlone } from "menisk/site/kit/block.ts";
import { find, heading, make } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { typedWindow } from "menisk/site/kit/typed.ts";
import { INSTALL, INSTALLED, UNINSTALL } from "../program.ts";
import type { Words } from "../text/words.ts";
import { DOCS } from "./footer.ts";

/** What each fact comes to: one plugin, no process, thirty days, one plugin less. */
const COUNTED = ["+1", "0", "30", "-1"];
const COUNT_SIDE = 52;

export function showInstall(words: Words, rendering: Rendering): void {
  const { title, lead, facts, remove, guide } = words.install;
  const said = [
    ...facts.map(([fact, more]) => [make("b", fact), more]),
    [make("b", remove), make("code", UNINSTALL)],
  ];
  const list = said.map((content, index) =>
    make("li", blockAlone("violet", COUNTED[index] ?? "", COUNT_SIDE), ...content),
  );
  const { window, typing } = typedWindow("zsh", INSTALL, INSTALLED, words);
  const more = make("a.guide", guide);
  more.setAttribute("href", `${DOCS}/usage.md`);
  find("install").replaceChildren(
    make("div.page.install", heading(title, lead), window, make("ul.counted", ...list), more),
  );
  arrive(typing, rendering, true);
}
