// Erzeugt src/recipes/registry.generated.ts aus allen Rezept-Dateien in src/recipes/.
// So muss für eine neue App keine gemeinsame Datei geändert werden: Rezept-Datei anlegen genügt.
// Regel: Jede Datei src/recipes/<name>.ts exportiert genau ein Rezept als `export const recipe`.
import { readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const dir = join(dirname(fileURLToPath(import.meta.url)), "..", "src", "recipes");
const skip = new Set(["types.ts", "registry.generated.ts"]);
const files = readdirSync(dir)
  .filter((f) => f.endsWith(".ts") && !skip.has(f))
  .sort();

const name = (f) => "r_" + f.replace(/\.ts$/, "").replace(/[^A-Za-z0-9]/g, "_");
const lines = [
  "// Automatisch erzeugt von scripts/gen-registry.mjs. Nicht von Hand ändern.",
  'import type { AnalysisRecipe } from "./types.ts";',
  ...files.map((f) => `import { recipe as ${name(f)} } from "./${f}";`),
  "",
  `const all: AnalysisRecipe[] = [${files.map(name).join(", ")}];`,
  "",
  "export const recipes: Record<string, AnalysisRecipe> = Object.fromEntries(all.map((r) => [r.id, r]));",
  "",
];
writeFileSync(join(dir, "registry.generated.ts"), lines.join("\n"));
console.log(`Rezepte: ${files.map((f) => f.replace(/\.ts$/, "")).join(", ")}`);
