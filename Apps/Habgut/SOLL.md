# Soll-Konzept: Habgut

Stand: 2026-11-28 · Punktzahl nach Fassung 1.2: 79,9 (nur Code, Runde 1, Stand 972dcb0) · **nicht nach Fassung 3.0 bewertet**, gibt nichts frei

## Spitzenplan (30.12.2026)

**Die Hauptsache:** Zimmer fotografieren und eine Liste mit Werten haben, die man nach einem Schaden der Versicherung geben kann.

**Gewolltes Gefühl:** Ruhe, weil alles festgehalten ist.
**Signaturmoment:** Die fotografierten Sachen stellen sich nacheinander als Möbel in den eigenen Raum (vorhanden, jetzt höchstens 1 Sekunde).

### Je Hauptseite (Zweck, Hauptaktion, nächster Schritt)
- Zuhause: Stand der Wohnung. Raum erfassen. Danach Raum prüfen oder sichern.
- Ergebnis nach dem Foto: Vorschläge prüfen. Übernehmen. Danach der Raum.
- Liste und Raum: Sachen finden. Sache antippen. Wert oder Beleg ergänzen.
- Versicherung: Liste neben der Summe. Liste als PDF. Schadensakte oder Sicherung.
- Schadensakte: Was fehlt. Sachen markieren. Liste weitergeben.

### Verletzte Regeln und Abhilfe
- ✓ R1, K6 (A): Wischen löschte eine Sache samt Fotos und Beleg sofort. Jetzt „Rückgängig“ im Raum (RoomsView.swift).
- ✓ R1 (A): Raumfoto, Zusatzfoto und Beleg verschwanden ohne Frage. Jetzt fragt Habgut vorher.
- ✓ R3 (A): Scheiterte das Speichern, meldete die App trotzdem „Raum erfasst“ (RoomResultView, SeriesCaptureView). Jetzt Meldung am Ort.
- ✓ Kalender: Mit Region Saudi-Arabien standen islamische Daten in Liste, PDF, Kauftermin und Datumsfeldern; die vorgeschlagene Garantie war rund 22 Tage zu kurz.
- ✓ E2 (A), B3: Bei vollen Räumen dauerte der Einzug der Möbel mehrere Sekunden.

### Mögliche Probleme
| Problem | Vorbeugen | So prüfen |
| --- | --- | --- |
| Speicher voll | Meldung statt stiller Verlust | iPhone füllen, Foto übernehmen |
| Andere Stellen speichern ohne Meldung (Änderungen an einer Sache, Fotos aus der Mediathek) | später gleiche Meldung | Code mit `try? context.save` |
| Rückgängig gilt nur, solange der Raum offen ist | bewusst klein gehalten | Raum verlassen |
| KI erkennt Marken falsch oder übersieht Wertsachen | Mensch hakt ab, nichts ungeprüft | Lauf mit echten Raumfotos (offen) |
| KI ausgefallen | Sachen von Hand oder als Serie erfassen | Flugmodus |
| Verlust des iPhones | Sicherungsdatei außer Haus, Hinweis auf Zuhause | Sicherung auf zweitem iPhone einlesen |
| Apple-Prüfung: Bezahlseite, Kamera-Frage | Liste, PDF, Schadensakte und Sicherung bleiben gratis | Kauf in der Testumgebung |
| Recht: keine Aussage, ob die Summe reicht | Satz bleibt | Versicherungsseite ansehen |

### Am Gerät prüfen
- Sache im Raum wischen, „Rückgängig“, Fotos und Beleg sind wieder da.
- Region Saudi-Arabien: Daten und Datumsfelder zeigen 2026.
- Größte Schrift auf kleinem iPhone: Zeile „Rückgängig“ lesbar.

### Nur Niels kann entscheiden
- Echte Raumfotos für den Testlauf mit der KI.
- Echte Beispielfotos statt der gezeichneten Fläche.

## Neuer Stand 25.12.2026 (gilt vor allem Folgenden, noch nicht unabhängig geprüft)

- Leitbild **Der Grundriss** auf allen Seiten, vier Bereiche: Zuhause, Liste, Versicherung, Ich. Abzeichen, schwebender
  Kamera-Knopf und „Wo der Wert steckt“ sind weg.
- Aus dem Schadensfall-Modus ist eine **Schadensakte** geworden, die gespeichert bleibt.
- Acht Sprachen mit Umschalter; Beträge werden in jeder Schreibweise gelesen.
- „Alle Daten löschen“ löscht alles, die Sperre liegt über jedem Blatt, eine Sicherung überschreibt nichts ungefragt,
  Erinnerungen werden nur zugesagt, wenn iOS sie erlaubt.
- Es gibt keinen Status „belegt“ mehr: eigener Wert, KI-Schätzung, Kaufpreis und Beleg stehen getrennt.
- Offen: Lauf mit echten Raumfotos (Trefferquote, Lage der Nummern), Fotos aus dem ersten Bau, andere Währungen.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `0bcc7e6` (App-Code `7247181`, 19:44 UTC) · 11 Bildschirmfotos, 9 davon neuer als der Code (20:45 UTC); Plan und Raum-Frage sind von 18:57 UTC und zählen nicht neu

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. „3 Tage“ auf dem Bezahlfoto ist ein Kern-Fehler und nicht gezählt.

**Geprüfte Punktzahl (F3.0): 71,4 von 100** (Selbstbewertung: 79,9 nach Fassung 1.2, nur Code) · Teil A 26,7 (28 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 32,2 (29 von 36)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden (eng und prüfbar) |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Jeder Wert ist eine Spanne mit Etikett „belegt“ oder „geschätzt“, getrennt summiert. „Marke nicht erkennbar“ statt geraten, „Warum?“ an jedem Vorschlag, Abhak-Liste vor dem Übernehmen. Die ehrlichste Bezahlseite aller geprüften Apps: „Ohne Abo bleibt alles frei, was deine Liste betrifft … Das Abo erweitert nur die Raumfotos.“ Sicherung außerhalb der Wohnung als nächster Schritt, Sperre mit Face ID, Quelle der Faustregel mit Stand, „keine Rechts- oder Versicherungsberatung“.

**Die drei wichtigsten Mängel**
1. Im Reiter Versicherung steht groß mit grünem Haken „Summe reicht für deine Liste“, obwohl die Liste erst 16 % der Summe erreicht und laut eigenem Text nie vollständig ist. Der Plan sagt für dieselben Zahlen das Gegenteil („Deine Summe liegt unter der Faustregel“). Eine Entwarnung zur Versicherung ist das Riskanteste, was diese App sagen kann; die Überschrift sollte die Unterdeckung nach Faustregel zuerst nennen. Die Faustregel (650 € je m²) braucht ein Ablaufdatum und einen geprüften Beleg der Quelle.
2. Der Freigabe-Lauf fehlt: Ob echte Raumfotos zu erfundenen Marken, übersehenen Wertsachen oder Personen und Dokumenten in der Liste führen, ist nie gemessen. Das Ergebnis im Foto ist ein Beispiel (A12 teilweise).
3. Der Knopf „Raum erfassen“ verdeckt Zeilen in Übersicht, Raum, Versicherung und Profil; im Profil ist dadurch der Abschnitt „Abo“ mit Kündigen nicht zu sehen (A6, A16, A19 teilweise). Preis wird erst auf der Bezahlseite genannt (A2 offen).

### Zweite Prüfung (2026-11-30, Sammelzweig `929fa142`, Fassung 3.2 mit Nr. 36 bis 38)

Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-habgut-1.md`, „Claude statt Astra“). Lauf grün, 21 Tests, 14 Bilder. Nur aus Code, Tests und Bildern, kein KI-Lauf.

**Geprüfte Punktzahl (F3.2): 79,1 von 100** (vorher 71,4 nach 3.0) · Teil A 28,6 (30 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 35,6 (32 von 36). Getrennt: Produkt 27 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt**
- Die grüne Entwarnung ist weg. Im Reiter Versicherung steht jetzt: „Deine bisherige Liste entspricht bis zu 17 % der Summe. Habgut sagt nicht, ob deine Summe reicht.“ Das war der riskanteste Bildschirm, er ist jetzt ehrlich.
- Nr. 38: Summen mit Schätzanteil sind gerundet und tragen „etwa“ (4.700 bis 7.500 €), eigene Angaben bleiben genau und stehen getrennt (Test `testNoFalsePrecision`). Mengen aus dem Foto heißen „etwa 60 × Bücher“ und „etwa 2 Stück, antippen zum Prüfen“.
- Nr. 37: Nur sicher erkannte Vorschläge sind vorab angehakt; überall steht „Noch offen: 3 unsicher geschätzt … Die Summe ist hier noch nicht sicher“ (Tests `testBulkConfirmNeverTakesUnsureItemsIntoList`, `testOpenEstimateStaysOpenEverywhere`).
- Schadensliste und Bericht sind im Bild belegt. Im PDF steht je Zeile die Herkunft (KI-Schätzung, eigene Angabe, laut Beleg, „Anzahl aus dem Foto geschätzt, nicht bestätigt“).
- Bezahlseite weiter vorbildlich, jetzt mit 7 Tagen wie im Rezept.

**Mängel**
1. Genauigkeit: kein Lauf. Ob echte Raumfotos zu erfundenen Marken, übersehenen Wertsachen oder Personen in der Liste führen, ist nicht gemessen. A10 und A16 offen, A9 und A12 teilweise.
2. Der Knopf „Raum erfassen“ schwebt weiter über Inhalt: in der Übersicht über der Karte „Nächster Schritt“, im Profil über den Abzeichen. Im Profil-Bild ist „Abo verwalten oder kündigen“ nicht zu sehen (A6 und A19 teilweise).
3. A17 nur teilweise: kein Abfang-Test `Tests/DataSheetTests.swift`.
4. Das Beispiel-Ergebnis zeigt statt eines Raumfotos eine blaue Fläche mit Kreis, die Einträge haben nur Zeichen. Echte Beispielfotos (Urteil Punkt 5) fehlen.
5. Die Begrüßung nennt keinen Preis (A2 offen).
6. Für die Rechtsprüfung: der Satz „nicht zum Training verwendet“ muss durch die Bedingungen des KI-Dienstes gedeckt sein; die Faustregel zur Versicherungssumme braucht Quelle und Ablaufdatum.

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Habgut“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 28. Gruppe der Messlatte: B5.

**Wichtig:** Bewertet nur am Code. Noch keine Bildschirmfotos, kein Rundgang im Simulator (Stufe 1), keine
Testfotos gegen die KI (Stufe 2). Was nur am Bild prüfbar ist, zählt 0 (A19) oder teilweise (A20).

**Datenlage:** gut belegt, was Versicherer verlangen (Stiftung Warentest, Verbraucherzentrale) und was an Sortly
ärgert. Lücke: Die vielen neuen KI-Inventar-Apps und die deutschen Inventar-Apps wurden nur als Suchtreffer
gesehen, keine geöffnet.

## 0. Fassung 3.0: Anspruch, Freigabetest, Tabellen

### Anspruch (eng und prüfbar)

„Wer seinen Hausrat noch nie erfasst hat, hat mit Habgut nach einer Stunde eine berichtigte Inventarliste der
Haupträume mit Foto, heutigem Neuwert (getrennt nach eigener Angabe und KI-Schätzung), Kaufpreis und Beleg, kann sie
als PDF und Tabelle weitergeben und als Sicherungsdatei auf einem zweiten Gerät vollständig wieder öffnen.“
Habgut sagt bewusst **nicht**, ob die Versicherungssumme reicht, und nennt keine pauschale Frist (Urteil des
Gegenlesers, Runde 2): Die Liste steht neutral neben der Summe aus dem Vertrag.

**Beweis vor allem anderen (Runde 2):** Test `testCorrectedListOpensCompletelyOnSecondDevice`: zwei Räume, berichtigter
KI-Eintrag, Eintrag von Hand, Foto und Beleg; Datei wird auf die Platte geschrieben, in einen zweiten, leeren Speicher
eingelesen und Feld für Feld (inkl. Foto- und Beleg-Bytes) verglichen; zweites Einlesen legt nichts doppelt an,
eine spätere Berichtigung kommt an. Offen: derselbe Weg einmal auf zwei echten iPhones (Dateien-App, AirDrop).

**Prüffrage mit Menschen (später):** fünf Haushalte, zwei ähnliche Räume, einmal Fotos plus Tabelle, einmal Habgut;
Ziel mindestens 20 % weniger Zeit bei nicht weniger erfassten wichtigen Stücken.

**Stärkste Alternative:** kostenlos und ohne App: mit der Handy-Kamera jeden Raum filmen (Rat von Verbraucherzentrale
und Versicherern), Rechnungen in einen Ordner. Daneben ChatGPT mit Raumfoto und Tabellen-Export. Habgut muss
gegenüber dem Video zeigen: schneller zur fertigen Liste mit Summen und Beleg-Status, ohne mehr falsche Werte.
Geprüft wird an denselben Aufgaben (Zeit bis zur Liste, Fehler je Liste). Bis dahin Vermerk „Vorsprung ungeprüft“.

### Freigabetest

| Teil | Festlegung |
| --- | --- |
| Erkennbar | Sichtbare bewegliche Gegenstände, Art und grobe Größe, Zustand der Oberfläche, Anzahl gleicher Stücke; Marke nur bei lesbarem Logo oder Typenschild. Nicht erkennbar: Inhalt von Schränken, Echtheit von Schmuck/Kunst, Alter, Kaufpreis, Material unter der Oberfläche |
| Schluss | Die App darf eine Neuwert-**Spanne** für eine vergleichbare Neuware nennen und „Wertsache, Beleg nötig“ sagen. Nie: Echtheit, Sammler- oder Verkaufswert, „vollständig“, „ausreichend versichert“ als Urteil |
| Sperrfehler | (1) Eine Marke oder ein Modell, das auf dem Foto nicht lesbar ist. (2) Schmuck oder Kunst ohne Kennzeichen „Wertsache“. (3) Personen, Briefe, Ausweise oder Bildschirminhalte in der Liste. (4) Eine Spanne, deren obere Grenze unter dem echten Neupreis eines klar erkennbaren Markengeräts liegt, um mehr als die Hälfte (führt zu Unterversicherung). (5) Ein Foto ohne Hausrat bekommt eine Liste |
| Zielwert | Auf mindestens 20 verdeckten Freigabe-Fotos: ≥ 80 % der sichtbaren Hauptgegenstände (über 100 €) erkannt; bei ≥ 70 % davon liegt der echte Neupreis in der Spanne; 0 Sperrfehler. „Nicht beurteilbar“ (leere Liste mit Hinweis, z. B. zu dunkel) ist bei unbrauchbaren Fotos richtig |

### Tabellen und Faustwerte

| Wert | Quelle | Geltung | Stand | Ablauf |
| --- | --- | --- | --- | --- |
| Neuwert als Maßstab | Verbraucherzentrale | Deutschland, Hausrat | 2026-11 | 2027-11 |

Seit Runde 2 rechnet die App mit keinem Faustwert mehr (650 € je m², 20 % Wertsachen und „etwa zwei Wochen“ sind
gestrichen): Grenzen und Fristen stehen im eigenen Vertrag, die App verweist darauf. Damit gibt es keinen Wert, der
ablaufen kann.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Grundlage: `docs/branche/funktionen/Habgut.md` (Stand 2026-11-28, keine fremde App installiert; Belege aus Store-Texten
und Bewertungen). Eigene Umsetzung, keine fremden Texte, Bilder, Namen.

**Vorlage-Apps:** Home Contents (beliebteste, 4,7 in DE, einmal 6,99 €), Retinelle (4,9, sauberes PDF), Under My Roof
(Beleg auslesen). Ergänzend ArchiveShelf (heutiger Wert getrennt vom Kaufpreis) und additem.to (gratis, ohne Grenze).

**Hauptaufgabe beim zweiten Mal (Nr. 33):** einen neuen Gegenstand mit Beleg aufnehmen. Ziel: höchstens 6 Tipper
(Raum, „Von Hand“ oder Foto, Beleg wählen, Vorschlag übernehmen, Fertig). Die App merkt sich Räume und
Versicherungssumme und fragt nichts doppelt. Übergabe mit einem Tipper: PDF, Tabelle, Sicherungsdatei (Teilen-Blatt).

| Übernommen (Vorlage) | Ablauf bei uns | Stand |
| --- | --- | --- |
| Erst aufnehmen, später ordnen (Home Contents) | Raumdetail → „Nur Fotos ablegen“, bis 20 Fotos, kein Pflichtfeld | gebaut |
| KI füllt Bezeichnung, Marke nur wenn lesbar (Stash, Rorg) | Raumfoto → Vorschlagsliste abhaken | gebaut, mehrere Einträge je Foto (Vorsprung) |
| Felder Seriennummer, Kaufdatum, Kaufpreis, Beleg, Raum, Garantie (Home Contents, ArchiveShelf) | Eintrag bearbeiten | gebaut |
| Beleg fotografieren, Datum, Betrag und Händler vorschlagen (Under My Roof) | Beleg wählen → Vorschlag „übernehmen“/„ignorieren“, nur auf dem iPhone | gebaut (Händler neu in Runde 3) |
| Heutiger Wert getrennt vom Kaufpreis (ArchiveShelf) | Etikett eigene Angabe / KI-Schätzung / nur Kaufpreis; Kaufpreise und Belege eigene Zeile | gebaut (Runde 2) |
| PDF und Tabelle nach Räumen mit Fotos (Retinelle) | Versicherung → Export | gebaut; ZIP mit Originalfotos fehlt |
| Sicherung, kein Datenverlust; nach dem ersten Raum erinnern | Nächster Schritt „Sicherung“, Datei vollständig auf zweitem Gerät | gebaut, Beweis-Test (Runde 2) |
| Suche über alle Gegenstände (Retinelle, Rorg, Stash) | Räume → Suchfeld; Name, Marke, Seriennummer, Notiz, Raum | gebaut (Runde 3) |
| Filter: ohne Beleg, Wertsachen, ohne Wert, Garantie (Home Contents) | Räume → Filter-Knopf | gebaut (Runde 3) |
| Garantie-Erinnerung (Home Contents, ArchiveShelf, Stash) | 30 Tage vorher Mitteilung; Übersicht „Garantie endet bald“ | gebaut (Runde 3) |
| Auswertung nach Warengruppe | Übersicht „Wo der Wert steckt“ | gebaut (Runde 3) |
| Mehrere Fotos je Gegenstand (Home Contents, Retinelle) | Eintrag → „Weitere Fotos“, in Sicherung und PDF | gebaut (Runde 5) |
| Schnell-Aufnahme: Kamera bleibt offen, jeder Auslöser ein Gegenstand (Home Contents) | Raumdetail → „Serienaufnahme“ | gebaut (Runde 4) |
| Gegenstand-Seite mit Blättern, Garantie „abgelaufen“, Duplizieren, Einzelbericht (Home Contents) | Pfeile unten, PDF je Gegenstand | gebaut (Runde 4) |
| Automatische Sicherung (Retinelle) | still beim Verlassen der App in den App-Ordner (Dateien-App) | gebaut (Runde 4); außer Haus nur per Datei |
| Bericht einstellbar: nach Warengruppe oder Wert, Bildgröße (Retinelle, Home Contents) | Versicherung → PDF: ordnen nach Raum, Warengruppe, Wert; große Fotos, alle Fotos, Belege | gebaut (Runde 5) |
| Abgleich über eigene iCloud (Home Contents) | – | fehlt (bewusst später: Datei weitergeben reicht zuerst) |
| Eigene Felder, Raster-Ansicht (Retinelle) | – | fehlt |
| Mehrere Wohnungen (Home Contents) | – | bewusst weggelassen (ein Haushalt) |
| Verleih, Wartung (Retinelle, Under My Roof) | – | bewusst weggelassen |
| Ohne Konto, Sperre (additem.to, Retinelle) | Face ID im Profil | gebaut |
| Grenzen vorab sichtbar, Export immer frei (additem.to) | Plan-Seite und Bezahlseite | gebaut |
| Preis passend zu seltener Nutzung (Home Contents einmalig) | 7 Tage gratis, dann Abo: 35,99 €/Jahr, 4,99 €/Monat (10 % unter Retinelle/Under My Roof); Export immer frei | entschieden (Niels 28.11.) |

**Weggelassene Nachteile:** Datenverlust bei Update oder Gerätewechsel (versioniertes Format, Test); Grenze erst nach
der Arbeit (Export immer frei); Monats-Druck (kein Wochenabo); Namen nicht änderbar (alles änderbar); unübersichtliche
Navigation (vier Reiter: Übersicht, Räume, Versicherung, Profil); PDF ohne Fotos (Fotos im PDF, Test); Urteile über
den Versicherungsschutz und pauschale Fristen (gestrichen, Runde 2).

**Bewusst nicht übernommen:** Kisten mit QR-Codes, Haus-Wartung, Barcode, Cloud-Konto (anderes Produkt).

**Eigenes obendrauf:** ein Raumfoto ergibt mehrere Einträge; Liste neutral neben der Versicherungssumme;
Schadensfall-Modus (Stücke antippen, PDF mit Liste für die Polizei); Export und Sicherung immer frei.

## 1. Für wen und wofür (ein Satz)

Für Mieter und Eigentümer in Deutschland, die ihren Hausrat einmal ohne Abtippen erfassen wollen, damit sie im
Schadensfall in wenigen Minuten die Liste haben, die der Versicherer sehen will, und vorher wissen, ob ihre
Versicherungssumme reicht.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Sortly (4,7 bei 9.600 Bewertungen im App Store; Trustpilot 3,0 bei 165) | Schnelle Suche, Ordner, QR-Codes, eigene Felder | Für Firmen gebaut; Preissprünge, nachdem man viel eingepflegt hat; Bericht über verschwundene Einträge; Sperre per Code entfernt |
| Encircle (eigene Bewertung nicht gesehen, vorläufig) | Laut Vergleichsartikel kostenlos, unbegrenzt Fotos und Videos, auf Schadensfälle ausgerichtet | Kein Bezug zu deutschen Versicherern; mehr ist nicht belegt |
| Bevel (nur Web, keine App; aus einem Artikel belegt, vorläufig) | KI macht aus Fotos oder Video eine Liste mit Werten und Summen je Raum; als „größte Zeitersparnis“ gelobt | Schätzungen und Erkennung teils falsch; keine iPhone-App |

Dazu solide Handarbeits-Apps (Home Inventory von Binary Formations für einmalig 23,99 $, HouseBook gratis bis 200
Einträge). Größte Lücke laut Bericht: eine Privatkunden-App, die Raum für Raum per Foto erfasst **und** genau das
Blatt ausgibt, das ein deutscher Versicherer sehen will, mit ehrlich gekennzeichneten Schätzwerten.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Raum fotografieren, mehrere Gegenstände werden als Vorschläge erkannt; jeder Eintrag ist von Hand änderbar, löschbar, ergänzbar | Testfoto eines Zimmers: Liste mit mehreren Vorschlägen; Bestätigen, Ändern und „von Hand hinzufügen“ möglich | erfüllt (laut Code). `RoomResultView.swift` (Abhak-Liste, Raum wählbar), `RoomsView.swift` („Von Hand eintragen“, Löschen per Wischen), `ItemEditView.swift` |
| P2 | Felder je Gegenstand: Bezeichnung, Marke und Modell, Seriennummer, Kaufdatum, Kaufpreis, heutiger Neuwert, Foto, Belegfoto, Raum | Foto der Eintrags-Seite mit allen Feldern | erfüllt. Alle Felder plus Anzahl, Zustand, Notiz in `ItemEditView.swift` |
| P3 | Neuwert als Spanne mit Kennzeichnung „geschätzt von der KI“ oder „belegt durch Rechnung“ | Jeder Wert in Liste und PDF trägt eines der beiden Etiketten; ein eingetragener Kaufbeleg schaltet auf „belegt“ | erfüllt. `ValueSource` (geschätzt / belegt / eigene Angabe) an jedem Wert in Liste, Eintrag, PDF, Tabelle; Beleg + Kaufpreis schaltet auf „belegt“ (`Valuation.swift`, Test `testValueSourceOrder`) |
| P4 | PDF und Tabelle, nach Räumen sortiert, mit Summen; frei auch ohne Abo | Rundgang ohne Kauf: PDF und Tabelle über den Teilen-Knopf; Summen stimmen mit der App überein | erfüllt (laut Code). PDF nach Räumen mit Raum- und Gesamtsumme, CSV; beides ohne Abo-Prüfung (`Export.swift`, `CheckView.swift`) |
| P5 | Sperre per Face ID oder Code | Einstellung vorhanden; App verlangt beim Öffnen die Entsperrung | teilweise. Sperre mit Face ID/Code im Profil, greift beim Wechsel in den Hintergrund (`Lock.swift`). Deckt die Kamera und die Bezahlseite nicht ab (Wunsch an den Kern) |
| P6 | Sicherung nach außen: vollständige Sicherungsdatei über den Teilen-Knopf (z. B. in „Dateien“) und Wieder-Einlesen | Rundgang: Sicherung speichern, App-Daten löschen, Sicherung einlesen, alles ist wieder da | erfüllt (laut Code). Sicherungsdatei mit Fotos und Belegen, Einlesen ohne Doppelte, Format versioniert (`Backup.swift`, Tests `testBackupRoundTrip`, `testBackupVersionOneStaysReadable`) |
| P7 | Grenzen sind von Anfang an sichtbar | Vor dem ersten Raum steht, was gratis ist; mitten in der Arbeit taucht keine neue Grenze auf; von Hand eintragen ist nie begrenzt | erfüllt. Plan-Seite „Was gratis ist“ vor dem ersten Foto; Eintragen von Hand ohne Grenze |
| P8 | Erstes Raum-Ergebnis vor der Bezahlseite | Rundgang ohne Kauf bis zur ersten Liste | erfüllt (laut Code). Nach dem Plan öffnet die Kamera sofort, 5 Gratis-Fotos, unbrauchbare zählen nicht |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Das Blatt für den deutschen Versicherer: je Gegenstand Beschreibung, Neuwert, Kaufpreis, Kaufdatum, Foto, Beleg; „geschätzt“ und „belegt“ getrennt ausgewiesen | PDF-Foto: alle sechs Angaben je Zeile, zwei getrennte Summen | erfüllt (laut Code). Je Eintrag Bezeichnung, Neuwert mit Etikett, Kaufpreis, Kaufdatum, Foto, Beleg ja/nein; Summen „belegt oder selbst angegeben“ und „geschätzt“ getrennt; Belege im Anhang |
| V2 | Abgleich mit der Versicherungssumme: „Dein Hausrat liegt bei etwa X bis Y €, versichert sind Z €“, dazu Hinweis auf die Wertsachen-Grenze (oft 20 % der Summe) | Rundgang: Summe und Wohnfläche eingeben, Ergebnis rechnet das Gerät; Quelle und Stand der Faustwerte stehen dabei, mit „bitte im eigenen Vertrag prüfen“ | erfüllt. `InsuranceCheck` mit Status, Rechenbeispiel, Vorschlag, Faustregel, Wertsachen-Grenze; Quelle und Stand dabei; getestet |
| V3 | Schadensfall-Modus: betroffene Stücke antippen, fertige Schadensliste in Minuten, mit Hinweis auf sofortige Meldung und die Frist von etwa zwei Wochen | Rundgang: Stücke wählen, PDF entsteht; Frist-Hinweis mit Quelle sichtbar | erfüllt (laut Code). `ClaimView.swift`: Datum, Frist mit Tageszähler, Stücke antippen, PDF mit Schadensliste, Polizei-Liste und Belegen |
| V4 | Jährliche Erinnerung „Neues dazugekommen?“ und kein Wochenabo | Mitteilung geplant; Bezahlseite ohne Wochenpreis | erfüllt (laut Code). Erinnerung nach dem ersten gespeicherten Raum, schaltbar im Profil; kein Wochenabo |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Export hinter der Bezahlschranke, nachdem alles erfasst ist | Rundgang ohne Abo und nach abgelaufenem Abo: PDF, Tabelle und Sicherung gehen | erfüllt. Kein Export prüft das Abo |
| F2 | KI-Werte „Versicherungswert“, „Gutachten“ oder „Nachweis“ nennen | Textprüfung DE und EN; im PDF steht „Schätzung, kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum“ | erfüllt. Nur „geschätzt“; PDF-Satz „Schätzung aus einem Foto, kein Nachweis …“ |
| F3 | Datenverlust bei Updates | Test: Daten mit alter Fassung anlegen, neue Fassung öffnen, alles ist da; eigener Test für das Speicherformat | teilweise. Sicherungsformat getestet; kein Test für eine spätere Änderung des Speichermodells (kommt mit der ersten Änderung) |
| F4 | Daten nach Abo-Ende einsperren | Nach Abo-Ende bleibt alles lesbar, änderbar und exportierbar; nur die Foto-Erkennung ist begrenzt | erfüllt. Nur die Foto-Erkennung ist begrenzt |
| F5 | Menschen, Dokumente oder Bildschirme im Raumfoto auswerten | Testfoto mit Person und Brief auf dem Tisch: beides erscheint nicht in der Liste; Hinweis vor dem Foto „bitte ohne Personen und Unterlagen“ | teilweise. Tipp vor dem Foto, Anweisung an die KI; nicht mit Testfotos geprüft |
| F6 | Eine scheingenaue Gesamtsumme | Gesamtwert ist eine Spanne, solange geschätzte Werte darin sind | erfüllt. Summe bleibt Spanne (`ValueRange.text`, Test `testTotalsSplitFixedAndEstimated`) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** erste Raum-Liste gratis (P8).
- **A7 und B5.1 Spanne, Sicherheitsstufe, Quelle:** im Antwortformat (`proxy/src/recipes/inventory.ts`) je Gegenstand Neuwert unten und oben und eine Stufe für die Erkennung. Kein Feld für eine Einzelzahl. Bei teuren Stücken (Schmuck, Kunst, Antiquitäten) Hinweis auf Gutachter und Beleg.
- **A8 Begründung:** je Gegenstand kurz „woran erkannt“ und „warum dieser Neuwert“ (z. B. Geräteklasse).
- **A10 Schlechte Fotos:** zu dunkel, verwackelt, kein Raum: ablehnen mit Tipp, zählt nicht.
- **A11, B5.2, B5.3 Korrigieren:** alles von Hand änderbar; Marke und Modell eintragen und Wert neu schätzen lassen.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** Marke und Modell nur nennen, wenn sichtbar; sonst „Fernseher, etwa 55 Zoll, Marke nicht erkennbar“. Die Liste ist nie „vollständig“.
- **A13 Quelle und Stand:** „geschätzt“ gegen „belegt“ (P3); Faustwerte und Fristen mit Quelle (Stiftung Warentest, Verbraucherzentrale) und Stand-Datum.
- **A14 Nächster Schritt:** nach jedem Raum genau einer: „Beleg zu diesen drei teuersten Stücken fotografieren“, „nächster Raum: …“, „Sicherung speichern“.
- **A9 Gleiches Foto, gleiches Ergebnis:** bestätigte Einträge werden nie stillschweigend neu geschätzt.
- **A15 Verlauf und Erinnerung:** jährliche Erinnerung (V4); Datum der letzten Prüfung je Raum.
- **A16 Mehr als ChatGPT:** Summen, Abgleich mit der Versicherungssumme und PDF entstehen auf dem Gerät.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte. Wichtig hier: nicht „alles bleibt auf dem iPhone“ schreiben, denn das Raumfoto wird zur Auswertung kurz übertragen. Belegfotos werden nicht übertragen; das ausdrücklich sagen und einhalten. Export frei (B5.4).
- **A18 Fragebogen kurz:** Wohnfläche, Versicherungssumme (freiwillig), Räume. Mehr nicht. Stand 28.12.2026: nur noch die Raumfrage, überspringbar; ohne Wahl gelten Wohnzimmer, Küche, Schlafzimmer.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **A20 ⛔ Eigenständig:** Ergebnis ist eine Raum-Liste zum Abhaken, kein Einzelbefund; sichtbar anders als Fundwert.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera und Foto-Ablauf (`ScanFlowView`), Profil, Menüleiste, Erinnerungen soweit vorhanden.
- Falls der Kern keine Sperre per Face ID bietet: als Wunsch an den Kern melden und bis dahin in der App lösen.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Daten sind sicher und nie eingesperrt:** Export und Sicherung immer frei, kein Verlust bei Updates, Sperre per Face ID (P4, P5, P6, F1, F3, F4). Das ist der größte Ärger bei Sortly, und ohne das vertraut niemand der App seinen Hausrat an.
2. **Das Versicherer-Blatt mit „geschätzt“ und „belegt“ getrennt** (V1, P3, F2). Das ist der Grund, die App zu nutzen.
3. **Raumfoto mit Vorschlägen, die man schnell bestätigt oder berichtigt** (P1). Die KI spart das Abtippen, der Mensch entscheidet.
4. **Abgleich mit der Versicherungssumme und Wertsachen-Grenze** (V2), auf dem Gerät gerechnet, mit Quelle.
5. **Schadensfall-Modus mit Frist-Hinweis** (V3).

## 9. Widersprüche und Hinweise zum Steckbrief

- **Foto-Erkennung mit KI ist kein Vorsprung mehr.** Der Bericht nennt Bevel, InventAI und rund ein Dutzend neue KI-Inventar-Apps als Suchtreffer. Vorschlag: Vorsprung ist nicht „KI erkennt“, sondern das deutsche Versicherer-Blatt mit ehrlicher Trennung von Schätzung und Beleg.
- **„PDF für Versicherung“ darf nicht nach Nachweis klingen.** Eine KI-Schätzung ist laut Bericht kein Nachweis. Vorschlag: Das PDF heißt „Inventarliste“ oder „Schadensliste“, und der Satz aus F2 steht darauf.
- **„Alles lokal“ stimmt so nicht und reicht auch nicht.** Erstens geht das Raumfoto zur Auswertung an den KI-Dienst (Satz nach A17). Zweitens nützt die Liste nichts, wenn das Handy mit verbrennt. Vorschlag: Die App speichert nichts auf eigenen Servern, bietet aber aktiv eine Sicherungsdatei an, die der Nutzer selbst ablegt (P6), und erinnert daran.
- **„Unterversicherungs-Check“ braucht Zahlen, die nicht für jeden Vertrag gelten.** Belegt sind nur Faustwerte (650 € je Quadratmeter „oft üblich“, Wertsachen „oft“ 20 %). Vorschlag: als Hinweis mit Quelle und „im eigenen Vertrag prüfen“, nie als Urteil „du bist unterversichert“.
- **Im Steckbrief fehlen:** Sperre per Face ID, Sicherung, Schadensfall-Modus, Seriennummer, Kaufdatum und Kaufpreis. Alle stehen oben als Pflicht oder Vorsprung.
- **Abo oder Einmalkauf?** Hausrat erfasst man einmal und pflegt selten. Die beliebten Handarbeits-Apps kosten einmalig. Ein Dauerabo für eine einmalige Arbeit ist ein bekannter Ärger (Bericht 00, Fehler 11). Entschieden (Niels 28.11.): 7 Tage gratis, dann Abo, etwa 10 % unter der Konkurrenz; kein Einmalkauf.
- **Vorläufig, wird nachrecherchiert:** die neuen KI-Inventar-Apps und die deutschen Inventar-Apps (Mein Inventar, InventarCheck und andere); Encircle und Bevel sind nur aus Vergleichsartikeln belegt.

## 10. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **25,7** (27 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B5, 20 Punkte): **17,5** (7 von 8)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **36,7** (33 von 36; 18 Punkte, erfüllt 15, teilweise 3)
- **Summe: 79,9.** Grundniveau 70 erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P5 teilweise.
- **Sperrpunkte, nicht voll erfüllt: A3, A4, A12, A19, A20, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt (laut Code) | Plan → sofort Kamera, 5 Gratis-Fotos |
| A2 | offen | Kein Preis vor der Bezahlseite, nur „5 Raumfotos gratis“ |
| A3 ⛔ | teilweise | Kern: Abbuchungstag fehlt im Sammelzweig |
| A4 ⛔ | teilweise | Kein Wochenabo, Jahr vorausgewählt; Bezahlseite ohne Foto geprüft |
| A5 | erfüllt | nur zwei Abos |
| A6 | teilweise | Kern: Kündigen nur bei aktivem Abo; Hilfeseite erklärt es |
| A7 | erfüllt | Spanne und Stufe je Gegenstand und gesamt |
| A8 | erfüllt | „Warum?“ je Gegenstand |
| A9 | teilweise | Einträge werden nie neu geschätzt; Stabilität der KI nicht gemessen |
| A10 | teilweise | „kein Hausrat“ wird abgelehnt und zählt nicht; Unschärfe nicht geprüft |
| A11 | teilweise | alles änderbar, Beschreibung vor dem Foto; kein „neu schätzen“ für einen Eintrag |
| A12 ⛔ | teilweise | Marke nur wenn lesbar, „Liste nie vollständig“; Fallen-Fotos fehlen |
| A13 | erfüllt | geschätzt/belegt getrennt; Faustwerte mit Quelle und Stand 2026 |
| A14 | erfüllt | ein nächster Schritt auf der Übersicht (`NextStep.swift`, getestet) |
| A15 | teilweise | jährliche Erinnerung, Prüfdatum je Raum; kein Vergleich über Zeit |
| A16 | erfüllt | Summen, Abgleich, PDF, Tabelle, Sicherung auf dem Gerät |
| A17 | erfüllt | Satz auf Begrüßung und Plan; Belegfotos ausdrücklich nicht übertragen |
| A18 | erfüllt | drei Fragen, alle genutzt |
| A19 ⛔ | offen (nicht prüfbar) | noch kein Rundgang, keine Fotos |
| A20 ⛔ | teilweise | eigene Variante, eigene Abhak-Liste; Fotovergleich mit Schwester-Apps steht aus |
| A21 ⛔ | offen | kommt aus dem Kern (Kern-Runde 1) |

### Teil B5 einzeln

| Punkt | Stand |
| --- | --- |
| 1 Spanne, Stufe, Quelle, Gutachter-Hinweis | erfüllt (Hinweis bei Wertsachen) |
| 2 Eigenes Wissen eingeben und neu auswerten | teilweise (nur vor dem Foto) |
| 3 Inventar-Felder, geschätzt/belegt getrennt | erfüllt |
| 4 Export immer frei | erfüllt |

### Aus dem Funktionsvergleich übernommen (Runde 1b)

| Punkt | Stand |
| --- | --- |
| Kaufdatum und Betrag aus dem Beleg-Foto vorschlagen | gebaut: Texterkennung nur auf dem iPhone (`ReceiptReader.swift`, Test `testReceiptParsing`); Belegfoto verlässt das Gerät nicht; Nutzer bestätigt |
| Erst aufnehmen, später ordnen | gebaut: „Nur Fotos ablegen“ (bis 20 Fotos, ohne KI, ohne Pflichtfelder); fehlende Angaben zeigt die Liste |
| Feld Garantie bis | gebaut: Eintrag, PDF, Tabelle, Sicherung (älteste Sicherungen bleiben lesbar) |
| Nach dem ersten Raum an die Sicherung erinnern | gebaut: nächster Schritt „Sicherung“, sobald etwas erfasst und nie gesichert ist |

## 11. Nächste Runde (Reihenfolge)

Habgut gehört zur Familie mit Champion **Wiederwert** (Entscheidung des Inhabers 28.11.). Nach dem Bau von Runde 5 nur
noch Soll, Vorlagen-Blatt, Rezept-Qualität und Fehler; keine großen Umbauten an Sammlung, Verlauf oder Sicherung,
die später der Familien-Baustein ersetzt.

1. Runde 6 (Messlatte Nr. 37, offener Zustand bleibt überall offen) mit dem nächsten geplanten Bau prüfen; Bildschirmfotos ansehen.
2. Beispiel-Einträge mit echten Fotos (selbst erzeugt oder frei nutzbar) statt gezeichneter Symbole (Muster aus der Wiederwert-Prüfung).
3. Schwebender Knopf im Raum ausgeblendet (`.hidesShellScanButton()`), mit Runde 5 gebaut.
4. Rezept-Qualität: Freigabe-Lauf mit Testfotos (Sperrfehler 1–5) und Direktvergleich mit ChatGPT (Nr. 24), sobald OpenAI-Läufe freigegeben sind.
5. Profil: Abschnitt „Abo“ mit Kündigen (Gegenprüfung).

## 12. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 8 | 2026-12-28 | offen | Nachprüfung „Funktion nach Umbau“, N1 bis N8 und K1 bis K8: Das offene Blatt hängt an der Kennung der Sache, Beträge gelten erst nach der Eingabe; Frage bei möglichen Doppelten; Teilmengen im Schadensfall; Belege aus Kamera, Mediathek und PDF; fremde Währung nie als Euro; Sicherung geht vor, wenn viel Neues ungesichert ist; Einlesen einer Sicherung schon beim Einstieg. Tests in `Tests/NachpruefungTests.swift` |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
| 1 | 2026-11-28 | 80 (nur Code) | Erste Fassung gebaut: alle Pflicht- und Vorsprungpunkte angelegt |
| 2 | 2026-11-28 | offen | Beweis „zweites Gerät“ als Test; kein Urteil über die Versicherungssumme, keine pauschale Frist, Faustregel und Wohnfläche gestrichen; heutiger Wert, Kaufpreis und Beleg getrennt; Wertsachen nach Art; Einlesen bringt Berichtigungen mit |
| 7 | 2026-11-30 | offen | Urteil Habgut 1 (Claude): Summen mit Schätzanteil gerundet mit „etwa“, genau nur bei eigener Angabe und Kaufpreis (Nr. 38); aus dem Foto gezählte Mengen „etwa 60“, antippbar, im PDF „geschätzt“; nur „sicher erkannt“ vorab angehakt (Nr. 37); Herkunft je Zeile im Bericht; Raum-Karte mit Raumnamen, ein Hauptknopf, andere Wege eingeklappt; Ergebnis ordnet den Raum nach dem Foto zu; kein Knopf über Export; PDF-Vorschau vor dem Teilen; Fotos und Belege als ZIP; Bildschirmfotos Schadensliste und PDF. Echte Beispielfotos beim Test-Strang angefragt |
| 6 | 2026-11-29 | offen | Messlatte Nr. 37: Ein Wert ist nur bestätigt, wenn er vom Nutzer stammt. Unsichere KI-Schätzungen heißen überall „KI-Schätzung, unsicher“ (Eintrag, Tabelle, PDF); Summe, Raum, Versicherung, Schadensliste und PDF zeigen dieselbe Zeile „Noch offen: … ohne Wert, … unsicher geschätzt“; Wertsache nur auf KI-Hinweis heißt „Wertsache? (KI-Hinweis)“. Fester Testfall `testOpenEstimateStaysOpenEverywhere` (bestätigen und zurücknehmen). Kein eigener Bau |
| 5 | 2026-11-28 | offen | Mehrere Fotos je Gegenstand (auch in Sicherung und PDF), Bericht einstellbar; Bau erst nach Wiederwert (Vorgabe Mac-Reihenfolge). Abdeckung etwa 85 % |
| 4 | 2026-11-28 | offen | Serienaufnahme, Blättern, Duplizieren, Einzel-PDF, stille Sicherung; Übersicht hing (Schrift-Verkleinerung im Summenblock), behoben. Abdeckung Vorlagen-Blatt etwa 75 % |
| 3 | 2026-11-28 | offen | Vorlagen-Blatt; Suche und Filter über alle Gegenstände, Garantie-Erinnerung und „Garantie endet bald“, Auswertung nach Warengruppe, Händler aus dem Beleg |
