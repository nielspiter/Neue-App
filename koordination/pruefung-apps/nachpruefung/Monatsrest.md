# Monatsrest (Quedo): unabhängige Funktionsprüfung
24.12. · `629c364be` gegen `b83bf1db` · Pfade ab `Apps/Monatsrest/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN. 1 schwerer und 4 mittlere Punkte.** Die Monatsrechnung selbst stimmt; falsch wird sie durch das Ändern großer Beträge (M1) und durch den neuen Kontoauszug (M2, M3).

## Schwer
- **M1 Beträge ab 1.000 schrumpfen beim Ändern auf 1 (alt, jetzt an mehr Stellen).** Das Feld wird mit Tausenderzeichen vorgefüllt (`Sources/L10n.swift:68`), gelesen wird aber nur ohne schmales Leerzeichen, geschütztes Leerzeichen und Apostroph (`Sources/Budget.swift:427-451`); `Decimal(string:)` nimmt dann nur den Anfang. Nachgerechnet: Frankreich „1 234,50“ → 1; Schweiz „1’234.50“ → 1; Österreich „1 234,50“ → 1; Polen und Portugal ab 10.000 → 12. Deutschland, Englisch, Niederlande, Spanien, Italien richtig. Es genügt, nur den Monatsbeginn zu ändern: `MonthValuesSheet.save` (V`ProfileView.swift:426-432`) macht aus 2.340 Einkommen 2. Ebenso Buchung (V`EntryEditView.swift:19`), Fixkosten (V`FixedView.swift:253`), Topf (V`PotsView.swift:221`), Einstieg (V`Einstieg.swift:70`). Keine Warnung. · **Lösung:** Eingabefelder ohne Tausenderzeichen vorfüllen (`.grouping(.never)`); `parse` entfernt alle Leerzeichen (auch U+00A0, U+202F) und ' ’ und verwirft Text mit Resten; Betrag nur übernehmen, wenn das Feld geändert wurde. Test: 780,50 · 1.234,50 · 12.846,90 hin und zurück in 8 Sprachen, de_CH, de_AT, fr_CH.

## Mittel
- **M2 Von Hand abgehakte Fixkosten zählen nach dem Kontoauszug doppelt.** Miete unter „Fix“ als bezahlt markieren, dann den Auszug einlesen: `free` lässt Buchungen mit `fixedID` weg (`Sources/StatementImport.swift:354`), `fixedMatch` überspringt gebuchte Termine (`:423`). Die Miete steht als „neu“ mit Haken da und wird noch einmal abgezogen. `STORE.md:43` verspricht „zählen nie doppelt“. `testStatementMatchesWhatIsAlreadyThere` prüft nur nicht abgehakte Fixkosten. · **Lösung:** Termin schon ohne `bankKey` gebucht und Betrag gleich → `.booked`, ohne Haken. Test dazu.
- **M3 Gehalt mitten im Monat zählt doppelt.** „Geld im Monat“ liegt immer auf dem Monatsbeginn (`BudgetStore+Views.swift:36`), Vorgabe ist der 1. Kommt das Gehalt zwischen dem 8. und 24., liegt es außerhalb der 6 Tage (`StatementImport.swift:415-416`) und kommt zusätzlich als neue Einnahme mit Haken: aus 2.340 werden 4.680. Ebenso bei mehr als 15 % Abweichung (Weihnachtsgeld). · **Lösung:** geplantes Gehalt irgendwo im selben Abrechnungsmonat zuordnen; größere Eingänge ohne Haken mit Frage „Ist das dein Gehalt?“. Test: Gehalt am 15., Beginn 1.
- **M4 Kontoauszug ist nur für deutsche und englische Köpfe brauchbar, wird aber in 8 Sprachen angeboten.** Namensspalten sind nur deutsch/englisch bekannt (`:142-146`). „Libellé“, „Concepto“, „Descrizione“, „Descrição“, „Naam tegenpartij“, „Opis operacji“ fehlen: jede Zeile heißt „Ohne Namen“, Kategorie „Sonstiges“. Tage als 20261218 (z. B. ING Niederlande) werden gar nicht gelesen (`:198-203`); dort steht außerdem das Vorzeichen in einer eigenen Spalte. · **Lösung:** diese Köpfe, JJJJMMTT und „Af/Bij“ ergänzen, je Land ein Test; bis dahin in fr, es, it, pt, nl, pl ehrlich „CAMT.053 empfohlen“.
- **M5 Datenschutz-Sätze stimmen nicht.** „Nur ein Bon-Foto geht … an den Erkennungsdienst“ (`profile.privacy`, 8 Sprachen): Mit gehen Sprache, Land, Währung und eine dauerhafte zufällige Kennung (Kern `AnalysisClient.swift:136-141`, `Sources/Recipe.swift:103`). Kamera, Ergebnis und Profil/Store sagen „dort nicht gespeichert“ (`scan.privacy`, `receipt.privacy`, `STORE.md:47`), die Zustimmung davor sagt richtig, der Dienst könne Anfragen kurz vorhalten. · **Lösung:** „Das Bon-Foto geht zum Lesen an den KI-Dienst, dazu Sprache, Land, Währung und eine zufällige Kennung. Wir speichern es nicht; der Dienst kann es kurz vorhalten.“ in App und `STORE.md`; `docs/monatsrest/privacy.html` („nichts davon wird gespeichert“, „nur Sprache, Land und Währung“; englisch fehlt die Kennung) und `STORE.md:264` angleichen.

## Klein
- **K1** CSV und CAMT desselben Zeitraums ergeben Doppel, weil Name/Zweck anders lauten und übernommene Zeilen nicht mehr verglichen werden (`:354,389`). Lösung: gleicher Tag und Betrag → „vielleicht schon da“, ohne Haken.
- **K2** Abgeschnittene CAMT-Datei wird teilweise gelesen, ohne es zu sagen (`:261`). Lösung: `parser.parse() == false` → Fehler.
- **K3** Verlängert sich ein Vertrag, bleibt das alte Ende stehen; die Erinnerung kommt nur beim ersten Mal (`Budget.swift:148`). Hinweis steht nur im Bearbeiten-Blatt. Lösung: nach Ablauf auf „Fix“ nach dem neuen Ende fragen.
- **K4** Termin vom kürzeren Monat auf den 31. verschoben landet dauerhaft auf dem 28. (`:134-139`).
- **K5** Tippflächen unter 44 pt: Kategorie im Auszug und Tag im Einstieg 30, Haken im Auszug 30 breit, Umschalter 40. VoiceOver: Zeilen in anderer Währung lassen sich antippen, ohne dass etwas passiert oder gesagt wird.
- **K6** Größte Schrift, „Ausgabe tippen“ (Foto): Kategorien liegen unsichtbar unter der Tastatur, kein Hinweis, wie man sichert.
- **K7** `STORE.md`: Test „Monats- oder Jahresabo“, vorgesehen nur fürs Jahr; Fremdsprachen beschreiben noch Tageslinie und „Balken = Rest“. Hilfe-Seite nennt „Stimmt“ und „Export CSV“, beides gibt es nicht mehr.

## Aufgaben
P1 behoben (V`PrivacyLock.swift:102-117`; ohne iPhone-Code kein Aussperren, `:29`) · **P2 teilweise** (M2–M4) · P3 behoben (`Budget.swift:99-106`) · P4 behoben, Rest K3 · P5 behoben (Aufteilen gratis, Tabelle passt; Inhaber bestätigt) · P6 behoben · P7 behoben · P8 offen, Guthaben, zählt nicht.

## Ohne Befund
Gehaltstag (31. wird 28.), Februar, 31., vierteljährlich/jährlich, Vertragsende, neuer Tag, Zeitzone. Auszug: Zeichensätze, Trennzeichen, Vorzeichen, zwei echte gleiche Buchungen, zweimal dieselbe Datei, Fremdwährung, PDF/ZIP. Sicherung: Abbruch, fremde und neuere Datei, Rückfrage vor dem Überschreiben, Gratisgrenze bleibt. Bezahlseite: Preis, Test nur bei Anspruch, Erinnerung Tag 5, Kündigung ehrlich. Verloren nur Kleines: anteilige Rücklage für Jahresverträge, Uhrzeit beim Ändern.
## Tests und Lauf
18 → 58, keiner verschwunden, alte Datei unverändert; echte Regeln. Lücken: M1 bis M4. Lauf 51433818829 selbst gelesen: grün, 58 Tests, 0 Fehler; App-Ordner (`92655a6c7`) und Kern (`c7631cc2e`) gleich dem Endstand. `testTrialReminderLeavesTimeToCancel` lief hier nicht (Kern „skipped“), aber für genau diesen Kern im Lauf 51381189771: bestanden, 106 Tests.
**Nur am iPhone:** Face ID, App-Umschalter, Mitteilungen, Kauf, VoiceOver, ob die Prüfliste nach der Dateiauswahl aufgeht, echte Bankdateien. **Inhaber:** Guthaben (P8), Gratis-Umfang, Preise, Kontaktangaben, Test nur fürs Jahresabo.

## Design Runde 1
Noten: leicht/modern 9 · menschlich statt KI 8 · eigenständig 8 · Klarheit 8 · Handwerk 7
Kurz: Eine Zahl, eine Kurve, ein Plus. Sehr ruhig und erwachsen. Abzug für zwei Stellen, an denen Bild und Zahl nicht dasselbe sagen (Kurve, Töpfe), für das Eintippen auf kleinen Geräten und für die größte Schrift.

**Muss bleiben:** große dünne Restzahl mit „99,67 € pro Tag“ (3-monat); randlose Kurve ohne Kasten, auch auf Begrüßung und Bezahlseite; Listen ohne Karten; genau eine Farbfläche für die Kündigungsfrist (7-fix); Plus in der Mitte; ehrliche Bezahlseite (10); ruhiger Hinweis im Minus (3c); Dunkel-Fassung.

**Monatsrest-D1 · Markenzeichen: die Restlinie** (3-monat, 40-dunkel-monat, 30-gross-monat, 3b)
Stört: Rechts von „Heute“ ist die Kurve leer. Die graue Schräge ist nirgends erklärt und läuft am Punkt vorbei. „99,67 € pro Tag“, der Kern der App, ist im Bild nicht zu sehen. „Heute“ steht rund 10 pt rechts neben dem Punkt (in 3b links daneben), das Monatsende ist nicht beschriftet.
Lösung: Vom Heute-Punkt eine gestrichelte Linie zur Nulllinie am letzten Monatstag (2 pt, Strich 2/Lücke 6, runde Enden, #6440CC, dunkel #A48BFA), Fläche darunter leer lassen. Ein kleiner offener Kreis (8 pt) je Tag nach heute auf dieser Linie. Graue Schräge auf dem Monatsschirm entfernen. „Heute“ mittig unter dem Punkt, rechts bündig „31.“ (12 pt, #5F6475); liegen Heute und Monatsende enger als 48 pt, nur „Heute“ zeigen. Im Minus (3c) entfällt die Linie. Beim Tippen eines Betrags (4b) wird „danach pro Tag“ mit derselben gestrichelten Linie (60 × 16 pt) eingeleitet.
Abnahme: 3-monat zeigt den Heute-Punkt und 8 Kreise (zusammen „noch 9 Tage“) bis „31.“; keine unbeschriftete graue Linie; „Heute“ und Punkt auf einer Senkrechten.

**Monatsrest-D2 · Ausgabe tippen: Kategorien sind der Speicherknopf, liegen aber verdeckt** (50-klein-tippen, 4b-tippen, 40-dunkel-tippen, 30-gross-tippen)
Stört: Ein Tipp auf die Kategorie speichert, doch auf dem kleinen Gerät sind nur 2 lesbar, die zweite Reihe steckt unter dem Ziffernblock; bei größter Schrift ist gar keine zu sehen, Speichern scheint unmöglich. „Lebensmittel“ ist lila gefüllt und wirkt schon gewählt.
Lösung: Kategorien als eine waagerecht rollende Reihe fest direkt über den Ziffernblock setzen (Höhe 52 pt, Abstand 8 pt, letzte angeschnitten). Alle gleich #F4F7FB, keine vorausgewählt; bei Betrag 0 mit 40 % Deckkraft. Überschrift „Kategorie wählen“ weg, darüber nur „Tippen zum Speichern“ (13 pt). „Wofür?“ und „Heute“ in eine Zeile. Bei größter Schrift: Wort „Betrag“ weg, Betrag höchstens 72 pt, Tag kurz „Heute“, Ziffernblock höchstens 220 pt hoch.
Abnahme: Auf allen vier Bildern ist die Kategorienreihe voll hoch sichtbar, nichts liegt halb unter dem Block.

**Monatsrest-D3 · Töpfe: Balken zeigt das Gegenteil der Zahl** (6-toepfe, 50-klein-toepfe, 20-toepfe-fr, 40-dunkel-toepfe)
Stört: Groß steht, was übrig ist (199 €), der Balken füllt sich aber mit dem Ausgegebenen. „Haushalt“ steht auf 0,00 € und hat den vollsten Balken. Rund 145 pt je Topf, auf dem kleinen Gerät passen nur zwei ganz ins Bild.
Lösung: Balken zeigt den Rest: links verankert, leert sich nach links; Heute-Strich beim noch übrigen Monatsanteil (9 von 31 Tagen = 29 %). Reicht die Füllung über den Strich, ist alles gut. Überzogen: leerer Balken, Betrag „−29,00 €“ in #C43D5A, darunter „von 60,00 €“, „29,00 € zu viel“ entfällt. Abstand Text zu Balken 12 pt, Topf zu Topf 32 pt.
Abnahme: Lebensmittel zu 47 % gefüllt, Haushalt leer mit −29,00 €; 5 Töpfe auf dem großen, 3 auf dem kleinen Gerät ganz sichtbar.

**Monatsrest-D4 · Größte Schrift: Bruch und verdeckter Preis** (30-gross-kontoauszug, 30-gross-bezahlseite)
Stört: „Kontoauszu/g prüfen“ bricht mitten im Wort; auf der Bezahlseite ist der Jahrespreis in der Auswahl vom Fußbereich verdeckt, das Häkchen halb abgeschnitten.
Lösung: Titel bei den Bedienungshilfen-Größen höchstens 44 pt und nie im Wort trennen, notfalls verkleinern bis 0,8. Bezahlseite: ab diesen Größen „Beispielpreise“ auf 17 pt begrenzen, Tarife vor die Vorteile setzen, nur der Knopf bleibt fest, der Abbuchungstext steht direkt darüber im rollenden Teil. Häkchen oben neben „Jährlich“ ausrichten.
Abnahme: „Kontoauszug“ in einer Zeile; „29,99 €“ in der Jahreskarte ohne Rollen lesbar.

**Monatsrest-D5 · Fixkosten: Erledigtes steht vor Offenem** (7-fix, 40-dunkel-fix, 20-fix-pt)
Stört: Vier bezahlte Posten mit kräftigen lila Haken ziehen den Blick, die zwei offenen kommen danach. Die Datumszeilen der bezahlten Posten sind zu blass (hell und dunkel).
Lösung: Offene zuerst, dann Zwischentitel „Bezahlt“ (15 pt). Haken dort als 16-pt-Strich in #6440CC ohne gefüllten Kreis; Text #5F6475, dunkel #A3A7B5, keine Deckkraft-Absenkung.
Abnahme: Handyvertrag und Streaming direkt unter der Frist; Datumszeilen mindestens 4,5:1 Kontrast.
