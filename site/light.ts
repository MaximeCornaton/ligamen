import { storeOf } from "menisk/site/kit/kept.ts";
import { lightsIn } from "menisk/site/kit/light.ts";

/** What the reader chose on an earlier visit: the light and the language. */
export const STORE = storeOf("ligamen");
export const LIGHT = lightsIn(STORE);
