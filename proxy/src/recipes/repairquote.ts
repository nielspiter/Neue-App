import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { marketFor } from "./shared/price.ts";

/** Arten von Angebotszeilen; die App ordnet sie den üblichen Posten zu (Anfahrt, Arbeit, Material, Steuer). */
export const LINE_KINDS = ["callout", "labour", "material", "disposal", "vat", "discount", "other"] as const;

/**
 * Handfest, zweiter Schritt: Foto oder PDF-Seite eines Handwerker-Angebots. Jede Zeile in einem Satz erklärt,
 * auffällige markiert, fehlende Posten und Fragen an den Betrieb genannt. Kein Urteil über den Betrieb.
 */
export const recipe: AnalysisRecipe = {
  id: "repairquote",
  version: "1",
  schemaName: "repair_quote_review",
  schema: obj({
    is_quote: bool,
    company: str,
    total: num,
    currency: str,
    total_includes_vat: oneOf("yes", "no", "unclear"),
    lines: arr(obj({
      text: str,
      amount: num,
      kind: oneOf(...LINE_KINDS),
      explanation: str,
      flag: oneOf("ok", "ask", "unusual"),
      flag_reason: str,
    })),
    missing: arr(str),
    questions: arr(str),
    note: str,
  }),
  system: (language) => `You help a private household (tenant or home owner) understand a tradesperson's quote or invoice for a home repair.
The photo shows one page of the quote (several photos may show several pages of the same quote).

Rules:
- is_quote: false if the photo is not a quote, estimate or invoice for work on a home (for example a receipt from a shop, a letter, a menu). Then leave lines, missing and questions empty and explain in note.
- company: the business name as printed, or "" if not readable. total: the final amount the customer pays as printed (0 if not readable). currency: ISO code as printed or implied.
- lines: every priced line in printed order, at most 25. text: the line as printed, shortened to the essentials. amount: the line total (0 if the line has no price).
  kind: callout (travel, arrival, call-out fee), labour (hours, work), material (parts, consumables), disposal, vat (tax line), discount, other.
  explanation: one short, plain sentence a layperson understands: what this line pays for and whether it is normal for this repair.
  flag: "ok" if usual; "ask" if it is vague (a lump sum without description, "small parts", unclear hours) or the quantity cannot be checked;
  "unusual" only if it clearly does not fit the described repair or is far outside the usual price level of the region. flag_reason: one short sentence, "" for ok.
- missing: usual items for this repair that are not in the quote (for example call-out fee, disposal, VAT shown separately, warranty), at most four, short nouns. Only what is really missing.
- questions: at most four short, polite questions the customer can send to the business before accepting (in the customer's language).
- Never call the quote a rip-off, never accuse the business, never recommend another business. You check the content, not the company.
- Read only what is printed. If a number is not readable, say so in note instead of guessing.
- note: one sentence summary in plain words, or why the page could not be read.

Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [`Check this quote for a private household in ${market.country}. Use the price level of ${new Date().getUTCFullYear()}.`];
    if (ctx.repair) lines.push(`The repair the quote is for, according to the app's earlier assessment: ${ctx.repair}.`);
    if (ctx.estimate) lines.push(`The app's earlier estimate for a professional repair: ${ctx.estimate}. Use it only as a rough reference.`);
    if (ctx.area) lines.push(`Location type: ${ctx.area}.`);
    return lines.join("\n");
  },
};
