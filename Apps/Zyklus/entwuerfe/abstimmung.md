# Design-Abstimmung Zyklusbuch (SOLL.md Nachträge 17:45 / 18:15 / 18:35)

| Runde | Wer | Stand | Ergebnis |
|---|---|---|---|
| 0 | App-Chat + Unter-Agent ohne Vorwissen | 14.12. abends | Platz 1: 2–2–2–2–2, Stil Taschenkalender (bewertung.md) |
| 1 | Astra blind (`frage-design-zyklus-1`, 31 Bilder, 20:11 UTC, cznay1 docs/qualitaet/gegenlesen/) | erledigt | Astra: Heute-2, Eintragen-2, Kalender-2, **Verlauf-4**, **Ich-3**; Stil-1 Rang 1 („Agentur“); Graustufen „klar andere App“; Flo-Nachzeichnung überall richtig erkannt |
| 2 | Stellungnahme App-Chat (14.12. ca. 22:20 Wien) | erledigt | Astras Gründe übernommen → **Einigung 2–2–2–4–3**, Stil Taschenkalender |

## Stellungnahme Runde 2 (App-Chat)
- Verlauf: Astra hat recht – „Regelmäßig.“ ist eine Schlussfolgerung aus wenigen Daten (Kriterium C). Neu-Bewertung App-Chat Verlauf-4 4,15 (A4 B4 C5 D4 E4 F4), Verlauf-2 3,90 (C3).
  Mittel aus drei Bewertern: Verlauf-4 4,07 · Verlauf-2 3,83 → Verlauf-4. Aus Verlauf-2 übernommen: Strichliste der Beschwerden (aufklappbar, mit Zeitraum und Bezugsgröße „x von 6 Zyklen“).
- Ich: Einstellungen dürfen vertraut sein. Neu-Bewertung App-Chat Ich-3 4,25, Ich-2 4,00. Mittel: Ich-3 4,22 · Ich-2 4,03 → Ich-3, im Taschenkalender-Stil (Linien, keine Symbole), damit E nicht sinkt.
- Einigung: beide nennen dieselben Varianten; kein Einwand „hoch“ bleibt offen, weil alle unten eingebaut werden. Keine Runde 3 nötig. Ergebnis gilt als vorab freigegeben (18:15 A).

## Einbau (Einwände Astra „hoch“ und „mittel“, verbindlich)
1. Vorausschau: „Periode voraussichtlich in 4 Tagen“, darunter „Beginn etwa 18.–20. Dezember“; Beginn-Spanne und Blutungsdauer getrennt; „Eisprung (geschätzt)“ überall am Begriff; Gemessenes und Vorausberechnetes auch ohne Farbe unterscheidbar (Form/Muster).
2. Eintragen: „nicht erfasst“ ≠ „nein“ (dreiwertig: leer / nein / ja); größere Felder, Scrollen erlaubt; Blutung zuerst, häufige Merkmale danach; Kinderwunsch-Felder nur bei Ziel „schwanger werden“.
3. Kalender: Monatswechsel mit Vor/Zurück + Wischen statt senkrechter Reiter; vollständige Legende; Tagesbereich unter dem Kalender (Datum, Zyklustag, Angaben, „Eintrag bearbeiten“).
4. Verlauf (Variante 4): oben „Ø 28 Tage · Spanne 27–30 · 6 abgeschlossene Zyklen“ (laufender Zyklus nicht im Schnitt); Tabelle mit Umbruch bei großer Schrift; Strichliste aufklappbar; Bericht mit Vorschau/Auswahl vor dem Export.
5. Ich (Variante 3): Datenschutz-Satz ehrlich („Kein Konto, keine Cloud: gespeichert auf diesem iPhone und in Ihrer eigenen Geräte-Sicherung“); „Sichern/Übertragen“ getrennt von „Alle Daten löschen“ (abgesichert); „Zyklus: 28 Tage“ / „Periode: 5 Tage“ getrennt, berechnet vs. selbst gesetzt unterscheidbar.
6. Heute: „1 Tipp“ und „Seite 24“ streichen; Schnellzugriff „Periode hat heute begonnen“ mit Rückgängig; Abkürzungen (ZT, LH) beim ersten Auftreten erklären; Zustände für 0, 1 und wenige Zyklen ehrlich.

## Design-Standard 23:25 (Entwürfe v3, hell) – Abstimmung
| Runde | Wer | Ergebnis |
|---|---|---|
| v3-0 | App-Chat + Blindtest-Unter-Agent (v3/blindtest.md) | leicht ja; „eher KI-Standard“ (fehlende Markenidee); Heute b und Verlauf b besser |
| v3-1 | Astra blind (`frage-design-zyklus-3`, 12 Bilder) | Platz 1: Heute a (81), Eintragen a (81), Kalender a (80), **Verlauf b** (82), Ich a (83); leicht ja / menschlich nein / Flo-ähnlich nein; Markenzeichen = **Zykluslineal** |
| v3-2 | Stellungnahme App-Chat | Übernommen: a–a–a–b–a (Heute a statt b: Zykluslineal ist laut Astra das stärkste eigene Element). Einigung. Nachbesserung v3.1 gegen den KI-Look (unten) – gilt als vorab freigegeben. |

### Einbau v3.1 (Astra H1–H9, M1–M6 + Blindtest)
- Zykluslineal als durchgehendes Markenzeichen (Heute, Kalender, Verlauf), exakt skaliert; weniger Karten (nur für zusammengehörige Bereiche), keine Kachel-Trios, kein dekoratives Mini-Diagramm, keine Erklärsätze über die Oberfläche.
- Vorausschau: Zeitraum zuerst („Beginn voraussichtlich 18.–20. Dez.“), „in etwa 4 Tagen“ kleiner; eine Datenquelle für Beginn, Dauer, Fenster; „Geschätztes fruchtbares Fenster: 2.–7. Dez.“, nie „vorbei“.
- Koralle nur für Flächen/Markierungen; Text schwarz/dunkelgrau; Links/Text in dunkler Koralle (≥ 4,5:1) oder Schwarz; Hauptknopf schwarz mit weißer Schrift.
- Eine Hauptaktion: tägliches Eintragen; „Periode hat begonnen“ nur kontextabhängig (um den erwarteten Beginn) hervorgehoben.
- Eintragen: sichtbares Abbrechen/Verwerfen; Statistik „in 4 von 6 Zyklen notiert“ (fehlend ≠ nein).
- Zustände für 0/1 Zyklus, Lücken, unregelmäßig; große Schrift/8 Sprachen mit Umbruch.

## Name (SOLL 19:40/19:50)
| Runde | Ergebnis |
|---|---|
| 1 | Claude: Calendula, Prevista, Ciclara · Astra: Ritmera, Kaleno, Orbinota |
| 2 | Astra blind über alle 6: **Calendula 20**, Kaleno 19, Ritmera 18 … · Claude Platz 1 Calendula → **Einigung: Calendula** |
Markenidee: Calendula (Ringelblume, lat. calendae = erster Tag des Monats) – warm, natürlich, ruhig; der eigene Rhythmus, ehrlich vorausgesagt. Bildwelt: Zykluslineal + Koralle.
Hürde: Marke (Klasse 9/44) vor Veröffentlichung prüfen (HUERDEN.md).
