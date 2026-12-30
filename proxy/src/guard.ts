/**
 * Schutz vor Missbrauch und vor unerwarteten Kosten. Gezählt wird nur, wie viele Auswertungen eine App heute hatte;
 * keine Fotos, keine Geräte-Kennungen, keine Netzadressen werden gespeichert.
 */
export interface RateLimit {
  limit(opts: { key: string }): Promise<{ success: boolean }>;
}

export interface GuardEnv {
  APP_SHARED_SECRET?: string;
  /** Nur für die Entwicklung am eigenen Rechner: "on" = ohne App-Geheimnis antworten. Nie veröffentlichen. */
  ALLOW_WITHOUT_SECRET?: string;
  PER_DEVICE?: RateLimit;
  /** Grenze je Netzadresse: Die Geräte-Kennung kann ein Angreifer bei jeder Anfrage wechseln, die Adresse kaum. */
  PER_IP?: RateLimit;
  /** Tagesgrenze je App-Kennung, als JSON: {"*":3000,"gainplate":5000}. Leer oder kaputt = `DEFAULT_DAILY_LIMIT` für alle. */
  DAILY_LIMITS?: string;
  DAILY?: DailyNamespace;
}

export interface DailyNamespace {
  idFromName(name: string): unknown;
  get(id: any): { fetch(url: string): Promise<Response> };
}

export const DEFAULT_DAILY_LIMIT = 3000;

/** Vergleich ohne vorzeitigen Abbruch, damit die Antwortzeit nichts über das Geheimnis verrät. */
export function sameText(a: string, b: string): boolean {
  const x = new TextEncoder().encode(a);
  const y = new TextEncoder().encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < x.length; i++) diff |= x[i]! ^ (y[i % (y.length || 1)] ?? 0);
  return diff === 0;
}

export interface Refusal {
  status: number;
  error: string;
}

/** Fehlt das Geheimnis in den Einstellungen, wird abgelehnt statt durchgelassen. */
export function checkSecret(request: Request, env: GuardEnv): Refusal | undefined {
  if (!env.APP_SHARED_SECRET) return env.ALLOW_WITHOUT_SECRET === "on" ? undefined : { status: 503, error: "not_configured" };
  return sameText(request.headers.get("x-app-secret") ?? "", env.APP_SHARED_SECRET) ? undefined : { status: 401, error: "unauthorized" };
}

/** Grenzen je Minute: erst die Netzadresse, dann das Gerät. IPv6 zählt je Anschluss (/64), sonst wäre jede Anfrage eine neue Adresse. */
export async function checkRate(request: Request, env: GuardEnv, prefix = ""): Promise<Refusal | undefined> {
  const limited: Refusal = { status: 429, error: "rate_limited" };
  const ip = request.headers.get("cf-connecting-ip");
  if (env.PER_IP && ip && !(await env.PER_IP.limit({ key: prefix + networkKey(ip) })).success) return limited;
  const device = (request.headers.get("x-device-id") ?? "unknown").slice(0, 100);
  if (env.PER_DEVICE && !(await env.PER_DEVICE.limit({ key: prefix + device })).success) return limited;
  return undefined;
}

export function networkKey(ip: string): string {
  if (!ip.includes(":") || ip.includes(".")) return ip;
  const [head = "", tail] = ip.toLowerCase().split("::");
  const front = head ? head.split(":") : [];
  const back = tail ? tail.split(":") : [];
  const fill = tail === undefined ? [] : Array(Math.max(0, 8 - front.length - back.length)).fill("0");
  return [...front, ...fill, ...back].slice(0, 4).map((part) => part.replace(/^0+(?=.)/, "")).join(":") + "::/64";
}

export function dailyLimit(raw: string | undefined, app: string): number {
  try {
    const all = JSON.parse(raw || "{}") as Record<string, unknown>;
    for (const value of [all[app], all["*"]]) if (typeof value === "number" && Number.isInteger(value) && value >= 0) return value;
  } catch {
    // Kaputte Einstellung: die vorsichtige Standard-Grenze gilt.
  }
  return DEFAULT_DAILY_LIMIT;
}

/** Zählt eine Auswertung dieser App. `false` = Tagesgrenze erreicht. Fällt nur der Zähler aus, gelten weiter die Grenzen je Minute. */
export async function withinDaily(env: GuardEnv, app: string, now = new Date()): Promise<boolean> {
  if (!env.DAILY) return true;
  try {
    const stub = env.DAILY.get(env.DAILY.idFromName(app));
    const res = await stub.fetch(`https://zaehler/?tag=${now.toISOString().slice(0, 10)}&max=${dailyLimit(env.DAILY_LIMITS, app)}`);
    return res.status !== 429;
  } catch {
    return true;
  }
}

interface CounterState {
  storage: { get<T>(key: string): Promise<T | undefined>; put<T>(key: string, value: T): Promise<void> };
  blockConcurrencyWhile<T>(work: () => Promise<T>): Promise<T>;
}

/** Ein Zähler je App (Durable Object). Speichert nur Tag und Zahl; am nächsten Tag beginnt er bei null. */
export class DailyCounter {
  private state: CounterState;
  constructor(state: CounterState) {
    this.state = state;
  }

  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);
    const day = url.searchParams.get("tag") ?? "";
    const max = Number(url.searchParams.get("max"));
    return this.state.blockConcurrencyWhile(async () => {
      const saved = await this.state.storage.get<{ day: string; count: number }>("heute");
      const count = saved?.day === day ? saved.count : 0;
      if (count >= max) return new Response(null, { status: 429 });
      await this.state.storage.put("heute", { day, count: count + 1 });
      return new Response(null, { status: 204 });
    });
  }
}
