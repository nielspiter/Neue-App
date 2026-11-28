# Übergabe: Möbelwert wird Bereich „Möbel“ in Fundwert

Entscheidung des Inhabers vom 28.11.2026 (Apple 4.3, siehe `docs/EINREICHEN.md` auf Zweig `claude/project-thread-cznay1`):
Möbelwert wird nicht eigenständig eingereicht. Der Ordner `Apps/Moebelwert` bleibt als Quelle bestehen und wird nicht
weiter als eigene App ausgebaut. Stand der Quelle: Zweig `claude/project-thread-xg2ueg`, Commit 9589df4, zuletzt grün
gebaut bei 7e4c9aa.

## Was Möbelwert besser kann als Fundwert heute (übernehmenswert)

Fundwert erkennt Möbel schon (`antique.ts`, `category: "furniture"`), beantwortet aber nur „was ist es, was ist es wert“.
Möbelwert beantwortet die Frage, die Möbelbesitzer tatsächlich haben: **behalten, herrichten oder verkaufen?**

| Baustein | Datei in Moebelwert | Nutzen in Fundwert | Aufwand |
| --- | --- | --- | --- |
| Wert-Leiter (so wie es ist / aufgefrischt / restauriert / Händlerpreis) | Proxy `furniture.ts` (`value`), `Models.swift` `ValueLadder` | Kern des Bereichs Möbel | Schema-Erweiterung |
| Herrichten-Rechnung auf dem Gerät: Kosten selbst vs. Werkstatt je nach Geschick, Reingewinn, Empfehlung mit Mindestgewinn max(30 €, 10 %) | `Appraisal.swift` `RestoreMath`, `Skill`, `WorkPlan` | Entscheidung statt nur Preis | Datei fast 1:1 |
| Sperre: nie „restaurieren“, wenn die Originaloberfläche erhalten bleiben soll (`keep_original_finish`) | `RestoreMath.recommendation`, Prompt | Sperrfehler (2) im Freigabetest | klein |
| Zustand nachträglich ändern skaliert nur „so wie es ist“ | `ConditionAdjust` | eigene Korrektur (P5) | klein |
| Sicherheit „hoch“ nur mit mehr als einem Foto | `Certainty.level` | passt zu Fundwerts Sicherheitsstufen | klein |
| Hersteller in der Anzeige nur bei `original` + hoch oder eigener Angabe | `Selling.makerForListing` | Sperrfehler (1) | klein |
| Gutachter-Hinweis ab 1.000 € | `Selling.needsAppraiser`, `AppraiserNote` | Sperrfehler (3) | klein |
| Zusatzfotos: Etikett/Unterseite, Verbindungen/Beschläge, Schäden | `Recipe.swift` `scanConfig` | bessere Bestimmung | klein |
| Maße (B × H × T) und Transport (Paket / Spedition / nur Abholung) | `Piece.measurements`, `transport` | Möbel-spezifisch, für die Anzeige | mittel |
| Verkaufswege mit Spanne und Dauer (Kleinanzeigen, eBay, Auktion 25 %, Händler) | `SaleChannel`, `ChannelList` | evtl. über Kern-`MarketComparison` | mittel |
| Anzeigentext bearbeitbar, mit Maßen und Transport | `Selling.listingText`, `PieceDetailView` | Verkauf | mittel |
| Merkmal-Fibel (Zinken, Schrauben, Platten, Furnier, Etiketten, Oberfläche, Neuauflagen, Holzwurm, Teak) | `GuideView.swift`, Texte `guide.*` | Fundwert-Lexikon ergänzen | Texte kopieren |
| Ziel (entscheiden / verkaufen / kaufen / herrichten) und Geschick als Fragen | `Recipe.swift` `questions` | nur im Bereich Möbel fragen | mittel |

Nicht übernehmen: eigene Bezahlseite, eigene Menüleiste, Werkbank-Start, App-Symbol, Store-Texte, `docs/moebelwert/`.

## Proxy-Rezept

`proxy/src/recipes/furniture.ts` mit Test `proxy/test/furniture.test.ts` (grün). Zwei Wege, Wahl beim Fundwert-Strang:

1. **Getrenntes Rezept behalten** (empfohlen, wenn der Kern je Scan eine andere Rezept-ID erlaubt): Fundwert ruft für
   „Möbel“ `furniture` auf, sonst `antique`. Vorteil: geprüfte Anweisung bleibt unverändert, Möbel-Felder blähen das
   Antik-Schema nicht auf. Falls der Kern das nicht kann: Kernwunsch „Rezept-ID je Scan“ an „Kern auf die Messlatte bringen“.
2. **In `antique.ts` einmischen**: bei `category == furniture` zusätzlich `value` (Leiter), `work[]`,
   `keep_original_finish`, `work_warning`, `transport`, `attribution` (original / licensed_reissue / later_copy /
   in_the_style_of / unknown) füllen. Strenges JSON-Schema verlangt dann diese Felder auch bei Nicht-Möbeln (leer).

Die Regeln im Prompt, die bleiben müssen: kein Designer ohne sichtbaren Beleg; „hoch“ nur mit Etikett plus passender
Bauweise; Händlerpreise sind keine Privatpreise; Kosten als breite, gerundete Spannen mit Hinweis auf ein Angebot;
Nutzer-Beschreibung ist Hinweis, kein Beleg.

## Tests

`Apps/Moebelwert/Tests/MoebelwertTests.swift`: 13 Tests für Rechnung, Sperren, Rundung, Anzeige, Verkaufswege. Mit den
Dateien mitnehmen und Typnamen anpassen (`FurnitureAppraisal`, `Piece` → Fundwert-Typen).

## Erkenntnisse (für das zusammengelegte Soll)

- Messlatte 3.0 Freigabetest, Anspruch, Bedarfsblatt, Tabellen-Quellen: `Apps/Moebelwert/SOLL.md` Abschnitt 0; Datenblatt:
  `Apps/Moebelwert/APP.md`. Direkt in das gemeinsame Soll übernehmbar.
- Bedarf: Erben und Haushaltsauflösungen sind ein einmaliger Anlass mit vielen Stücken; ein 30-Tage-Paket passt
  besser als ein Dauerabo (gilt für Fundwert genauso).
- Stärkste Alternative: ChatGPT mit Foto und Google Lens plus Kleinanzeigen-Suche; Vorsprung ungeprüft.
- Tabellen ohne geprüfte Quelle: Gebühren der Verkaufswege, Zustands-Faktoren (Annahmen, Stand 11/2026).
- Bildschirmfotos: `docs/screenshots/Moebelwert/` (Gutachten mit Stempel, Entscheidungs-Karte, Fibel).
