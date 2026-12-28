/**
 * Pfotencheck nennt nie ein Mittel und nie eine Dosis. Die Anleitung verbietet es der KI; dieser Nachschritt streicht Sätze, die es
 * trotzdem tun. Die App prüft auf dem iPhone noch einmal (`Sources/NoAdvice.swift`).
 */
const DOSE = /\d+([.,]\d+)?\s*(mg|mcg|µg|ml|milligram|millilit|tropfen|drops|gouttes|gotas|gocce|druppels|kropl|tablet|comprim|compress|pastill|ie\b|iu\b)/i;
const DRUG = /paracetamol|acetaminophen|ibuprofen|aspirin|diclofenac|naproxen|prednisolon|[ck]ortison|hydro[ck]ort|dexameth|amoxi[ck]ill|antibioti[kcq]|metacam|meloxicam|rimadyl|carprofen|novalgin|metamizol|cetirizin|diphenhydramin|benadryl|loratadin|omeprazol|bepanthen|betaisodona|povidon|peroxid|teebaum|tea tree|kamillentee|salbe|ointment|pommade|pomada|pomata|zalf|augentropfen|eye drops|ohrentropfen|ear drops|aktivkohle|activated charcoal/i;

export const hasDose = (text: string): boolean => DOSE.test(text);
export const namesMedicine = (text: string): boolean => DOSE.test(text) || DRUG.test(text);

/** Leert Textfelder und kürzt Listen um Einträge, auf die `bad` zutrifft. Andere Felder bleiben unverändert. */
export function dropText(raw: unknown, fields: string[], bad: (text: string) => boolean): unknown {
  if (typeof raw !== "object" || raw === null) return raw;
  const out: Record<string, unknown> = { ...(raw as Record<string, unknown>) };
  for (const field of fields) {
    const value = out[field];
    if (typeof value === "string" && bad(value)) out[field] = "";
    if (Array.isArray(value)) {
      out[field] = value.filter((entry) => !bad(typeof entry === "string" ? entry : Object.values(entry as object).join(" ")));
    }
  }
  return out;
}
