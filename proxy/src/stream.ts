/**
 * Teil-Ergebnisse während der Auswertung (nur auf Wunsch der App, `stream: true`, und nur für Rezepte mit `stream`).
 *
 * Ehrlich statt Schein: Ein Feld wird erst gemeldet, wenn alle Felder fertig sind, von denen sein Endwert abhängt
 * (`needs`), und es läuft vorher durch denselben Nachschritt (`finalize`) wie das Endergebnis. So zeigt die App
 * während des Wartens nur Werte, die so auch im Ergebnis stehen. Nichts wird gespeichert.
 */

/** Ein Schritt der festen Reihenfolge: Pfad im Ergebnis (z. B. "listing.title") und die Felder, die fertig sein müssen. */
export interface StreamStep {
  path: string;
  /** Oberste Felder der Antwort, die vollständig da sein müssen. Ohne Angabe: das oberste Feld des Pfads. */
  needs?: string[];
}

/**
 * Liest den Antworttext des Modells Stück für Stück und merkt sich jedes oberste Feld, sobald sein Wert vollständig
 * ist. Jedes Zeichen wird nur einmal angesehen; ein fertiger Wert wird einmal mit JSON.parse gelesen.
 */
export class TopLevelScanner {
  private text = "";
  private pos = 0;
  private mode: "start" | "key" | "keystr" | "colon" | "value" | "done" = "start";
  private inString = false;
  private escape = false;
  private nest = 0;
  private keyStart = 0;
  private valueStart = 0;
  private key = "";
  readonly complete: Record<string, unknown> = {};
  /** Zahl der fertigen obersten Felder (steigt nur). */
  count = 0;

  feed(chunk: string): void {
    this.text += chunk;
    const text = this.text;
    for (; this.pos < text.length; this.pos++) {
      const c = text[this.pos];
      if (this.inString) {
        if (this.escape) this.escape = false;
        else if (c === "\\") this.escape = true;
        else if (c === '"') {
          this.inString = false;
          if (this.mode === "keystr") {
            try {
              this.key = JSON.parse(text.slice(this.keyStart, this.pos + 1)) as string;
            } catch {
              this.key = "";
            }
            this.mode = "colon";
          }
        }
        continue;
      }
      switch (this.mode) {
        case "start":
          if (c === "{") this.mode = "key";
          break;
        case "key":
          if (c === '"') {
            this.inString = true;
            this.keyStart = this.pos;
            this.mode = "keystr";
          } else if (c === "}") this.mode = "done";
          break;
        case "colon":
          if (c === ":") {
            this.mode = "value";
            this.valueStart = this.pos + 1;
            this.nest = 0;
          }
          break;
        case "value":
          if (c === '"') this.inString = true;
          else if (c === "{" || c === "[") this.nest++;
          else if (c === "}" || c === "]") {
            if (this.nest === 0) {
              this.finish();
              this.mode = "done";
            } else this.nest--;
          } else if (c === "," && this.nest === 0) {
            this.finish();
            this.mode = "key";
          }
          break;
        default:
          break;
      }
    }
  }

  private finish(): void {
    const raw = this.text.slice(this.valueStart, this.pos).trim();
    if (!this.key || !raw) return;
    try {
      this.complete[this.key] = JSON.parse(raw);
      this.count++;
    } catch {
      // Kaputter Wert: nicht melden. Das Endergebnis wird ohnehin vollständig geprüft.
    }
  }
}

/** Wert an einem Pfad wie "item.category". */
export function valueAt(source: unknown, path: string): unknown {
  let current: unknown = source;
  for (const part of path.split(".")) {
    if (!current || typeof current !== "object" || Array.isArray(current)) return undefined;
    current = (current as Record<string, unknown>)[part];
  }
  return current;
}

function isEmpty(value: unknown): boolean {
  if (value === undefined || value === null) return true;
  if (typeof value === "string") return value.trim() === "";
  if (Array.isArray(value)) return value.length === 0;
  return false;
}

/**
 * Meldet die Schritte in fester Reihenfolge, sobald ihre Grundlage fertig ist. `prepare` macht aus den fertigen Feldern
 * das, was die App sehen darf (Nachschritt des Rezepts); `undefined` oder ein Fehler heißt: (noch) nichts zeigen.
 * Leere Werte werden übersprungen, nicht gemeldet.
 */
export class PartialEmitter {
  private readonly scanner = new TopLevelScanner();
  private next = 0;
  private seen = -1;
  private readonly steps: StreamStep[];
  private readonly prepare: (partial: Record<string, unknown>) => unknown;
  private readonly emit: (path: string, value: unknown) => void;

  constructor(steps: StreamStep[], prepare: (partial: Record<string, unknown>) => unknown, emit: (path: string, value: unknown) => void) {
    this.steps = steps;
    this.prepare = prepare;
    this.emit = emit;
  }

  feed(delta: string): void {
    if (this.next >= this.steps.length) return;
    this.scanner.feed(delta);
    if (this.scanner.count === this.seen) return;
    this.seen = this.scanner.count;
    const complete = this.scanner.complete;
    let prepared: unknown;
    let preparedReady = false;
    while (this.next < this.steps.length) {
      const step = this.steps[this.next];
      const needs = step.needs ?? [step.path.split(".")[0]];
      if (!needs.every((key) => key in complete)) return;
      if (!preparedReady) {
        try {
          prepared = this.prepare({ ...complete });
        } catch {
          prepared = undefined;
        }
        preparedReady = true;
      }
      if (prepared === undefined) return;
      const value = valueAt(prepared, step.path);
      if (!isEmpty(value)) this.emit(step.path, value);
      this.next++;
    }
  }
}
