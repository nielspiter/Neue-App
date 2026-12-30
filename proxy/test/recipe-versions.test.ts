import { test } from "node:test";
import assert from "node:assert/strict";
import { recipes } from "../src/recipes/registry.generated.ts";

// Die Apps erkennen eine geänderte Antwort nur an der Fassung. Bei jeder inhaltlichen Änderung am Rezept hochzählen.
const versioned = [
  "antique", "cards", "coins", "colortype", "correction", "fishing", "fridge", "furniture",
  "halal", "inventory", "kids", "lawn", "repair", "resale",
];

test("recipes with saved answers name their version", () => {
  for (const id of versioned) assert.match(recipes[id]?.version ?? "", /^[1-9]\d*$/, id);
});
