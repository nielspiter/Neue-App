import OpenAI from "openai";
import { ProviderError, rejectsTemperature, type VisionProvider, type VisionRequest } from "./types.ts";

export class OpenAIProvider implements VisionProvider {
  readonly name = "openai";
  private client: OpenAI;

  private model: string;

  constructor(apiKey: string, model: string) {
    this.model = model;
    this.client = new OpenAI({ apiKey, maxRetries: 1, timeout: 45_000 });
  }

  async analyze(req: VisionRequest): Promise<string> {
    return this.withTemperatureFallback(req, (fixed) => this.call(req, fixed));
  }

  /** Wie `analyze`, liefert die Antwort aber Stück für Stück (`onText`), sobald OpenAI sie schickt. */
  async analyzeStream(req: VisionRequest, onText: (delta: string) => void): Promise<string> {
    return this.withTemperatureFallback(req, (fixed) => this.callStreaming(req, fixed, onText));
  }

  private async withTemperatureFallback(req: VisionRequest, call: (fixed: boolean) => Promise<string>): Promise<string> {
    const key = `openai:${this.model}`;
    const fixed = req.deterministic === true && !rejectsTemperature.has(key);
    try {
      return await call(fixed);
    } catch (err) {
      // Manche Modelle nehmen `temperature` nicht an (Antwort 400). Dann einmal ohne, und für später merken.
      if (fixed && err instanceof OpenAI.APIError && err.status === 400) {
        rejectsTemperature.add(key);
        console.warn("temperature abgelehnt: " + key);
        try {
          return await call(false);
        } catch (second) {
          throw this.wrap(second);
        }
      }
      throw this.wrap(err);
    }
  }

  private wrap(err: unknown): ProviderError {
    if (err instanceof ProviderError) return err;
    if (err instanceof OpenAI.APIError) {
      return openAIError(err.status, err.code);
    }
    return new ProviderError("openai_network", true);
  }

  private async call(req: VisionRequest, fixed: boolean): Promise<string> {
    const response = await this.client.responses.create(this.params(req, fixed));
    const text = response.output_text;
    if (!text) throw new ProviderError("empty_response", true);
    return text;
  }

  /** Gleiche Anfrage wie `call`, nur mit `stream: true`. Der fertige Text kommt aus dem Abschluss-Ereignis. */
  private async callStreaming(req: VisionRequest, fixed: boolean, onText: (delta: string) => void): Promise<string> {
    const stream = await this.client.responses.create({ ...this.params(req, fixed), stream: true });
    let text = "";
    for await (const event of stream) {
      if (event.type === "response.output_text.delta") {
        text += event.delta;
        onText(event.delta);
      } else if (event.type === "response.completed") {
        const done = event.response.output_text;
        if (done) text = done;
      } else if (event.type === "response.incomplete" || event.type === "response.failed" || event.type === "error") {
        throw new ProviderError(event.type === "response.incomplete" ? "openai_incomplete" : "openai_stream_failed", true);
      }
    }
    if (!text) throw new ProviderError("empty_response", true);
    return text;
  }

  private params(req: VisionRequest, fixed: boolean): OpenAI.Responses.ResponseCreateParamsNonStreaming {
    return {
      model: this.model,
      instructions: req.system,
      input: [
        {
          role: "user",
          content: [
            ...req.imagesBase64.map((data) => ({
              type: "input_image" as const,
              image_url: `data:image/jpeg;base64,${data}`,
              detail: (req.detail ?? "auto") as "auto" | "high",
            })),
            { type: "input_text", text: req.userText },
          ],
        },
      ],
      text: { format: { type: "json_schema", name: req.schemaName, schema: req.schema, strict: true } },
      store: false, // nichts beim Anbieter speichern
      // Gleiche feste Anweisung, gleicher Zwischenspeicher: Der Anbieter rechnet den wiederholten Anfang günstiger ab.
      ...(req.cacheKey ? { prompt_cache_key: req.cacheKey } : {}),
      ...(fixed ? { temperature: 0 } : {}),
    };
  }
}

/**
 * Fehler von OpenAI als kurze Meldung. Nur Status und der kurze Fehlercode kommen mit (kein Text, kein Schlüssel),
 * damit man bei 429 sieht, ob es das Minutenlimit ist (rate_limit_exceeded) oder das Guthaben bzw. der Deckel
 * (insufficient_quota). Bei aufgebrauchtem Guthaben hilft kein neuer Versuch.
 */
export function openAIError(status: number | undefined, rawCode: unknown): ProviderError {
  const code = typeof rawCode === "string" && /^[a-z0-9_]{1,40}$/.test(rawCode) ? rawCode : "";
  const empty = code === "insufficient_quota" || code === "credit_balance_exhausted" || code === "billing_hard_limit_reached";
  const retryable = !empty && (status === 429 || (status ?? 500) >= 500);
  return new ProviderError(`openai_${status ?? "error"}${code ? "_" + code : ""}`, retryable, empty);
}
