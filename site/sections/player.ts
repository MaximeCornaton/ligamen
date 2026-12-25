import { make } from "menisk/site/kit/dom.ts";
import { draw } from "menisk/site/kit/svg.ts";
import type { Words } from "../text/words.ts";

const ICONS = { pause: "M-5-7V7M5-7V7", play: "M-4-7L7 0L-4 7Z" };

/** The button that stops, and starts again, something that moves by itself. */
export interface Player {
  button: HTMLElement;
  playing: () => boolean;
  play: (playing: boolean) => void;
  /** Its name, in the language of the page. */
  say: (words: Words["player"]) => void;
}

export function newPlayer(): Player {
  const button = make("button.player");
  button.setAttribute("type", "button");
  const icon = draw("svg", { viewBox: "-12 -12 24 24", "aria-hidden": "true" });
  const path = draw("path", {}, icon);
  button.append(icon);
  let playing = true;
  let names: Words["player"] = { play: "", pause: "" };
  const show = () => {
    const act = playing ? "pause" : "play";
    path.setAttribute("d", ICONS[act]);
    button.setAttribute("aria-label", names[act]);
    button.classList.toggle("paused", !playing);
  };
  const play = (now: boolean) => {
    playing = now;
    show();
  };
  button.addEventListener("click", () => play(!playing));
  return {
    button,
    playing: () => playing,
    play,
    say(words) {
      names = words;
      show();
    },
  };
}
