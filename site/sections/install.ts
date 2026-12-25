import { arrive } from "menisk/site/kit/arrival.ts";
import { blockAlone } from "menisk/site/kit/block.ts";
import { find, heading, make } from "menisk/site/kit/dom.ts";
import type { Rendering } from "menisk/site/kit/lifetime.ts";
import { typedWindow } from "menisk/site/kit/typed.ts";
import { LANGUAGE } from "../language.ts";
import { INSTALL, INSTALLED, UNINSTALL } from "../program.ts";
import type { Words } from "../text/words.ts";

const COUNT_SIDE = 52;

export function showInstall(words: Words, rendering: Rendering): void {
  const { title, lead, facts, remove, guide } = words.install;
  const counted = (figure: string, title: string, ...more: (Node | string)[]) =>
    make("li", blockAlone("violet", figure, COUNT_SIDE), make("b", title), ...more);
  const list = [
    ...facts.map((fact) => counted(...fact)),
    counted("-1", remove, ...UNINSTALL.map((line) => make("code", line))),
  ];
  const { window, typing } = typedWindow("zsh", INSTALL, INSTALLED, words);
  const more = make("a.guide", guide);
  more.setAttribute("href", LANGUAGE.linkTo("docs"));
  find("install").replaceChildren(
    make("div.page.install", heading(title, lead), window, make("ul.counted", ...list), more),
  );
  arrive(typing, rendering, true);
}
