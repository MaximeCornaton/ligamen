// The work of the demo, passed from one conversation to the next: pure rules, no page here.

export const STEPS = 6;

// How each way to stop leaves the work, in the words of `left_as` (lib/conversation.sh).
export const STOPS = {
  limit: "stopped by an error",
  close: "cut in the middle of a turn",
  pause: "paused",
};

const FIRST_ID = 0x3f2a;
const ID_STEP = 0x1d35;
const ID_END = 0x10000;
const idOf = (place) => ((FIRST_ID + place * ID_STEP) % ID_END).toString(16).padStart(4, "0");

// A conversation is what it did, a list of steps, and its state: working, told, finished, or a way to stop.
const opened = (place, state) => ({ id: idOf(place), did: [], state });

export const begin = () => [opened(0, "working")];

export const current = (talks) => talks[talks.length - 1];

const become = (talks, change) => [...talks.slice(0, -1), { ...current(talks), ...change }];

export const done = (talks) => talks.flatMap((talk) => talk.did.map((step) => ({ step, by: talk.id })));

export function work(talks) {
  const { state, did } = current(talks);
  if (state !== "working") return talks;
  const step = done(talks).length;
  return become(talks, { did: [...did, step], state: step + 1 === STEPS ? "finished" : "working" });
}

export const stop = (talks, how) => (current(talks).state === "working" ? become(talks, { state: how }) : talks);

export const open = (talks) => (current(talks).state in STOPS ? [...talks, opened(talks.length, "told")] : talks);

export const take = (talks) => (current(talks).state === "told" ? become(talks, { state: "working" }) : talks);

const holding = (talks) =>
  talks.reduce((inside, { id, state }) => ({ id, note: state === "pause", inside }), null);

// The folders of ~/.ligamen: each work holds the one that was taken over, and finished work holds none.
export function folders(talks) {
  const last = current(talks);
  if (last.state === "finished") return [{ id: last.id, note: false, inside: null }];
  if (last.state === "told") return [holding(talks.slice(0, -1)), { id: last.id, note: false, inside: null }];
  return [holding(talks)];
}
