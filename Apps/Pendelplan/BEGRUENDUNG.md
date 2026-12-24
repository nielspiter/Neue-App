# Alternio – Begründung je Bildschirm (bevorzugte Fassung, Stand 18.12.2026)

Projekt-id `eltern`, Ordner `Apps/Pendelplan`, Zweig `claude/eltern-leitbild`. Entscheidungsweg: `koordination/entscheidungen/eltern.md`
(Zweig `claude/project-thread-cznay1`). Bildschirmfotos der App: `docs/screenshots/Pendelplan-*.jpg` (aus dem Lauf „Bildschirmfotos“).
Entwürfe mit allen Alternativen: `entwuerfe/v2/bilder/` (neuer Standard) und `entwuerfe/bilder/` (erste Runde, 5 Grundstile × 8 Bildschirme).

So ist jeder Abschnitt gebaut: Bild · Nutzerziel · warum diese Lösung (Belege) · Annahmen · Alternativen (wann besser) · vorbereitet.

---

## 0. Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Name** | Alternio, Untertitel „Mein Betreuungsplan“ / „My Parenting Time Planner“ | 3 Runden Claude + Astra (`marke/NAME.md`); international, in 8 Sprachen gleich, klingt nach „abwechselnd“, nicht nach „Streit“ | Pontio (2. Platz, Ø 22,5; besser, wenn „Alternio“ markenrechtlich belegt ist), Kalenduo (raus: klingt nach geteiltem Kalender, den es ohne Server nicht gibt) | Name steht nur in `Sources/Brand.swift`, `project.yml`, `InfoPlist.strings` – Wechsel in 10 Minuten |
| **Logo** | „Pendel“: Pille halb Aprikose, halb Iris, dünner schwarzer Strich = Übergabe, weißer Grund (`marke/symbole-v2/pendel-1024.png`) | Dasselbe Bild wie die Leiste auf „Heute“ (Wiedererkennung); leicht und weiß wie der Projektstandard; bei 60 px noch klar | „Wochen“ (7 Kapseln, 3 + 4 – besser, wenn der Plan-Charakter stärker zählt), „Zwei Kreise“ (weicher, aber beliebig), alt „Lochrand“ (Fahrkarte, verworfen: zu schwer) | alle als SVG/PNG hell+dunkel in `marke/symbole-v2/`, `marke/symbole-claude/`; Tausch = eine Datei kopieren |
| **Grundstil** | „Leicht Duo“: Grund #F6F7F9, weiße Karten (Radius 18, Linie #E4E6EA, Hauch Schatten), SF Pro, Zahlen SF Pro Rounded leicht, schwarzer Pillen-Hauptknopf | Projektstandard (DESIGN_STANDARD.md, Cal AI/GainPlate); Blindprüfung 18.12.: **82/100** vor Ton-in-Ton 66 und Zeitkarte-Farben 58 | L2 „Ton-in-Ton“ (nur Iris + Tönung; besser für Farbschwache, aber das zweite Zuhause wirkt „zweitrangig“), L3 Koralle/Kobalt (Kontinuität zur 1. Abstimmung; Rot wirkt wie Vorwurf), alt „Zeitkarte“ (Fahrkarte mit Stempeln – verstößt gegen den Standard) | Alle Farben, Ecken, Schriften nur in `Sources/Style.swift`; L2/L3 als Werte in `entwuerfe/v2/stile.json` |
| **Farbe** | Zwei gleichwertige Zuhause-Farben **nur** in Leiste, Kalender, Waage: Aprikose #F47B3B (bei mir), Iris #4F6BED (beim anderen, zusätzlich schraffiert). Bedienung schwarz | Keine Partei wird bevorzugt (Prüfer: „etwa gleich stark“); A/B auch ohne Farbe unterscheidbar (Schraffur, Namen in der Leiste); schwarz = ruhig und neutral | Ein-Farb-Akzent (Standard-Regel „eine Farbe“) – geprüft als L2, verlor wegen Ungleichgewicht | `Style.homeA/homeB` |
| **Bezahlmodell** | Gratis: Plan, Heute, Kinder-Infos. Plus 3,99 €/Monat oder 29,99 €/Jahr, 7 Tage gratis mit Erinnerung am 5. Tag; nur ein Elternteil braucht Plus | OurFamilyWizard 150–300 $/Jahr **je Elternteil**, Elterntakt 6,99 €/Monat; Bewertungen beklagen Doppelzahlung | 4,99/39,99 (mehr Umsatz, mehr Abbrüche); Einmalkauf 49,99 (gut gegen „Abo-Müdigkeit“, schlechter planbar) | Preise in App Store Connect (bei Niels), Texte in L10n |
| **Datenweg** | Alles nur auf dem iPhone (geschützte Datei, nicht iCloud, nicht in der Sicherung). Austausch nur selbst ausgelöst: PDF mit Prüfsumme, .ics, Text, verschlüsselte Sicherung. Nur Fotos von Briefen/Belegen gehen kurz zur KI | Wunsch des Inhabers 13.12. (kein Server/iCloud); Datenblatt in `APP.md`, geprüft in `Tests/DataSheetTests.swift` | Geteilter Kalender wie OFW (braucht Server, vom Inhaber ausgeschlossen) | – |

---

## 1. Fragebogen (Einstieg) – `Pendelplan-1-fragebogen`, `-1b-bundesland`
![Fragebogen](../../docs/screenshots/Pendelplan-1-fragebogen.jpg)
- **Ziel:** in unter einer Minute Kinder, Bundesland und Betreuungsmodell angeben, ohne Konto.
- **Warum so:** Schritte mit Zeilen (Kern `onboardingProgress: .segments`, `.rows`); OFW verlangt Konto + Einladung des anderen Elternteils, das ist der meistbeklagte Punkt (66 von 76 Bewertungen negativ, `recherche/`). Bundesland nötig für Feiertage/Ferien.
- **Annahmen:** Die meisten kennen ihr Modell (Wechselmodell, Residenz mit Wochenende).
- **Alternativen:** Kacheln statt Zeilen (besser bei sehr kurzen Antworten); ein einziger Bildschirm (schneller, aber überfordernd).
- **Vorbereitet:** `LayoutVariants.onboardingOptions` (.rows/.tiles) in `Recipe.swift` umschaltbar.

## 2. Plan-Assistent – `Pendelplan-2-plan-assistent`
![Plan-Assistent](../../docs/screenshots/Pendelplan-2-plan-assistent.jpg)
- **Ziel:** das eigene Modell aus Vorlagen wählen (7-7, 2-2-3, 2-2-5-5, 3-4-4-3, jedes 2. Wochenende, Nestmodell, eigenes) und sofort als Mini-Leiste sehen.
- **Warum so:** OFW-Hilfe-Center zeigt Vorlagen mit %-Anteil (Leitbild); Abstimmung 15.12. Platz 1 = v2 mit ausgeschriebener Erklärung; deutsche Modelle (Elterntakt).
- **Alternativen:** Kalender zum Antippen (flexibel, aber langsam) – `entwuerfe/bilder/assistent-3-s1.png`; Fragen-Dialog („Wer hat die Kinder am Montag?“) – `assistent-4-s1.png`.
- **Vorbereitet:** Entwürfe v1–v5 in `entwuerfe/bilder/assistent-*`; eigenes Muster im Code (`Plan.swift`, Modell `.custom`).

## 3. Heute – `Pendelplan-3-heute`, `-10-heute-groesste-schrift`, `-11-heute-dunkel`
![Heute](../../docs/screenshots/Pendelplan-3-heute.jpg)
- **Ziel:** sofort wissen „Wo sind die Kinder, wann ist die nächste Übergabe, was ist offen?“
- **Warum so:** großer Satz („Leo und Mia sind **bei dir.**“) + Zeitband über 14 Tage, schiebbar, mit Übergabe-Strich und Uhrzeit + Übergabe-Karte mit Mitbring-Liste + Anteil des Monats + offene Punkte. Blindprüfung 18.12.: Heute A vor B („beantwortet die Kernfrage sofort“). Leiste = Markenzeichen (auch im Logo).
- **Annahmen:** Übergabe-Zeitpunkt ist meist fest; Anteil (Nächte) ist für Unterhalt/Wechselmodell relevant, wird aber neutral gezeigt.
- **Alternativen:** **Heute B** – Wochenstreifen mit 7 Tageskacheln + große Statuskarte (besser, wenn die Woche wichtiger ist als 14 Tage) `entwuerfe/v2/bilder/heute-b-L1.png`; Farbvarianten L2/L3 `heute-a-L2.png`, `heute-a-L3.png`; Zeitkarte-Layouts v1–v5 `entwuerfe/bilder/heute-*`.
- **Vorbereitet:** Leiste und Karte sind eigene Bausteine (`Pieces.swift` `TodayBand`, `TodayView.swift`), Heute B lässt sich aus denselben Bausteinen zusammensetzen.

## 4. Plan (Kalender) – `Pendelplan-4-plan`
![Plan](../../docs/screenshots/Pendelplan-4-plan.jpg)
- **Ziel:** Monat überblicken, Tausch eintragen, Ferien hälftig teilen, als Kalenderdatei weitergeben.
- **Warum so:** Monatskalender mit zarten Flächen je Zuhause (nachgebessert 18.12. nach dem ersten Foto: vorher Vollfarbe, zu schwer) (Prüfer: „blasse Flächen statt 31 kräftiger Kästchen“), Feiertage/Ferien des Bundeslands, Ausnahmen-Liste, .ics-Teilen statt Server.
- **Annahmen:** Schulferien bis Sommer 2028 aus übereinstimmenden Ferienportalen (KMK-Seite nicht abrufbar).
- **Alternativen:** Wochenliste (besser bei vielen Tauschen), Jahresband (besser für Ferienplanung); Farbvarianten `entwuerfe/v2/bilder/plan-a-L2.png`, `plan-a-L3.png`.
- **Vorbereitet:** `PlanScreen.swift`; Ferienteilung schaltbar (`holidaySplit`).

## 5. Ausgaben – `Pendelplan-5-ausgaben`
![Ausgaben](../../docs/screenshots/Pendelplan-5-ausgaben.jpg)
- **Ziel:** gemeinsame Kinderkosten festhalten und wissen, wer wem wie viel schuldet.
- **Warum so:** Ausgleich als eine große, leichte Zahl, darunter beide Anteile gleich gewichtet, dann die Belege mit Aufteilung (50/50 oder nach Einkommen). Abstimmung 15.12.: „Rechnung“ von Astra (Tage und Euro getrennt); Blindprüfung 18.12.: Ausgaben A vor B.
- **Alternativen:** **Ausgaben B** – zwei Kacheln „du gezahlt / Jana gezahlt“ + Kategorien (besser für Jahresrückblick) `entwuerfe/v2/bilder/ausgaben-b-L1.png`; OFW-Nachzeichnung (Liste mit Status) `entwuerfe/bilder/ausgaben-1-s1.png`.
- **Vorbereitet:** Kategorien und Aufteilung im Modell (`Expenses.swift`), Kategorie-Summen schon berechnet.

## 6. Foto → Termin/Ausgabe – `Pendelplan-8-brief-erkannt`
![Brief erkannt](../../docs/screenshots/Pendelplan-8-brief-erkannt.jpg)
- **Ziel:** Elternbrief oder Beleg fotografieren und Termine/Ausgabe übernehmen, ohne abzutippen.
- **Warum so:** Astra-Hybrid (Abstimmung 15.12.): zuerst „1 Angabe prüfen“ mit Briefausschnitt, unsichere Angaben rot markiert, „Wer geht hin?“ bleibt offen bis gewählt; nur geprüfte Termine werden übernommen. KI nur für Papiere, nie Kinderfotos (Datensparsamkeit).
- **Alternativen:** alles auf einmal übernehmen (schneller, fehleranfälliger) – `entwuerfe/bilder/foto-2-s1.png`; Brief groß mit Markierungen – `foto-4-s1.png`.
- **Vorbereitet:** `DocumentReviewView.swift`; Proxy-Rezept `proxy/src/recipes/pendelplan.ts` mit Test.

## 7. Kinder – `Pendelplan-6-kinder`
![Kinder](../../docs/screenshots/Pendelplan-6-kinder.jpg)
- **Ziel:** Größen, Ärzte, Allergien, Medikamente, Schule – griffbereit bei jeder Übergabe; Notfallausweis zum Zeigen.
- **Warum so:** v2 mit Abnahmebedingungen aus der Abstimmung (Medikament/Notfall gut lesbar, Stand direkt am Ausweis); OFW „Info Bank“ ist laut Bewertungen beliebt.
- **Alternativen:** Steckbrief-Raster (kompakter) `entwuerfe/bilder/kinder-3-s1.png`; Zeitleiste der Änderungen `kinder-5-s1.png`.
- **Vorbereitet:** `ChildrenScreen.swift` (Änderungsverlauf je Feld schon gespeichert).

## 8. Bericht / Export – (über „Ich“ → Bericht)
- **Ziel:** Plan, Übergaben, Ausgaben als PDF für Gespräche (Jugendamt, Mediation, Anwalt) – geordnet und nachvollziehbar.
- **Warum so:** PDF mit Prüfsumme („Datei unverändert“), bewusst **nicht** „gerichtsfest“ (Annahme A5, keine Rechtsberatung). OFW wirbt mit Gerichtstauglichkeit, braucht dafür Server.
- **Alternativen:** reiner Text zum Kopieren (schon da), CSV (besser für Steuerberater); Entwürfe `entwuerfe/bilder/bericht-1-s1.png` … `bericht-5-s1.png`.
- **Vorbereitet:** `Export/CareReport.swift`, `CalendarExport.swift`.

## 9. Ich (Profil) – `Pendelplan-7-ich`
![Ich](../../docs/screenshots/Pendelplan-7-ich.jpg)
- **Ziel:** Name des anderen Elternteils, Sprache (8), Face-ID-Sperre, Datensicherung, Abo, alles löschen.
- **Warum so:** Kern-Profil + eigene Karte; Face-ID-Sperre, weil Daten sensibel sind (Bewertungen: Angst, dass der andere mitliest).
- **Alternativen:** Einstellungen als reine iOS-Liste (schlichter) – `entwuerfe/bilder/ich-1-s1.png`.

## 10. Bezahlseite – `Pendelplan-9-bezahlseite`
![Bezahlseite](../../docs/screenshots/Pendelplan-9-bezahlseite.jpg)
- **Ziel:** ehrlich zeigen, was gratis bleibt und was Plus bringt; Testwoche ohne Überraschung.
- **Warum so:** Gegenüberstellung Gratis/Plus (Astra X, Abstimmung 15.12.), Jahrespreis vorausgewählt mit Monatswert, Erinnerung am 5. Tag, „nur ein Elternteil braucht Plus“, Wiederherstellen/Bedingungen sichtbar (Messlatte, ehrliche Bezahlseite).
- **Alternativen:** Funktionsliste mit einem Preis (schlichter) `entwuerfe/v2/bilder/bezahl-a-L1.png`; Zeitleiste der Testwoche (Kern `roadmap: .timeline`).
- **Vorbereitet:** Kern `paywall: .comparison` ↔ `.features` in `Recipe.swift`.

---

## Was offen ist (ehrlich)
- Die 13 Bildschirmfotos zeigen den Stand vom 18.12.; nach dem Umbau vom 24.12. sind neue nötig (Läufe 50283912379, 50319653505, 50333339579). Das Ausgaben-Foto zeigt den Zustand ohne Plus (gesperrt mit Hinweis).
- Astra (zweites Modell) konnte v2 nicht mitprüfen (Guthaben leer); Ersatz: blinde Claude-Prüfung.
- Ferien ab Herbst 2028, Markenprüfung „Alternio“, App-Eintrag bei Apple: siehe `koordination/FUER_NIELS_AM_ENDE.md`.
