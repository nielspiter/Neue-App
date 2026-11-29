export interface AnalysisRecipe {
  /** Muss zur App-ID in der iOS-App passen (AppRecipe.id). */
  id: string;
  schemaName: string;
  schema: Record<string, unknown>;
  system(language: string): string;
  /** Baut den Nutzertext aus dem (bereinigten) Kontext der App. */
  userText(context: Record<string, string>, language: string): string;
  /** Fassung des Rezepts; bei jeder inhaltlichen Änderung hochzählen. Wird mit dem Ergebnis gemeldet. */
  version?: string;
  /**
   * "strong" = das stärkere Modell (Einstellung OPENAI_MODEL_STRONG bzw. ANTHROPIC_MODEL_STRONG), für Rezepte, bei denen
   * Genauigkeit der Kern ist. Solange der Inhaber kein stärkeres Modell eingetragen hat, läuft weiter das Standard-Modell.
   */
  model?: "strong";
  /** "high" = Fotos genauer ansehen (kleine Schrift). Kostet etwas mehr je Auswertung. */
  detail?: "auto" | "high";
  /**
   * Erlaubt Anfragen ohne Foto: Der Text des Nutzers steht dann in `context.description`. Auch Rückfragen zum letzten
   * Ergebnis gehen dann ohne Foto: Frage in `context.user_question`, Zusammenfassung des Ergebnisses in
   * `context.previous_result` (der Kern hängt beides selbst an den Nutzertext an).
   */
  allowsTextOnly?: boolean;
  /**
   * Zufall herausnehmen (temperature 0), damit dasselbe Foto denselben Preis, dieselben Kalorien, dasselbe Urteil gibt.
   * Standard: an. Nur für Rezepte abschalten, die bewusst jedes Mal anders schreiben sollen (`false`).
   */
  deterministic?: boolean;
  /**
   * Nachschritt nach der Antwort des Modells: rechnet nach festen Regeln nach (z. B. die Preisspanne aus Art, Marke,
   * Zustand und Neupreis). So kann eine Zahl beim selben Foto nur noch schwanken, wenn ein Merkmal kippt.
   * Das Ergebnis muss weiter zum Schema passen, das die App erwartet.
   */
  finalize?(result: unknown, context: Record<string, string>): unknown;
}

/** Hilfsfunktion: Objekt-Schema im strengen Format (alle Felder Pflicht, keine Extras). */
export function obj(properties: Record<string, unknown>): Record<string, unknown> {
  return { type: "object", properties, required: Object.keys(properties), additionalProperties: false };
}
export const num = { type: "number" };
export const int = { type: "integer" };
export const str = { type: "string" };
export const bool = { type: "boolean" };
export const arr = (items: unknown) => ({ type: "array", items });
export const oneOf = (...values: string[]) => ({ type: "string", enum: values });

export function languageName(code: string): string {
  const base = code.toLowerCase().slice(0, 2);
  const names: Record<string, string> = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", tr: "Turkish", ja: "Japanese" };
  return names[base] ?? "English";
}
