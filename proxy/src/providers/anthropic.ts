import Anthropic from "@anthropic-ai/sdk";
import { ProviderError, type VisionProvider, type VisionRequest } from "./types.ts";

export class AnthropicProvider implements VisionProvider {
  readonly name = "anthropic";
  private client: Anthropic;

  private model: string;

  constructor(apiKey: string, model: string) {
    this.model = model;
    this.client = new Anthropic({ apiKey, maxRetries: 1, timeout: 45_000 });
  }

  async analyze(req: VisionRequest): Promise<string> {
    try {
      const response = await this.client.messages.create({
        model: this.model,
        max_tokens: 8000,
        system: req.system,
        output_config: { effort: "low", format: { type: "json_schema", schema: req.schema } },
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
    } catch (err) {
      if (err instanceof ProviderError) throw err;
      if (err instanceof Anthropic.APIError) {
        const retryable = err.status === 429 || (err.status ?? 500) >= 500;
        throw new ProviderError(`anthropic_${err.status ?? "error"}`, retryable);
      }
      throw new ProviderError("anthropic_network", true);
    }
  }
}
