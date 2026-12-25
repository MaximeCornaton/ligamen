import { languagesOf } from "menisk/site/kit/language.ts";
import { STORE } from "./light.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES } from "./text/words.ts";

/** The language of the page, said by its address: /en/ and /fr/ (build.ts). */
export const { first, settle, onReturn } = languagesOf({
  codes: LANGUAGE_CODES,
  defaultLanguage: DEFAULT_LANGUAGE,
  store: STORE,
  homeOf: (path) => path,
});
