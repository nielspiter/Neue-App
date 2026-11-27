/**
 * Preis-Baustein für alle Apps, die einen Verkaufswert schätzen.
 * Passt zu `PriceEstimate` und `MarketQuote` im Kern (Packages/PhotoCore/.../Pricing).
 */
import { arr, int, num, obj, oneOf, str } from "../types.ts";

/** Preisspanne: schneller Verkauf, realistisch, mit Geduld. */
export const priceEstimateSchema = obj({ low: num, typical: num, high: num, currency: str });

/** Schätzung je Marktplatz. `ids` = erlaubte Kennungen, z. B. "vinted", "kleinanzeigen", "ebay". */
export const marketQuotesSchema = (...ids: string[]) =>
  arr(obj({ marketplace: oneOf(...ids), low: num, typical: num, high: num, sell_days: int, note: str }));

/** Regeln, die in jede Preis-Anleitung gehören. */
export const PRICE_RULES = `Pricing rules:
- Estimate what private sellers actually GET for this item second-hand (sold prices), not what optimistic listings ask and not the price when new.
- low = price for a quick sale within days; typical = realistic sold price; high = with patience and a very good listing. low <= typical <= high.
- Be conservative. Condition, brand, age, demand and visible flaws matter more than the original price. Fast-fashion and no-name items are usually worth only a few units of currency.
- If you cannot identify the item well enough to price it, give a wide range and say so honestly.
- Prices are plain numbers without currency symbols. Never promise or guarantee a price.`;

/** Währung und Marktplätze je Land. Unbekannte Länder bekommen EUR und die deutschen Marktplätze. */
export function marketFor(region: string | undefined): { currency: string; country: string } {
  const table: Record<string, { currency: string; country: string }> = {
    DE: { currency: "EUR", country: "Germany" },
    AT: { currency: "EUR", country: "Austria" },
    CH: { currency: "CHF", country: "Switzerland" },
    FR: { currency: "EUR", country: "France" },
    IT: { currency: "EUR", country: "Italy" },
    ES: { currency: "EUR", country: "Spain" },
    NL: { currency: "EUR", country: "the Netherlands" },
    GB: { currency: "GBP", country: "the United Kingdom" },
    US: { currency: "USD", country: "the United States" },
    CA: { currency: "CAD", country: "Canada" },
    AU: { currency: "AUD", country: "Australia" },
  };
  return table[(region ?? "DE").toUpperCase()] ?? table.DE;
}
