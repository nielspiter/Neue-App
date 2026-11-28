# Soll-Konzept: Bauchgefühl

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 65 von 100 (genau 64,5)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Bauchgefühl“ (gut belegt, 8 Store-Seiten
geöffnet, nur US-Store). Geprüft nur am Code; noch kein Rundgang im Simulator (Stufe 1), keine Testfotos gegen die KI
(Stufe 2). Was nur so zu prüfen wäre, ist höchstens „teilweise“.

## 1. Für wen und wofür (ein Satz)

Schwangere im deutschsprachigen Raum, die beim Essen, Einkaufen und im Restaurant per Foto in Sekunden wissen wollen,
ob etwas nach deutschen Empfehlungen passt, nur mit Vorsicht geht oder lieber nicht, mit Grund und sicherer Alternative.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| The Prenatal Nutrition Library | Echte Fachleute, Nutzerinnen fühlen „endlich Ruhe“ | Sehr teuer (19,99 $/Monat), kein Foto |
| SafeMom | Breiter Scanner, Deutsch vorhanden | Erkennung unzuverlässig, Zutaten stimmen nicht mit Packung |
| Pregnancy AI Food Companion | Foto von Essen und Speisekarte | Wochenabo, teuer, keine Quellen |

Größte Lücke laut Bericht: Foto + deutsche Empfehlungen in gutem Deutsch + sichtbarer Grund. Die einzige deutsche
Ampel-App (Lebensmittelampel) ist seit 2022 nicht aktualisiert und kann nicht scannen. Einen Koffein-Zähler hat keine.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Ampel je Zutat mit Grund und Namen des Risikos | Ergebnis-Foto: jede Zeile Farbe, Grund, ggf. sichere Alternative | erfüllt |
| P2 | Drei Wege: Gericht, Etikett (Zusatzfoto), Suche ohne Netz | Kamera mit Zusatzfoto „Etikett“; Reiter „Liste“ mit Suche | erfüllt |
| P3 | Speisekarten-Foto | Testfoto Speisekarte ergibt riskante Gerichte als Liste | teilweise (Rezept kann es, keine eigene Ansicht, ungeprüft) |
| P4 | Verlauf ohne Netz | Reiter „Verlauf“ mit Filter | erfüllt |
| P5 | Hinweis „Hebamme oder Ärztin“ im Ergebnis selbst | Ergebnis-Foto unten | erfüllt |

## 4. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Deutsche Fachempfehlungen, Quelle sichtbar | Quellenzeile unter jedem Ergebnis und in der Liste | teilweise (Quelle allgemein, nicht je Aussage antippbar, kein Stand-Datum) |
| V2 | Gelb nennt die eine entscheidende Frage („Steht ‚aus Rohmilch‘ drauf?“) | Karte „Bitte selbst prüfen“ | erfüllt |
| V3 | Profil: Woche, Toxoplasmose-Status, Ernährung gehen in die Auswertung | Profil-Foto; Kontext im Rezept | teilweise (Schwangerschaftsdiabetes fehlt) |
| V4 | Koffein-Zähler über den Tag, Koffein aus dem Foto zählt mit | Start-Foto mit Balken, Schnell-Knöpfen | erfüllt |
| V5 | Einmalpreis „für die ganze Schwangerschaft“ | Bezahlseite | offen (Kern kann noch keine Einmalkäufe; Wochenabo dafür gestrichen) |

## 5. Vermeiden

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Pauschales „meiden“ ohne Grund, zu streng (Ingwer-Fehler) | Testfoto Ingwertee ist Grün; jede rote Zeile hat Grund | erfüllt im Rezept (ungeprüft mit Fotos); App zeigt „strenger eingestuft“, wenn ihre Wortliste greift |
| F2 | Grün bei unlesbarem Etikett | Testfoto halbes Etikett ist mindestens Gelb | teilweise (Regel in KI-Anweisung und `SafetyRules`: geringe Sicherheit nie Grün; ungeprüft) |
| F3 | Wochenabos, viele Preisstufen | Bezahlseite | erfüllt (nur Jahr und Monat) |
| F4 | Zusatzfunktionen stapeln (Tritte, Sprüche) | Reiter | erfüllt (nur Essen, Koffein, Folsäure/Jod) |
| F5 | Maschinelle Texte mit Sprachfehlern | Durchsicht DE und EN | teilweise (sorgfältig geschrieben, keine Zweitprüfung) |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **23,8** (25 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B2, 20 Punkte): **10,0** (4 von 8)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **30,7** (23 von 30)
- **Summe: 64,5.** Ziel Grundniveau 70, Einreichen ab 85.
- Offene Pflichtpunkte: P3 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A20, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Drei Seiten, dann sofort Kamera (`.straightToScan`), 3 Gratis-Prüfungen; unbrauchbare Fotos zählen nicht |
| A2 | offen | Kein Preis vor der Bezahlseite |
| A3 ⛔ | teilweise | Kern-Bezahlseite (Zeitleiste); Abbuchungstag als Datum ungeprüft |
| A4 ⛔ | teilweise | Kein Wochenabo mehr; Vorauswahl und Angebot nach „Nein“ liegen im Kern, ungeprüft |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern-Profil, Erklärung zum Kündigen ungeprüft |
| A7 | teilweise | Sicherheitsstufe hoch/mittel/gering im Ergebnis, Koffein als „etwa“; ungeprüft |
| A8 | erfüllt | Grund je Zutat und für das Gesamturteil |
| A9 | teilweise | Wird gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Kein Essen oder unscharf: eigene Seite mit Tipp, kostet nichts; ungeprüft |
| A11 | teilweise | „Ergänzen und neu prüfen“ führt zurück zur Kamera mit Beschreibungsfeld; Zutaten nicht direkt änderbar |
| A12 ⛔ | teilweise | „Im Zweifel strenger“, geringe Sicherheit nie Grün, Wortliste; Fallen-Fotos ungeprüft |
| A13 | teilweise | Quelle genannt, ohne Stand-Datum |
| A14 | erfüllt | „So wird es sicherer“ und „Bitte selbst prüfen“ mit konkreten Handlungen |
| A15 | teilweise | Verlauf, Folsäure-Serie mit täglicher Erinnerung; kein Vergleich über Zeit nötig/vorhanden |
| A16 | erfüllt | Lebensmittel-Liste, Koffein-Rechnung, Wochen-Rechnung, Regeln auf dem Gerät |
| A17 | teilweise | Ehrlicher Satz in der Begrüßung; kein Export |
| A21 ⛔ | offen | Kein Zustimmungs-Bildschirm (Kern); Datenschutzseite nennt den Dienst |
| A18 | erfüllt | Drei Seiten: Begrüßung, Woche, Ernährung; beide Antworten gehen in die Auswertung |
| A19 ⛔ | teilweise | Hell/dunkel, DE/EN vollständig; kein Rundgang |
| A20 ⛔ | teilweise | Eigene Zeile in `docs/VARIANTEN.md`, eigene Ansichten; Altersfreigabe und Store-Prüfung offen |

### Teil B (B2) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B2.1 Gelesenen Etikett-Text zeigen | erfüllt | Karte „Gelesener Text vom Etikett“ zum Vergleichen |
| B2.2 Ampel mit Grund, Gelb = „kommt darauf an“ | teilweise | Grund und „Bitte selbst prüfen“; Wortliste könnte zu streng sein (z. B. Tiramisu ohne Ei) |
| B2.3 Fehler melden, Fachquelle bei Rot | teilweise | Hebamme/Ärztin-Hinweis immer; „Ergänzen und neu prüfen“, aber kein Melden |
| B2.4 Einmalpreis für die Schwangerschaft | offen | Kern-Wunsch |

## 7. Nächste Runde: die wirksamsten Änderungen

1. Stufe 2: zehn Testfotos mit bekannter Antwort (Carbonara, Sushi, Brie-Etikett mit/ohne „Rohmilch“, Ingwertee,
   halbes Etikett, Speisekarte, Espresso, Tiramisu, Pizza Salami, kein Essen) gegen das Rezept laufen lassen.
2. Speisekarten-Ansicht: riskante Gerichte der Karte als eigene Liste mit „bestell lieber …“ (P3).
3. Schwangerschaftsdiabetes im Profil (V3), Stand-Datum der Empfehlungen in der Quellenzeile (A13, V1).
4. Kern: Einmalkauf, Zustimmung vor erstem Foto, Melden-Baustein (V5, B2.4, A21, B2.3).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 64,5 | Erste Messung nach Einbau von Sicherheitsstufe, Etikett-Text, Toxoplasmose-Profil, „Ergänzen und neu prüfen“, ehrlichem Datenschutz-Satz, ohne Wochenabo |
