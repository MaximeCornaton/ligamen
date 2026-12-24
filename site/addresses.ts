import { MARKETPLACE } from "./program.ts";

const [owner = "", repository = ""] = MARKETPLACE.split("/");
/** Where GitHub serves this page. */
export const SITE = `https://${owner.toLowerCase()}.github.io/${repository}/`;
export const MENISK = "https://maximecornaton.github.io/menisk/";
export const SOURCE = `https://github.com/${MARKETPLACE}`;
const FILES = `${SOURCE}/blob/main`;
export const LICENCE = `${FILES}/LICENSE`;
export const SECURITY = `${FILES}/SECURITY.md`;
export const RELEASES = `${SOURCE}/releases`;
export const GUIDE = `${FILES}/docs/usage.md`;
export const ARCHITECTURE = `${FILES}/docs/architecture.md`;
