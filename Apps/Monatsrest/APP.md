# Monatsrest (Projekt „haushaltsbuch“)

**Zweck:** Haushaltsbuch ohne Bankzugang. Kassenbon fotografieren oder Betrag tippen, die App ordnet ein und zeigt jeden Tag,
was vom Monat noch übrig ist („Monatsrest“). Fixkosten und Verträge von Hand, Töpfe (Budgets) je Kategorie. Buchungen bleiben auf dem iPhone; nur das Bon-Foto geht auf Wunsch zur KI-Auswertung (Datenblatt).
Leitbild: Finanzguru (Übersicht, Verträge, Budgets), Hand-Eingabe wie bei Money Manager (nur Ablauf, eigenes Aussehen).

| Feld | Wert |
| --- | --- |
| Zielgruppe | Haushalte, Paare, Studierende, alle, die ihr Bankkonto nicht an eine App geben wollen (DE zuerst) |
| Bundle-ID | `com.nielspiter.monatsrest` |
| Proxy-ID | `receipt` (Kassenbon lesen: Summe, Datum, Geschäft, Kategorie, Posten) |
| Abos | `monatsrest.premium.yearly` 29,99 € · `monatsrest.premium.monthly` 3,99 € · 7 Tage gratis (Vorschlag, Geld entscheidet der Inhaber) |
| Gratis | Eingabe von Hand unbegrenzt, Monatsübersicht, 3 Töpfe; 10 Bon-Fotos im Monat |
| Premium | Töpfe ohne Grenze; faire Grenze 150 Bon-Fotos im Monat (Annahme, `premiumReceiptsPerMonth`), danach Hinweis |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL, Sprachauswahl unter Profil |
| Alter / Hinweise | keine Finanzberatung; Hinweis „Schätzung der KI, bitte prüfen“ nach jedem Bon |

## Datenblatt (was das iPhone verlässt)
| Daten | Verlässt das iPhone? |
| --- | --- |
| Buchungen, Töpfe, Fixkosten, Verträge, Notizen | nein |
| Kassenbon-Foto | ja, nur wenn der Nutzer „Bon lesen“ wählt: an unseren Proxy zur KI-Auswertung, nichts wird gespeichert |
| Bankdaten | nie (keine Bankanbindung) |
| CSV/PDF-Export | nur, wenn der Nutzer selbst teilt |

## Offen
- Zeile in `docs/VARIANTEN.md` und Eintrag in `scripts/aktive_apps.txt` (Steuerung).
- Proxy-Rezept `proxy/src/recipes/receipt.ts` (eigene Datei, kein Kern).

## Bau (14.12.2026, erster Stand)
- Eigene Menüleiste Monat · Buchungen · ＋ · Töpfe · Fix, Profil oben rechts; Stil zentral in `Sources/Views/MRStyle.swift` (5 Grundstile, Standard Überweisungsträger, Wahl im Profil).
- Bon: `ScanFlowView` des Kerns (Zustimmung, Kamera, Rezept `receipt`, Demo-Bon `Resources/DemoReceipt.json`); gebucht wird nur mit „Stimmt“.
- Texte: `python3 werkzeuge/texte.py` erzeugt alle 8 Sprachen. App-Symbol: `werkzeuge/symbol.py`.

## Wünsche an den Kern
- Gratis-Grenze je Monat im `AccessGate` (heute nur Gesamtzahl): Monatsrest zählt 10 Bons/Monat selbst und setzt `isFreeOfCharge`.
- `AnalysisClient.analyze(_:imageJPEG:context:recipeID:)` für ein Foto mit Rezept (heute nur über `imagesJPEG:`).
