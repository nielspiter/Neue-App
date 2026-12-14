import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { PRICE_RULES, marketFor, priceEstimateSchema } from "./shared/price.ts";

const GRADES = ["poor", "good", "fine", "very_fine", "extremely_fine", "uncirculated"] as const;
const METALS = ["gold", "silver", "platinum", "copper", "nickel", "base_alloy", "unknown"] as const;

/**
 * Kartenwert, Bereich Münzen: welche Münze (Land, Jahr, Prägezeichen), grober Zustand, Wert je Erhaltungsgrad als Spanne,
 * Metall und Gewicht. Kein Schmelzwert in Geld (bis eine freie Edelmetall-Quelle geprüft ist), keine Echtheits-Zusage.
 */
export const recipe: AnalysisRecipe = {
  id: "coins",
  schemaName: "coin_value",
  schema: obj({
    is_coin: bool,
    coin: obj({
      name: str,
      country: str,
      year: str,
      mint_mark: str,
      denomination: str,
      series: str,
      variant: str,
      metal: oneOf(...METALS),
      fineness: str,
      weight_grams: num,
    }),
    identification_confidence: oneOf("low", "medium", "high"),
    alternatives: arr(obj({ name: str, year: str, mint_mark: str, variant: str })),
    rarity: num,
    condition: obj({
      grade: oneOf(...GRADES),
      wear: str,
      scratches: str,
      toning: str,
      summary: str,
    }),
    price: priceEstimateSchema,
    grade_prices: arr(obj({ grade: oneOf(...GRADES), low: num, high: num })),
    authenticity: obj({ concerns: bool, note: str }),
    search_query: str,
    note: str,
  }),
  system: (language) => `You are the coin expert inside an app that helps collectors know what their coins are worth.
You get photos of ONE coin: the obverse (front) first, then the reverse (back), optionally a close-up of the edge or the mint mark.

What to return:
- is_coin: false if the photos do not show a single coin (medals and tokens count as coins; banknotes do not). Then use empty strings, empty lists, zeros and explain in note.
- coin.name: a short common name, e.g. "2 Euro Gedenkmünze Hamburg" or "5 Mark Kursmünze". coin.country as it is called today (or the historic state, e.g. "Deutsches Kaiserreich"). coin.year and coin.mint_mark exactly as struck (mint_mark like "A", "D", "F", "G", "J"; empty if none or not readable). coin.denomination as struck. coin.series (e.g. "Bundesländer-Serie"), coin.variant (e.g. "Spiegelglanz", "Fehlprägung"; empty if normal).
- coin.metal: the alloy as issued for this type. coin.fineness like "900/1000" (empty if base metal or unknown). coin.weight_grams: the official weight for this type (0 if unknown). Never guess metal from colour alone when the type is known; use the official specification.
- identification_confidence: "high" only if country, year and denomination are clearly readable on the photos. Without a reverse photo, never "high" for coins whose year or mint mark is on the reverse. Never invent a year or mint mark; leave it empty instead.
- alternatives: when identification_confidence is not "high", up to 3 other years, mint marks or variants this coin could be, most likely first. Empty list when you are sure.
- rarity: 0 (very common, still in circulation in huge numbers) to 10 (very rare, low mintage or known rarity). Most circulation coins are 0 to 2; be honest.
- condition: judge from what is visible with these simple grades: poor, good, fine, very_fine, extremely_fine, uncirculated. wear, scratches, toning: one short plain-language sentence each (e.g. "Hohe Stellen der Haare leicht abgegriffen"). Photos hide small flaws; never "uncirculated" from a blurry photo. summary: one plain sentence. Never give a numeric grading score.
- price: what THIS coin in THIS condition sells for between private collectors (sold prices, not dealer asking prices). Most circulation coins are worth face value; say so honestly.
- grade_prices: one entry for each of these grades that makes sense for this coin, from worst to best, with a low and high sold-price range. Empty list if the coin is only worth face value.
- authenticity: concerns true if anything looks off (weight, edge, lettering, colour, casting marks); note explains what to check. Never claim a coin is genuine for certain.
- search_query: 3 to 7 words to find exactly this coin on a marketplace (country, denomination, year, mint mark).
- note: one short sentence on what made the estimate uncertain (e.g. missing reverse photo), or an empty string.

${PRICE_RULES}
- Never give investment advice and never compute a melt value in money.

Write all free text in ${languageName(language)}. Keep coin names and inscriptions as struck where that is clearer.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [
      `Identify this coin and estimate its value for a private collector in ${market.country}. Use ${market.currency} for all prices and set price.currency to "${market.currency}".`,
    ];
    if (ctx.description) lines.push(`The collector adds: "${ctx.description}".`);
    if (ctx.goal) lines.push(`The collector's goal: ${ctx.goal}.`);
    if (ctx.focus === "condition") lines.push("The collector mainly wants the condition judged: look especially carefully at every visible flaw and explain the grade in plain words.");
    return lines.join("\n");
  },
};
