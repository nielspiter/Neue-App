import OpenAI from "openai";
import { ProviderError, type VisionProvider, type VisionRequest } from "./types.ts";

export class OpenAIProvider implements VisionProvider {
  readonly name = "openai";
  private client: OpenAI;

  private model: string;

  constructor(apiKey: string, model: string) {
    this.model = model;
    this.client = new OpenAI({ apiKey, maxRetries: 1, timeout: 45_000 });
  }

  async analyze(req: VisionRequest): Promise<string> {
    try {
      const response = await this.client.responses.create({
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
      });
      const text = response.output_text;
      if (!text) throw new ProviderError("empty_response", true);
      return text;
    } catch (err) {
      if (err instanceof ProviderError) throw err;
      if (err instanceof OpenAI.APIError) {
        const retryable = err.status === 429 || (err.status ?? 500) >= 500;
        throw new ProviderError(`openai_${err.status ?? "error"}`, retryable);
      }
      throw new ProviderError("openai_network", true);
    }
  }
}
