// Probelauf nach dem Veröffentlichen: schickt ein kleines Testbild an jedes Rezept und prüft,
// ob der KI-Dienst eine gültige Antwort im erwarteten Format liefert. Gibt keine Geheimnisse aus.
// Aufruf: PROXY_URL=https://… APP_SHARED_SECRET=… node scripts/smoke.mjs
import { readdirSync } from "node:fs";

const url = process.env.PROXY_URL;
const secret = process.env.APP_SHARED_SECRET ?? "";
if (!url) {
  console.error("PROXY_URL fehlt");
  process.exit(1);
}
const image = "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAA0JCgsKCA0LCgsODg0PEyAVExISEyccHhcgLikxMC4pLSwzOko+MzZGNywtQFdBRkxOUlNSMj5aYVpQYEpRUk//2wBDAQ4ODhMREyYVFSZPNS01T09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0//wAARCAEAAQADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD0GiiipAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiuT8df8uP8A20/9lq6cOeSiTJ2VzrKK8morq+qeZn7XyPWaK8moo+qeYe18j1mivJqKPqnmHtfI9Zoryaij6p5h7XyPWaK8moo+qeYe18j1mivJqKPqnmHtfI9Zoryaij6p5h7XyPWaK8moo+qeYe18j1miuH8E/wDIYl/69z/6EtdxXNVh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";
const ids = readdirSync(new URL("../src/recipes/", import.meta.url))
  .filter((f) => f.endsWith(".ts") && !["types.ts", "registry.generated.ts"].includes(f))
  .map((f) => f.replace(/\.ts$/, ""));

let failed = 0;
// Eigene Geräte-Kennung je Rezept: Der Proxy erlaubt 30 Aufrufe je Gerät und Minute, es gibt aber mehr Rezepte.
for (const app of ids) {
  const started = Date.now();
  let line;
  try {
    const res = await fetch(url + "/v1/analyze", {
      method: "POST",
      headers: { "content-type": "application/json", "x-app-secret": secret, "x-device-id": "smoke-test-" + app },
      body: JSON.stringify({ app, locale: "de", region: "DE", images: [image], context: {} }),
    });
    const body = await res.json().catch(() => ({}));
    const ok = res.status === 200 && body.result && typeof body.result === "object";
    if (!ok) failed += 1;
    line = ok
      ? "OK   (" + Object.keys(body.result).length + " Felder, " + (body.provider ?? "?") + ")"
      : "FEHLER " + res.status + " " + String(body.error ?? "").slice(0, 300);
  } catch (err) {
    failed += 1;
    line = "FEHLER " + String(err).slice(0, 200);
  }
  console.log(app.padEnd(12) + " " + line + "  " + (Date.now() - started) + " ms");
}
console.log(failed === 0 ? "Alle " + ids.length + " Rezepte liefern echte Ergebnisse." : failed + " von " + ids.length + " Rezepten fehlgeschlagen.");
process.exit(failed === 0 ? 0 : 1);
