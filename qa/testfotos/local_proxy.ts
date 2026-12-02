// Startet den Proxy-Code dieses Zweigs lokal (ohne Cloudflare), damit die Testfotos genau die Rezepte
// prüfen, die gerade im Repo stehen, und nicht die zuletzt veröffentlichte Fassung.
// Aufruf: node --experimental-strip-types qa/testfotos/local_proxy.ts   (braucht OPENAI_API_KEY)
import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import worker, { handleAnalyze, type Env } from "../../proxy/src/index.ts";
import { OpenRouterProvider } from "./openrouter_provider.ts";

const toml = readFileSync(new URL("../../proxy/wrangler.toml", import.meta.url), "utf8");
const setting = (name: string) => toml.match(new RegExp(`^${name}\\s*=\\s*"([^"]+)"`, "m"))?.[1] ?? "";

const env: Env = {
  PROVIDER: process.env.PROVIDER || setting("PROVIDER") || "openai",
  OPENAI_MODEL: process.env.OPENAI_MODEL || setting("OPENAI_MODEL"),
  ANTHROPIC_MODEL: process.env.ANTHROPIC_MODEL || setting("ANTHROPIC_MODEL"),
  OPENAI_API_KEY: process.env.OPENAI_API_KEY,
  ANTHROPIC_API_KEY: process.env.ANTHROPIC_API_KEY,
};

// Token-Zählung für die Kennzahl „Kosten je Auswertung“: Antworten des KI-Dienstes mitlesen (nur Zahlen, keine Inhalte).
let lastUsage: { input: number; output: number; cached: number; reasoning: number; model: string; cost_usd?: number } | null = null;
const originalFetch = globalThis.fetch;
globalThis.fetch = async (input: any, init?: any) => {
  const response = await originalFetch(input, init);
  const url = typeof input === "string" ? input : input?.url ?? String(input);
  if (url.includes("openrouter.ai/api/v1/chat") && response.ok) {
    try {
      const u = (await response.clone().json())?.usage;
      if (u) {
        lastUsage = {
          input: u.prompt_tokens ?? 0,
          output: u.completion_tokens ?? 0,
          cached: u.prompt_tokens_details?.cached_tokens ?? 0,
          reasoning: u.completion_tokens_details?.reasoning_tokens ?? 0,
          model: process.env.OPENAI_MODEL ?? "",
          // Abgerechneter Betrag in US-Dollar, falls OpenRouter ihn mitschickt (dann zählt er statt der Preisliste).
          ...(typeof u.cost === "number" ? { cost_usd: u.cost } : {}),
        };
      }
    } catch {
      // keine JSON-Antwort, nichts zu zählen
    }
  }
  if (url.includes("api.openai.com") && response.ok) {
    try {
      const data = await response.clone().json();
      if (data?.usage) {
        lastUsage = {
          input: data.usage.input_tokens ?? 0,
          output: data.usage.output_tokens ?? 0,
          // Zwischenspeicher-Rabatt und verdeckte Denk-Tokens, nur zum Ausweisen (Kosten je Foto)
          cached: data.usage.input_tokens_details?.cached_tokens ?? 0,
          reasoning: data.usage.output_tokens_details?.reasoning_tokens ?? 0,
          model: data.model ?? "",
        };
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
  lastUsage = null;
  // Modellvergleich über OpenRouter (QA_ANBIETER=openrouter): gleiche Rezepte und Prüfungen, nur anderer Anbieter.
  const response =
    process.env.QA_ANBIETER === "openrouter" && req.url?.startsWith("/v1/analyze")
      ? await handleAnalyze(request, env, new OpenRouterProvider(process.env.OPENROUTER_API_KEY ?? "", env.OPENAI_MODEL))
      : await worker.fetch(request, env);
  const headers = Object.fromEntries(response.headers);
  if (lastUsage) headers["x-qa-usage"] = JSON.stringify(lastUsage);
  res.writeHead(response.status, headers);
  res.end(Buffer.from(await response.arrayBuffer()));
}).listen(port, "127.0.0.1", () => console.log(`Proxy lokal auf Port ${port} (${env.PROVIDER}, ${env.OPENAI_MODEL})`));
