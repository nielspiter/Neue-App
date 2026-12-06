import { ProviderError, rejectsTemperature, type Thinking, type VisionProvider, type VisionRequest } from "./types.ts";

const BASE = "https://generativelanguage.googleapis.com/v1beta/models/";

/**
 * Google Gemini über die bezahlte Entwickler-Schnittstelle (generateContent), ohne Zusatzpaket: ein einfacher
 * HTTPS-Aufruf. Der Schlüssel steht nur im Kopf der Anfrage, nie in der Adresse. Der Proxy speichert nichts.
 *
 * STAND 2.12.2026: vorbereitet, noch nie mit echtem Schlüssel aufgerufen. Die Feldnamen (systemInstruction,
 * inlineData, generationConfig.responseJsonSchema) sind noch nicht gegen die aktuelle Anleitung von Google geprüft
 * (die Seite war aus der Arbeitsumgebung nicht lesbar). Google führt generateContent inzwischen als „Legacy" neben
 * einer neueren Schnittstelle (Interactions). Vor dem ersten echten Einsatz: Anleitung lesen, einen Probe-Aufruf machen.
 * NACHTRAG 4.12.2026: Der Test-Strang hat echte Aufrufe gemacht. Die Denk-Grenze (`thinkingConfig`) ist gegen die
 * Anleitung „Gemini thinking" (ai.google.dev, Stand 4.12.2026) geprüft.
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
    // Bei Antwort 400 schrittweise einfacher werden und für später merken, was das Modell annimmt:
    // erst das Schema in Googles älterer Schreibweise, dann zusätzlich ohne `temperature`.
    // Zuletzt ohne Denk-Grenze, falls das Modell die Angabe nicht kennt (dann teurer, aber die Auswertung klappt).
    const attempts: [boolean, boolean, boolean][] = [];
    const fixed = req.deterministic === true && !rejectsTemperature.has(key);
    const limited = req.thinking !== undefined && !rejectsThinking.has(key);
    if (!needsPlainSchema.has(key)) attempts.push([fixed, false, limited]);
    attempts.push([fixed, true, limited]);
    if (fixed) attempts.push([false, true, limited]);
    if (limited) attempts.push([false, true, false]);
    let last: unknown;
    for (const [withTemperature, plain, withThinking] of attempts) {
      try {
        const text = await this.call({ ...req, thinking: withThinking ? req.thinking : undefined }, withTemperature, plain);
        if (plain) needsPlainSchema.add(key);
        if (fixed && !withTemperature) {
          rejectsTemperature.add(key);
          console.warn("temperature abgelehnt: " + key);
        }
        if (limited && !withThinking) {
          rejectsThinking.add(key);
          console.warn("Denk-Grenze abgelehnt: " + key);
        }
        return text;
      } catch (err) {
        last = err;
        if (!(err instanceof ProviderError && err.message.startsWith("google_400"))) throw err;
      }
    }
    throw last;
  }

  /**
   * Der Anfrage-Körper, getrennt, damit Tests ihn ohne Netz prüfen können. Reihenfolge wie in der Messung des
   * Test-Strangs: erst der Text, dann die Fotos. `plain` = Schema in Googles älterer Schreibweise (`responseSchema`).
   */
  static body(req: VisionRequest, fixed: boolean, plain = false, model = ""): Record<string, unknown> {
    const thinking = thinkingConfig(model, req.thinking);
    return {
      systemInstruction: { parts: [{ text: req.system }] },
      contents: [
        {
          role: "user",
          parts: [
            { text: req.userText },
            ...req.imagesBase64.map((data) => ({ inlineData: { mimeType: "image/jpeg", data } })),
          ],
        },
      ],
      generationConfig: {
        responseMimeType: "application/json",
        ...(plain ? { responseSchema: plainSchema(req.schema) } : { responseJsonSchema: req.schema }),
        ...(fixed ? { temperature: 0 } : {}),
        ...(thinking ? { thinkingConfig: thinking } : {}),
      },
    };
  }

  private async call(req: VisionRequest, fixed: boolean, plain: boolean): Promise<string> {
    let response: Response;
    try {
      response = await this.fetcher(`${BASE}${this.model}:generateContent`, {
        method: "POST",
        headers: { "content-type": "application/json", "x-goog-api-key": this.apiKey },
        body: JSON.stringify(GoogleProvider.body(req, fixed, plain, this.model)),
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

/** Modelle, die die Denk-Grenze ablehnen. Gemerkt, damit nicht jede Anfrage erst scheitert. */
export const rejectsThinking = new Set<string>();

/**
 * Denk-Grenze in Googles Schreibweise (generationConfig.thinkingConfig, Stand Anleitung 4.12.2026):
 * Gemini 2.5 kennt nur `thinkingBudget` (Token; 2.5 Pro mindestens 128, Flash-Lite mindestens 512 oder 0 = aus),
 * ab Gemini 3 gilt `thinkingLevel` (minimal/low/medium/high; nicht jedes Modell kennt jede Stufe). Beides zusammen
 * lehnt Google ab, darum steht immer nur eines drin. Fehlt die Angabe, bleibt alles beim Standard des Modells.
 */
export function thinkingConfig(model: string, thinking: Thinking | undefined): Record<string, unknown> | undefined {
  if (!thinking || (thinking.level === undefined && thinking.budget === undefined)) return undefined;
  const name = model.toLowerCase();
  if (/gemini-2\./.test(name)) {
    const steps = { minimal: 0, low: 1024, medium: 4096, high: 8192 } as const;
    let budget = Math.round(thinking.budget ?? steps[thinking.level ?? "low"]);
    if (name.includes("pro")) budget = Math.max(budget, 128);
    else if (name.includes("lite") && budget > 0) budget = Math.max(budget, 512);
    return { thinkingBudget: Math.min(Math.max(budget, 0), 24576) };
  }
  if (thinking.level) return { thinkingLevel: thinking.level };
  const budget = thinking.budget ?? 0;
  return { thinkingLevel: budget <= 0 ? "minimal" : budget <= 2048 ? "low" : budget <= 8192 ? "medium" : "high" };
}

/** Modelle, die das Schema nur in Googles älterer Schreibweise annehmen. Gemerkt, damit nicht jede Anfrage erst scheitert. */
export const needsPlainSchema = new Set<string>();

/**
 * Unser Schema in Googles älterer Schreibweise (`responseSchema`), die nur einen Teil von JSON Schema versteht.
 * Unsere Rezepte nutzen nur type, properties, required, enum, items und additionalProperties: Nur das Letzte kennt
 * die ältere Schreibweise nicht. Es fällt weg (alle Felder bleiben Pflicht), dafür hält `propertyOrdering` die
 * Reihenfolge der Felder fest. Ein unbekanntes Schlüsselwort wird nicht stillschweigend verschluckt, sondern gemeldet.
 */
export function plainSchema(schema: unknown): unknown {
  if (Array.isArray(schema)) return schema.map(plainSchema);
  if (!schema || typeof schema !== "object") return schema;
  const node = schema as Record<string, unknown>;
  const out: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(node)) {
    if (key === "additionalProperties") continue;
    if (key === "properties" && value && typeof value === "object") {
      out.properties = Object.fromEntries(Object.entries(value as Record<string, unknown>).map(([name, sub]) => [name, plainSchema(sub)]));
      out.propertyOrdering = Object.keys(value as Record<string, unknown>);
    } else if (key === "items") {
      out.items = plainSchema(value);
    } else if (key === "type" || key === "required" || key === "enum" || key === "description") {
      out[key] = value;
    } else {
      throw new ProviderError("google_schema_unsupported", false);
    }
  }
  return out;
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
