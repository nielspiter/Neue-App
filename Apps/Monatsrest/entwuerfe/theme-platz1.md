# Monatsrest – Bauvorlage Platz 1 (SwiftUI)

Stand 14.12.2026 · Grundstil **Überweisungsträger** (Empfehlung) · Quelle der Werte: `entwuerfe.json` → `stile[0].vars`.
Alle Werte zentral in einem `MonatsrestTheme` halten (Farben, Schriften, Radius, Linien), damit die vier anderen Stile ohne Umbau tauschbar bleiben.

## 1. Farben (Hex)

| Token | Hex | Einsatz |
|---|---|---|
| bg | `#FFFFFF` | Papier, Bildschirmgrund, Menüleiste |
| card | `#FFF3EC` | Bon-Papier, Formularfeld-Fläche |
| ink | `#161514` | Text, Zahlen, „über Plan“ im Tagesstreifen, Heute-Rahmen |
| sub | `#6A625D` | Nebentext, Feldnamen |
| line | `#E0521F` | Formularlinien, Kästchen-Rahmen, Trennlinie über der Menüleiste |
| hair | `#F3C2AC` | feine Trennlinien, leere Kästchen, Schraffur der Zukunft |
| ac | `#E0521F` | Hauptknopf (Bon fotografieren, Stimmt, ＋), Tagesstreifen „im Plan“, Topf-Füllung |
| onac | `#FFFFFF` | Schrift auf ac |
| ac2 | `#161514` | zweite Topf-Farbe im Bon-Streifen (z. B. Haushalt) |
| warn | `#161514` | Stempel „knapp“, „bitte prüfen“, Kündigungsfrist (schwarz wie ein Stempel, nicht rot) |
| ok | `#1F7A4D` | „✓ sicher“ beim Bon |
| tint | `#FFF3EC` | Hintergrund der Tagessäulen, Hinweis-Kästen, gewählte Zeile |

Kontrast: ink auf bg 18:1; Weiß auf ac 3,9:1 (nur fette Knopfschrift ≥ 17 pt); Text nie in ac auf Weiß.

## 2. Schriften (Google Fonts, als Datei in die App)

| Stufe | Familie | Schnitt | Einsatz |
|---|---|---|---|
| Groß-Zahl | **Geologica** | 800 | Monatsrest 70 pt, Tageszahlen in Buchungen 28 pt, „Danach pro Tag“ 26 pt (`--font-big`) |
| Titel | **Geologica** | 800, Laufweite −1 % | Bildschirmtitel 24–26 pt, Abschnittstitel 15 pt |
| Text | **Reddit Sans** | 400/600/700 | Grundtext 15 pt, Nebentext 12,5–13 pt |
| Beträge | **Reddit Mono** | 500/600/700, Ziffern gleich breit | alle Beträge, Ziffern-Kästchen, Datumsspalten |
| Feldname | Reddit Sans | 600, 10,5 pt, Großbuchstaben, Laufweite +10 % | „MONATSREST“, „TAGESSTREIFEN“, „BETRAG IN EURO“ |

Dynamic Type: alle Größen relativ (`.custom(_, size:, relativeTo:)`); Groß-Zahl bei XXL auf `minimumScaleFactor(0.6)`.

## 3. Formen

- Ecken **0 pt** überall (Formular). Einzige Ausnahme: Topf-Glas oben 12 pt Schulter (`radius + 12`).
- Linien: Rahmen 1,5 pt in `line`; Trennlinien 1 pt in `hair`; Tagesplan-Linie 1 pt gestrichelt in `ink`.
- Keine Schatten, keine Verläufe, keine Karten. Gliederung nur über Linien, Feldnamen und Abstand.
- Ziffern-Kästchen: 30×42 pt (Start), 40×54 pt (Tippen), Rahmen 1,5 pt `line`, leeres Kästchen in `hair`.
- Stempel: Großbuchstaben 10,5 pt auf `warn`, Schrift `bg`, Innenabstand 2×6 pt.
- Symbole: eigene Linien-Symbole 1,8 pt, eckige Enden (Monat = Säulen, Buchungen = Zeilen, Töpfe = Glas, Fix = Kalender mit Haken).
- Menüleiste: 5 Plätze Monat · Buchungen · ＋ · Töpfe · Fix; aktiv = 3-pt-Strich oben in `ac` + fette Schrift; ＋ als Rechteck 54×40 pt in `ac`.

## 4. Aufbau Platz 1 je Bildschirm (von oben nach unten)

**Monat (Start, Variante 2 „Monatsrest + Tagesstreifen“)**
1. Kopf: „Dezember“ (Titel) + „Tag 14 von 31 · Monat ab 1.“; rechts Profil-Knopf 40×40 mit Rahmen.
2. Feldname „MONATSREST“, darunter Groß-Zahl „836,92 €“.
3. Zeile „pro Tag noch“ + Ziffern-Kästchen „46,50“ + „€“ + „für 18 Tage“.
4. Rechenzeile klein in Mono: „2.340,00 € rein − 971,18 € fix − 531,90 € ausgegeben“.
5. **Tagesstreifen**: 31 Säulen (10 pt breit, 1,5 pt Abstand, 76 pt hoch), Füllung = Tagesausgabe / Tagesplan (Planlinie gestrichelt in halber Höhe),
   im Plan `ac`, über Plan `ink`, heute mit 2-pt-Rahmen, Zukunft schraffiert mit Strich auf Höhe „pro Tag noch“; Achse 1 · 7 · 14 · 21 · 28 · 31.
6. „FIX KOMMT NOCH“: drei Spalten mit linker Linie (Tag groß, Name, Betrag).
7. „HEUTE“: letzte Buchungen (Name · Topf · Quelle · Betrag), darunter Stempel „KNAPP“ für den knappsten Topf.
8. Unten über der Menüleiste: breiter Knopf „Bon fotografieren“ (`ac`) + „Tippen“ (Rahmen).

**Ausgabe tippen (Variante 2 „Betrag in Kästchen, Topf speichert“)** – Vollbild ohne Menüleiste
1. ✕ links, Umschalter „Ausgabe | Einnahme“ (Unterstrich), rechts „heute ▾“.
2. „BETRAG IN EURO“ + Ziffern-Kästchen (leere Kästchen blass) + „€“.
3. „Wofür?“ (optional, unterstrichen) links, rechts „danach pro Tag 46,14 €“.
4. „TOPF ANTIPPEN = GESPEICHERT“: Liste der Töpfe in einem Rahmen, zuletzt/passend oben (getönt, „passt zu …“), je Zeile „noch … €“ + Pfeil.
5. Unten eigene Zifferntastatur 3×4 mit Haarlinien, Komma und Löschen.

**Bon gelesen (Variante 2 „Bon neben Ergebnis + Bon-Streifen“)** – Vollbild
1. ✕, Titel „Bon gelesen“, „Foto 1/1“; Satz „Schätzung der KI – gebucht wird erst mit „Stimmt““.
2. Links Bon-Abbild (150 pt, Zackenrand, Geschäft und Summe umrandet), rechts Felder Summe/Geschäft/Datum/Topf mit „✓ SICHER“ oder Stempel „BITTE PRÜFEN“.
3. **Bon-Streifen**: Balken aus Posten (Breite = Betrag), Farbe je Topf, Legende mit Summen.
4. Hinweis-Kasten „Spülmittel passt eher zu Haushalt. Aufteilen?“.
5. Linie, „Danach pro Tag noch 46,50 €“.
6. Unten: „Das Foto bleibt nur auf diesem iPhone.“, Knöpfe „Ändern“ (Rahmen, 120 pt) + „✓ Stimmt“ (`ac`, breit).

**Buchungen (Variante 2 „Tagesblöcke mit Tagesbalken“)**
1. Titel „Buchungen“ + rechts „Dezember · 531,90 €“.
2. Suchzeile als unterstrichenes Feld „Geschäft, Topf oder Betrag“.
3. Filter als Wörter „Alle · Bon · Getippt · Topf ▾“ (aktiv unterstrichen).
4. Je Tag ein Block: links Tageszahl groß + Wochentag; rechts Einträge (Name, Topf, Marke „BON“ gerahmt oder „getippt“, Betrag);
   darunter Tagesbalken gegen Tagesplan (Strich = Plan) und „Tag 18,40 €“. Blöcke durch 1,5-pt-Linie getrennt.

**Töpfe (Variante 2 „Topf-Füllstand nebeneinander“)**
1. Titel „Töpfe“ + „820,00 € verteilt“; Satz „Füllstand = was noch im Topf ist · 548,82 € noch frei“.
2. Fünf Gläser nebeneinander: Deckel (ink), Hals, Glas 64×142 pt mit Füllung von unten (= Rest), Etikett mit Restbetrag; darunter Name und „von … €“; unter 25 % in `warn`.
3. Tabelle „Topf · noch je Tag · Vormonat“ (Vormonat hervorgehoben, wenn überschritten).
4. Rahmen-Knopf „＋ Topf anlegen“.

**Fix (Variante 2 „Fixkosten-Kalender“)**
1. Titel „Fix“ + rechts „971,18 € / Monat“; „schon vom Monatsrest abgezogen“.
2. **Fixkosten-Kalender** Mo–So, Dezember: Tage mit Abbuchung zeigen Summe; bezahlt = Rahmen + durchgestrichen, kommt noch = `ac`-Fläche, heute 2-pt-Rahmen.
3. „KOMMT NOCH · 91,99 €“: Zeilen Tag · Name · Hinweis (Kündigungsfrist fett) · Betrag.
4. „BEZAHLT · 872,99 €“: Zeilen durchgestrichen, Zusatzzeile für Zurückgelegtes (Haftpflicht).
5. Knopf „＋ Fixkosten“ + Vorschläge als gerahmte Wörter (Versicherung, Verein, Sparplan).

**Profil (Variante 2 „Formularblatt“)** – geöffnet über den Knopf oben rechts auf „Monat“
1. Zurück, Titel „Profil“.
2. Abschnitt „Mein Monat“: „Monat beginnt am“ in Ziffern-Kästchen „01“ (z. B. Gehaltstag), Geld im Monat, Währung · Sprache.
3. Abschnitt „Meine Daten“: Schloss + „Alles bleibt auf diesem iPhone. Kein Konto, keine Bank, keine Anmeldung.“; zwei Rahmen-Knöpfe „Export CSV“ und „Sicherung“; Face-ID-Schalter (eckig).
4. Abschnitt „Abo“: Gratis-Umfang und Voll-Preis ausgeschrieben (7 Tage gratis, 29,99 €/Jahr oder 3,99 €/Monat, Kündigung in den iPhone-Einstellungen).
5. Zeilen „Hilfe“ und „Datenschutz · keine Finanzberatung“.
