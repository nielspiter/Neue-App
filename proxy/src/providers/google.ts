import { ProviderError, rejectsTemperature, type VisionProvider, type VisionRequest } from "./types.ts";

const BASE = "https://generativelanguage.googleapis.com/v1beta/models/";

/**
 * Google Gemini über die bezahlte Entwickler-Schnittstelle (generateContent), ohne Zusatzpaket: ein einfacher
 * HTTPS-Aufruf. Der Schlüssel steht nur im Kopf der Anfrage, nie in der Adresse. Der Proxy speichert nichts.
 *
 * STAND 2.12.2026: vorbereitet, noch nie mit echtem Schlüssel aufgerufen. Die Feldnamen (systemInstruction,
 * inlineData, generationConfig.responseJsonSchema) sind noch nicht gegen die aktuelle Anleitung von Google geprüft
 * (die Seite war aus der Arbeitsumgebung nicht lesbar). Google führt generateContent inzwischen als „Legacy" neben
 * einer neueren Schnittstelle (Interactions). Vor dem ersten echten Einsatz: Anleitung lesen, einen Probe-Aufruf machen.
 */
export class GoogleProvider implements VisionProvider {
  readonly name = "google";
  private apiKey: string;
  private model: string;
  private fetcher: typeof fetch;

  constructor(apiKey: string, model: string, fetcher: typeof fetch = fetch) {
    this.apiKey = apiKey;
    this.model = model;
    this.fetcher = fetcher;
  }

  async analyze(req: VisionRequest): Promise<string> {
    if (!/^[A-Za-z0-9._-]{1,80}$/.test(this.model)) throw new ProviderError("missing_google_model", false);
    const key = `google:${this.model}`;
    const fixed = req.deterministic === true && !rejectsTemperature.has(key);
    try {
      return await this.call(req, fixed);
    } catch (err) {
      // Nimmt ein Modell `temperature` nicht an (Antwort 400): einmal ohne, und für später merken.
      if (fixed && err instanceof ProviderError && err.message.startsWith("google_400")) {
        rejectsTemperature.add(key);
        console.warn("temperature abgelehnt: " + key);
        return await this.call(req, false);
      }
      throw err;
    }
  }

  /** Der Anfrage-Körper, getrennt, damit Tests ihn ohne Netz prüfen können. */
  static body(req: VisionRequest, fixed: boolean): Record<string, unknown> {
    return {
      systemInstruction: { parts: [{ text: req.system }] },
      contents: [
        {
          role: "user",
          parts: [
            ...req.imagesBase64.map((data) => ({ inlineData: { mimeType: "image/jpeg", data } })),
            { text: req.userText },
          ],
        },
      ],
      generationConfig: {
        responseMimeType: "application/json",
        responseJsonSchema: req.schema,
        ...(fixed ? { temperature: 0 } : {}),
      },
    };
  }

  private async call(req: VisionRequest, fixed: boolean): Promise<string> {
    let response: Response;
    try {
      response = await this.fetcher(`${BASE}${this.model}:generateContent`, {
        method: "POST",
        headers: { "content-type": "application/json", "x-goog-api-key": this.apiKey },
        body: JSON.stringify(GoogleProvider.body(req, fixed)),
        signal: AbortSignal.timeout(45_000),
      });
    } catch {
      throw new ProviderError("google_network", true);
    }
    let data: unknown;
    try {
      data = await response.json();
    } catch {
      data = undefined;
    }
    if (!response.ok) throw googleError(response.status, (data as { error?: { status?: unknown } } | undefined)?.error?.status);
    return GoogleProvider.text(data);
  }

  /** Holt den Antwort-Text heraus; eine gesperrte oder leere Antwort wird als Fehler gemeldet. */
  static text(data: unknown): string {
    const body = (data ?? {}) as {
      promptFeedback?: { blockReason?: string };
      candidates?: { finishReason?: string; content?: { parts?: { text?: string; thought?: boolean }[] } }[];
    };
    if (body.promptFeedback?.blockReason) throw new ProviderError("refused", false);
    const candidate = body.candidates?.[0];
    const text = (candidate?.content?.parts ?? []).filter((part) => !part.thought).map((part) => part.text ?? "").join("");
    if (text) return text;
    const reason = candidate?.finishReason ?? "";
    if (/SAFETY|BLOCKLIST|PROHIBITED_CONTENT|SPII|RECITATION/.test(reason)) throw new ProviderError("refused", false);
    throw new ProviderError("empty_response", true);
  }
}

/**
 * Fehler von Google als kurze Meldung: nur Status und der kurze Fehlercode (kein Text, kein Schlüssel).
 * 429 heißt bei Google sowohl „zu schnell" als auch „Kontingent aufgebraucht"; beides wird als später erneut
 * versuchbar gemeldet, weil sich das nicht sicher unterscheiden lässt.
 */
export function googleError(status: number | undefined, rawCode: unknown): ProviderError {
  const code = typeof rawCode === "string" && /^[A-Z_]{1,40}$/.test(rawCode) ? rawCode.toLowerCase() : "";
  const retryable = status === 429 || (status ?? 500) >= 500;
  return new ProviderError(`google_${status ?? "error"}${code ? "_" + code : ""}`, retryable);
}
