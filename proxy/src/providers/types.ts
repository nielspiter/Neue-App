/** Eine Anfrage an ein KI-Modell mit Bild und gewünschtem JSON-Format. */
export interface VisionRequest {
  system: string;
  userText: string;
  /** Ein bis vier Fotos als JPEG (Base64). */
  imagesBase64: string[];
  schemaName: string;
  schema: Record<string, unknown>;
  /** Wie genau das Modell die Fotos ansieht. "high" liest kleine Schrift besser, kostet aber mehr. */
  detail?: "auto" | "high";
  /** Zufall herausnehmen (temperature 0), damit dasselbe Foto dasselbe Ergebnis gibt. */
  deterministic?: boolean;
  /**
   * Kennung für den Zwischenspeicher des Anbieters: gleich für alle Anfragen mit derselben festen Anweisung
   * (Rezept und Sprache, z. B. "gainplate-de"). Enthält nie Nutzerdaten.
   */
  cacheKey?: string;
  /** Wie viel das Modell vor der Antwort „denken" darf (kostet Token). Ohne Angabe: Standard des Anbieters. */
  thinking?: Thinking;
}

/**
 * Denk-Grenze. `level` für neuere Modelle, `budget` (Token) für ältere; der Anbieter rechnet das eine ins andere um,
 * wenn das Modell nur das andere kennt. Bisher nur bei Google wirksam.
 */
export interface Thinking {
  level?: "minimal" | "low" | "medium" | "high";
  budget?: number;
}

/** Modelle, die `temperature` ablehnen (manche Denk-Modelle). Gemerkt, damit nicht jede Anfrage erst scheitert. */
export const rejectsTemperature = new Set<string>();

export interface VisionProvider {
  readonly name: string;
  /** Liefert das JSON-Ergebnis als Text (vom Modell gemäß Schema erzeugt). */
  analyze(req: VisionRequest): Promise<string>;
  /**
   * Wie `analyze`, meldet aber jedes neue Textstück der Antwort, sobald der Anbieter es schickt (`onText`).
   * Liefert am Ende denselben vollständigen Text wie `analyze`. Optional: Anbieter ohne diese Fähigkeit
   * werten wie bisher am Stück aus.
   */
  analyzeStream?(req: VisionRequest, onText: (delta: string) => void): Promise<string>;
}

export class ProviderError extends Error {
  readonly retryable: boolean;
  /** Dienst steht still (z. B. Guthaben leer): Die App zeigt dann die Pause-Meldung, der Versuch zählt nicht. */
  readonly paused: boolean;
  constructor(message: string, retryable: boolean, paused = false) {
    super(message);
    this.retryable = retryable;
    this.paused = paused;
  }
}
