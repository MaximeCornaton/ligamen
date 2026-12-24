import { arrive, cameFromOutside, finished } from "menisk/site/kit/arrival.ts";
import { showCommand } from "menisk/site/kit/command.ts";
import { find, make } from "menisk/site/kit/dom.ts";
import { heroSequence, riseHero, wordByWord } from "menisk/site/kit/hero.ts";
import { page, type Rendering } from "menisk/site/kit/lifetime.ts";
import { INSTALL } from "../program.ts";
import type { Words } from "../text/words.ts";
import { drawScene } from "./scene.ts";

export function showHero(words: Words, rendering: Rendering): void {
  const { title, lead, stops, on, once } = words.hero;
  const [before = "", work = "", after = ""] = title.split("*");
  const heading = wordByWord(before, make("span.work-word", work), after);
  const [start = "", end = ""] = lead.split("*");
  const command = make("div.command");
  showCommand(command, INSTALL, words);
  const [left = "", agent = "", right = ""] = on.split("*");
  const blocks = [
    make("p", start, make("b.go", words.quoted(words.how.go)), end),
    command,
    make("p.small", left, make("b", agent), right, make("br"), once),
  ];
  find("promise").replaceChildren(make("h1", ...heading.nodes), ...blocks);
  scene.say(stops);
  const sequence = heroSequence(heading, blocks);
  arrive(
    { play: (signal) => finished(riseHero(sequence, signal)), end() {} },
    rendering,
    cameFromOutside(),
  );
}

// The line of conversations is drawn once for the visit.
const scene = drawScene(find("scene"));
arrive(scene.arrival, page, cameFromOutside());
