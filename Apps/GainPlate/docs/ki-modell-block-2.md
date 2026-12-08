# GainPlate: KI-Modell für den Start – was bekannt ist, was fehlt (Vorbereitung Block 2)

Entwurf, 8.12.2026, Konto 1 Dauerlauf GainPlate (GP-0255). Grundlage: Masterplan Nr. 1, Block 2 (19.–23.12.):
„KI-Modell für den Start wählen (die Zahlen liegen bereit)“. Diese Seite sammelt nur vorhandene, belegte Zahlen. Es wurde
kein neuer Lauf gestartet (Kosten, siehe F15 und `Apps/GainPlate/G15-HEBEL.md`, Abschnitt „Wiederholung am heutigen Rezept“).

## Heute eingestellt

- Vermittler: `PROVIDER = "openai"`, Standard-Modell `OPENAI_MODEL = "gpt-5.4-mini"` (Testmodell), kein stärkeres Modell je
  Rezept (`OPENAI_MODEL_STRONG = ""`, `MODELS = ""`) – `proxy/wrangler.toml`.
- Rezept-Fassung GainPlate: `@8` für alle Modelle, `8h` mit Zusatzregeln nur für Gemini – `proxy/src/recipes/gainplate.ts`.

## Was gemessen ist (mit Quelle)

| Messung | Modell(e) | Rezept | Ergebnis | Quelle |
| --- | --- | --- | --- | --- |
| Teller mit bekanntem Wert (Nutrition5k, 20 Teller) | Testmodell | Fassung vom 29.11. (noch mit Spanne) | 15 von 20 in der Spanne, mittlere Abweichung 22 % | `docs/qualitaet/teller/gainplate.md` |
| G-15 öffentliche Tellerläufe | Terra | `@2`–`@4` (30.11.) | nicht bestanden: hoch/mittel in der Abstimmung weit unter 70 %; Kosten etwa 6,40–6,60 € je 1.000 Fotos, 17–27 s je Foto | `Apps/GainPlate/SOLL.md`, Verlauf „G-15 mit Terra gemessen“ |
| Gemini auf den 40 öffentlichen Tellern ×3 | Gemini 3 Flash Preview | `@8` | Werte je 100 g stimmen; Eiweiß-Quellen zu leicht (Median 0,84), Mischposten, Bratfett doppelt, Grenzfälle streuen (1,63 bei einem Teller) → Zusatzregeln `8h` | Kommentar in `proxy/src/recipes/gainplate.ts` (Lauf 46909699348) |
| Modellvergleich Kosten/Dauer (Rotstift, Wiederwert – nicht GainPlate) | gpt-5.4-mini, Terra, Astra | jeweilige App-Rezepte | Cent je Auswertung: mini 0,39–0,46, Terra 0,71, Astra 5,70; Sekunden 4 / 11 / 14 | `docs/qualitaet/modellvergleich/README.md` (28.11.) |

## Was fehlt (für eine Wahl nach Messung)

1. **GainPlate am heutigen Rezept `@8`** mit den Modellen, die in Frage kommen (Testmodell, Terra, ggf. Astra und Gemini mit
   `8h`), auf denselben öffentlichen Tellern: Treffer, mittlere Abweichung, Streuung bei Wiederholung, Sekunden, Cent.
   Kostet Guthaben; Vorschlag in F15: nur die 40 öffentlichen Teller, die 20 zurückgehaltenen bleiben für den Prüflauf im Januar.
2. **Sperrfehler-Fälle** (kein Essen, leerer Teller, kleine Portionen) je Modell.
3. **Wartezeit am Gerät** (der Modellvergleich misst nur die Zeit beim Vermittler).

## Vorschlag für Block 2 (zur Entscheidung des Inhabers, nicht entschieden)

Liegt die Messung aus „Was fehlt“ Nr. 1 vor, auf einer Seite nebeneinander: je Modell Treffer, typische Abweichung, Sekunden
und Kosten je 1.000 Fotos, dazu eine Empfehlung. Ohne diese Messung lässt sich für GainPlate keine belegte Empfehlung geben;
die Zahlen oben stammen aus älteren Rezepten oder anderen Apps.
