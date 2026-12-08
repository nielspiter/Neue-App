import Anthropic from "@anthropic-ai/sdk";
import { ProviderError, rejectsTemperature, type VisionProvider, type VisionRequest } from "./types.ts";

export class AnthropicProvider implements VisionProvider {
  readonly name = "anthropic";
  private client: Anthropic;

  private model: string;

  constructor(apiKey: string, model: string) {
    this.model = model;
    this.client = new Anthropic({ apiKey, maxRetries: 1, timeout: 45_000 });
  }

  async analyze(req: VisionRequest): Promise<string> {
    return this.withTemperatureFallback(req, (fixed) => this.call(req, fixed));
  }

  /** Wie `analyze`, liefert die Antwort aber Stück für Stück (`onText`), sobald Anthropic sie schickt. */
  async analyzeStream(req: VisionRequest, onText: (delta: string) => void): Promise<string> {
    return this.withTemperatureFallback(req, (fixed) => this.callStreaming(req, fixed, onText));
  }

  private async withTemperatureFallback(req: VisionRequest, call: (fixed: boolean) => Promise<string>): Promise<string> {
    const key = `anthropic:${this.model}`;
    const fixed = req.deterministic === true && !rejectsTemperature.has(key);
    try {
      return await call(fixed);
    } catch (err) {
      // Manche Modelle nehmen `temperature` nicht an (Antwort 400). Dann einmal ohne, und für später merken.
      if (fixed && err instanceof Anthropic.APIError && err.status === 400) {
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
    if (err instanceof Anthropic.APIError) {
      const retryable = err.status === 429 || (err.status ?? 500) >= 500;
      return new ProviderError(`anthropic_${err.status ?? "error"}`, retryable);
    }
    return new ProviderError("anthropic_network", true);
  }

  private async call(req: VisionRequest, fixed: boolean): Promise<string> {
    const response = await this.client.messages.create(this.params(req, fixed));
    if (response.stop_reason === "refusal") throw new ProviderError("refused", false);
    for (const block of response.content) {
      if (block.type === "text") return block.text;
    }
    throw new ProviderError("empty_response", true);
  }

  /**
   * Gleiche Anfrage wie `call`, nur mit `stream: true`. Gesammelt wird nur der erste Textblock (wie bei `call`).
   * Eine Ablehnung des Modells (stop_reason "refusal") gilt wie dort als Fehler, auch wenn schon Text kam.
   */
  private async callStreaming(req: VisionRequest, fixed: boolean, onText: (delta: string) => void): Promise<string> {
    const stream = await this.client.messages.create({ ...this.params(req, fixed), stream: true });
    let text = "";
    let textBlock: number | undefined;
    let stop: string | null | undefined;
    for await (const event of stream) {
      if (event.type === "content_block_start" && event.content_block.type === "text" && textBlock === undefined) {
        textBlock = event.index;
      } else if (event.type === "content_block_delta" && event.index === textBlock && event.delta.type === "text_delta") {
        text += event.delta.text;
        onText(event.delta.text);
      } else if (event.type === "message_delta") {
        stop = event.delta.stop_reason;
      }
    }
    if (stop === "refusal") throw new ProviderError("refused", false);
    if (!text) throw new ProviderError("empty_response", true);
    return text;
  }

  private params(req: VisionRequest, fixed: boolean): Anthropic.MessageCreateParamsNonStreaming {
    return {
      model: this.model,
      max_tokens: 8000,
      system: req.system,
      output_config: { effort: "low", format: { type: "json_schema", schema: req.schema } },
      ...(fixed ? { temperature: 0 } : {}),
      messages: [
        {
          role: "user",
          content: [
            ...req.imagesBase64.map((data) => ({
              type: "image" as const,
              source: { type: "base64" as const, media_type: "image/jpeg" as const, data },
            })),
            { type: "text", text: req.userText },
          ],
        },
      ],
    };
  }
}
