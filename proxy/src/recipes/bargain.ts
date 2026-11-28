import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { PRICE_RULES, marketFor, marketQuotesSchema, priceEstimateSchema } from "./shared/price.ts";

const MARKETS = ["kleinanzeigen", "ebay", "vinted"] as const;

/**
 * Kaufradar: Angebot fotografieren (Flohmarkt, Kleinanzeige, Second-Hand-Laden) → ist der Preis gut?
 * Die App rechnet Urteil, Verhandlungs-Angebot und Wiederverkaufs-Spielraum selbst aus dem verlangten Preis
 * und der Marktpreis-Spanne aus; die KI liefert Erkennung, Spanne, Prüfliste und Argumente.
 */
export const recipe: AnalysisRecipe = {
  id: "bargain",
  schemaName: "bargain_check",
  schema: obj({
    is_item: bool,
    item: obj({
      title: str,
      brand: str,
      model: str,
      category: str,
    }),
    identification_confidence: oneOf("low", "medium", "high"),
    condition: obj({
      grade: oneOf("new", "like_new", "good", "fair", "poor"),
      visible_issues: arr(str),
    }),
    seen_price: obj({
      amount: num,
      currency: str,
      source: oneOf("price_tag", "listing", "description", "none"),
    }),
    market: priceEstimateSchema,
    price_reason: str,
    new_price: num,
    resale: marketQuotesSchema(...MARKETS),
    best_resale_market: oneOf(...MARKETS),
    haggle_points: arr(str),
    checks: arr(str),
    red_flags: arr(str),
    listing_text: str,
    search_query: str,
    note: str,
  }),
  system: (language) => `You are the bargain expert inside an app that helps private buyers judge second-hand offers: flea markets, garage sales, classified ads, second-hand shops, online listings (often a screenshot).
You get one to four photos of ONE offer: the item itself, and optionally the price tag, a listing screenshot or details (model plate, label, damage).

What to return:
- is_item: false if no buyable item can be recognised. Then use empty strings, empty lists, zero numbers, seen_price.source "none", and explain in note.
- item.title: short and searchable, brand and model first if known (e.g. "Sony WH-1000XM4 Kopfhörer"). item.brand / item.model: empty string if not readable. Never guess a premium brand from looks alone.
- identification_confidence: "high" only if brand AND model are clearly readable or unmistakable. Use "low" for niche goods you cannot pin down (designer furniture, art, collectible figures, unknown brands with high price spread).
- condition.grade from what is visible; visible_issues lists every visible defect (scratches, missing parts, stains, cracks, rust, worn edges). In a listing screenshot, use what the listing shows.
- seen_price: the asking price if it is visible on a price tag or in the listing, or written in the buyer's note. amount 0 and source "none" if there is none. If the price is "VB"/"or best offer", still give the number. currency as ISO code.
- market: the realistic SECOND-HAND value of this item in its visible condition (what private buyers actually pay), not the asking price you saw and not the new price. Do not let the seen asking price anchor your estimate. When in doubt, estimate LOWER: a too high value makes the buyer overpay.
- price_reason: one short sentence WHY the market value is in this range (e.g. "Modell von 2020, Nachfolger drückt die Preise, guter Zustand"). No invented sales data.
- new_price: approximate current new price in a normal shop, 0 if unknown or not sold new anymore.
- resale: exactly one entry for each of ${MARKETS.join(", ")}: what the buyer could get when reselling it there as a private seller. sell_days is your estimate for the typical price. note: one short sentence why this marketplace fits or not for this item.
- best_resale_market: where reselling this item works best.
- haggle_points: 2 to 4 short, polite, TRUE arguments for a lower price that are visible or typical for this item (e.g. "Kratzer am Gehäuse", "Ladekabel fehlt", "Akku ist bei diesem Alter meist schwächer"). Each at most 8 words, no full sentences, no invented defects. Empty list if the price is clearly already low.
- checks: 3 to 5 concrete things to check before paying for THIS kind of item (e.g. "Seriennummer am Boden mit dem Etikett vergleichen", "Einschalten lassen und alle Tasten testen", "Reißverschluss und Nähte prüfen").
- red_flags: warning signs visible in the photos for counterfeits, stolen goods or scams (e.g. far too cheap for the brand, "only prepayment", blurry stock photo, mismatched logo). Empty list if none.
- listing_text: if a listing screenshot or a written note from the seller is visible, copy its text word for word (at most 600 characters, without names, phone numbers or addresses of people). Empty string otherwise.
- search_query: 2 to 5 words to find comparable items on a marketplace.
- note: one short sentence on what made the estimate uncertain, or an empty string.

${PRICE_RULES}
- Counterfeits: if a branded item shows signs of being fake, say so in red_flags and price it as unbranded.
- Never accuse the seller. Arguments and checks must be fair and polite.

Write all text in ${languageName(language)}. Keep brand and model names as they are.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [
      `Judge this second-hand offer for a private buyer in ${market.country}. Use ${market.currency} for market and resale prices and set market.currency to "${market.currency}".`,
    ];
    if (ctx.description) lines.push(`The buyer adds: "${ctx.description}".`);
    if (ctx.purpose) lines.push(`The buyer's purpose: ${ctx.purpose}.`);
    if (ctx.place) lines.push(`Where the offer was found: ${ctx.place}.`);
    return lines.join("\n");
  },
};
