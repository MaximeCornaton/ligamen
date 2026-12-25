import { arrive, cameFromOutside, finished } from "menisk/site/kit/arrival.ts";
import { WAYS } from "menisk/site/kit/coming.ts";
import { showCommand } from "menisk/site/kit/command.ts";
import { find, make } from "menisk/site/kit/dom.ts";
import { heroSequence, riseHero, wordByWord } from "menisk/site/kit/hero.ts";
import { page, type Rendering } from "menisk/site/kit/lifetime.ts";
import { inviteTo } from "menisk/site/kit/onward.ts";
import { hueOf, standingAlone } from "../draw/piece.ts";
import { INSTALL } from "../program.ts";
import type { Words } from "../text/words.ts";
import { drawScene } from "./scene.ts";

/** In pixels: the side of the piece that invites the reader down. */
const INVITES = 34;

export function showHero(words: Words, rendering: Rendering): void {
  const { title, lead, on } = words.hero;
  const [before = "", work = "", after = ""] = title.split("*");
  const heading = wordByWord(before, make("span.work-word", work), after);
  const command = make("div.command");
  showCommand(command, INSTALL, words);
  const [left = "", agent = "", right = ""] = on.split("*");
  const blocks = [make("p", lead), command, make("p.small", left, make("b", agent), right)];
  find("promise").replaceChildren(make("h1", ...heading.nodes), ...blocks);
  const onward = inviteTo("how", words.nav.how, standingAlone(hueOf(0), INVITES));
  scene.say(words);
  // Each word fits the one before it, and the work falls into its place, as they do in the scene.
  const ways = heading.words.map(({ element }) => {
    const way = element.classList.contains("work-word") ? "above" : "right";
    return [element, WAYS[way]] as const;
  });
  const sequence = heroSequence(heading, [...blocks, onward], new Map(ways));
  arrive(
    { play: (signal) => finished(riseHero(sequence, signal)), end() {} },
    rendering,
    cameFromOutside(),
  );
}

// The line of conversations is drawn once for the visit.
const scene = drawScene(find("scene"));
find("scene").after(scene.button);
arrive(scene.arrival, page, cameFromOutside());
