/** The work of the demo, passed from one conversation to the next: pure rules, no page here. */
export const STEPS = 5;
export const STOPS = ["limit", "pause", "close"] as const;
export type Stop = (typeof STOPS)[number];
type State = Stop | "working" | "told" | "finished";
export interface Talk {
  id: string;
  /** How many steps it did. */
  did: number;
  state: State;
}
export type Talks = readonly Talk[];

/** Left alone, a conversation of the demo stops after this many steps. */
const DOES = 2;
const IDS = ["3f2a", "9c41", "b7d0", "e218", "5a6c", "c03e", "71fb", "d95a"];
export const idAt = (place: number): string => IDS[place % IDS.length] ?? "";
const opened = (place: number, state: State, did = 0): Talk => ({ id: idAt(place), did, state });
/** A first step is done: there is something to keep. */
export const begin = (): Talks => [opened(0, "working", 1)];
export const current = (talks: Talks): Talk => talks[talks.length - 1] ?? opened(0, "working");
export const isStop = (state: State): state is Stop => STOPS.some((stop) => stop === state);
const become = (talks: Talks, change: Partial<Talk>): Talks => [
  ...talks.slice(0, -1),
  { ...current(talks), ...change },
];
/** Which conversation, by its place, did each of the steps that are done. */
export const done = (talks: Talks): number[] =>
  talks.flatMap(({ did }, place) => Array.from({ length: did }, () => place));

export function work(talks: Talks): Talks {
  const { state, did } = current(talks);
  if (state !== "working") return talks;
  const all = done(talks).length + 1 === STEPS;
  return become(talks, { did: did + 1, state: all ? "finished" : "working" });
}
export const stop = (talks: Talks, how: Stop): Talks =>
  current(talks).state === "working" ? become(talks, { state: how }) : talks;
export const open = (talks: Talks): Talks =>
  isStop(current(talks).state) ? [...talks, opened(talks.length, "told")] : talks;
export const take = (talks: Talks): Talks =>
  current(talks).state === "told" ? become(talks, { state: "working" }) : talks;

/** What comes next while nobody touches the demo: one stops at a limit, the next one is paused, and the last one ends the work. */
export function play(talks: Talks): Talks {
  const { state, did } = current(talks);
  if (isStop(state)) return open(talks);
  if (state === "told") return take(talks);
  if (state === "finished") return begin();
  const how = STOPS[talks.length - 1];
  return did >= DOES && how ? stop(talks, how) : work(talks);
}

/** Where the work is on its way (`way` in the words): it is kept, it was stopped, it is offered, it goes on. */
export function moment(talks: Talks): number {
  const { state } = current(talks);
  if (isStop(state)) return 1;
  if (state === "told") return 2;
  return talks.length > 1 ? 3 : 0;
}

export interface Kept {
  /** The last step that was answered, from 0. */
  answer: number;
  /** How the conversation that has not been taken over yet stopped; the note of a pause stays with the work. */
  end: Stop | undefined;
}
/** What is kept of the work. */
export function kept(talks: Talks): Kept {
  const { state } = current(talks);
  const before = talks.at(-2)?.state;
  const left = isStop(state) ? state : state === "told" || before === "pause" ? before : undefined;
  return { answer: done(talks).length - 1, end: left && isStop(left) ? left : undefined };
}
