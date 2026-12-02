// Nur für Modellvergleiche in der QA (Niels 2.12.2026: günstigere Modelle parallel testen), nicht im ausgelieferten Proxy.
// Spricht die OpenAI-kompatible Sammel-Schnittstelle von OpenRouter an (Chat Completions, Bild als data-URL,
// festes JSON-Schema über response_format). Quelle: openrouter.ai/docs/guides/features/structured-outputs und
// …/multimodal (gelesen 2.12.2026). Es gehen nur öffentliche Testfotos raus, keine Nutzerdaten.
import { ProviderError, type VisionProvider, type VisionRequest } from "../../proxy/src/providers/types.ts";

export const OPENROUTER_URL = "https://openrouter.ai/api/v1";

export class OpenRouterProvider implements VisionProvider {
  readonly name = "openrouter";
  private apiKey: string;
  private model: string;
  constructor(apiKey: string, model: string) {
    this.apiKey = apiKey;
    this.model = model;
  }

  /** Modelle, für die OpenRouter mit „require_parameters“ keinen Anbieter findet (404): danach ohne diese Bedingung. */
  static ohneZwang = new Set<string>();

  async analyze(req: VisionRequest): Promise<string> {
    try {
      return await this.call(req, !OpenRouterProvider.ohneZwang.has(this.model));
    } catch (err) {
      if (err instanceof ProviderError && err.message === "openrouter_404" && !OpenRouterProvider.ohneZwang.has(this.model)) {
        // Kein Anbieter erfüllt alle Parameter (oft das strenge JSON-Schema). Einmal ohne Zwang versuchen; ob die
        // Antwort dem Schema folgt, zeigt die Auswertung (fehlende Felder zählen als Fehltreffer).
        console.warn(`openrouter: ${this.model} ohne require_parameters`);
        OpenRouterProvider.ohneZwang.add(this.model);
        return this.call(req, false);
      }
      throw err;
    }
  }

  private async call(req: VisionRequest, zwang: boolean): Promise<string> {
    const body = {
      model: this.model,
      messages: [
        { role: "system", content: req.system },
        {
          role: "user",
          content: [
            { type: "text", text: req.userText },
            ...req.imagesBase64.map((data) => ({ type: "image_url", image_url: { url: `data:image/jpeg;base64,${data}` } })),
          ],
        },
      ],
      response_format: { type: "json_schema", json_schema: { name: req.schemaName, strict: true, schema: req.schema } },
      // Nur Anbieter nehmen, die das feste JSON-Format wirklich können (sonst kämen freie Texte zurück).
      provider: { require_parameters: zwang, data_collection: process.env.QA_OR_DATENSAMMLUNG === "allow" || this.model.endsWith(":free") ? "allow" : "deny" },
      ...(req.deterministic ? { temperature: 0 } : {}),
      usage: { include: true },
      // Nachdenken begrenzen (Kostenregel 2.12.): höchstens QA_DENK_MAX Token (Standard 2000), 0 = ohne Grenze.
      ...(Number(process.env.QA_DENK_MAX ?? 2000) > 0 ? { reasoning: { max_tokens: Number(process.env.QA_DENK_MAX ?? 2000) } } : {}),
    };
    let res: Response;
    try {
      res = await fetch(`${OPENROUTER_URL}/chat/completions`, {
        method: "POST",
        headers: { authorization: `Bearer ${this.apiKey}`, "content-type": "application/json", "x-title": "foto-ki-qa" },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(90_000),
      });
    } catch {
      throw new ProviderError("openrouter_network", true);
    }
    if (!res.ok) {
      const code = res.status === 402 ? "credits" : res.status === 429 ? "rate_limit" : String(res.status);
      throw new ProviderError(`openrouter_${code}`, res.status === 429 || res.status >= 500, res.status === 402);
    }
    const data: any = await res.json().catch(() => null);
    let text = data?.choices?.[0]?.message?.content;
    if (Array.isArray(text)) text = text.map((p: any) => p?.text ?? "").join("");
    if (typeof text !== "string" || !text.trim()) throw new ProviderError("empty_response", true);
    // Manche Modelle setzen das JSON in ```json … ```; das Schema-Format verlangt reines JSON.
    return text.trim().replace(/^```(?:json)?\s*/i, "").replace(/\s*```$/, "");
  }
}

/** Prüft vor dem Lauf, ob es das Modell bei OpenRouter gibt und ob es Bild-Eingabe und festes JSON-Format kann. */
export async function checkModel(model: string): Promise<{ ok: boolean; why: string; preis?: { in: number; out: number } }> {
  const res = await fetch(`${OPENROUTER_URL}/models`, { signal: AbortSignal.timeout(30_000) });
  if (!res.ok) return { ok: false, why: `Modellliste nicht erreichbar (${res.status})` };
  const list: any[] = (await res.json())?.data ?? [];
  const m = list.find((x) => x.id === model);
  if (!m) return { ok: false, why: "Modell bei OpenRouter nicht gefunden" };
  const bild = (m.architecture?.input_modalities ?? []).includes("image");
  const params: string[] = m.supported_parameters ?? [];
  const schema = params.includes("structured_outputs") || params.includes("response_format");
  const preis = { in: Number(m.pricing?.prompt ?? 0) * 1e6, out: Number(m.pricing?.completion ?? 0) * 1e6 };
  if (!bild) return { ok: false, why: "kann keine Bilder", preis };
  if (!schema) return { ok: false, why: "kein festes JSON-Format", preis };
  return { ok: true, why: "ok", preis };
}

// Aufruf von der Kommandozeile: node --experimental-strip-types qa/testfotos/openrouter_provider.ts pruefen <modell>
if (process.argv[2] === "pruefen") {
  const r = await checkModel(process.argv[3] ?? "");
  console.log(JSON.stringify(r));
  process.exit(r.ok ? 0 : 3);
}
