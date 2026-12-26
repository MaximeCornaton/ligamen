import { MARKETPLACE } from "./program.ts";

const [owner = "", repository = ""] = MARKETPLACE.split("/");
/** Where GitHub serves this page. */
export const SITE = `https://${owner.toLowerCase()}.github.io/${repository}/`;
/** Who made Ligamen and its site: said by the footer and by what a crawler reads. */
export const AUTHOR = {
  name: "Maxime Cornaton",
  url: "https://maximecornaton.github.io/",
} as const;
export const MENISK = "https://maximecornaton.github.io/menisk/";
export const SOURCE = `https://github.com/${MARKETPLACE}`;
/** Where to read a file of the repository, by its path. */
export const fileAt = (path: string) => `${SOURCE}/blob/main/${path}`;
export const LICENCE = fileAt("LICENSE");
export const SECURITY = fileAt("SECURITY.md");
export const RELEASES = `${SOURCE}/releases`;
