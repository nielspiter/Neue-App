# Zusatz-Modelle: Ergo, Kimi, DeepSeek, Gemini (2.12.2026)

Test-Strang. Geprüft in der öffentlichen Modellliste von OpenRouter am 2.12. um ca. 19:45 UTC. Preise sind Listenpreise in US-Dollar je 1 Mio. Token (Eingabe / Ausgabe).

**Kosten gesamt: ca. 1,48 €, also über der Grenze von 1 €.** Grund: Kimi denkt sehr lange (ca. 5.600 Denk-Token je Foto). Allein Kimis Foto-Test kostete 1,22 €. Das hatte ich unterschätzt.

## Verfügbarkeit

| Modell | Kennung bei OpenRouter | Liest Bilder | Festes JSON | Preis |
| --- | --- | --- | --- | --- |
| Amazon „Ergo“ | `amazon/ergo-1.0` | nein, nur Text | ja | 1,00 / 3,00 |
| Amazon Nova 2 Lite | `amazon/nova-2-lite-v1` | ja | **nein** | 0,30 / 2,50 |
| Amazon Nova Lite | `amazon/nova-lite-v1` | ja | **nein** | 0,06 / 0,24 |
| Kimi K3.1 Pro | `moonshotai/kimi-k3.1-pro` | ja | ja | 0,253 / 8,80 |
| DeepSeek V4.1 Flash | `deepseek/deepseek-v4.1-flash` | ja | ja | 0,051 / 0,48 |
| DeepSeek V4 Flash Vision (Versuch) | `deepseek/deepseek-v4-flash-vision-exp` | ja | ja | 0,216 / 0,647 |
| DeepSeek V4 Pro | `deepseek/deepseek-v4-pro-0813` | nein, nur Text | ja | 0,275 / 4,30 |
| Gemini 3.5 Flash-Lite | `google/gemini-3.5-flash-lite` | ja | ja | 0,30 / 2,50 |
| Gemini 3.6 / 3.7 / 3.8 Flash | `google/gemini-3.6-flash` usw. | ja | ja | 0,75–0,825 / 3,75–4,125 (nicht getestet, teurer als Gemini 3 Flash Preview) |

Die Nova-Modelle wurden vor dem ersten Aufruf ohne Kosten aussortiert, weil sie kein festes Antwortformat liefern. Das braucht die App.

## Fotos: 20 Einstell-Teller, je 1×, Rezept gainplate@7

Lauf 46954645021. Vergleichswert: Gemini 3 Flash Preview, der bisherige Favorit.

| Modell | kcal-Abweichung | kleine Teller (Abw. / Median) | Eiweiß | Rückfragen | fehlende Antworten | Sek./Foto | Cent/Foto | je Abonnent (90 Fotos) | Urteil |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Gemini 3 Flash Preview** (Vergleich) | 23 % | 31 % / 1,14 | 32 % | 20 % | 0 | 4,9 | 0,33 | 0,29 € | bleibt der Favorit |
| DeepSeek V4.1 Flash | 26 % | 37 % / 1,24 | 37 % | 60 % | 0 | 20 | 0,21 | 0,19 € | knapp schlechter, zu viele Rückfragen, langsam |
| Gemini 3.5 Flash-Lite | 26 %, 2× weit daneben | 49 % / 1,14 | 37 % | 35 % | 0 | 2,2 | 0,27 | 0,24 € | schnell, aber kleine Teller schlecht und teurer als erwartet |
| Kimi K3.1 Pro | 35 % | 59 % / 1,53 | 44 % | 70 % | 4 | 77 | 6,1 | 5,48 € | durchgefallen, viel zu teuer und langsam |
| DeepSeek V4 Flash Vision | 41 % | 76 % / 1,75 | 52 % | 35 % | **11 von 20** | 350 | 0,16 | 0,14 € | durchgefallen, unzuverlässig |

**Ergebnis:** Keines der neuen Modelle schlägt Gemini 3 Flash Preview. Nach der Wechselregel (mindestens so genau, höchstens halb so teuer) kommt keines in Frage.

## Gegenleser: dieselbe Prüfaufgabe wie zuletzt Astra (frage-aufgaben-2)

Lauf 46954582914. Nur Text: Die Modelle bekamen den Auftrag und das Protokoll der Runde 1, aber keine Bildschirmfotos.

| Modell | Kosten | Fand Stichhaltiges, das Claude und Astra übersahen? |
| --- | --- | --- |
| Amazon Ergo 1.0 | ca. 0,03 $ | nein |
| DeepSeek V4 Pro | ca. 0,03 $ | nein |
| Kimi K3.1 Pro | ca. 0,08 $ | nein |

Alle drei meldeten korrekt, dass sie die Aufgabe ohne die Bilder nicht beurteilen können. Sie erfanden aber nichts, das ist ein gutes Zeichen. Die Prüfaufgabe besteht zu großen Teilen aus Bildschirmfotos, deshalb ist dieser Vergleich so nicht aussagekräftig.

Wer Gegenleser fair testen will, braucht eine reine Textaufgabe, zum Beispiel ein Konzept oder einen Plan. Kosten je Modell und Aufruf: etwa 3–8 Cent.

Berichte im Repo (Zweig 3eas0q): `docs/qualitaet/gegenlesen/versuch/` und `docs/qualitaet/teller/*-20261202-19*` bzw. `*-2016*`.
