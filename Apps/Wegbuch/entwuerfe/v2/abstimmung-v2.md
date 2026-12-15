# Abstimmung Design v2 (Claude + Astra), 15.12.2026

Quelle Astra: `docs/qualitaet/gegenlesen/frage-design-wegbuch-v2.md` (cznay1, 01:45 UTC, gpt-6.3-astra, 1,19 $).

## Ergebnis Runde 1
- Astra-Blindtest: alle drei Claude-Stile **durchgefallen** – S1 Gelbe Kappe (dünne Ziffern, Gelb als Aktionsfarbe = Regelverstoß),
  S2 Kobalt leicht (wirkt „KI-Standard“: schwarze Pille + graue Karte + Ring), S3 Mittelstreifen (zu nah an Driversnote, Blau-Weiß-Listen).
  Deckt sich mit unserem eigenen Blindtest (6/10, „hochwertig/menschlich“ nicht bestanden, `theme.md` Abschnitt 9).
- Astra-eigene Stile (HTML, nicht gerendert): **A1 Buchfalz 92**, A2 Messfeld 89, A3 Kehre 81, S3 77, S2 69, S1 67.
- **Claude-Bewertung (blind gegen dieselbe Formel):** A1 vorn – die Randspalte (Bezugsgröße links, Eintrag rechts) folgt aus dem
  Produktkern Tachokette, setzt das Straßenbuch-Symbol fort und hat ≥ 4/6 sichtbare und ≥ 3/6 Aufbau-Unterschiede zu Driversnote.
  Vorbehalt wie Astra: große Schrift/lange Übersetzungen → Randspalte muss bei Dynamic Type zu gestapelten Einträgen werden.
- **Gemeinsamer Platz 1: A1 Buchfalz** (vorab freigegeben, SOLL 18:15). Rückfall: A2 Messfeld. Keine Runde 2 nötig (beide gleiche Wahl).

## Umbau-Vorgaben (Astra 4.1/4.2, verbindlich)
1. Fahrten: eigenes SwiftUI-Shape „Doppelfalz“ (zwei feine parallele Kanten), Unterbrechung bei Lücke, kleiner gerundeter Kilometerpfosten an Anfang/Ende.
2. Eingang: Fristzeile auf die nächste fällige Fahrt („15. Dez.“ links, „Morgen“ rechts, darunter „1 Fahrt fällig · 4 insgesamt offen“); gelber Punkt nur dort.
3. Einordnen: Karte weiß, Linie #ECEDF0, Radius 20, Zweck in Kobalt, Begründung darunter; fehlender Partner als direkte Eingabe,
   **Hauptknopf deaktiviert, bis Pflichtangaben da sind** (heute bleibt er aktiv – ändern).
4. Plus + Ersteinrichtung: eine Kilometer-Komponente (46–48 pt Regular, tabellarische Ziffern, kleine Einheit, feine blaue Falz);
   kein Rollentacho (`KmRoll` ersetzen), kein nachgebautes Kennzeichenblech.
5. Alle: adaptive Randspalte (80 pt Start), native Schalter, SF Symbols feinlinig; aktiver Reiter Symbol + Kobalt; Plus nur getönt.
Werte: Grund #FFFFFF (dunkel #101116), Text #111318 / #626B79, Akzent #1F4FD8, Tönung #EAF0FD, Gelb #FFC72C nur Frist/offen mit Text,
Karten weiß Radius 16–20 Linie #ECEDF0 ohne Schatten, Rand 24 pt (knapp 16), Titel SF Pro 34 Semibold, Messwerte 44–48 Regular,
Hauptknopf schwarz 56 pt volle Breite Pille. Markenzeichen nur Buchfalz + Kilometer-Randspalte.
Astra-HTML der 7 A1-Bildschirme: Abschnitt „A1 – Buchfalz: sieben Bildschirme“ (Zeilen ~89–295 der Astra-Datei) → nach `entwuerfe/v2/astra/` rendern.
