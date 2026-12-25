import { arrive } from "menisk/site/kit/arrival.ts";
import { blockAlone } from "menisk/site/kit/block.ts";
import { comeIn } from "menisk/site/kit/coming.ts";
import { find, heading, make } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { typedWindow } from "menisk/site/kit/typed.ts";
import { hueOf } from "../draw/piece.ts";
import { LANGUAGE } from "../language.ts";
import { INSTALL, INSTALLED, UNINSTALL } from "../program.ts";
import type { Words } from "../text/words.ts";

const COUNT_SIDE = 52;

export function showInstall(words: Words, rendering: Rendering): void {
  const { title, lead, facts, remove, guide } = words.install;
  const said: (readonly [figure: string, title: string, ...more: (Node | string)[]])[] = [
    ...facts,
    ["-1", remove, ...UNINSTALL.map((line) => make("code", line))],
  ];
  const list = said.map(([figure, title, ...more], place) =>
    make("li", blockAlone(hueOf(place), figure, COUNT_SIDE), make("b", title), ...more),
  );
  const { window, typing } = typedWindow("zsh", INSTALL, INSTALLED, words);
  const more = make("a.guide", guide);
  more.setAttribute("href", LANGUAGE.linkTo("docs"));
  const opening = heading(title, lead);
  const section = find("install");
  section.replaceChildren(
    make("div.page.install", opening, window, make("ul.counted", ...list), more),
  );
  // All with the section: what stands at the end of the page may never be higher on the screen.
  comeIn(rendering, section, [
    [opening, "below"],
    [window, "left"],
    ...list.map((fact) => [fact, "right"] as const),
    [more, "below"],
  ]);
  arrive(typing, rendering, true);
}
