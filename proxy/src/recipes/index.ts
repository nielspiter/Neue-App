import type { AnalysisRecipe } from "./types.ts";
import { gainplate } from "./gainplate.ts";
import { fridge } from "./fridge.ts";

/** Neue App: Rezept-Datei anlegen und hier eintragen. */
export const recipes: Record<string, AnalysisRecipe> = {
  [gainplate.id]: gainplate,
  [fridge.id]: fridge,
};
