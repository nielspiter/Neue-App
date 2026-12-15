# Zeilenweise (Arbeitsname, Projekt-id `uebersetzer`)

**Zweck:** Alte und schwer lesbare Handschrift fotografieren (Briefe der Großeltern, Feldpost, Postkarten, Kirchenbuch-Einträge,
Rezepthefte, Urkunden) und Zeile für Zeile lesen und übersetzen: Abschrift im Original, heutige Schreibweise, Übersetzung in die
eigene Sprache, unsichere Wörter markiert, alte Begriffe erklärt.

**Nische gegenüber Apple Übersetzen (4.3):** Apple Übersetzen und iTranslate übersetzen gedruckten, gut lesbaren Text. Kurrent,
Sütterlin, alte Kanzleischrift, Latein in Kirchenbüchern und verblasste Tinte lesen sie nicht. Zeilenweise ist ein Übersetzer für
Handschrift aus der Vergangenheit, nicht für den Alltag.

**Zielgruppe:** Familienforscher (DE, AT, CH, US mit deutschen Vorfahren), Erben beim Ausräumen, Menschen, die Briefe der
Großeltern lesen möchten.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zeilenweise` / „Zeilenweise“ |
| Bundle-ID (Vorschlag) | `com.nielspiter.zeilenweise` |
| Proxy-Rezept | `proxy/src/recipes/zeilenweise.ts` (Zielsprache aus `target_language`, 8 Sprachen) |
| Abos (Annahme A4) | `zeilenweise.premium.monthly` 6,99 €, `zeilenweise.premium.yearly` 39,99 €, 7 Tage gratis; kein Wochenabo |
| Einmalkauf | `zeilenweise.pages100`: 100 Seiten, 9,99 € (für Erben, die einmal eine Kiste lesen) |
| Gratis | 3 Seiten |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Zeilenweise (alte Handschrift) | classic | counter | rows | links | straightToScan | comparison | beam | none | timeline | outlined | block, solid | plain | default, semibold |

Begründung: beschrifteter Foto-Knopf (Zielgruppe 45–75), sofort zur ersten Seite (3 gratis), kein Rahmen (Briefe haben jedes Format),
Scan-Strahl passt zum zeilenweisen Lesen; Kombination ist in VARIANTEN.md noch frei. Farben/Schriften kommen aus dem gewählten Grundstil (Theme zentral).

## Bau (Stand 14.12.2026)
Grundstil „Lichttisch“ zentral in `Sources/Style.swift` (Farben `Ink`, Schriften `Typo`: Alegreya Sans + SC, Sometype Mono, alle SIL OFL,
in `Resources/Fonts`). Bildschirme nach Platz 1 (x-2): Lesen (`HomeView`), Ergebnis zeilenweise (`ReadingView`), Wort-Detail (`WordDetailView`),
Mappe mit Personen-Reitern (`FolderView`), Wörterbuch mit Daumenindex (`DictionaryView`, 40 Begriffe offline, `Resources/glossary.json`),
Ich als Formblatt mit Sprachauswahl (`MeView`). Beispielseite „Feldpost 1916“ erfunden, erzeugt mit `beispielseite.py`.
Pflicht-Verbesserungen aus `entwuerfe/abstimmung.md` 1–5 eingebaut (Muster statt nur Farbe, ≥ 15 pt, Original einklappbar, umbrechende Reiter,
einheitlicher Fotosatz, Start ohne leere Fläche).

## Offene Punkte
- Wörterbuch-Bedeutungen in allen 8 Sprachen (FR, ES, IT, PT, NL, PL am 14.12. ergänzt; Gegenlesen durch Astra beantragt).
- Name „Zeilenweise“ ist Arbeitsname: Namens- und Logo-Abstimmung (Auftrag 19:40/19:50) steht aus; Symbol ist Platzhalter.
- Schärfere Fotos (`sendsFineDetail`) an: Kosten je Seite messen (Hürde H4).

## Wünsche an den Kern
- Bildausschnitt einer Zeile aus dem Originalfoto (top/bottom-Anteil) als wiederverwendbare Ansicht – bis dahin in der App gelöst (`LineStrip`, `StripCache`).
- Sprachauswahl für Kern-Texte zur Laufzeit (Schnittstelle, über die die App ihre Sprache an den Kern gibt). Bis dahin wechseln Kern-Texte erst beim nächsten Start (`AppleLanguages`).
- `languageName` in `proxy/src/recipes/types.ts` kennt NL und PL nicht (fällt auf Englisch); im Rezept selbst gelöst.
