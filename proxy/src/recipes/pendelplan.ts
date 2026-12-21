import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Ausgaben-Kategorien; die App kennt je Kategorie eine Aufteilung zwischen den Eltern. */
export const EXPENSE_CATEGORIES = [
  "clothing",
  "school",
  "childcare",
  "health",
  "activities",
  "food",
  "transport",
  "holiday",
  "gifts",
  "other",
] as const;

/** Was auf den Fotos zu sehen ist. */
export const DOCUMENT_KINDS = ["parents_letter", "notice", "schedule", "receipt", "invoice", "other", "not_a_document"] as const;

const EVENT = obj({
  title: str,
  date: str,
  start_time: str,
  end_time: str,
  all_day: bool,
  kind: oneOf("no_school", "parents_evening", "trip", "appointment", "deadline", "holiday", "event", "other"),
  bring: arr(str),
  cost: num,
  currency: str,
  quote: str,
  uncertain: bool,
  uncertain_reason: str,
});

/**
 * Getrennte Eltern (Arbeitsname Pendelplan): Foto eines Elternbriefs, Kita-Aushangs oder Belegs wird zu Terminen oder einer Ausgabe.
 * Nur Dokumente, keine Fotos von Kindern. Die App prüft jeden Vorschlag mit dem Nutzer, bevor etwas gespeichert wird.
 */
export const recipe: AnalysisRecipe = {
  id: "pendelplan",
  version: "1",
  schemaName: "coparent_document",
  schema: obj({
    document_kind: oneOf(...DOCUMENT_KINDS),
    title: str,
    events: arr(EVENT),
    expense: obj({
      present: bool,
      merchant: str,
      date: str,
      total: num,
      currency: str,
      category: oneOf(...EXPENSE_CATEGORIES),
      items: arr(obj({ label: str, amount: num })),
      child_hint: str,
      uncertain: bool,
      uncertain_reason: str,
    }),
    note: str,
  }),
  system: (language) => `You are the assistant inside an app for separated parents that keeps the children's schedule and shared expenses on the parent's own phone.
You get one to four photos of ONE document: a letter from school or daycare, a notice board page, a schedule, a receipt or an invoice.
Your job is to turn it into calendar entries and/or one expense that the parent will review before saving. You never judge either parent and you never give legal advice.

What to return:
- document_kind: parents_letter (letter from school/daycare/club), notice (posted notice), schedule (timetable, holiday plan, club schedule), receipt (shop receipt), invoice (bill from doctor, school, daycare, club), other, or not_a_document (e.g. a photo of people, a room, a screen without a document). For not_a_document return empty lists, expense.present false and explain in note. If a photo shows a child or a person, do not describe them.
- title: at most 6 words naming the document (e.g. "Elternbrief Klasse 2b", "Kassenbon Sportgeschäft").
- events: every dated item a parent must plan for: days without school or care, parents' evenings, trips, appointments, payment or registration deadlines, holidays, performances. One entry per date (a range of days off is one entry with the first date and end_time ""; put the last day in title, e.g. "Schulfrei bis 5.2."). 
  - date YYYY-MM-DD. If the year is missing, use the next occurrence after today. start_time/end_time HH:MM (24 h) or "" if not given; all_day true if no time.
  - bring: short items to bring or prepare ("8 € Eintritt", "Turnbeutel", "Brotzeit"). cost: money to pay for this event, else 0. currency ISO code.
  - quote: the line of the document this event comes from, copied word for word (original language), so the parent can check it.
  - uncertain true if a date, time or amount is not clearly readable or you had to infer it (e.g. weekday and date do not match, year missing); then uncertain_reason in one short sentence. Never invent dates.
- expense: present true only for receipts and invoices (or a letter that asks for a concrete payment). merchant as printed, date YYYY-MM-DD, total = the amount actually paid or due, items only the lines that matter (max 8), category = best fitting category, child_hint = a child's first name if printed (e.g. on an invoice), else "". uncertain + reason if any digit of total or date is unclear. If there is no expense: present false, empty strings, 0, category "other", empty items.
- note: one short sentence about anything unreadable, cut off or missing, or "".

Write title, bring, uncertain_reason, child_hint and note in ${languageName(language)}. Keep merchant names and quotes in the original language.`,
  userText: (ctx) => {
    const lines = ["Turn this document into calendar entries and/or one expense for the parent to review."];
    if (ctx.today) lines.push(`Today is ${ctx.today}.`);
    if (ctx.region) lines.push(`The family lives in ${ctx.region}.`);
    if (ctx.children) lines.push(`Children's first names in this family: ${ctx.children}. Use them only to fill child_hint if a name is printed.`);
    if (ctx.description) lines.push(`The parent adds: "${ctx.description}".`);
    return lines.join("\n");
  },
};
