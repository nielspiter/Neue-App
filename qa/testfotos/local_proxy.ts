// Startet den Proxy-Code dieses Zweigs lokal (ohne Cloudflare), damit die Testfotos genau die Rezepte
// prüfen, die gerade im Repo stehen, und nicht die zuletzt veröffentlichte Fassung.
// Aufruf: node --experimental-strip-types qa/testfotos/local_proxy.ts   (braucht OPENAI_API_KEY)
import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import worker, { type Env } from "../../proxy/src/index.ts";

const toml = readFileSync(new URL("../../proxy/wrangler.toml", import.meta.url), "utf8");
const setting = (name: string) => toml.match(new RegExp(`^${name}\\s*=\\s*"([^"]+)"`, "m"))?.[1] ?? "";

const env: Env = {
  PROVIDER: process.env.PROVIDER || setting("PROVIDER") || "openai",
  OPENAI_MODEL: process.env.OPENAI_MODEL || setting("OPENAI_MODEL"),
  ANTHROPIC_MODEL: process.env.ANTHROPIC_MODEL || setting("ANTHROPIC_MODEL"),
  OPENAI_API_KEY: process.env.OPENAI_API_KEY,
  ANTHROPIC_API_KEY: process.env.ANTHROPIC_API_KEY,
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
  const response = await worker.fetch(request, env);
  res.writeHead(response.status, Object.fromEntries(response.headers));
  res.end(Buffer.from(await response.arrayBuffer()));
}).listen(port, "127.0.0.1", () => console.log(`Proxy lokal auf Port ${port} (${env.PROVIDER}, ${env.OPENAI_MODEL})`));
