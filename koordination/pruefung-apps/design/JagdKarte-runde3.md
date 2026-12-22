# JagdKarte – Gestaltungsprüfung Runde 3 (nur Bilder, docs/screenshots/JagdKarte-*.jpg)

## Noten
leicht/modern 8 · menschlich statt KI 7 · eigenständig 8 · Klarheit 7 · Handwerk 6

## Befunde
- 3-karte/-sitz: stark. Karte zuerst, Windkegel an den Sitzen sind eigenständig (besser lesbar als die Sitz-Pins bei onX Hunt/Waidly), ein Hauptknopf (+). Sitz-Blatt „Bachsitz · knapp“ + schwarzer Knopf sauber. Schwächen: zwei graue Runden-Symbole (Kirrung, Kamera) ohne Beschriftung; Kartenkacheln unten stoßen fast an „Rechtl. Informationen“ (Abstand ~4 pt).
- 4-plus: jedes Symbol im runden Kästchen (grau 40 pt) = KI-Standard; Untertitel ~11 pt grau, zu klein.
- 4-abschuss: Titel „Abschuss“ nicht mittig (x≈207 erwartet, steht bei ≈205 neben Pillen-„Abbrechen“ mit Schatten); ~55 pt tote Fläche über „Welches Wild?“; deaktivierter Knopf „Abschuss sichern“ liegt über der Zeile „Foto hinzufügen“ (Überlappung); grauer 3-Zeilen-Hilfstext.
- 5-strecke: „7“ in Ultraleicht neben fetten Zahlen 4/2/1 = zwei Schriftsysteme; ~45 pt Lücke Segment→Karte; Kalender-Knopf allein links, Teilen/Filter rechts; 4 Zeilen grauer Rechtstext (Bundesjagdgesetz) = Textwüste.
- 6-ansitz: Windrose klar und eigenständig. Gelber Außenring ohne Erklärung; „Stand 9:41“ bricht als Waise in Zeile 2; „Bester Sitz“ ~12 pt grau.
- 7-ich: Revier-Vorschau mit Creme-Fläche (#F5EFC8-artig) – verbotener Erdton; drei graue Fußnoten unter je einer Gruppe; Trennung „dei-nes“. 2-plan: gleiche Creme-Polygonfläche.
- Dunkel (9-*): sauber, Kontrast gut, weißer +-Knopf richtig gesetzt.
- Baukasten: 1-begruessung luftig, aber Fortschrittsbalken beginnt bei x≈75 statt am Rand; goldener Verlauf im Kartensymbol. 8-bezahlseite (fr): Name „VentoMap“ statt JagdKarte; Zeitleiste „Aujourd'hui“ vom unteren Blatt abgeschnitten.

## Aufgaben
JagdKarte-D13 · Abschuss (4-abschuss) · Überlappung, schiefer Titel, tote Fläche · Titel als Navigationstitel mittig 17 pt Semibold; „Abbrechen“ als reiner Text #1C1C1E ohne Pille/Schatten; Abstand Kopf→„Welches Wild?“ 16 pt; Inhalt-Unterkante = Knopfhöhe 52 + 16 pt; Knopfleiste fester Grund #F2F2F7 (dunkel #000000); deaktiviert #D1D1D6 / Text #8E8E93; Hilfstext auf 1 Zeile 13 pt „Ort und Zeit vom Sitz übernommen.“, Rest weg · Abnahme: Foto-Zeile vollständig sichtbar über dem Knopf, Titelmitte x=207±2, kein Schatten im Kopf.
JagdKarte-D14 · Strecke (5-strecke) · zwei Zahlstile, Lücke, Rechtstext · „7“ 44 pt Semibold #1C1C1E wie 4/2/1, „Stück“ 17 pt #8E8E93; Lücke Segment→Karte 16 pt; Kalender, Teilen, Filter in eine Gruppe rechts; Rechtstext ersetzt durch 1 Zeile 13 pt #8E8E93 „Jagdjahr 2026/27 · 1. April – 31. März“ über der Karte, Gesetzestext nach Ich → „Über die App“ · Abnahme: genau eine Zahl-Schriftstärke, kein grauer Absatz > 1 Zeile, Knöpfe nur rechts.
JagdKarte-D15 · Ansitz (6-ansitz, 9-ansitz-dunkel) · Ring ohne Bedeutung, Zeilenwaise · Gelben Ring entfernen, Außenring einfarbig #E5E5EA (dunkel #2C2C2E) 6 pt; Unterzeile Wind „3 Bft · Stand 9:41“ einzeilig, „von Hand“ als Tipp-Ziel 13 pt #007A4D hinter dem Wert; „Bester Sitz“ 15 pt Medium #3C3C43 · Abnahme: keine einzelne Uhrzeit in eigener Zeile, nur eine Akzentfarbe (Grün) in der Rose.
JagdKarte-D16 · Ich + Plan (7-ich, 2-plan) · Creme-Fläche, Fußnoten-Wüste · Revier-Polygon Füllung #E6F0E9 (dunkel #1E2B23), Rand #1C1C1E 2 pt, Vorschau-Grund #F2F4F3; Fußnoten „Gilt sofort …“ und „Sicherung als Textdatei …“ streichen, „Kündigen …“ einzeilig 13 pt ohne Silbentrennung; „Einrichtungen: 6“ → „6 Sitze & Einrichtungen“ · Abnahme: kein Gelb-/Beigeton als Fläche auf beiden Bildern, höchstens 1 Fußnote je Bildschirm, keine Trennstriche.
JagdKarte-D17 · Eintragen-Blatt (4-plus) + Karte (3-karte) · Symbole im runden Kästchen, unbeschriftete Runden · Kreise 40 pt weg, SF-Symbole 22 pt #1C1C1E frei, nur Abschuss-Symbol #B8860B; Untertitel 13 pt #6C6C70; auf der Karte Kirrung/Kamera als 28-pt-Pins mit 11-pt-Namen wie die Sitze; Kartenkacheln 12 pt höher (Abstand zu „Rechtl. Informationen“ ≥ 12 pt) · Abnahme: kein rundes Symbol-Kästchen im Blatt, jedes Kartensymbol beschriftet, Rechtshinweis frei lesbar.

## Umsetzung (22.12.)
D13–D17 umgesetzt (Commit nach 439e2d007). Abweichung D15: gelber Büchsenlicht-Bogen bleibt (von Runde 1, D5, verlangt), bekommt aber eine Erklärzeile. 1-begruessung/8-bezahlseite = Kern (gemeldet).
