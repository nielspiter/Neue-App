/** Eine Anfrage an ein KI-Modell mit Bild und gewünschtem JSON-Format. */
export interface VisionRequest {
  system: string;
  userText: string;
  imageBase64: string; // JPEG
  schemaName: string;
  schema: Record<string, unknown>;
}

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
