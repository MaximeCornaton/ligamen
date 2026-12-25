/** What a part of the page tells of, which gives it its colour (page.css): what a person asks, what is done, what stopped,
    what Ligamen says by itself, the work that goes on. */
export const TONES = ["asks", "done", "stops", "tells", "works"] as const;
export type Tone = (typeof TONES)[number];
