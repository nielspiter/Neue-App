# Funktionsvergleich: Verkaufsklar (Gegenstand fotografieren, fertiges Inserat)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.

## Das Wichtigste

1. **Es gibt inzwischen fünf deutschsprachige Inserat-Apps** (VintSnap, Vendly, Listed AI, FlipFast, PreLoved AI).
   Alle sind klein (3 bis 41 Bewertungen im deutschen Store), aber VintSnap und Vendly sind durchdacht und haben
   mehrere Ideen, die uns fehlen. „Deutsch und sachlich“ allein reicht nicht mehr.
2. **Direktes Einstellen auf den Plattformen ist die Funktion, die überall scheitert.** Bei SellRaze, Vendoo, SellOut,
   Offload und Listed AI handeln die schlechtesten Bewertungen fast nur davon (Fehler, leere Anzeigen, zerstörte
   eBay-Einstellungen, nur USA). Unser Weg „kopieren und selbst einstellen“ ist der verlässlichere. Er muss dafür der
   bequemste sein: Feld für Feld einfügen wie bei VintSnap.
3. **Fotos sind das zweite große Thema neben dem Text.** Fast jede App verbessert Fotos. Erzeugte Model-Bilder werden
   beklagt (verändern das Teil). Den Hintergrund freistellen kann das iPhone selbst, kostenlos und ohne Server.
4. **Nach dem Einstellen kümmert sich fast niemand.** Vendly und VintSnap erinnern an Preissenkungen; wir haben
   fertige Antworten an Käufer, die sonst keiner zeigt. Das ist unser Platz: vom Foto bis zum Verkauf begleiten.
5. **Preis-Ärger:** Wochenabos (Offload 7,99 bis 9,99 €), viele Stufen, Abo nach 3 Tagen. VintSnap verkauft Guthaben
   ohne Abo, Vendly ein Einmal-Paket für 4,99 €, FlipFast einen Einmalkauf für 7,99 €.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| SR | SellRaze | 4,8 / 44.971 | 4,7 / 242 | 3,0 / 2,2 | ja | 8,99 bis 39,99 € im Monat, 44,99 bis 99,99 € im Jahr; Einstellen nur mit Abo | 18.11.2026 |
| VD | Vendoo | 4,5 / 2.949 | nicht im deutschen Store | 2,7 | nein | Abo (im Store nicht aufgeführt) | 26.11.2026 |
| EP | eProfit (eBay) | 4,8 / 2.950 | 4,6 / 19 | 3,6 | nur Store-Text | „Business“ 22,99 € im Monat, 129,99 € im Jahr | 10.10.2026 |
| HE | Hero: AI Reseller Listing | 4,7 / 2.071 | keine | 3,7 | nein | 10 bis 99,99 € in mehreren Stufen, dazu Guthaben; 5 Scans und 1 Inserat im Monat gratis | 22.11.2026 |
| OF | Offload AI | 4,5 / 394 | keine | 3,1 | nein | Woche 7,99 bis 9,99 €, Monat 8,99 bis 22,99 €, Jahr 39,99 bis 69,99 € | 24.11.2026 |
| SO | SellOut | 4,7 / 157 | nicht im deutschen Store | 4,4 | nein | Abo | 18.04.2026 |
| LA | Listed AI - Anzeigen Ersteller | 3,8 / 9 | 4,6 / 41 | 2,0 / 1,5 (nur 3) | ja | Pro-Abo; gratis mit Werbung | 04.11.2026 |
| FF | FlipFast: Anzeigen mit KI | 4,9 / 15 | 4,9 / 27 | keine | ja | Pro 7,99 € (Einmalkauf laut Store-Liste); gratis mit Werbung | 11.11.2026 |
| VT | Vintly: Kleidung verkaufen | 5,0 / 1 | 5,0 / 14 | 5,0 (nur 3) | nur Store-Text | Abo und Guthaben-Pakete | 20.10.2026 |
| VY | Vendly: Second Hand verkaufen | 5,0 / 5 | 5,0 / 7 | keine | ja | gratis 3 Inserate im Monat; Paket 4,99 € einmalig; Pro 9,99 €, Unbegrenzt 24,99 € im Monat | 21.10.2026 |
| PL | PreLoved AI: Vinted Listings | keine | 4,2 / 5 | 3,0 (nur 2) | ja | 1 Inserat im Monat gratis; vier Abo-Stufen (20 bis 1.000 Inserate) | 17.10.2026 |
| VS | VintSnap: Verkaufen auf Vinted | 4,3 / 27 | 5,0 / 3 | keine | ja | nur Guthaben: 2,99 / 7,99 / 14,99 €, kein Abo | 18.11.2026 |

Dazu die Plattformen selbst (R1): eBay schreibt Inserate mit KI (im deutschen eBay-Forum als floskelhaft und teils
falsch beklagt), Kleinanzeigen erstellt aus einem Foto Titel, Kategorie und Beschreibung und hat am 17.11.2026 einen
Wert-„Scanner“ angekündigt. Beides ist kostenlos, gilt aber nur für die jeweilige Plattform.

## Funktionen

★ = Muss-Funktion. „Wir heute“ nach `Apps/Verkaufsklar/SOLL.md` (Stand vor der Umsetzungsrunde).

### Aufnahme und Fotos

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Mehrere Fotos je Gegenstand | VS 3 (S: bis 3), LA 2 (S: 2 bis 4), OF 2, SR 2 | VintSnap | ja, bis 4 | haben wir |
| 2 ★ | Geführte Aufnahme: Vorderseite, Rückseite, Etikett, mit Prüfung auf unscharf und dunkel | VS 3 (S) | VintSnap | teilweise (Foto-Check nennt fehlende Fotos; Prüfung unscharf/dunkel seit Kern-Runde 1) | **übernehmen:** Ansage je Aufnahme nach Art des Gegenstands (Kleidung: Etikett; Technik: Typenschild; Möbel: Maße) |
| 3 | Mehrere Gegenstände in einem Rutsch | LA 3 (S: bis 15 Inserate gleichzeitig), PL 3 (S: alle Fotos auf einmal, App gruppiert sie zu Artikeln), VS 2 (S: Stapelmodus), FF 2 (nur Pro) | PreLoved AI: Fotos hineinwerfen, App sortiert | nein | **übernehmen** für die Ausmist-Aktion: Fotos aus der Mediathek wählen, die App bildet die Gruppen, der Nutzer bestätigt |
| 4 | Hintergrund freistellen, Licht verbessern | FF 3 (S: Vorher-Nachher-Schieber), LA 2 (S), SO 2 (S: viele auf einmal), VS 2 (S, F: fünf Looks, als „KI-Studio“ gekennzeichnet, echtes Foto bleibt vorn) | FlipFast für den Vergleich, VintSnap für die Ehrlichkeit | nein | **besser machen:** Freistellen und Aufhellen auf dem iPhone selbst (kostenlos, kein Server), mit Vorher-Nachher. Nichts erzeugen |
| 5 | Erzeugte Bilder am Model oder an der Puppe | PL 1 (B: „verändert die Kleidung zu mindestens 80 %“), VT 2, HE 2, VS 2 | keine | nein | weglassen: zeigt Käufern etwas, das es so nicht gibt (Erkenntnis 10) |
| 6 | Inserat diktieren oder per Video aufnehmen | HE 2 (S; B: Videos kamen nicht im Inserat an) | Hero | freies Textfeld | **übernehmen, klein:** Mängel und Besonderheiten einsprechen (iPhone-Diktat), statt tippen |
| 7 | Maße mit der Kamera nehmen | SO 2 (S) | SellOut | nein | später prüfen: bei Kleidung und Möbeln gefragt, aber fehleranfällig |

### Text und Angaben

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 8 ★ | Titel, Beschreibung, Marke, Größe, Farbe, Zustand, Kategorie aus dem Foto | alle (S); HE 1 (B: „didn't even come close“), eBay 1 (R1: Floskeln, falsche Angaben) | VintSnap (F: Angaben einzeln zum Bestätigen) | ja | haben wir; Qualität mit Testfotos messen |
| 9 ★ | Zustand und Mängel abfragen statt raten | VS 2 (F: „Confirm the details“) | keine überzeugt | teilweise (freies Feld und Mängel-Foto) | **besser machen:** zwei bis drei Antipp-Fragen (funktioniert? Mängel? Zubehör?). Hier ist die ganze Nische schwach |
| 10 ★ | Alles vor dem Kopieren ändern | FF 2, OF 2, VT 2 (S: „du behältst die Kontrolle“) | gleichwertig | teilweise (Titel, Text, Preis ja; Zustand, Kategorie nein) | **übernehmen:** auch Zustand und Kategorie |
| 11 ★ | Eigene Fassung je Plattform | VY 3 (S: drei Versionen, je im Stil einer Plattform), SnapFlip (siehe Wiederwert; fünf Marktplätze), LA 2 (S) | Vendly | ja, mit Zeichenzähler | haben wir, hält mit |
| 12 | Ton einstellen: Emojis an oder aus, Schlagworte, Länge | LA 3 (S), PL 2 (S: Hashtags) | Listed AI | teilweise (Textlänge im Profil) | **übernehmen:** Schalter für Emojis und Schlagworte bei Vinted; sachlich bleibt Voreinstellung |
| 13 | Sprache des Inserats getrennt von der App-Sprache | FF 3 (S), LA 2 (S: elf Sprachen) | FlipFast | nein | **übernehmen, klein:** Inserat auch auf Englisch (eBay international, Vinted-Ausland) |
| 14 | Qualitätsnote für das Inserat mit Tipps | VS 2 (S) | VintSnap | teilweise („Bitte ergänzen“ fehlt, Soll V4) | **besser machen:** keine Note, sondern Liste „Das fehlt noch: Maße, Modellnummer“ |
| 15 | Hinweis auf fehlende Angaben statt sie zu erfinden | niemand ausdrücklich | – | teilweise | **Vorsprung**, siehe 14 |

### Preis

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 16 ★ | Preisvorschlag mit Spanne | VS 3 (F: Spanne mit drei Stufen), HE 2 (F: drei Preise, Vergleichsangebote darunter), LA 2, VY 2, FF 2 (S: „Vorschläge, keine garantierten Verkaufspreise“) | VintSnap | ja | haben wir |
| 17 ★ | Preis nach Tempo: schnell, fair, maximal | VS 3 (S, F), FF 2 (S: „an dein Verkaufsziel anpassen“) | VintSnap | teilweise (Preis, Spanne, Untergrenze; keine Wahl des Tempos, Soll V3) | **übernehmen**: Wahl des Tempos, Preis und Untergrenze ziehen mit |
| 18 | Vergleichsangebote neben dem Preis | HE 2 (F: „Similar items sell for“; B: lag daneben), SR 2 (S), SO 2 (S), EP 3 (B: „comps reliable, rates how much they match“) | eProfit | nein (KI-Schätzung) | wie Wiederwert Nr. 14: eBay.de-Angebote über den Proxy prüfen; bis dahin ehrlich „Schätzung“ |
| 19 | Was nach Gebühren und Versand bleibt | EP 2 (S; B: Rechnung stimmt nicht, Komma-Fehler bei Euro), VY 2 (S: Marge) | keine fehlerfrei | Gebühren je Plattform im Kern | **besser machen:** Gebühren und Versand je Plattform auf dem Gerät rechnen, mit Stand-Datum |

### Einstellen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 20 ★ | Jedes Feld einzeln kopieren | VS 3 (F: Feld für Feld mit Kopier-Knopf, „Kein Tippen. Nur einfügen.“), PL 2 (V) | VintSnap | ja (Kopieren je Teil) | haben wir; Reihenfolge genau wie im Formular der Plattform anbieten |
| 21 ★ | Kopieren und die Verkaufs-App gleich öffnen | LA 3 (F: Liste der Plattformen zum Öffnen), PL 2 (S) | Listed AI | teilweise („Fotos teilen und Text kopieren“) | **übernehmen:** ein Knopf je Plattform öffnet deren Einstell-Seite |
| 22 | Direkt einstellen (Konto verbinden) | SR 1 (B: Fehler, zerstört eBay-Versandeinstellungen, Konto nur USA), VD 1 (B), SO 1 (B: „says it posted, it's not“), OF 1 (B: Werbung nennt Plattformen, die fehlen), LA 1 (B: leere Anzeige bei Vinted), EP 2 | keine verlässlich | nein, und wir sagen es offen | **weglassen.** Am häufigsten beklagte Funktion der ganzen Nische |
| 23 | Versandmarke erstellen, Abholung buchen | SR 2 (S) | SellRaze | nein | weglassen; stattdessen Versand-Tipp: Paketgröße und günstigster Tarif als Zeile |
| 24 | Fertiges Inserat an sich selbst mailen | VS 2 (S) | VintSnap | Teilen-Knopf | haben wir sinngemäß |

### Nach dem Einstellen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 25 ★ | Liste aller Inserate mit Stand (zu posten, online, verkauft), durchsuchbar | VY 3 (S, F), PL 2 (S: durchsuchbar), VD 2 | Vendly | ja („Inserate“, „Heute“) | haben wir; Suche ergänzen |
| 26 | Erinnerung „verkauft sich nicht“: Preissenkung vorschlagen | VY 3 (S: Preissenkung oder fertige Nachricht an alle, die es gemerkt haben), VS 2 (S) | Vendly | nein | **übernehmen:** nach 14 Tagen neuer Preis und neuer Titel-Vorschlag |
| 27 | Fertige Antworten an Käufer („noch da?“, „letzter Preis?“) | VY 2 (nur Nachricht an Merker); SR und OF kündigen KI-Verhandeln an | – | ja („Antworten“; Sprachfehler laut Soll F6) | **Vorsprung:** ausbauen (Gegenangebot mit Untergrenze, Abholung, Absage), Fehler beheben |
| 28 | Tagesrunde: „heute Abend 3 Inserate einstellen“ | VY 3 (V, S) | Vendly | „Heute“-Bildschirm | haben wir sinngemäß; mit Zahl versehen („noch 4 Dinge, etwa 95 €“) |
| 29 | Wochenrückblick: Verkäufe und Erlös | VY 2 (S), EP 2 (B: Daten laden nicht) | Vendly | nicht bekannt | **übernehmen, schlicht:** „Diesen Monat 3 Dinge verkauft, 86 €“ (Kennzahl N4) |
| 30 | Aufstellung für die Steuer, Tabelle | EP 2 (S) | eProfit | nein | übernehmen als Liste zum Teilen; kein Steuer-Rat |

### Was wir bewusst nicht bauen

| Nr. | Funktion | Wer hat sie | Warum weglassen |
| --- | --- | --- | --- |
| 31 | Verteilen auf viele Plattformen mit Lagerabgleich | VD, SR, SO | Händler-Werkzeug; braucht Konten und bricht laut Bewertungen ständig |
| 32 | Schnäppchen-Suche, Läden-Karte | VT, EP | andere Zielperson |
| 33 | Echtheitsprüfung | VY (S: „nie ein Zertifikat“) | nur als Prüfliste denkbar, siehe Wiederwert |
| 34 | Anmeldung mit Konto, Abgleich über Geräte | FF, VY, SR (B: Konto nicht mehr gefunden), LA (B: danach Spam-Mails) | bei uns bleibt alles auf dem iPhone, ohne Konto |
| 35 | Werbung in der Gratis-Fassung | FF, LA (B: Werbung trotz Pro) | Ärger |
| 36 | Wochenabo, viele Abo-Stufen | OF, SR, HE, PL | Ärger; bei uns ist ein Wochenabo noch eingetragen (Soll F5): streichen |

## Design und Bedienung (nur aus den Store-Fotos)

| App | Note | Was gut ist | Was stört |
| --- | --- | --- | --- |
| VintSnap | 4,5 | Dunkel und edel mit Serifenschrift; jeder Schritt hat einen Bildschirm; Preis als Regler mit drei Stufen; Felder als einzelne Karten mit Kopier-Zeichen | nur Vinted; Guthaben-Rechnung muss man verstehen |
| Vendly | 4 | Freundlich grün, große Zahl „+152 € diesen Monat“ auf dem Start, klare Überschriften | Start wirkt voll (Ring, Zahl, zwei Knöpfe, Liste) |
| Hero | 3,5 | Preisbereich mit drei Zahlen und Vergleichsangebot darunter | Store-Seite zeigt mehr Werbebilder als App |
| Listed AI | 3 | Liste „Öffnen in …“ mit den Plattformen in ihren Farben ist sofort verständlich | bunt und unruhig |

Unsere Bildschirme (`Verkaufsklar-3-ergebnis.jpg`, `-4-heute.jpg`, `-6-antworten.jpg`) habe ich für diesen Vergleich
nicht neu bewertet; das macht der Prüf-Strang im Blindvergleich gegen VintSnap (Kennzahl G2).

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Bei uns |
| --- | --- | --- |
| Einstellen schlägt fehl, Anzeige leer, „Zurück“ löscht alles | SR, SO, VD, LA, EP (B) | kein Direkt-Einstellen; Entwurf nach jedem Schritt speichern prüfen |
| Werbung verspricht Plattformen, die fehlen | OF (B, fünf der acht hilfreichsten Klagen) | nur nennen, was geht (Soll F3 erfüllt) |
| Funktioniert nur in den USA | SR (B, deutscher Store) | für Deutschland und Österreich gebaut |
| Abo nach 3 Tagen, hoher Preis für eine neue App | SR, HE (B) | Gratis-Inserate; Wochenabo streichen |
| Preis und Vergleich daneben | HE (B) | nicht gemessen |
| Gebühren falsch gerechnet, Komma-Fehler | EP (B) | Rechnung auf dem Gerät testen (Zahlen mit Komma) |
| Erzeugte Fotos verändern das Teil | PL (B) | nichts erzeugen |
| Spam nach Anmeldung | LA (B) | kein Konto |
| Floskel-Texte, erfundene Angaben | eBay-KI (R1) | Anweisung verbietet es; mit Testfotos belegen |

## Lücken unserer App gegen den Bestand

Muss-Funktionen: 11. Davon haben wir 6 ganz (1, 8, 11, 16, 20, 25), 5 teilweise (2, 9, 10, 17, 21) und keine gar
nicht. **N5 heute: 6 von 11 ganz erfüllt.**

Reihenfolge nach Wirkung:

1. Antipp-Fragen zu Zustand, Mängeln, Zubehör; Zustand und Kategorie änderbar (9, 10).
2. Preis nach Tempo wählen (17).
3. Ein Knopf je Plattform: Text kopieren, Einstell-Seite öffnen, Felder in der Reihenfolge des Formulars (20, 21).
4. Liste „Das fehlt noch“ (14, 15).
5. Erinnerung nach 14 Tagen mit neuem Preis (26) und Monatszahl (29).
6. Fotos freistellen und aufhellen auf dem iPhone (4).
7. Mehrere Gegenstände in einem Rutsch (3), geführte Aufnahme nach Art (2), Schalter für Emojis und Schlagworte (12),
   Mängel einsprechen (6), englische Fassung (13).

## Zusatznutzen, den keine der zwölf Apps zeigt

1. **Antworten an Käufer mit eigener Untergrenze:** „Für 45 € ist zu wenig, bei 55 € bin ich dabei.“ Vorhanden,
   ausbauen. Zwei Konkurrenten kündigen KI-Verhandeln nur an.
2. **Ehrliches Inserat als Merkmal:** Mängel stehen drin, Fehlendes wird genannt statt erfunden, mit Hinweis
   „Privatverkauf“ passend je Plattform. Schützt den Verkäufer vor Ärger nach dem Verkauf.
3. **Wo lohnt es sich?** Je Gegenstand die passende Plattform mit Grund (Möbel: Kleinanzeigen wegen Abholung;
   Markenkleidung: Vinted; Sammlerstück: eBay). Die Inserat-Apps fragen das nicht.
4. **Sicher verkaufen:** kurze Warnung bei typischen Betrugsmaschen in der Antwort-Hilfe (Bezahlung über fremde
   Links, „Kurier holt ab“). Das hat keine der Apps und ist auf Kleinanzeigen ein echtes Alltagsproblem.
5. **Alles ohne Konto und ohne Werbung**, Daten auf dem iPhone.
6. **Abstand zu Wiederwert (A20):** Verkaufsklar ist für alle Dinge und begleitet bis zum Verkauf; Wiederwert
   beantwortet für Kleidung „was bringt es und lohnt es sich“.
