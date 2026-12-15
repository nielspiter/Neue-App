# Abstimmung Claude ↔ Astra – Runde 1 (Claude-Seite)

Stand 15.12.2026. Grundlage: `astra-entwurf-1.md` (Astra, 3 Grundstile, 16 Varianten), per Skript zerlegt nach
`astra/html/<bildschirm>-<X|Y>.html` (16 Dateien, 3,4–4,3 KB) und `astra/stile.json` (Webkante, Leitstand, Atlasrand; Google-Fonts-Links ergänzt).
Gerendert mit `astra/render.js` (`node astra/render.js astra 0` = Webkante, `node astra/render.js claude 0` = unsere Zeitkarte)
nach `astra/bilder/<bildschirm>-<X|Y>-webkante.png` und `-zeitkarte.png`.

## 0. Bildprüfung (Fehler nur vermerkt, nicht repariert)

| Datei | Befund |
|---|---|
| `bericht-Y` in Zeitkarte | **abgeschnitten**: Inhalt 47 px zu hoch, Hauptknopf „Teilen-Menü öffnen“ nur als roter Streifen am unteren Rand sichtbar. In Webkante (schmale Barlow Condensed) passt es knapp – bricht also bei breiterer Schrift, größerer Schrift und längeren Sprachen. |
| `assistent-Y` (beide Stile) | nicht kaputt, aber „7 T · 50 %“ in Festbreitenschrift mit Sperrung liest sich holprig. |
| alle übrigen 30 Bilder | vollständig, nichts abgeschnitten, keine Brüche. Kleinste Schrift überall 13 px (unsere v2: heute-2 Stempel 12 px, foto-2 Ziffernmarken 11 px). |
| Technik | Astra nutzt `@scope` und `:where(html)`-Vorgaben statt Klassen-Präfix `b<n>-`. Funktioniert in Chromium, weicht aber vom Vertrag in `SPEC.md` ab (für den SwiftUI-Bau egal). Menüleiste auch auf Foto-Ergebnis und Bezahlseite (dort unüblich). |
| Inhalt | Abweichungen von `SPEC.md`: Tausch „21. Dez“ statt Sa 19.12.; Mitgabe „Sportbeutel, Hausschuhe“ statt Rucksack/Turnbeutel; Bundesland **NRW** statt Bayern (ich-X/Y); Bericht-Zeitraum 1.–15. statt 1.–31. Dez, Bereiche ohne Übergaben/Absprachen; Kinder ohne Medikament („keine Angabe“) und ohne „zuletzt geändert“; Foto ohne „wer bringt hin“; Rollen „Mutter/Onkel“ (nicht neutral – gilt auch für unsere kinder-2). |

## 1. Blinde Bewertung je Bildschirm

Kandidaten: unser bisheriger Platz 1 (`bilder/<b>-2-s1.png`, Zeitkarte) und Astras X und Y (`astra/bilder/<b>-<X|Y>-zeitkarte.png`, also gleicher Stil –
nur der Aufbau zählt). Gewichte A Hauptaufgabe 25 · B Lesbarkeit 20 · C Ehrlichkeit 15 · D vertrauter Ablauf 10 · E Eigenständigkeit 20 · F Baubarkeit/8 Sprachen/große
Schrift 10; Noten 1–5, Summe = gewichtetes Mittel × 20. Abstand = Aufbau-Punkte anders als der Marktführer (`bilder/<b>-1-s1.png`): a Hauptelement, b Anordnung,
c Diagrammart, d Lage/Form der Hauptknöpfe, e Gruppierung/Menge, f Aufteilung der Bildschirme (Pflicht ≥ 3). Look: „Agentur“ oder „KI-Standard“.

Gesamteindruck Astra: sauber, sehr gut lesbar, sachlich-redaktionell (große Schmalschrift-Titel, dicke Linie, Zeilen mit Wert rechts, breiter Knopf unten).
Stärke ist Ehrlichkeit und Rechen-Nachvollziehbarkeit. Schwäche: fast jeder Bildschirm folgt derselben Schablone (KI-Muster „jede Seite nach derselben Schablone“),
wenige zur Sache erfundene Anzeigen (Ausnahmen: Wechselkante, Saldo-Achse, Größen-Lineal).

### 1 heute
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Fahrkarte mit Kerben“ | 5 | 4 | 5 | 4 | 4 | 4 | **88** | 5/6 (gleich f) | Agentur |
| Astra X „Die Wechselkante“ | 4 | 5 | 4 | 4 | 4 | 4 | 84 | 5/6 (gleich f) | Agentur |
| Astra Y „Zwei Wochen am Stück“ | 4 | 4 | 4 | 4 | 3 | 4 | 76 | 5/6 (gleich f) | Agentur, eher Schablone |

**Platz 1: unser v2.** Alles Geforderte auf einem Blick (wer, bis wann, Übergabe mit Mitgabe, Leiste, Monatsanteil, 2 offene Punkte, Foto-Knopf).
X ist sehr klar, ersetzt aber „offene Punkte“ teils durch den Saldo und lässt den Monatsanteil weg. **Übernehmen aus X:** Uhrzeit 16:30 sehr groß in
Zahlenschrift (deckt sich mit Zweitprüfer-Wunsch), Zeile „Ich · 7 Tage / Jana · 7 Tage“ direkt unter der Leiste, Mitgabe-Zeile mit Rucksack-Strichsymbol.

### 2 assistent
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Liste mit Bändern“ | 5 | 4 | 4 | 5 | 4 | 4 | **87** | 4/6 (gleich a, f) | Agentur |
| Astra X „Rhythmen lesen“ | 4 | 4 | 4 | 5 | 4 | 5 | 84 | 4/6 (gleich a, f) | Agentur |
| Astra Y „Erst sehen, dann wählen“ | 3 | 4 | 5 | 4 | 5 | 4 | 82 | 5/6 (gleich f) | Agentur |

**Platz 1: unser v2.** v2 und X sind fast dieselbe Idee; v2 erklärt jedes Modell in einer Zeile und zeigt Tage als Kästchen (lesbarer als X' Balken).
Y erfüllt die Pflicht „Mini-Vorschau je Modell“ nicht (Knöpfe ohne Bild). **Übernehmen:** aus Y den ausgeschriebenen Satz zum gewählten Modell
(„Mo und Di bei mir, Mi und Do bei Jana, Wochenenden wechseln“) und „gezählt nach Übernachtungen“; aus X die sechste Vorlage 3-4-4-3 und den Startsatz „Ab 14. Dez. · Ich zuerst · 16:30“.

### 3 ausgaben
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Waage als Mitte“ | 5 | 4 | 4 | 4 | 5 | 4 | 89 | 5/6 (gleich f) | Agentur |
| Astra X „Die offene Rechnung“ | 5 | 5 | 4 | 4 | 4 | 5 | **91** | 5/6 (gleich f) | Agentur |
| Astra Y „Vom Anteil zum Saldo“ | 4 | 4 | 4 | 4 | 3 | 5 | 78 | 5/6 (gleich f) | eher KI-Standard (Balken + Liste) |

**Platz 1: Astra X (knapp).** Der Saldo setzt sich sichtbar aus den offenen Anteilen zusammen (29,95 + 13,20 = 43,15 €), „Nicht im Saldo“ ist eigene Gruppe,
zwei klare Knöpfe Belegfoto/Von Hand. v2 vermischt unter dem Saldo Euro und Betreuungstage (Astras berechtigter Einwand). **Übernehmen aus v2:**
Waage als Saldo-Bild statt der Achse (Markenzeichen, nur Euro), Aufteilungs-Etiketten je Posten (50/50, 0/100, 60/40), Status-Stempel, Grund „Beleg fehlt“
(fehlt bei X), Rechenzeile „86,30 € ÷ 2 = 43,15 €“.

### 4 foto
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Brief mit Markierungen“ | 5 | 4 | 4 | 5 | 5 | 4 | **91** | 6/6 | Agentur |
| Astra X „Drei Vorschläge“ | 4 | 5 | 5 | 5 | 3 | 5 | 87 | 5/6 (gleich d) | Agentur, nüchtern |
| Astra Y „Die Prüfstelle“ | 4 | 5 | 5 | 4 | 4 | 4 | 87 | 6/6 | Agentur |

**Platz 1: unser v2.** Nur v2 zeigt die Fundstellen im Brief und „wer geht hin“ (Pflicht, fehlt bei X und Y). Schwächen von v2: unsicherer Termin ist vorab
angehakt, Knopf „3 Termine übernehmen“, Marken 11 px. **Übernehmen aus Y:** unsicheren Termin als eigene Frage oben („Stimmt die Uhrzeit mit dem Brief überein?“ –
Zeit ändern / Bestätigen), Knopftext zählt mit („Nur diese 2 übernehmen“), Satz „Ohne Bestätigung wird der Elternabend nicht eingetragen“; aus X: „Nichts ist bisher
eingetragen“ und Datum mit Jahr (2027).

### 5 kinder
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Notfall-Ausweis“ | 5 | 5 | 4 | 4 | 5 | 4 | **93** | 5/6 (gleich f) | Agentur |
| Astra X „Was man sofort wissen muss“ | 4 | 5 | 4 | 5 | 3 | 5 | 84 | 5/6 (gleich f) | Agentur, Schablone |
| Astra Y „Das persönliche Register“ | 4 | 5 | 4 | 4 | 4 | 4 | 84 | 5/6 (gleich f) | Agentur |

**Platz 1: unser v2.** Allergie, Medikament, Ärztin und Notrufnummern mit Anruf-Knopf auf einen Blick, „geändert 2. Dez · von dir“ vorhanden (fehlt bei X/Y).
**Übernehmen:** aus X die Unterscheidung „keine Angabe“ ≠ „keine Medikamente“; aus Y die Register-Randmarken (MEDIZIN · ALLTAG · ANZIEHEN · NOTFALL) und das Größen-Lineal
(bestätigt unsere Übernahme aus v3). Bei allen: neutrale Rollen statt „Mutter“.

### 6 bericht
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Seite zuerst“ | 5 | 4 | 4 | 4 | 5 | 4 | **89** | 5/6 (gleich f) | Agentur |
| Astra X „Erst die Vorschau“ | 4 | 4 | 5 | 5 | 3 | 5 | 83 | 4/6 (gleich d, f) | Agentur, Schablone |
| Astra Y „Inhalt und Ausgabe“ | 3 | 4 | 5 | 4 | 4 | 2 | 74 | 4/6 (gleich d, f) | Agentur – **abgeschnitten** |

**Platz 1: unser v2.** Echte Seitenvorschau mit Pendel-Band, Übergaben und Prüfsumme; alle vier Bereiche; PDF + .ics gleichrangig. X/Y fehlen Übergaben/Absprachen.
**Übernehmen:** Astras ehrliche Prüfsummen-Sprache („SHA-256 · zeigt nur, ob die Datei verändert wurde“, kein Beweis für Richtigkeit); aus Y die Format-Zeile
„Text – kurze Zusammenfassung zum Weitergeben“ als dritte Ausgabe; aus X „Seite 1 von 2“ in der Vorschau.

### 7 ich
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 (Zeitkarte als Ausweis) | 5 | 4 | 5 | 4 | 4 | 3 | **86** | 5/6 (gleich f) | Agentur |
| Astra X „Mein Gerät“ | 4 | 4 | 5 | 5 | 2 | 5 | 79 | 3/6 (gleich b, d, f) | **KI-Standard** (iOS-Einstellungsliste, Symbol im Kasten) |
| Astra Y „Der persönliche Schlüssel“ | 4 | 4 | 5 | 4 | 4 | 4 | 83 | 4/6 (gleich b, f) | Agentur |

**Platz 1: unser v2.** Sprachen ausgeschrieben (X/Y nur Kürzel DE/EN/PL – für viele Eltern unverständlich), Bundesland stimmt, Hinweis trennt bereits lokale Daten und
kurze Foto-Auswertung. **Übernehmen:** aus X die Zeilen „Kein Konto · kein automatischer Abgleich“ und „Foto-Auswertung: Einwilligung“; aus Y den dunklen
Face-ID-Block mit Schlüssel als stärkeres Bild für die App-Sperre (statt des Kippschalters).

### 8 bezahl
| Kandidat | A | B | C | D | E | F | Summe | Abstand | Look |
|---|---|---|---|---|---|---|---|---|---|
| unser v2 „Gratis und Plus nebeneinander“ | 5 | 4 | 4 | 4 | 5 | 4 | 89 | 5/6 (gleich f) | Agentur |
| Astra X „Ein Plus, zwei Laufzeiten“ | 5 | 5 | 5 | 5 | 3 | 5 | **92** | 4/6 (gleich b, f) | Agentur, eher üblich |
| Astra Y „Der Moment, in dem Plus hilft“ | 4 | 4 | 5 | 3 | 5 | 4 | 85 | 5/6 (gleich f) | Agentur |

**Platz 1: Astra X (knapp).** Sehr klar und am ehrlichsten: „Automatische jährliche Verlängerung bis zur Kündigung“, Wiederherstellen/Datenschutz/AGB, gewählte Laufzeit
als Häkchen-Zeile. **Übernehmen aus v2:** Gratis-Spalte mit gleichem Gewicht wie Plus (unser Eigenständigkeits-Merkmal), Foto-Grenze „bis 100 Fotos/Monat“, Monatspreis
im Jahrespreis („2,50 €/Monat“), „Nicht jetzt ✕“ oben; aus v4 die Testwochen-Leiste mit Erinnerung; Menüleiste weglassen. Y als Bezahlseite im Zusammenhang
(nach Tippen auf Foto-Funktion) testen – deckt sich mit Astra.

### Übersicht Platz 1 (Claude-Seite)
| Bildschirm | Platz 1 | Summe (v2 / X / Y) | Astras Empfehlung | gleich? |
|---|---|---|---|---|
| heute | unser v2 | 88 / 84 / 76 | X | nein (unter Astras: X wie Astra) |
| assistent | unser v2 | 87 / 84 / 82 | X | nein (unter Astras: X wie Astra) |
| ausgaben | **Astra X** | 89 / 91 / 78 | X | ja |
| foto | unser v2 | 91 / 87 / 87 | Y | nein (unter Astras: Gleichstand X/Y) |
| kinder | unser v2 | 93 / 84 / 84 | X | nein (unter Astras: Gleichstand) |
| bericht | unser v2 | 89 / 83 / 74 | X | nein (unter Astras: X wie Astra) |
| ich | unser v2 | 86 / 79 / 83 | X | nein (unter Astras: **Y** statt X) |
| bezahl | **Astra X** | 89 / 92 / 85 | X | ja |

Hinweis: Astra kannte unsere Entwürfe nicht (verglich nur mit den Marktführer-Bildern); die Abweichungen sind daher vor allem „v2 war nicht im Feld“.

## 2. Grundstile (alle 8 gemeinsam)

Probe: unser heute-2 in allen 8 Stilen gerendert und Astras heute-X in ihren 3 Stilen. Kontraste nach WCAG (gerechnet, nicht geschätzt):

| Stil | Text/Grund | Nebentext | Farbe A/Grund | Farbe B/Grund | Schrift auf A | Helligkeit A:B | A:B bei Grünschwäche |
|---|---|---|---|---|---|---|---|
| Zeitkarte (Claude) | 15,8 | 5,9 | **3,0** | 6,5 | **3,5** | 2,13 | 2,71 |
| Schlüsselbrett (Claude) | 15,0 | 7,4 | 8,9 | 8,5 | 8,9 | 1,04 | 1,15 |
| Magnettafel (Claude) | 16,9 | 6,5 | **2,6** | 5,3 | **2,6** | 2,04 | 2,43 |
| Wendejacke (Claude) | 16,3 | 7,3 | 4,1 | **1,9** | 4,9 | 2,15 | 1,92 |
| Briefbogen (Claude) | 14,9 | 6,0 | 7,4 | 4,5 | 7,6 | 1,65 | 1,46 |
| Webkante (Astra) | 14,3 | 6,3 | 6,7 | 6,6 | 7,1 | **1,01** | 1,21 |
| Leitstand (Astra) | 16,4 | 9,5 | 10,2 | 11,6 | 10,4 | 1,14 | 1,29 |
| Atlasrand (Astra) | 14,2 | 6,2 | 13,2 | 5,4 | 14,2 | 2,45 | 2,30 |

Bewertung 1–5 je Merkmal (gleich gewichtet, max. 30):

| Platz | Stil | Passung | Lesbarkeit | Eigenständig | kein KI-Look | App Store | Baubarkeit | Summe | Begründung |
|---|---|---|---|---|---|---|---|---|---|
| **1** | **Zeitkarte** (Claude) | 5 | 3 | 5 | 5 | 5 | 4 | **27** | Fahrkarte/Kerbe = „ruhiger Takt“, zwei gleich starke Farben, sofort wiedererkennbar. Pflicht: Koralle für Text und weiße Schrift darauf abdunkeln (heute 3,0 bzw. 3,5); Alata ist breit (bericht-Y lief über). |
| 2 | Webkante (Astra) | 5 | 4 | 3 | 4 | 3 | 5 | 24 | „Zwei Fäden, ein Verlauf“ passt genau, beste Textkontraste, Schmalschrift spart Platz für 8 Sprachen. Aber Petrol und Karmin gleich hell (1,01) → Graustufen-Probe fällt durch; Petrol/Karmin + Barlow wirkt wie Behörde/Bank, auf kleinen Store-Bildern blass. |
| 3 | Schlüsselbrett (Claude) | 4 | 4 | 4 | 3 | 4 | 4 | 23 | guter Dunkelstil; Gold auf Schwarz ist häufiges „Premium“-Muster; A und B gleich hell. |
| 4 | Atlasrand (Astra) | 3 | 5 | 3 | 4 | 2 | 5 | 22 | sehr gut lesbar; aber Zuhause A = Graphit = Textfarbe → „bei mir“ ist keine Farbe mehr, B wirkt wie die Ausnahme: nicht gleichwertig, also nicht neutral. |
| 5 | Briefbogen (Claude) | 4 | 4 | 3 | 4 | 2 | 5 | 22 | ruhig und sachlich, im Store kaum sichtbar. |
| 6 | Magnettafel (Claude) | 3 | 3 | 4 | 4 | 4 | 4 | 22 | zu kindlich für einen Eltern-Fahrplan; Orange-Kontrast 2,6. |
| 7 | Wendejacke (Claude) | 4 | 2 | 5 | 5 | 4 | 2 | 22 | stark eigen, aber Senf auf Grau 1,9 und Rubik Mono One in Großbuchstaben schwer lesbar und für 8 Sprachen zu breit. |
| 8 | Leitstand (Astra) | 2 | 4 | 3 | 2 | 3 | 4 | 18 | Cyan/Gelb auf Schwarz = typischer Technik-/KI-Dashboard-Look; zu kalt für Familienalltag (Astra sieht es selbst nur als Dunkelmodus-Basis). |

**Stil-Platz 1: Zeitkarte**, mit zwei Übernahmen aus Webkante: schmalere Überschriftenschrift prüfen (Platz für Übersetzungen) und dunklere Akzentfarbe für Text.
Astras Empfehlung (Webkante Platz 1) weicht ab.

## 3. Fragen / Erwiderung an Astra für Runde 2

1. **Du kanntest unsere Entwürfe nicht.** Bitte bewerte je Bildschirm unser v2 (`bilder/<b>-2-s1.png`) gegen deine X/Y (`astra/bilder/<b>-<X|Y>-zeitkarte.png`).
   Wir liegen bei heute, assistent, foto, kinder, bericht, ich mit v2 vorn; bei ausgaben und bezahl mit deinem X. Wo widersprichst du?
2. **foto:** Du empfiehlst Y. Wir nehmen v2 (Brief mit Markierungen) und bauen deine „Prüfstelle“ als Frage oben ein. Einverstanden? X und Y fehlt „wer bringt hin“ (Pflicht).
3. **ich:** Warum X statt Y? X ist für uns eine übliche iOS-Einstellungsliste (Abstand nur 3/6). Und: Sprachen als Kürzel (DE/EN/PL) statt ausgeschrieben – für Eltern verständlich?
4. **ausgaben:** Wir übernehmen deine Rechnung (X), möchten die Achse aber durch unsere Waage ersetzen – nur in Euro, ohne Tage. Siehst du darin dasselbe Problem wie bei Tage+Euro?
5. **bezahl:** Wir übernehmen X, ergänzen aber die gleichgewichtige Gratis-Spalte aus v2. Schwächt das die Klarheit?
6. **Stil:** Webkante hat A und B gleich hell (1,01) – ohne Farbe nicht unterscheidbar; Zeitkarte schwach im Text-Kontrast der Koralle (3,0). Würdest du Zeitkarte mit abgedunkelter
   Koralle (≥ 4,5) und einer schmaleren Überschriftenschrift Webkante vorziehen? Oder Webkante mit hellerem Petrol / dunklerem Karmin?
7. **Deine vier Korrekturen nehmen wir an:** (a) „Alles bleibt auf diesem iPhone“ nur mit Zusatz zur kurzen Foto-Auswertung (steht in v2 schon so), (b) 3-4-4-3 als sechste Vorlage,
   (c) Tage und Euro getrennt anzeigen, (d) Prüfsumme nur als „Datei unverändert“, nicht als Beweis. Bitte bestätigen, dass damit nichts offen ist.
8. **Daten-Abweichungen in deinen Entwürfen** (nur zur Info, keine Wertung): Tausch 21.12. statt 19.12., NRW statt Bayern, Bericht 1.–15. statt 1.–31. Dez und ohne Übergaben/Absprachen,
   Medikament und „zuletzt geändert“ fehlen, Rollen „Mutter/Onkel“, Menüleiste auf Foto-Ergebnis und Bezahlseite, bericht-Y läuft bei breiterer Schrift über (47 px).
