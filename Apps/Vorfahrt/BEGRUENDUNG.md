# Etavo (Führerschein-Theorie) – Begründung je Bildschirm

Stand 18.12.2026 · Zweig `claude/fuehrerschein-leitbild` · Entscheidungsweg: `koordination/entscheidungen/fuehrerschein.md` (Zweig `claude/project-thread-cznay1`)
Fotos der gebauten Fassung: `docs/screenshots/Vorfahrt-*.jpg` (Simulator, iPhone). Entwürfe: `entwuerfe/bilder/<bildschirm>-V1…V4.jpg` (V1 = graue
Nachzeichnung des Marktführers theorie24, wird nie gebaut), Astra-Entwürfe `entwuerfe/astra/<bildschirm>-a/b.jpg`, alte dunkle Fassung `entwuerfe/alt/`.
Abstimmung mit Punkten: `entwuerfe/bewertung.md`, `entwuerfe/abstimmung-v2.md`.

---

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Name** | **Etavo** („Etappe“), Store-Titel „Etavo: Führerschein Theorie“, Untertitel „Täglich üben für Klasse B“ | In 8 Sprachen sprechbar, kurz, keine Verwechslung bekannt; Claude-Blind und Astra (Runde 1 und 3) nennen unabhängig dasselbe Paar | **Zebro** (Astra Runde 2): eingängiger, aber Verwechslung mit „ZeBro: Visual Learning“ · **Semaro**, **Kurso** (Claude): neutraler, weniger Bild | `marke/namen-claude.md`, Astra-Runden in `docs/qualitaet/gegenlesen/` |
| **Logo** | **Etappen-E**: E aus drei Fahrstreifen, Senkrechte mit 2 Lücken, Gelb auf Weiß / Schwarz | Trägt die Markenidee „jeden Tag eine Etappe“; bei 29 px noch lesbar (`marke/bilder/probe-29-60-120.png`) | Symbol 1 „Schild-Dreieck“ (sofort „Fahrschule“, aber wie viele andere) · S2 (Astra, wirkt wie US-Warnschild) | `marke/` mit allen Symbolen |
| **Grundstil** | **Etappe**: Weiß, Tinte #121417, Leuchtstift-Gelb #FFD23F nur als Markierung, feine Linien, Pillenknöpfe | Erfüllt DESIGN_STANDARD (hell, leicht, kein KI-Look), stärkste Nähe zum App-Symbol, Gelb wird in keiner anderen App als Akzent geführt | **Grüne Welle** (sehr freundlich, aber Grün ist in Lern-Apps verbreitet) · **Morgenfahrt** (frisch, aber Rot liest sich als „falsch“) · **Astra Spurversatz** (Violett-Knöpfe; nicht blind gewonnen) | Farben zentral in `Sources/Views/Style.swift` (`Palette`) – Wechsel = 6 Zeilen; Bilder `entwuerfe/bilder/stile-v2.jpg`, `entwuerfe/astra/stile.jpg` |
| **Bezahlmodell** | **Einmalkauf „Bis zur Prüfung“ 9,99 €**, kein Abo. Gratis: Tagesetappe 15 Fragen/Tag, 1 Übungsprüfung/Tag, Schilder-Übersicht, 3 Schild-Fotos | theorie24 GOLD verkauft genau so (4,8 ★); Zutobis Wochen-Abo wird in Bewertungen beklagt; ehrliche Bezahlseite (CLAUDE.md) | **Abo 4,99 €/Monat** (mehr Umsatz bei langen Lernzeiten, aber passt nicht zu 4–8 Wochen Lernzeit) · **Gratis mit Werbung** (passt nicht zu „kein Tracking“) | Preis nur in App Store Connect + `Recipe.swift`; Gratisgrenzen als Konstanten in `Logic/Exam.swift` |
| **Datenweg** | Alles auf dem iPhone; nur ein Schild-Foto geht auf Knopfdruck (mit Zustimmung) über den Proxy an die KI | Kernfunktion Schild-Kamera braucht Bilderkennung; alles andere offline (Bewertungen loben Offline bei theorie24) | **Erkennung auf dem Gerät** (Apple Vision mit eigenem Modell: datensparsamer, aber Trainingsdaten nötig – Schritt 2) · **iCloud-Abgleich** (Wunsch aus dem Leitbild, Schritt 2) | `proxy/src/recipes/fuehrerschein.ts` + Test; Datenschutz `docs/vorfahrt/privacy.html` |
| **Fragen** | 251 selbst geschriebene Übungsfragen nach StVO/FeV, nie „amtlich“ genannt | Amtlicher Katalog (TÜV/DEKRA arge tp 21) ist lizenzpflichtig = Geld/Vertrag → bei Niels | Lizenz kaufen (alle ~1.100 Fragen + Videofragen; nötig, um mit theorie24 gleichzuziehen) | `tools/fragen.py` erzeugt `Resources/Fragen/`; Austausch der Quelle ohne Bildschirm-Änderung |

---

## 1. Einstieg (Fragebogen) – `docs/screenshots/Vorfahrt-1-fragebogen.jpg`
**Ziel:** In unter einer Minute Klasse, Land und (optional) Prüfungstermin – daraus entsteht die Tagesetappe.
**Warum so:** Kern-`OnboardingFlow` in der App-eigenen Ausführung; nur drei Fragen, Termin überspringbar (viele kennen ihn noch nicht – Bewertungen theorie24/Zutobi).
**Annahme:** Klasse B / Deutschland reicht für Fassung 1; Österreich zeigt einen ehrlichen Hinweis.
**Alternativen:** längerer Fragebogen mit Lerntyp und Tageszeit (besser für Erinnerungen, aber mehr Abbrüche) · gar kein Fragebogen (schneller, aber keine Etappe).
**Vorbereitet:** Kern-Varianten des Fragebogens (`LayoutVariants`), Umschalten im Rezept.

## 2. Plan – `docs/screenshots/Vorfahrt-2-plan.jpg`
**Ziel:** Nach dem Fragebogen sehen, was bis zur Prüfung täglich ansteht.
**Warum so:** Kern-Fahrplan (`RoadmapView`) mit Etappen statt Wochen – dieselbe Bildsprache wie das Logo.
**Alternativen:** Kalenderansicht (genauer, aber schwer bei unbekanntem Termin) · direkt „Heute“ ohne Plan (schneller, aber der Kaufmoment fehlt).

## 3. Heute – `docs/screenshots/Vorfahrt-3-heute.jpg` · Entwurf `entwuerfe/bilder/heute-V4.jpg`
**Ziel:** In einem Tipp die heutige Etappe starten.
**Warum V4:** Gemeinsame Summe der Blindbewertungen Claude + Astra = 182 (höchster Wert; V2 161, Astra-b 175). Ein ruhiger Satz „Noch **N Fragen**, dann ist die Etappe geschafft“,
gegliederter Fahrstreifen (Markenzeichen 1), darunter Wiederholen/Neu, Knopf „Weiter mit Frage N“ unten fest. Prüfungsreife erscheint erst nach der ersten Übungsprüfung
(Astra-Einwand: keine Prognose ohne Daten). Gegen theorie24: Tagesaufgabe statt vier Felder, Fahrstreifen statt Ampel (6/6 Aufbaupunkte anders).
**Alternativen:**
- `heute-V2.jpg` „Etappe zuerst“ (Spanne gleich groß sichtbar) – besser, wenn Nutzer vor allem „wie weit bin ich?“ wissen wollen.
- `astra/heute-b.jpg` (Astra, 175) „Tageskurve“ – besser für Nutzer, die viel Statistik mögen.
- `heute-V3.jpg` (Karte je Bereich) – besser, wenn mehrere Klassen dazukommen.
**Vorbereitet:** V2 lag bis 15.12. gebaut vor (Git-Verlauf vor Commit 63d134ae), Rückbau ≈ 1 Stunde.

## 4. Frage – Entwurf `entwuerfe/bilder/frage-V2.jpg`
**Ziel:** Eine Frage wie in der Prüfung beantworten, sofort lernen, warum.
**Warum V2:** Kein klarer Sieger (V2 168, Astra-a 170, V4 170 – ≤ 2 Punkte), deshalb bleibt die gebaute V2: Frage zuerst, Bild darunter, Etappen-Streifen statt 30 Striche,
ein „Prüfen“-Knopf, „Kurz gesagt“-Tipp vor der ganzen Erklärung, Hinweis „Mehrere Antworten möglich“. In der Übungsprüfung keine Richtig-Anzeige bis zur Abgabe.
**Annahme:** Sie-Form in den Fragen (wie die amtliche Prüfung), du-Form in der App.
**Alternativen:**
- `astra/frage-a.jpg` „Erst die Frage“ – besser, wenn lange Fragetexte überwiegen (mehr Platz für Text).
- `frage-V4.jpg` „Blatt über der Szene“ – besser, sobald echte Bildfragen (amtliche Lizenz) kommen.
- `frage-V3.jpg` – frühere Wahl; fiel bei „Kopie-Gegenprobe“ nicht durch, wirkt aber dichter.
**Vorbereitet:** Entwürfe als HTML (`entwuerfe/quelle/`, `entwuerfe/astra/html/`). Größte Unsicherheit dieser App – Kandidat für eine umschaltbare Variante nach der TestFlight-Rückmeldung.

## 5. Ergebnis der Übungsprüfung – `docs/screenshots/Vorfahrt-6-pruefung.jpg` · Entwurf `entwuerfe/bilder/ergebnis-V2.jpg`
**Ziel:** Sofort sehen: bestanden? Welche Fehler kosten am meisten?
**Warum V2:** Gemeinsame Summe 178 (Platz 1). Fehlerpunkte als feine Skala bis 10, darunter immer die volle Regel „zweimal 5 Punkte falsch = nicht bestanden“, teuerste Fehler zuerst,
„Zuerst <Thema> üben“ mit einem Knopf (Astra-Idee).
**Alternativen:** `astra/ergebnis-a.jpg` „Fehlerlinie“ (173; besser bei vielen Prüfungen im Verlauf) · `ergebnis-V4.jpg` (Liste je Thema; besser für Ausdrucken/Fahrlehrer).

## 6. Themen – `docs/screenshots/Vorfahrt-4-themen.jpg` · Entwurf `entwuerfe/astra/themen-a.jpg`
**Ziel:** Gezielt Schwächen üben, Lernkasten verstehen.
**Warum Astra-a „Lernstrecke“:** Einziger Bildschirm, bei dem beide Blindbewerter denselben Platz 1 nennen (Summe 173). Gewundene Strecke Neu → Unsicher → Fast sicher → Sicher
mit Fahne (Markenzeichen 2), Antippen übt genau diese Station; darunter „Alle Themen“ mit Suche und Filtern „Zahlenfragen“/„noch nie gesehen“ (aus 18 Videos zu theorie24).
In unseren Farben (Schwarz/Gelb statt Violett).
**Alternativen:** `themen-V2.jpg` (164; reine Themenliste mit Linie – besser für Nutzer, die nur nach Thema lernen) · `astra/themen-b.jpg` (159; Suche zuerst) ·
Netzdiagramm der Themen (geprüft und verworfen: bei 8 Themen schwer lesbar, mit VoiceOver kaum nutzbar).

## 7. Schild-Kamera – `docs/screenshots/Vorfahrt-5-schild-erkannt.jpg` · Entwurf `entwuerfe/astra/kamera-a.jpg`
**Ziel:** Ein Schild am Straßenrand fotografieren und verstehen – der eigene Nutzen gegen Apple 4.3.
**Warum Astra-a „Schild verstanden“:** Summe 180 (Platz 1). Gezeichnetes Zeichen neben Nummer und Name, Bedeutung, „passende Fragen üben“, „Falsches Schild erkannt?“;
Hinweis „Foto wird nicht gespeichert“, Zustimmung vor dem ersten Foto. Keine Prozentzahl (Astra: nie „98 % sicher“ aus Rohwerten).
**Alternativen:** `astra/kamera-b.jpg` „Der Unterschied“ (175 Summe, Claude-blind Platz 1; besser für leicht verwechselbare Schilder) · `kamera-V2.jpg` (171; Foto groß, Text klein).
**Vorbereitet:** Drei Erkennungszustände (sicher / unsicher mit Auswahl / nicht erkannt) sind als Idee notiert; Fassung 1 hat „sicher“ und „nicht erkannt“.

## 8. Ich (Profil) – `docs/screenshots/Vorfahrt-7-ich.jpg` · Entwurf `entwuerfe/bilder/ich-V2.jpg`
**Ziel:** Prüfungstermin, Sprache, Datenschutz, Kauf an einem Ort.
**Warum V2:** Gemeinsame Summe 174 (Platz 1): Termin oben mit „noch N Tage“, Klasse/Land, Sprache (Wie das iPhone + 8), Satz „Dein Lernstand bleibt auf diesem iPhone“.
**Alternativen:** `ich-V4.jpg` (172; Verlauf der Übungsprüfungen oben – besser kurz vor der Prüfung) · `astra/ich-a.jpg` „Mein Termin“ (Termin als großes Datum).

## 9. Bezahlseite – `docs/screenshots/Vorfahrt-8-bezahlseite.jpg`
**Ziel:** Ehrlich zeigen, was gratis bleibt und was der Einmalkauf freischaltet.
**Warum so:** Kern-`PaywallView`, eine Stufe, kein Abo, kein Countdown; Satz „Terminverschiebung oder Nichtbestehen kostet nichts extra, Kauf wiederherstellbar“ (Astra-Idee).
**Alternativen:** Bezahlseite erst nach der ersten Übungsprüfung (mehr Vertrauen, später Umsatz) · Zwei Stufen „Bis zur Prüfung“ / „Ein Jahr“.
**Vorbereitet:** Kern-Varianten der Bezahlseite (`LayoutVariants`).
**Hinweis zum Foto:** Der Preis 19,99 € auf dem Bildschirmfoto ist der feste Beispielpreis des Kerns (Simulator ohne Apple-Preise, „Beispielpreise“ steht klein darunter). In der echten App steht der Preis aus App Store Connect (geplant 9,99 €, wie unter „Ich“). Den Satz „Kündigen geht jederzeit … Gratis-Tage“ (nur für Abos richtig) ersetzt die App seit 18.12. durch „Kein Abo, also nichts zu kündigen. Du zahlst einmal über Apple.“ Dieses Foto ist deshalb nicht für den App Store gedacht.

---

## Offene Punkte (stehen in `koordination/FUER_NIELS_AM_ENDE.md`)
App-Eintrag in App Store Connect (blockiert TestFlight), Lizenz amtlicher Fragenkatalog, Markenprüfung „Etavo“, Name/Anschrift in Datenschutz- und Hilfeseite, Preis in App Store Connect, Einreichen.
