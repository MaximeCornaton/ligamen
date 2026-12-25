import { languagesOf } from "menisk/site/kit/language.ts";
import { STORE } from "./light.ts";
import { PAGES } from "./pages.ts";

/** The language of a page, said by its address: /en/ and /fr/ (pages.ts). */
export const LANGUAGE = languagesOf({ pages: PAGES, store: STORE });
