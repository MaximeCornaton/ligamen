// The time of the scene, with no drawing in it: where each conversation and the work are at each moment.

/** The conversations before the one that has the work that are still seen. */
export const BEHIND = 3;
/** Milliseconds, one after the other: the work is at work, its conversation stops, the next one fits in, the work goes
    over to it. */
const WORKS = 2000;
const STOPS = 450;
const FITS = 950;
const GOES = 700;
const CYCLE = WORKS + STOPS + FITS + GOES;
/** The next one comes from this far along the line, and has its size after this part of its way. */
const FAR = 190;
const GROWS = 0.4;
/** The work goes over in one jump this high; it is this much flatter as it lands, for this long, and what it lands on
    gives way by this much. */
const JUMP = { high: 46, flatter: 0.16, lands: 380, gives: 7 };
/** The opening: a conversation comes at each beat and fits the one before, then the work falls on the last one. */
const OPENS = { beat: 210, falls: 430, from: 260 };
/** The work touches its first place then; the opening is what comes before. */
export const TOUCHES = CYCLE * BEHIND;
export const OPENS_AT = TOUCHES - (OPENS.beat * BEHIND + FITS);
/** The line at rest, the work on a conversation that is at work. */
export const RESTS_AT = TOUCHES + JUMP.lands;

/** What moves at one time: places are counted along the line, in conversations. */
export interface Moment {
  /** The conversation the work is on, or leaves. */
  place: number;
  eye: number;
  work: { at: number; high: number; flat: number };
  gives: number;
  /** How far each one still is from its place, and how much of its size it has. */
  piece: (each: number) => { away: number; grown: number; runs: boolean };
}

/** How much of a moment is over at `time`: from 0 to 1. */
const partOf = (time: number, start: number, lasts: number) =>
  Math.min(1, Math.max(0, (time - start) / lasts));
const settle = (part: number) => 1 - (1 - part) ** 4;
const glide = (part: number) => part ** 2 * (3 - 2 * part);
/** The way of a conversation that comes along the line and fits. It grows, and never fades: its edge would show through
    its face. */
const fitted = (part: number) => ({
  away: FAR * (1 - settle(part)),
  grown: settle(Math.min(1, part / GROWS)),
});

/** The line comes to be, until the work touches its place. */
function openingAt(time: number): Moment {
  const falls = partOf(time, TOUCHES - OPENS.falls, OPENS.falls);
  return {
    place: BEHIND,
    eye: BEHIND,
    work: { at: BEHIND, high: OPENS.from * (1 - falls ** 2), flat: 0 },
    gives: 0,
    piece: (each) => ({
      ...fitted(each > BEHIND ? 0 : partOf(time, OPENS_AT + each * OPENS.beat, FITS)),
      runs: each === BEHIND,
    }),
  };
}

/** The line lives: each conversation stops, the next one fits in, and the work goes over to it. */
function lifeAt(time: number): Moment {
  const place = Math.floor(time / CYCLE);
  const since = time - place * CYCLE;
  const fits = partOf(since, WORKS + STOPS, FITS);
  const goes = partOf(since, WORKS + STOPS + FITS, GOES);
  const lands = partOf(since, 0, JUMP.lands);
  const weight = Math.sin(Math.PI * lands) * (1 - lands);
  return {
    place,
    eye: place + glide(partOf(since, WORKS + STOPS, FITS + GOES)),
    work: {
      at: place + glide(goes),
      high: JUMP.high * 4 * goes * (1 - goes),
      flat: JUMP.flatter * weight,
    },
    gives: JUMP.gives * weight,
    piece: (each) => ({
      ...fitted(each > place ? fits : 1),
      runs: each > place || (each === place && since < WORKS),
    }),
  };
}

/** What the line shows at one time of its own, in milliseconds. */
export const momentAt = (time: number): Moment => (time < TOUCHES ? openingAt(time) : lifeAt(time));
