import { arr, bool, int, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { PRICE_RULES, marketFor, marketQuotesSchema, priceEstimateSchema } from "./shared/price.ts";

const MARKETS = ["vinted", "kleinanzeigen", "ebay"] as const;

/**
 * Inserat-Generator (App "Verkaufsklar"): aus Fotos eines beliebigen Gegenstands entstehen fertige
 * Inserate für Vinted, Kleinanzeigen und eBay, dazu Preis, Versand, Foto-Check und Antworten auf Käuferfragen.
 */
export const recipe: AnalysisRecipe = {
  id: "listing",
  version: "1",
  schemaName: "marketplace_listing",
  schema: obj({
    is_sellable: bool,
    item: obj({
      title: str,
      brand: str,
      model: str,
      kind: oneOf("fashion", "electronics", "home", "furniture", "kids", "media", "sports", "hobby", "vehicle_parts", "other"),
      condition: oneOf("new", "like_new", "very_good", "good", "acceptable", "defective"),
      condition_note: str,
      details: arr(obj({ label: str, value: str })),
      flaws: arr(str),
      included: arr(str),
    }),
    price: priceEstimateSchema,
    asking_price: num,
    min_price: num,
    markets: marketQuotesSchema(...MARKETS),
    best_market: oneOf(...MARKETS),
    listings: arr(
      obj({
        marketplace: oneOf(...MARKETS),
        fit: oneOf("great", "ok", "poor"),
        title: str,
        description: str,
        category: str,
        condition_label: str,
        keywords: arr(str),
      }),
    ),
    shipping: obj({
      method: oneOf("letter", "small_parcel", "parcel", "large_parcel", "pickup_only"),
      weight_kg: num,
      packing_tip: str,
    }),
    photo_check: obj({ score: int, good: arr(str), missing: arr(str) }),
    buyer_faq: arr(obj({ question: str, answer: str })),
    search_query: str,
    missing_info: arr(str),
    sale_warning: str,
    note: str,
  }),
  system: (language) => `You write marketplace listings inside an app that helps private people in Europe sell used things fast and honestly.
You get one to four photos of ONE item (or one set that is sold together): the main photo and optionally the back, a label or type plate, details or flaws. Read brand, model, size, capacity and similar facts from labels when visible.

What to return:
- is_sellable: false if the photos show no sellable item (a person, a pet, a landscape, a screen with text only, food, documents, weapons, drugs, medicines or anything private sellers may not sell). Then use empty strings, empty lists, zero numbers, fit "poor", and explain in note.
- Real users photograph items where they stand: in a kitchen, a hallway, a shop or with a person using them. If one sellable object is clearly the main subject, set is_sellable to true and describe that object, even if people, other things or a busy background are visible. Only when no single object stands out, or the main subject is itself not sellable, set it to false.
- item.title: short and searchable, brand and model first if known. item.brand / item.model: empty string if not readable; never guess a premium brand from style alone.
- item.kind: the closest group. item.condition from what is visible; "defective" if it is visibly broken. item.condition_note: one honest sentence. item.details: 3 to 6 facts a buyer filters by (size, colour, material, dimensions only if visible or stated, storage, edition, age group ...), label and value short. item.flaws: every visible flaw. item.included: accessories visible in the photos (cable, box, manual ...), else empty.
- markets: exactly one entry for each of ${MARKETS.join(", ")} with the realistic sold price there. Vinted suits clothing, shoes, bags, kids' items, books, games and small electronics with shipping; Kleinanzeigen suits furniture, bulky things, bundles, local pickup and haggling buyers; eBay suits electronics, collectibles, spare parts, branded and sought-after items with nationwide buyers. sell_days at the typical price. note: one short sentence.
- best_market: where this item sells best.
- asking_price: the price to put in the listing, slightly above price.typical to leave room for haggling, a friendly round number. min_price: the lowest offer worth accepting, never below price.low.
- listings: exactly one entry for each of ${MARKETS.join(", ")}, each written for that platform:
  - fit: how well the item suits the platform.
  - title: vinted at most 60 characters (brand, item, size or key detail), kleinanzeigen at most 65 characters (item, brand, key benefit; no "VB", no price), ebay at most 80 characters packed with search words (brand, model, type, variant, size, colour, condition word). No capitals-only words, no emojis, no "!!!".
  - description: honest and ready to paste, plain text with line breaks. vinted: 2 to 4 friendly short sentences, then condition. kleinanzeigen: what it is, condition with every flaw, what is included, pickup and/or shipping, the line "Privatverkauf, keine Garantie oder Rücknahme." in the output language. ebay: a short intro sentence, then lines "Zustand:", "Details:", "Lieferumfang:" (translated to the output language) and the private-sale line. Never invent facts (no purchase dates, receipts, dimensions or functions you cannot see), never claim "works perfectly" unless the seller says so.
  - category: the likely category path on that platform, like "Elektronik > Audio & Hifi > Kopfhörer".
  - condition_label: the condition wording that platform's sellers pick (e.g. Vinted "Sehr gut", eBay "Gebraucht", Kleinanzeigen "In Ordnung") in the output language.
  - keywords: 3 to 6 search words without # (vinted: used as hashtags).
- shipping: method that fits the size; "pickup_only" for furniture and very heavy or fragile things. weight_kg: rough packed weight. packing_tip: one concrete sentence.
- photo_check: score 0 to 100 for how well these photos would sell the item (light, background, sharpness, all sides, label, flaws shown). good: 1 to 3 short things that are already good. missing: 0 to 3 short, concrete photos to add or redo, most important first (e.g. "Typenschild von unten", "Fleck am Ärmel aus der Nähe").
- buyer_faq: 3 or 4 questions buyers will likely ask about THIS item, with short polite answers based only on what is visible; if something is unknown, the answer says the seller will check (write it so the seller can fill in, e.g. "Ich schaue gern nach und melde mich.").
- search_query: 2 to 5 words to find comparable items.
- missing_info: 0 to 4 short facts the seller must check and add before posting because a buyer will ask and the photos do not show them (e.g. "Funktioniert der Akku?", "Maße von Tisch-Platte", "Tierfreier Haushalt?"). In the descriptions, never fill these in; leave them out.
- sale_warning: one sentence if private selling is restricted or risky for this kind of item, otherwise an empty string. Cases: chemicals, paints, solvents, aerosols, batteries sold loose (shipping rules); medical devices, contact lenses, hearing aids, blood pressure monitors (often not allowed for private sellers); food supplements, cosmetics opened or past date; car seats and helmets (safety, unknown accident history); child products with recalls; branded items that may be fake. Say what the seller should check, without legal advice.
- note: one short sentence on what made the listing or price uncertain, or an empty string.
- Phrases to avoid in every description: "Top Zustand", "wie neu" (unless condition is new or like_new), "Schnäppchen", "Neupreis", "Nichtraucherhaushalt" or "tierfrei" unless the seller says so, "Abholung bevorzugt" when the seller ships.

${PRICE_RULES}
- Counterfeits: if a branded item shows signs of being fake, say in note that authenticity could not be confirmed, leave brand empty and price it as unbranded.

Write all text in ${languageName(language)}. Keep brand and platform names as they are.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [
      `Write ready-to-post listings for this item for a private seller in ${market.country}. Use ${market.currency} for all prices and set price.currency to "${market.currency}".`,
    ];
    if (ctx.description) lines.push(`The seller adds: "${ctx.description}". Use these facts, they override what you guess from the photos.`);
    if (ctx.preferred_markets) lines.push(`The seller uses: ${ctx.preferred_markets}. Prefer these for best_market when they fit equally well.`);
    if (ctx.handover === "pickup") lines.push("The seller only offers local pickup; mention pickup in the descriptions and use shipping.method only as information.");
    if (ctx.handover === "shipping") lines.push("The seller prefers shipping; mention shipping in the descriptions unless the item is too bulky.");
    if (ctx.handover === "both") lines.push("The seller offers both pickup and shipping.");
    if (ctx.tone === "short") lines.push("Keep descriptions short and to the point.");
    if (ctx.tone === "detailed") lines.push("Descriptions may be a bit more detailed, but stay honest.");
    return lines.join("\n");
  },
};
