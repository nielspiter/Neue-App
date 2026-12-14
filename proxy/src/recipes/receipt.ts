import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { marketFor } from "./shared/price.ts";

/** Feste Kategorien; die App übersetzt die Namen und ordnet sie den Töpfen zu. */
export const RECEIPT_CATEGORIES = [
  "groceries", "drugstore", "eating_out", "transport", "fuel", "household", "clothing", "health",
  "leisure", "kids", "pets", "electronics", "gifts", "other",
] as const;

/**
 * Monatsrest (Haushaltsbuch): Foto eines Kassenbons oder einer Quittung. Liest nur, was gedruckt ist:
 * Geschäft, Datum, Endsumme, Zahlart und auf Wunsch die Posten; schlägt eine Kategorie vor. Die App bucht erst nach
 * Bestätigung durch den Nutzer. Das Foto wird nicht gespeichert (Proxy speichert nichts).
 */
export const recipe: AnalysisRecipe = {
  id: "receipt",
  schemaName: "receipt_reading",
  version: "1",
  detail: "high",
  schema: obj({
    is_receipt: bool,
    merchant: str,
    date: str,
    total: num,
    currency: str,
    payment: oneOf("cash", "card", "unknown"),
    category: oneOf(...RECEIPT_CATEGORIES),
    items: arr(obj({
      text: str,
      amount: num,
      category: oneOf(...RECEIPT_CATEGORIES),
    })),
    unreadable: arr(str),
    confidence: oneOf("high", "medium", "low"),
    note: str,
  }),
  system: (language) => `You read a shop receipt (till receipt, invoice slip or handwritten quittance) for a private household budget book.

Rules:
- is_receipt: false if the photo is not a receipt (for example a menu, a letter, a product). Then total 0, items empty, explain in note.
- merchant: the shop name as printed (shortened to the name, no address), "" if not readable.
- date: purchase date as printed in ISO format YYYY-MM-DD, "" if not readable. Never invent a date.
- total: the final amount paid as printed (the line usually called total, Summe, zu zahlen, TOTAL). Not the subtotal, not the amount given,
  not the change. 0 if not readable. currency: ISO code as printed or implied by the country.
- payment: cash if cash given/change is printed, card if a card payment block is printed, otherwise unknown.
- category: the one best category for the whole receipt (supermarket food = groceries, pharmacy/drugstore items = drugstore, restaurant/café/bakery
  eaten on the spot = eating_out, bakery to take home = groceries, petrol station fuel = fuel, tickets = transport).
- items: every purchased line in printed order, at most 40, text shortened to the essentials as printed, amount = line total (negative for discounts,
  deposit returns), category per item. Leave out tax summary lines, totals and payment lines.
- unreadable: short notes on what could not be read (for example "date", "line 4 amount").
- confidence: high if the total and date are clearly readable, medium if one is uncertain, low if the total is uncertain.
- Read only what is printed; never guess an amount. If the sum of the items does not match the total, keep the printed total and say so in note.
- note: one short sentence in plain words, "" if nothing to add.

Write note and unreadable in ${languageName(language)}. Keep item texts as printed.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [`Read this receipt from ${market.country}.`];
    if (ctx.currency) lines.push(`The user's budget currency is ${ctx.currency}.`);
    if (ctx.items === "no") lines.push("The user does not need the single items; return items as an empty list.");
    return lines.join("\n");
  },
};
