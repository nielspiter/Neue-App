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
}

/** Modelle, die `temperature` ablehnen (manche Denk-Modelle). Gemerkt, damit nicht jede Anfrage erst scheitert. */
export const rejectsTemperature = new Set<string>();

export interface VisionProvider {
  readonly name: string;
  /** Liefert das JSON-Ergebnis als Text (vom Modell gemäß Schema erzeugt). */
  analyze(req: VisionRequest): Promise<string>;
}

export class ProviderError extends Error {
  readonly retryable: boolean;
  constructor(message: string, retryable: boolean) {
    super(message);
    this.retryable = retryable;
  }
}
