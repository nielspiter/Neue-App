// Startet den Proxy-Code dieses Zweigs lokal (ohne Cloudflare), damit die Testfotos genau die Rezepte
// prüfen, die gerade im Repo stehen, und nicht die zuletzt veröffentlichte Fassung.
// Aufruf: node --experimental-strip-types qa/testfotos/local_proxy.ts   (braucht OPENAI_API_KEY)
import { createServer } from "node:http";
import { AsyncLocalStorage } from "node:async_hooks";
import { readFileSync } from "node:fs";
import worker, { handleAnalyze, type Env } from "../../proxy/src/index.ts";
import { OpenRouterProvider } from "./openrouter_provider.ts";

const toml = readFileSync(new URL("../../proxy/wrangler.toml", import.meta.url), "utf8");
const setting = (name: string) => toml.match(new RegExp(`^${name}\\s*=\\s*"([^"]+)"`, "m"))?.[1] ?? "";

const env = {
  PROVIDER: process.env.PROVIDER || setting("PROVIDER") || "openai",
  OPENAI_MODEL: process.env.OPENAI_MODEL || setting("OPENAI_MODEL"),
  ANTHROPIC_MODEL: process.env.ANTHROPIC_MODEL || setting("ANTHROPIC_MODEL"),
  OPENAI_API_KEY: process.env.OPENAI_API_KEY,
  ANTHROPIC_API_KEY: process.env.ANTHROPIC_API_KEY,
  // Direkter Google-Weg (Kern vw10q6 b2331b72): Modell je Rezept über MODELS, z. B. {"gainplate":"google:gemini-3-flash-preview"}.
  ...(process.env.GOOGLE_API_KEY ? { GOOGLE_API_KEY: process.env.GOOGLE_API_KEY } : {}),
  ...(process.env.MODELS ? { MODELS: process.env.MODELS } : {}),
  // Denk-Grenze je Rezept (Kern vw10q6 729a6102), z. B. {"gainplate":"low"} oder {"gainplate":1024}.
  ...(process.env.THINKING ? { THINKING: process.env.THINKING } : {}),
} as Env;

// Token-Zählung für die Kennzahl „Kosten je Auswertung“: Antworten des KI-Dienstes mitlesen (nur Zahlen, keine Inhalte).
type Usage = { input: number; output: number; cached: number; reasoning: number; model: string; cost_usd?: number };
// Je Anfrage eigene Zählung (mehrere Aufrufe laufen gleichzeitig, QA_PARALLEL).
const perRequest = new AsyncLocalStorage<{ usage: Usage | null }>();
const setUsage = (u: Usage) => {
  const slot = perRequest.getStore();
  if (slot) slot.usage = u;
};
const originalFetch = globalThis.fetch;
globalThis.fetch = async (input: any, init?: any) => {
  const response = await originalFetch(input, init);
  const url = typeof input === "string" ? input : input?.url ?? String(input);
  if (url.includes("openrouter.ai/api/v1/chat") && response.ok) {
    try {
      const u = (await response.clone().json())?.usage;
      if (u) {
        setUsage({
          input: u.prompt_tokens ?? 0,
          output: u.completion_tokens ?? 0,
          cached: u.prompt_tokens_details?.cached_tokens ?? 0,
          reasoning: u.completion_tokens_details?.reasoning_tokens ?? 0,
          model: process.env.OPENAI_MODEL ?? "",
          // Abgerechneter Betrag in US-Dollar, falls OpenRouter ihn mitschickt (dann zählt er statt der Preisliste).
          ...(typeof u.cost === "number" ? { cost_usd: u.cost } : {}),
        });
      }
    } catch {
      // keine JSON-Antwort, nichts zu zählen
    }
  }
  if (url.includes("generativelanguage.googleapis.com") && response.ok) {
    // Direkter Google-Weg: Denk-Token (thoughtsTokenCount) werden wie Ausgabe abgerechnet, darum zur Ausgabe gezählt.
    try {
      const m = (await response.clone().json())?.usageMetadata;
      if (m) {
        const denken = m.thoughtsTokenCount ?? 0;
        setUsage({
          input: m.promptTokenCount ?? 0,
          output: (m.candidatesTokenCount ?? 0) + denken,
          cached: m.cachedContentTokenCount ?? 0,
          reasoning: denken,
          model: process.env.QA_MODELL ?? "",
        });
      }
    } catch {
      // keine JSON-Antwort, nichts zu zählen
    }
  }
  if (url.includes("api.openai.com") && response.ok) {
    try {
      const data = await response.clone().json();
      if (data?.usage) {
        setUsage({
          input: data.usage.input_tokens ?? 0,
          output: data.usage.output_tokens ?? 0,
          // Zwischenspeicher-Rabatt und verdeckte Denk-Tokens, nur zum Ausweisen (Kosten je Foto)
          cached: data.usage.input_tokens_details?.cached_tokens ?? 0,
          reasoning: data.usage.output_tokens_details?.reasoning_tokens ?? 0,
          model: data.model ?? "",
        });
      }
    } catch {
      // keine JSON-Antwort, nichts zu zählen
    }
  }
  return response;
};

const port = Number(process.env.PORT || 8787);
createServer(async (req, res) => {
  const chunks: Buffer[] = [];
  for await (const chunk of req) chunks.push(chunk as Buffer);
  const body = chunks.length ? Buffer.concat(chunks) : undefined;
  const request = new Request(`http://127.0.0.1:${port}${req.url}`, {
    method: req.method,
    headers: req.headers as Record<string, string>,
    body: req.method === "GET" || req.method === "HEAD" ? undefined : body,
  });
  const slot: { usage: Usage | null } = { usage: null };
  const response = await perRequest.run(slot, async () => {
    // Modellvergleich über OpenRouter (QA_ANBIETER=openrouter): gleiche Rezepte und Prüfungen, nur anderer Anbieter.
    // Modell je Aufruf aus dem Kopf x-qa-model (mehrere Modelle in einem Lauf), sonst OPENAI_MODEL.
    if (process.env.QA_ANBIETER === "openrouter" && req.url?.startsWith("/v1/analyze")) {
      const wanted = String(req.headers["x-qa-model"] ?? "");
      const model = /^[A-Za-z0-9._:\/-]{3,100}$/.test(wanted) ? wanted : env.OPENAI_MODEL;
      return handleAnalyze(request, env, new OpenRouterProvider(process.env.OPENROUTER_API_KEY ?? "", model));
    }
    return worker.fetch(request, env);
  });
  const headers = Object.fromEntries(response.headers);
  if (slot.usage) headers["x-qa-usage"] = JSON.stringify(slot.usage);
  res.writeHead(response.status, headers);
  res.end(Buffer.from(await response.arrayBuffer()));
}).listen(port, "127.0.0.1", () => console.log(`Proxy lokal auf Port ${port} (${env.PROVIDER}, ${env.OPENAI_MODEL})`));
