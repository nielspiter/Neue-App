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
    const key = `anthropic:${this.model}`;
    const fixed = req.deterministic === true && !rejectsTemperature.has(key);
    try {
      return await this.call(req, fixed);
    } catch (err) {
      // Manche Modelle nehmen `temperature` nicht an (Antwort 400). Dann einmal ohne, und für später merken.
      if (fixed && err instanceof Anthropic.APIError && err.status === 400) {
        rejectsTemperature.add(key);
        console.warn("temperature abgelehnt: " + key);
        try {
          return await this.call(req, false);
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
    const response = await this.client.messages.create({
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
    });
    if (response.stop_reason === "refusal") throw new ProviderError("refused", false);
    for (const block of response.content) {
      if (block.type === "text") return block.text;
    }
    throw new ProviderError("empty_response", true);
  }
}
