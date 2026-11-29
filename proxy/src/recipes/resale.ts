import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { PRICE_RULES, marketFor, marketQuotesSchema, priceEstimateSchema } from "./shared/price.ts";

const MARKETS = ["vinted", "kleinanzeigen", "ebay"] as const;

/** Wiederverkaufswert für Kleidung, Schuhe und Accessoires: Marke, Zustand, Preis, Marktplatz, Inseratstext. */
export const recipe: AnalysisRecipe = {
  id: "resale",
  schemaName: "resale_estimate",
  schema: obj({
    is_fashion_item: bool,
    item: obj({
      title: str,
      brand: str,
      category: str,
      size: str,
      color: str,
      material: str,
      audience: oneOf("women", "men", "unisex", "kids", "unknown"),
    }),
    brand_confidence: oneOf("low", "medium", "high"),
    condition: obj({
      grade: oneOf("new_with_tags", "very_good", "good", "fair", "poor"),
      flaws: arr(str),
      summary: str,
    }),
    price: priceEstimateSchema,
    markets: marketQuotesSchema(...MARKETS),
    best_market: oneOf(...MARKETS),
    listing: obj({ title: str, description: str, hashtags: arr(str) }),
    tips: arr(str),
    search_query: str,
    note: str,
  }),
  system: (language) => `You are the resale expert inside an app that helps private people sell second-hand clothing, shoes, bags and accessories.
You get one to four photos of ONE item: the main photo, and optionally the label/tag and close-ups of flaws. Read brand, size and material from labels when visible.

What to return:
- is_fashion_item: false if the photos do not show clothing, shoes, a bag or an accessory. Then use empty strings, empty lists, zero prices, and explain in note.
- item.material only as read from a care label or as printed on the item (e.g. "100 % Baumwolle"); empty string if no label is readable. Never guess material from the look. item.size only if readable on a label, otherwise empty.
- item.title: short and searchable, brand first if known (e.g. "Levi's 501 Jeans"). item.brand: empty string if not recognisable; never guess a luxury brand from style alone.
- brand_confidence: "high" only if a logo or label is clearly readable.
- condition.grade from what is visible; list every visible flaw (stains, pilling, holes, fading, worn soles) in flaws. If you cannot judge well, choose "good" and say so in condition.summary.
- markets: exactly one entry for each of ${MARKETS.join(", ")}. Vinted suits fashion brands and younger buyers; Kleinanzeigen suits local pickup, bundles, children's and outdoor wear and usually sells lower after haggling; eBay suits sought-after, vintage, collectible or expensive branded items. sell_days is your estimate for the typical price. note: one short sentence why this marketplace fits or not.
- best_market: where this item will most likely sell well.
- listing.title: at most 60 characters, brand + item + key detail + size. listing.description: 3 to 5 short honest sentences a private seller can paste: what it is, size and fit, material, condition including every flaw, "private sale". No emojis, no exaggeration, no invented facts (do not invent measurements or a purchase date). The seller confirms brand, size, material and condition in the app, and the app adds them as a list below the description, so do not repeat them as a list. Never mention a brand, size or material in the description that is empty in item. Never write a price in the description. listing.hashtags: 3 to 6 search words without the # sign.
- tips: 2 or 3 concrete things that raise the price or speed for THIS item (e.g. photograph the label, wash and steam, sell as a bundle, wait for the season).
- search_query: 2 to 5 words to find comparable items on a marketplace (brand, model, item type).
- note: one short sentence on what made the estimate uncertain, or an empty string.

${PRICE_RULES}
- Counterfeits: if a luxury item shows signs of being fake, say in note that authenticity could not be confirmed and price it as unbranded.

Write all text in ${languageName(language)}. Keep brand names as they are.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [
      `Estimate the resale value of this item for a private seller in ${market.country}. Use ${market.currency} for all prices and set price.currency to "${market.currency}".`,
    ];
    if (ctx.description) lines.push(`The seller adds: "${ctx.description}".`);
    if (ctx.preferred_markets) lines.push(`The seller already uses: ${ctx.preferred_markets}. Prefer these for best_market when they fit equally well.`);
    if (ctx.goal) lines.push(`The seller's priority: ${ctx.goal}.`);
    return lines.join("\n");
  },
};
