/**
 * Foto-KI-Proxy. Nimmt ein Foto von einer unserer Apps an, schickt es an den
 * eingestellten KI-Anbieter und gibt das Ergebnis zurück. Es wird nichts gespeichert:
 * keine Fotos, keine Ergebnisse, keine Nutzerdaten.
 */
import { recipes } from "./recipes/registry.generated.ts";
import { OpenAIProvider } from "./providers/openai.ts";
import { AnthropicProvider } from "./providers/anthropic.ts";
import { ProviderError, type VisionProvider } from "./providers/types.ts";

export interface Env {
  PROVIDER: string;
  OPENAI_MODEL: string;
  ANTHROPIC_MODEL: string;
  OPENAI_API_KEY?: string;
  ANTHROPIC_API_KEY?: string;
  APP_SHARED_SECRET?: string;
  /** Not-Schalter: Rezepte (App-Kennungen), die gerade nichts auswerten, mit Komma getrennt; "*" = alle. */
  DISABLED_APPS?: string;
  /** Modell je Rezept, als JSON: {"correction":"gpt-5.4"}. Fehlt ein Rezept, gilt das Standard-Modell. */
  MODELS?: string;
  /** Stärkeres Modell für Rezepte mit `model: "strong"`. Leer = diese Rezepte nutzen das Standard-Modell. */
  /** Bildgenauigkeit für alle Rezepte erzwingen ("high" oder "auto"), z. B. für Vergleichsmessungen. Leer = wie im Rezept. */
  DETAIL?: string;
  /** "on" = Zufall wieder zulassen (nur für Vergleichsmessungen). Leer = ohne Zufall. */
  RANDOMNESS?: string;
  OPENAI_MODEL_STRONG?: string;
  ANTHROPIC_MODEL_STRONG?: string;
  PER_DEVICE?: { limit(opts: { key: string }): Promise<{ success: boolean }> };
}

interface AnalyzeBody {
  app: string;
  locale?: string;
  region?: string;
  context?: Record<string, unknown>;
  /** Ein bis vier Fotos (JPEG, Base64). Das erste ist das Hauptfoto. */
  images?: string[];
  /** Ältere Schreibweise mit genau einem Foto. */
  image?: string;
}

const MAX_IMAGE_BASE64 = 3_000_000; // ca. 2,2 MB JPEG
const MAX_IMAGES = 4;
const MAX_CONTEXT_VALUE = 300;
// Zusammenfassung des letzten Ergebnisses für eine Rückfrage ohne Foto darf länger sein.
const MAX_PREVIOUS_RESULT = 2000;

export function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });
}

/**
 * Welches Modell wertet dieses Rezept aus? Reihenfolge: Einstellung `MODELS` (ohne neue App-Version änderbar),
 * dann für Rezepte mit `model: "strong"` das stärkere Modell (falls eingetragen), sonst das Standard-Modell.
 */
export function modelFor(env: Env, app: string, recipeModel?: string): string {
  const fallback = env.PROVIDER === "anthropic" ? env.ANTHROPIC_MODEL : env.OPENAI_MODEL;
  if (env.MODELS) {
    try {
      const chosen = (JSON.parse(env.MODELS) as Record<string, unknown>)[app];
      if (typeof chosen === "string" && /^[A-Za-z0-9._:-]{1,80}$/.test(chosen)) return chosen;
    } catch {
      // Kaputte Einstellung: lieber mit dem Standard weiterarbeiten als gar nicht.
    }
  }
  if (recipeModel === "strong") {
    const strong = (env.PROVIDER === "anthropic" ? env.ANTHROPIC_MODEL_STRONG : env.OPENAI_MODEL_STRONG)?.trim();
    if (strong && /^[A-Za-z0-9._:-]{1,80}$/.test(strong)) return strong;
  }
  return fallback;
}

export function makeProvider(env: Env, model?: string): VisionProvider {
  if (env.PROVIDER === "anthropic") {
    if (!env.ANTHROPIC_API_KEY) throw new ProviderError("missing_anthropic_key", false);
    return new AnthropicProvider(env.ANTHROPIC_API_KEY, model ?? env.ANTHROPIC_MODEL);
  }
  if (!env.OPENAI_API_KEY) throw new ProviderError("missing_openai_key", false);
  return new OpenAIProvider(env.OPENAI_API_KEY, model ?? env.OPENAI_MODEL);
}

/** Nur einfache Text-Werte, gekürzt, damit niemand den Proxy als freien Chat missbraucht. */
export function cleanContext(raw: unknown): Record<string, string> {
  const out: Record<string, string> = {};
  if (!raw || typeof raw !== "object") return out;
  for (const [key, value] of Object.entries(raw as Record<string, unknown>)) {
    if (!/^[a-z_]{1,40}$/.test(key)) continue;
    if (typeof value !== "string" && typeof value !== "number") continue;
    out[key] = String(value).replace(/[\u0000-\u001f]/g, " ").slice(0, key === "previous_result" ? MAX_PREVIOUS_RESULT : MAX_CONTEXT_VALUE);
  }
  return out;
}

/** Gilt für jedes Rezept: gleiche Fotos und Angaben sollen dasselbe Ergebnis geben, und es wird nie geraten. */
/**
 * Kennung für den Zwischenspeicher des Anbieters: Rezept und Sprache, sonst nichts (keine Nutzerdaten).
 * Die feste Anweisung hängt nur von diesen beiden ab; alles Wechselnde steht im Nutzertext nach dem Bild.
 */
export function cacheKey(app: string, language: string): string {
  const id = String(app).toLowerCase().replace(/[^a-z0-9_]/g, "").slice(0, 40);
  const lang = /^[A-Za-z]{2}/.test(language) ? language.slice(0, 2).toLowerCase() : "en";
  return `${id}-${lang}`;
}

export const COMMON_RULES = `General rules for every answer:
- Be consistent: the same photo and details must lead to the same result. Decide by fixed, visible criteria, not by chance; prefer the most typical value and round numbers the same way every time.
- Never claim more than the photo shows. If something is not clearly visible, say so instead of guessing.`;

/** Ergänzungen und Korrekturen des Nutzers ("Marke: Levi's; Material: Wolle") als Zusatz zum Nutzertext. */
export function correctionText(context: Record<string, string>): string {
  const correction = context.user_correction?.replace(/["\\]/g, "'").trim();
  if (!correction) return "";
  return `\n\nThe user reviewed an earlier result for the same photo and corrects or adds the following facts: "${correction}". Treat these facts as true unless the photo clearly contradicts them, and update every part of the result that depends on them.`;
}

/**
 * Rückfrage ohne Foto: Die App schickt eine kurze Zusammenfassung des letzten Ergebnisses mit (`previous_result`),
 * damit die Antwort sich darauf bezieht. Das Foto selbst wird nicht noch einmal übertragen.
 */
export function previousText(context: Record<string, string>): string {
  const previous = context.previous_result?.replace(/["\\]/g, "'").trim();
  if (!previous) return "";
  return `\n\nNo photo is sent this time. This is the result the app showed the user earlier: "${previous}". Rely only on this summary and the user's details; do not invent anything that would need the photo, and say so if the question cannot be answered without it.`;
}

/** Rückfrage des Nutzers zum Ergebnis. Rezepte, die das anbieten, haben im Schema ein Textfeld `answer`. */
export function questionText(context: Record<string, string>): string {
  const question = context.user_question?.replace(/["\\]/g, "'").trim();
  if (!question) return "";
  return `\n\nThe user asks a follow-up question about this result: "${question}". Answer it directly, concretely and in the user's language in the field "answer" if the schema has one (otherwise in the most fitting free-text field). Keep the rest of the result consistent with your earlier assessment unless the question reveals a mistake.`;
}

export function isDisabled(list: string | undefined, app: string): boolean {
  if (!list) return false;
  const names = list.split(",").map((name) => name.trim()).filter(Boolean);
  return names.includes("*") || names.includes(app);
}

export async function handleAnalyze(request: Request, env: Env, provider?: VisionProvider): Promise<Response> {
  if (env.APP_SHARED_SECRET && request.headers.get("x-app-secret") !== env.APP_SHARED_SECRET) {
    return json(401, { error: "unauthorized" });
  }
  const deviceId = request.headers.get("x-device-id") ?? "unknown";
  if (env.PER_DEVICE) {
    const { success } = await env.PER_DEVICE.limit({ key: deviceId });
    if (!success) return json(429, { error: "rate_limited" });
  }

  let body: AnalyzeBody;
  try {
    body = (await request.json()) as AnalyzeBody;
  } catch {
    return json(400, { error: "invalid_json" });
  }
  const recipe = recipes[body.app];
  if (!recipe) return json(400, { error: "unknown_app" });
  // Not-Schalter: Ein einzelnes Rezept lässt sich abschalten, ohne die App neu zu veröffentlichen.
  // Die App zeigt dann eine freundliche Meldung; es geht kein Foto an den KI-Dienst.
  if (isDisabled(env.DISABLED_APPS, body.app)) return json(423, { error: "paused", retryable: false });
  const images = Array.isArray(body.images) ? body.images : body.image !== undefined ? [body.image] : [];
  // Ohne Foto nur, wenn das Rezept es erlaubt und der Nutzer etwas geschrieben hat.
  const filled = (value: unknown) => typeof value === "string" && value.trim().length > 0;
  // Als Text zählt ein Eintrag (`description`) oder eine Rückfrage zum letzten Ergebnis (`user_question` + `previous_result`).
  const hasText = filled(body.context?.description) || (filled(body.context?.user_question) && filled(body.context?.previous_result));
  if (images.length === 0 && !(recipe.allowsTextOnly && hasText)) return json(400, { error: "missing_image" });
  if (images.length > MAX_IMAGES) return json(413, { error: "too_many_images" });
  for (const image of images) {
    if (typeof image !== "string" || image.length < 100) return json(400, { error: "missing_image" });
    if (image.length > MAX_IMAGE_BASE64) return json(413, { error: "image_too_large" });
    if (!/^[A-Za-z0-9+/=]+$/.test(image.slice(0, 1000))) return json(400, { error: "invalid_image" });
  }

  const language = typeof body.locale === "string" ? body.locale.slice(0, 10) : "en";
  const context = cleanContext(body.context);
  // Land des Nutzers (z. B. "DE") für Preise und Marktplätze; nur zwei Buchstaben erlaubt.
  if (typeof body.region === "string" && /^[A-Za-z]{2}$/.test(body.region)) context.region = body.region.toUpperCase();

  try {
    const model = modelFor(env, body.app, recipe.model);
    const p = provider ?? makeProvider(env, model);
    const text = await p.analyze({
      system: `${recipe.system(language)}\n\n${COMMON_RULES}`,
      userText: recipe.userText(context, language) + previousText(context) + correctionText(context) + questionText(context),
      imagesBase64: images,
      schemaName: recipe.schemaName,
      schema: recipe.schema,
      cacheKey: cacheKey(body.app, language),
      // Rezepte mit viel kleiner Schrift (Briefe, Schularbeiten, Zutatenlisten) können `detail: "high"` angeben.
      detail: env.DETAIL === "high" || env.DETAIL === "auto" ? env.DETAIL : recipe.detail === "high" ? "high" : "auto",
      // Ohne Zufall: dasselbe Foto soll dasselbe Ergebnis geben. Abschaltbar je Rezept oder mit RANDOMNESS = "on".
      deterministic: env.RANDOMNESS === "on" ? false : recipe.deterministic !== false,
    });
    let result: unknown;
    try {
      result = JSON.parse(text);
    } catch {
      return json(502, { error: "bad_model_output", retryable: true });
    }
    // Nachschritt des Rezepts: feste Rechenregeln (z. B. Preisspanne aus Merkmalen), damit Zahlen nicht vom Modell abhängen.
    if (recipe.finalize) {
      try {
        result = recipe.finalize(result, context);
      } catch {
        return json(502, { error: "bad_model_output", retryable: true });
      }
    }
    // Herkunft des Ergebnisses: Die App speichert sie mit dem Ergebnis auf dem Gerät.
    const recipeVersion = recipe.version ?? "1";
    return json(200, { result, provider: p.name, meta: { provider: p.name, model, recipe: `${body.app}@${recipeVersion}` } });
  } catch (err) {
    if (err instanceof ProviderError) {
      // Guthaben beim Anbieter leer: wie eine Pause melden, damit die App freundlich erklärt und nichts abzieht.
      if (err.paused) return json(423, { error: "paused", detail: err.message, retryable: false });
      return json(err.retryable ? 503 : 502, { error: err.message, retryable: err.retryable });
    }
    return json(500, { error: "internal", retryable: true });
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname === "/health") return json(200, { ok: true, provider: env.PROVIDER });
    if (url.pathname === "/v1/analyze" && request.method === "POST") return handleAnalyze(request, env);
    return json(404, { error: "not_found" });
  },
};
