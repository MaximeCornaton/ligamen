/**
 * The film at the top of the README (docs/demo.svg): `bun run film` writes it, and tests/film.test.ts refuses one that
 * is not what would be written now. Ligamen's scenario only: the task and its steps are those of the demo of the page
 * (text/en.ts, by the rules of demo.ts), what Ligamen says is what the program prints (film-program.ts), and the film is
 * made by the kit (menisk/site/kit/build/film.ts). No clock, no chance.
 */
import { join } from "node:path";
import {
  type Frame,
  filmOf,
  filmSheet,
  filmTheme,
  typedFrames,
} from "menisk/site/kit/build/film.ts";
import * as demo from "../demo.ts";
import { en } from "../text/en.ts";
import { ALT, FILM } from "../text/film.ts";
import { type Said, saidBy } from "./film-program.ts";

/** The file, from the root of the repository: a file of it, not the address of a page. */
export const DEMO = join("docs", "demo.svg");
const ROOT = join(import.meta.dir, "../..");
/** The sheet that gives the site its colours. */
const COLOURS = join(import.meta.dir, "../theme.css");

/** The two conversations, named as in the demo. */
const FIRST = demo.idAt(0);
const NEXT = demo.idAt(1);

/** The width of the window: narrow, so that its letters can still be read on a phone, and wide enough for what Ligamen
    says first to stand on two lines. */
const COLUMNS = 58;
/** Milliseconds: a key typed, the pause before Enter, then how long each thing stays before the next. */
const TYPING = { keyMs: 55, enterMs: 500 };
const MS = {
  step: 600,
  done: 300,
  stopped: 1400,
  opened: 600,
  offer: 2700,
  command: 700,
  taken: 1300,
  end: 3400,
};

/** The orders of a terminal that the story uses (film.css). The colours are the theme's: what waits, and what is done.
    What no program nor person says, the film's own narration and the commands of the agent, is dim. */
const BOLD = "1";
const DIM = "2";
const DONE = "32";
const WAITS = "33";
const painted = (order: string, text: string) => `\x1b[${order}m${text}\x1b[0m`;
const PROMPT = "> ";
const RULE = "─";
/** What happens to a conversation, told by the film: in a rule across the window, so that it reads as no output of a
    program. */
function narrated(text: string): string {
  const around = COLUMNS - text.length - 2;
  const before = Math.floor(around / 2);
  return painted(DIM, `${RULE.repeat(before)} ${text} ${RULE.repeat(around - before)}`);
}

/** A text on lines of at most `columns` cells, cut at its spaces. */
function wrapped(text: string, columns: number): string[] {
  const lines: string[] = [];
  for (const word of text.split(" ")) {
    const last = lines.at(-1);
    if (last !== undefined && last.length + 1 + word.length <= columns)
      lines[lines.length - 1] = `${last} ${word}`;
    else lines.push(word);
  }
  return lines;
}

/** A window that scrolls nothing away: each thing is added under what is there, and the last picture holds it all. */
function transcript() {
  const lines: string[] = [];
  const frames: Frame[] = [];
  const show = (ms: number, ...under: string[]) =>
    frames.push({ text: [...lines, ...under].join("\n"), ms });
  const say = (ms: number, ...more: string[]) => {
    lines.push(...more);
    show(ms);
  };
  return {
    frames,
    say,
    /** What the person types, key by key, then sends. */
    types(words: string) {
      const prompt = [...lines, `\x1b[${BOLD}m${PROMPT}`].join("\n");
      frames.push(...typedFrames(prompt, words, TYPING));
      lines.push(painted(BOLD, `${PROMPT}${words}`));
    },
    /** A step of the agent, at work then done. */
    does(step: string) {
      show(MS.step, `${painted(WAITS, "●")} ${step}`);
      say(MS.done, `${painted(DONE, "✓")} ${step}`);
    },
  };
}

/** The story by the rules of the demo: a conversation is cut by its window being closed, and a new one takes its work to
    the end. A pure function of what the program said. */
function story(said: Said): Frame[] {
  const { how } = en;
  const acts = [
    demo.work,
    (talks: demo.Talks) => demo.stop(talks, "close"),
    demo.open,
    demo.take,
    demo.work,
    demo.work,
    demo.work,
  ];
  const talks = acts.reduce((now, act) => act(now), demo.begin());
  if (demo.current(talks).state !== "finished")
    throw new Error("the story of the film does not end its work");
  const by = demo.done(talks);
  const stepsOf = (place: number) => how.steps.filter((_, step) => by[step] === place);
  const window = transcript();
  const header = (rest: string) => painted(DIM, `${how.conversation} ${rest}`);
  const runs = (command: string) => window.say(MS.command, painted(DIM, `  ${command}`));

  window.say(MS.opened, header(FIRST));
  window.types(how.ask);
  for (const step of stepsOf(0)) window.does(step);
  window.say(MS.stopped, narrated(how.ends.close.text));
  window.say(MS.opened, header(`${NEXT}: ${FILM.opened}`));
  window.say(
    MS.offer,
    ...wrapped(said.offer, COLUMNS).map((line) => painted(`${BOLD};${WAITS}`, line)),
  );
  window.types(how.go);
  runs(said.take.command);
  // Of the brief, the person reads the line that says which work was taken.
  window.say(MS.taken, painted(`${BOLD};${DONE}`, `  ${said.take.output.split("\n")[0]}`));
  window.does(FILM.check);
  for (const step of stepsOf(1)) window.does(step);
  window.say(MS.end, painted(`${BOLD};${DONE}`, how.finished));
  return window.frames;
}

export async function demoFilm(): Promise<string> {
  return filmOf(
    {
      columns: COLUMNS,
      frames: story(saidBy(FIRST, NEXT, en.how.ask, en.how.go)),
      title: "Ligamen",
      note: FILM.note,
      label: ALT.en,
      theme: await filmTheme(await Bun.file(COLOURS).text()),
    },
    await filmSheet(),
  );
}

if (import.meta.main) await Bun.write(join(ROOT, DEMO), await demoFilm());
