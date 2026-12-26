import type { Thinking } from "../providers/types.ts";
import type { StreamStep } from "../stream.ts";

/** Wer wertet aus? Anbieter ("openai", "anthropic", "google") und Modell. */
export interface ModelTarget {
  provider: string;
  model: string;
}

export interface AnalysisRecipe {
  /** Muss zur App-ID in der iOS-App passen (AppRecipe.id). */
  id: string;
  schemaName: string;
  schema: Record<string, unknown>;
  /**
   * Feste Anweisung. `target` nennt Anbieter und Modell: Ein Rezept darf damit je Modell einen eigenen Text liefern
   * (z. B. Zusatzregeln nur für ein Modell). Wer `target` nicht beachtet, gibt allen Modellen denselben Text.
   */
  system(language: string, target?: ModelTarget): string;
  /** Baut den Nutzertext aus dem (bereinigten) Kontext der App. */
  userText(context: Record<string, string>, language: string, target?: ModelTarget): string;
  /** Fassung je Modell, wenn sich der Text je Modell unterscheidet (z. B. "8g"). Ohne Angabe gilt `version`. */
  versionFor?(target: ModelTarget): string | undefined;
  /**
   * Zweite Meinung: Trifft `wanted` auf das erste Ergebnis zu (z. B. Schätzung unter einer Schwelle), fragt der Proxy
   * ein zweites Modell und nimmt dessen Ergebnis (oder was `choose` daraus macht). Ab Werk aus: Es läuft nur, wenn
   * der Inhaber für dieses Rezept ein zweites Modell einträgt (Einstellung `SECOND_OPINION`). Kostet einen zweiten Aufruf.
   */
  secondOpinion?: {
    wanted(first: unknown, context: Record<string, string>): boolean;
    choose?(first: unknown, second: unknown, context: Record<string, string>): unknown;
  };
  /**
   * Denk-Grenze je Modell, z. B. `(t) => t.provider === "google" ? { level: "low" } : undefined`, damit ein Denk-Modell
   * nicht tausende Token je Foto verbraucht. Ohne Angabe: Standard des Anbieters (wie bisher).
   * Die Einstellung `THINKING` im Proxy geht vor (für Messungen ohne neue Fassung).
   */
  thinking?(target: ModelTarget): Thinking | undefined;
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
   * So viele Zeichen darf der Text des Nutzers (`description`) lang sein. Ohne Angabe: 300. Nur für Rezepte, die ganze
   * Nachrichten lesen; die App muss dieselbe Grenze kennen und vorher Bescheid geben.
   */
  maxDescription?: number;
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
  /**
   * Teil-Ergebnisse während des Wartens (nur wenn die App `stream: true` schickt). `steps` ist die feste Reihenfolge der
   * gemeldeten Felder; jedes Feld kommt erst, wenn seine Grundlage (`needs`) fertig ist, und läuft vorher durch
   * `prepare` (Standard: `finalize`), damit nur Werte erscheinen, die so auch im Endergebnis stehen.
   * `prepare` gibt `undefined` zurück, wenn (noch) nichts gezeigt werden soll. Ohne `stream`: Antwort wie bisher am Stück.
   */
  stream?: {
    steps: StreamStep[];
    prepare?(partial: Record<string, unknown>, context: Record<string, string>): unknown;
  };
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
  const names: Record<string, string> = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", tr: "Turkish", ja: "Japanese", nl: "Dutch", pl: "Polish" };
  return names[base] ?? "English";
}
