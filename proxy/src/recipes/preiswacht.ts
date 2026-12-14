import { bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Preiswacht: Preisschild im Laden oder Bildschirmfoto eines Angebots auslesen (Produkt, Marke, Laden, Preis, Währung).
 * Die App speichert daraus eine Wache auf dem iPhone. Keine Bewertung, keine Kaufempfehlung.
 */
export const recipe: AnalysisRecipe = {
  id: "preiswacht",
  version: "1",
  schemaName: "price_tag_reading",
  schema: obj({
    is_offer: bool,
    product: str,
    brand: str,
    shop: str,
    price: num,
    currency: str,
    old_price: num,
    url: str,
    confidence: oneOf("high", "medium", "low"),
    note: str,
  }),
  system: (language) => `You read price information from one photo for a price-alert app. The photo shows either a shelf price tag or label in a physical store, a printed flyer, or a screenshot of an online shop, marketplace or comparison page.
Return exactly what is visible; never guess a price that is not shown.
- is_offer: true only if a concrete product and its current selling price are visible.
- product: the product name as shown, including model and size/variant (e.g. "WH-1000XM5, black" or "Whole milk 1 l"). Without the brand if brand is separate.
- brand: the brand if visible, otherwise "".
- shop: store or shop name if visible (logo text, receipt header, website name in a screenshot), otherwise "".
- price: the current price the buyer pays now (the sale price if a crossed-out price is shown). Use a dot as decimal separator. 0 if not visible.
- currency: ISO 4217 code (EUR, CHF, GBP, PLN, USD …). Infer from the symbol; "" if unknown.
- old_price: a crossed-out or "was" price if shown, otherwise 0. Ignore unit prices (per kg/l) for price and old_price.
- url: a full product URL only if it is clearly readable in a screenshot address bar, otherwise "".
- confidence: how sure you are about the price.
- note: one short sentence in ${languageName(language)} only if something is unclear (e.g. two prices, member price, price per unit), otherwise "".`,
  userText: (ctx) => {
    const lines = ["Read the product and price from this photo."];
    if (ctx.description) lines.push(`The user adds: "${ctx.description}".`);
    return lines.join("\n");
  },
};
