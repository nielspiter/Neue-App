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


# Monatsrest (Quedo): unabhängige Funktionsprüfung 10
24.12. · Programmstand `40eab6b48` (danach nur Fotos) gegen `629c364be` · Pfade ab `Apps/Monatsrest/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Zahlenlesen in Python nachgebaut; nichts bedient.

**Urteil: NICHT BESTANDEN. 1 mittlerer Punkt, nichts Schweres.** Der schwere Punkt (Beträge schrumpfen) und M2 bis M5 sind in ihrer beschriebenen Form behoben. Offen ist derselbe Doppelzähl-Fehler wie beim Gehalt, jetzt bei Fixkosten mit falschem Tag.

## Mittel
- **M1 Fixkosten zählen nach dem Kontoauszug doppelt, wenn der eingetragene Tag mehr als 6 Tage daneben liegt.** Der Einstieg gibt für jede Zeile „am 1.“ vor (V`Einstieg.swift:92`, Foto 1c). Wer nur Beträge einträgt, hat Strom 64 € am 1.; die Bank bucht am 15. ab. `inReach` lässt Ausgaben nur 6 Tage zu (`Sources/StatementImport.swift:456-459`), die Nachfrage benutzt dieselbe Schranke (`:503`). Die Zeile steht unter „Neu“ mit Haken: 64 € gehen zweimal ab, obwohl Betrag und Art genau passen. Gilt auch für abgehakte Fixkosten; `STORE.md:45` sagt „Abgehakte Fixkosten zählen nicht doppelt“, `:41` „fragt im Zweifel nach“. Kein Test prüft Fixkosten mit mehr als 6 Tagen Abstand. · **Lösung:** Für Ausgaben außerhalb der 6 Tage, aber im selben Abrechnungsmonat: gleicher Betrag oder (passende Art/Name und höchstens 15 % Abweichung) → `.ask`, ohne Haken. Beim „Ja“ den Tag der Fixkosten zum Übernehmen anbieten. Test: Strom 64 am 1., Auszug −64 am 15., einmal offen, einmal abgehakt; der Rest bleibt gleich.

## Klein
- **K1** Von Hand getippte Ausgabe mit späterem Datum als die Bankbuchung (gestern gekauft, heute mit „Heute“ getippt) gilt als neu: `isSame` erlaubt nur 0 bis 4 Tage danach (`StatementImport.swift:608`). Lösung: 1 bis 2 Tage davor → „vielleicht schon da“, ohne Haken.
- **K2** Weicht eine Abbuchung mit gleichem Namen über 15 % ab (Preiserhöhung, Nachzahlung), kommt sie ohne Frage mit Haken (`:508`). Lösung: bei Namensgleichheit immer fragen.
- **K3** `PrivacyInfo.xcprivacy` nennt nur UserDefaults (CA92.1). Der Kern liest Datei-Zeitstempel (`Packages/PhotoCore/…/AI/ResultCache.swift:40-41,62-65`): Kategorie `NSPrivacyAccessedAPICategoryFileTimestamp`, Grund `C617.1`, fehlt. Trifft keinen Nutzer, **muss aber vor dem Hochladen zu Apple hinein**.
- **K4** „Alle Daten löschen“ (V`ProfileView.swift:363-371`) lässt die zufällige Kennung im Schlüsselbund und eine geplante Test-Erinnerung (`core.trial`) stehen; `delete.message` nennt beides nicht (die Datenschutzseite nennt die Kennung). Lösung: Satz ergänzen: „Eine zufällige Kennung und die Erinnerung zum Gratis-Test bleiben.“
- **K5** Restlinie und große Zahl rechnen verschieden: „pro Tag“ teilt durch die Tage mit heute (900 € / 9 = 100 €), die Punkte fallen in 8 Schritten (112,50 €). Der Kommentar V`RampView.swift:77` („Jeder Schritt ist das pro Tag“) stimmt nicht. Lösung: Kommentar ändern oder den ersten Schritt für heute zählen.
- **K6** Tabellen mit „Umsatzart“ und Soll/Haben, ohne Spalte „Betrag“: „umsatz“ trifft als Wortanfang „Umsatzart“ (`:145`), Soll/Haben wird dann verworfen, die Datei heißt „nicht gelesen“. Falsch gezählt wird nichts, CAMT.053 wird empfohlen. Ob eine echte Bank so liefert, ist nicht geprüft. Lösung: „umsatz“ nur ganz oder „umsatz in/(“; ist der Betrag leer, Soll/Haben nehmen.

## Offene Punkte aus Prüfung 9
- **M1 behoben:** eine Lesefunktion (`Budget.swift:443-481`), eine Vorfüllung ohne Tausenderzeichen (`:486-513`), benutzt in Buchung, Bon-Änderung, Fixkosten, Topf, Einkommen, Einstieg; unverändertes Feld behält den Betrag.
- **M2 behoben** innerhalb von 6 Tagen (`StatementImport.swift:446-449,522`), sonst M1 oben. · **M3 behoben:** ganzer Abrechnungsmonat, Abweichung wird gefragt (`:456-466,505`). · **M4 behoben** im belegten Umfang (`:141-166,207,242`), Grenzen ehrlich in `APP.md`. · **M5 behoben:** App, `STORE.md`, Webseite.
- **K1 behoben** (`:546,560-565`) · **K2 behoben** (`:304`) · **K3 behoben** (V`FixedView.swift:90-114`) · **K4 behoben** (`Budget.swift:123-148`) · **K5 behoben** · **K6 behoben** (Foto 30-gross-tippen) · **K7 behoben**.

## Nachgerechnet, ohne Befund
- **Zahlen:** 1.000 · 1,000 · 1 000 · 1'000 · 1’000 · geschützt · schmal → 1000; 0,5 · ,5 · 0.500 → 0,5; 1.234,56 und 1,234.56 → 1234,56; −5, 1.23.4, 12abc → kein Betrag. Im Auszug: „-1.234,56 €“, „12.50-“, „(4.00)“ behalten das Minus.
- **Auszug im Kopf:** NL (Af/Bij, D/C), FR und IT (Soll/Haben), ES, PT, PL, CAMT mit Storno und Vorgemerktem. Zwei echte gleiche Zahlungen bleiben zwei; dieselbe Datei zweimal ergibt nichts Neues; CSV, dann CAMT nur als Vorschlag.
- Gehalt um den Monatswechsel (30.11. und 30.12. bei Beginn 1.) belegt je einen Termin. 28. bis 31., Februar, Rückkehr auf den 31., bezahlte Monate bleiben bezahlt. Töpfe: überzogen leer mit Minus, Summe zieht es ab. Neues Feld `dueDay` ist freiwillig, alte Daten lesbar; Mitternacht und Zeitzone unverändert.
- 8 Sprachen: gleiche Schlüssel und Platzhalter, kein Text fehlt. Verlorene Funktionen: keine.
- **Bezahlseite:** Preis und erste Abbuchung am Knopf, Test nur bei Anspruch, Erinnerung Tag 5 von 7, Kündigung bis 24 Stunden vorher. `STORE.md` nennt den Test nur fürs Jahr; „ohne Abo“ steht in keinem Kundentext.

## Tests und Lauf
58 → 82, keiner verschwunden. Geändert nur `testPotWarnsOnlyWhenFasterThanTheMonth`: Füllung zeigt jetzt den Rest (überzogen 0 statt 1). Berechtigt, die Warnregel selbst blieb, dazu 3 neue Zusicherungen; nicht abgeschwächt. Lücke: M1. Lauf 51515781059 selbst gelesen: grün, 82 Tests, 0 Fehler; App-Ordner `cdcf21364` und Kern `844cfbdbd` gleich dem Stand. Der Schritt „Kern-Tests“ wurde übersprungen, auch in Lauf 51381189771; dort liefen sie aber im Schritt „App bauen (Paketlotse)“ mit genau diesem Kern: 106 Tests, 0 Fehler, samt `testTrialReminderLeavesTimeToCancel`.

**Nur am iPhone:** Face ID, Mitteilungen, Kauf, VoiceOver, echte Bankdateien und Bons.
**Inhaber:** je eine echte Auszug-Datei, Guthaben für echte Bons, Preise, Test nur fürs Jahresabo in App Store Connect, Name, Anschrift, E-Mail.

## Design Runde 2
Noten: leicht/modern 9 · menschlich statt KI 9 · eigenständig 8 · Klarheit 9 · Handwerk 8

**Muss bleiben:** Kurve mit offenen Punkten bis zum Monatsende (3-monat, 1-begruessung, 10-bezahlseite); große dünne Zahl plus lila Tagesbetrag; Listen ohne Karten; Antippen der Kategorie speichert sofort (4c); ruhiger Minus-Zustand (3c); Kündigungshinweis als einzige Farbfläche (7-fix); offene Bezahlseite.
**Kein Handlungsbedarf:** Begrüßung, Monat hell und dunkel, Fixkosten, Kontoauszug, Vergleich, Buchungen, Bezahlseite.

## Aufgaben nach Wirkung
**Monatsrest-D1 · Markenzeichen: Die Kurve antwortet beim Tippen** (4b-tippen, 4c-tippen-betrag, 40-dunkel-tippen)
- Stört: Der 58 pt kleine Kurvenstummel ist bei 0 € und bei 23,40 € genau gleich, also nur Schmuck. Über und unter dem Betrag liegt tote Fläche. Gerade hier könnte die App zeigen, was eine Ausgabe mit dem Rest macht.
- Lösung: Stummel entfernen. Betrag 40 pt nach oben. Zwischen Betrag und „Wofür?“ die echte Restkurve ab heute bis Monatsende, randlos, 88 pt hoch: bisheriger Verlauf gepunktet in #D5CDF2 (dunkel #4A3D78), neuer Verlauf in #6442CE (dunkel #A08BFA) mit offenen Tagespunkten. Beim Tippen sackt der Heute-Punkt sichtbar ab (0,25 s, bei „Bewegung reduzieren“ ohne Animation). Damit auch kleine Beträge sichtbar sind: Ausschnitt so wählen, dass der Abstand mindestens 6 pt beträgt. Zeile „danach pro Tag 106,36 €“ bleibt darunter, Betrag in #6442CE. Kleines iPhone: 56 pt hoch. Größte Schrift: Kurve entfällt, Zeile bleibt.
- Abnahme: 4b zeigt eine Linie, 4c zwei klar getrennte; keine leere Fläche über 60 pt zwischen Betrag und „Wofür?“.

**Monatsrest-D2 · Überzogener Topf sieht leer aus** (6-toepfe, 50-klein-toepfe, 40-dunkel-toepfe)
- Stört: „Haushalt“ steht bei −29 €, der Balken ist nur grau. Das Wichtigste der Seite ist damit das Unauffälligste. Unter dem Namen fehlt als Einziges die zweite Zeile.
- Lösung: Bei Minus Balken von links in #C23B59 (dunkel #F0718C) füllen, Breite = Überzug ÷ Topfbetrag (29/60 = 48 %, höchstens 100 %), Heute-Strich weglassen. Unter „Haushalt“ in 13 pt #C23B59: „überzogen“. Keine rote Fläche, kein Symbol.
- Abnahme: Haushalt ist auf den ersten Blick als einziger Topf im Minus erkennbar, auch ohne die Zahl zu lesen.

**Monatsrest-D3 · Bon prüfen: Fußbereich deckt die Prüfung zu** (50-klein-bon; milder 8-bon, 40-dunkel-bon)
- Stört: Der feste Fuß nimmt auf dem kleinen iPhone fast ein Drittel ein. Ausgerechnet „Kategorie · bitte prüfen“ ist durchgeschnitten, kein Posten ist sichtbar.
- Lösung: Im festen Fuß nur Knopf (52 pt) und darunter mittig „Nicht buchen“ (15 pt, Trefferfläche 44 pt). Datenschutzsatz ans Ende des rollenden Inhalts unter die Posten. „Noch nicht gebucht“ streichen, der Untertitel „Bitte vor dem Buchen prüfen“ sagt es schon.
- Abnahme: 50-klein-bon zeigt die Kategorie samt „bitte prüfen“ vollständig; Fuß höchstens 120 pt.

**Monatsrest-D4 · Kategorien vor der Eingabe kaum lesbar** (4b-tippen, 40-dunkel-tippen, 50-klein-tippen, 30-gross-tippen)
- Stört: Blassgrau auf fast Weiß bzw. dunkelgrau auf Schwarz; „noch 176,25 €“ verschwindet. Dabei ist das vor dem Kauf die nützlichste Auskunft. „Tippen zum Speichern“ stimmt bei 0 € noch nicht.
- Lösung: Schrift auch ohne Betrag voll zeigen: Name #1E1E2A (dunkel #F2F2F7), Rest #5F6272 (dunkel #A9ACBA). Gesperrt nur durch fehlende Füllung mit 1-pt-Rand #E1E4EC (dunkel #343843); mit Betrag Füllung #F3F6FB. Text bei 0 €: „Erst Betrag, dann Kategorie“. Platzhalter „Wofür?“ auf #767A8A (dunkel #8E92A2).
- Abnahme: Alle Kategorien in 4b und 40-dunkel-tippen mit Kontrast mindestens 4,5:1.


# Monatsrest (Quedo): unabhängige Funktionsprüfung 11
24.12. · Programmstand `bce0d6a45` gegen `40eab6b48` · Pfade ab `Apps/Monatsrest/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Terminrechnung und Kurve in Python nachgebaut; nichts bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen, 5 kleine Punkte.** M1 ist behoben.

## Klein
- **K1 Falsche Zeile in der Frage bei zwei gleich teuren Verträgen derselben Art.** Netflix 12,99 und Spotify 12,99, beide „am 1.“, die Bank bucht Spotify am 15.: Beide gelten als gleich deutlich, es gewinnt der zuerst eingetragene (`Sources/StatementImport.swift:539,562`). Die App fragt „Gehört das zu Netflix?“; wer ehrlich „Nein“ sagt, zählt Spotify doppelt, denn nach dem richtigen Vertrag wird nicht mehr gefragt. Braucht gleichen Preis, gleiche Art und falschen Tag. · Lösung: in `doubt` Namensgleichheit vor bloße Art stellen (eigene Stufe vor `.clear`).
- **K2 Eine Antwort lässt sich nicht zurücknehmen.** Nach „Ja“ oder „Nein“ ist die Frage weg (`StatementImport.swift:418-431`, V`StatementReviewView.swift:228`). Bei einem Fehltipp bleibt nur, den Haken zu ändern oder die Datei neu einzulesen. · Lösung: die Frage in der Zeile merken und sie nach der Antwort antippbar lassen.
- **K3 Unbeantwortete Fragen bleiben beim Übernehmen still liegen.** Der Knopf sagt „6 übernehmen“, danach „Übernommen: 6“; offene Zeilen werden nicht erwähnt (V`StatementReviewView.swift:123`, V`RootView.swift:218`). Eine echte Ausgabe darunter fehlt dann im Rest, bis die Datei noch einmal gelesen wird. Oben steht „2 zu prüfen“, darum nur klein. · Lösung: am Knopf oder danach „2 noch offen“ zeigen.
- **K4 Bei „Ja“ zu schon Abgehaktem wird die Bankzeile nicht gemerkt** (`:424-426`). Passt der Name nicht, fragt derselbe oder ein überlappender Auszug jedes Mal wieder; doppelt gezählt wird nichts. · Lösung: den Fingerabdruck (`bankKey`) an die vorhandene Buchung schreiben.
- **K5 Die Kurve beim Tippen zeigt kleine Beträge alle gleich groß.** Bei 874 € Rest springt der Punkt für 1 €, 23,40 € und 60 € immer genau 6 pt; nur das Datum rechts ändert sich (V`SpendCurve.swift:36-45`; nachgerechnet bis 77 €, auf dem kleinen iPhone bis rund 146 €). Maßstab und Datum stimmen, gelogen ist nichts, aber die Größe des Betrags sieht man nicht. · Lösung: den Ausschnitt nennen („nächste 3 Tage“) oder die Spanne nur in wenigen festen Stufen wechseln.

## Offene Punkte aus Prüfung 10
- **M1 behoben** (`StatementImport.swift:529-550`, `Sources/BudgetStore+Views.swift:99`, V`RootView.swift:214-222`). Eigene Fälle siehe unten.
- **K1 behoben** (`:631-636,677`) · **K2 behoben** (`:565`), Grenze ehrlich: ohne Namen in der Zeile und über 15 % Abweichung bleibt sie neu · **K3 behoben** (C617.1) · **K4 behoben:** alle eigenen Schlüssel, Dateien, Bon-Fotos und Frist-Mitteilungen gehen; Kennung, Test-Erinnerung und Abo nennt der Text in 8 Sprachen (`Sources/DataEraser.swift`) · **K5 behoben** (V`RampView.swift:52-59`) · **K6 behoben** (`:135,146,187`).

## Nachgerechnet, ohne Befund
- **M1:** 96.146 Fälle im Nachbau der Terminrechnung: Monatsbeginn 1., 15., 25., 28.; Tag 1 bis 31; Bank an jedem Tag des Monats; offen und abgehakt; mit und ohne „künftig am …“; mit und ohne frühere bezahlte Monate; Februar, März, Jahreswechsel. Keine Abweichung in diesem, den vorigen und den zwei folgenden Monaten, auch bei Verschiebung um mehr als 15 Tage. „Rückgängig“ stellt überall den alten Rest her.
- **Zwei gleiche Beträge:** Jeder Termin fragt nur einmal, die zweite Zeile bleibt neu mit Haken. Einkauf mit dem Betrag offener Fixkosten nah am Termin wird zugeordnet; die Summe stimmt trotzdem, sobald die echte Abbuchung kommt.
- **Fragt die App zu oft? Nein:** höchstens eine Frage je Fixkosten-Zeile und Monat, bei sechs Zeilen „am 1.“ also einmalig bis zu sechs, einzeln zu beantworten; nach „künftig am …“ im nächsten Monat keine.
- **Kurve auf „Monat“:** je verbleibendem Tag mit heute ein Schritt von genau „pro Tag“, bis null; am ersten Tag so viele wie der Monat Tage hat, am letzten einer, im Minus keiner, bei eigenem Monatsbeginn ebenso (Foto 3b: 828,92 € am letzten Tag, ein Schritt).
- **Tippen:** gleiche Rechnung wie nach dem Buchen, auch Einnahme, Vormonat und Minus. Der Bon nutzt jetzt dieselbe Rechnung.
- **Alte Daten:** keine neuen Pflichtfelder. Mitternacht und Zeitzone unverändert (Fälligkeiten mittags). Verlorene Funktionen: keine; der doppelte Weg „Bearbeiten“ im Bon ist weg, „Ändern“ und die Zeilen bleiben.
- 8 Sprachen: je 363 Schlüssel, gleiche Platzhalter. VoiceOver nennt „überzogen“, Betrag und Tag; „Bewegung reduzieren“ greift bei beiden Kurven. Bei größter Schrift entfällt die Tipp-Kurve, die Zahl bleibt.
- **Bezahlseite, STORE.md, Datenschutz:** stimmen mit dem Code; der Doppelzähl-Satz und „fragt im Zweifel nach“ sind jetzt wahr.

## Tests und Lauf
82 → 92, keiner verschwunden, vier geändert. **testPotWarnsOnlyWhenFasterThanTheMonth:** überzogen 0,3 statt 0, folgt der neuen Darstellung, Warnregel unverändert. **testRampLeadsToZeroAtTheEndOfTheMonth:** strenger, prüft jede Stufe gegen „pro Tag“. **testFingerPicksTheDayBelowIt, testAxisNamesSitUnderTheirPoints:** folgen „Heute“ am Tagesanfang, die Tagwahl unter dem Finger ist gleich. Alle vier berechtigt, keiner abgeschwächt. Der M1-Test prüft echte Summen, aber nur 1. → 15. bei Monatsbeginn 1.; Lücke: größere Verschiebung, eigener Monatsbeginn, K1.
Lauf 51604640922 selbst gelesen: grün, 92 Tests, 0 Fehler; App-Ordner `515d1f7b7` und Kern `844cfbdbd` gleich dem Stand. „Kern-Tests“ übersprungen; dieser Kern lief laut Prüfung 10 mit 106 Tests grün.

**Nur am iPhone:** Auswahlblatt „künftig am …“ (auf keinem Foto), Bewegung der Kurve, Face ID, Mitteilungen, Kauf, VoiceOver, echte Bankdateien und Bons.
**Inhaber:** echte Auszug-Dateien, Guthaben für Bons, Preise, Test nur fürs Jahresabo in App Store Connect, Name, Anschrift, E-Mail.

## Design Runde 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Klarheit 8: In `6-toepfe` steht „Heute“ am 24. Dezember im linken Viertel, auf `3-monat` rechts bei drei Vierteln. In `4c-tippen-betrag` steht neben der Frage „Wofür?“ das Wort „Heute“.
- Handwerk 8: Der Heute-Punkt hängt sichtbar unter dem Linienende (`3c-monat-minus`, `1-begruessung`); der überzogene Topf zeigt einen halb vollen Balken (`6-toepfe`, `40-dunkel-toepfe`).

**Muss bleiben:** große dünne Zahl mit „109,29 € pro Tag“ darunter; Restlinie mit einem Punkt je verbleibendem Tag, randlos, ohne Karte; dieselbe Linie bei Einstieg, Eingabe und Bezahlseite; Rot nur bei Minus; Listen ohne Kästen und Symbole; Dunkelfassung; Vorschau „danach pro Tag“; ehrliche Bezahlseite.

## Aufgaben nach Wirkung
**Monatsrest-D1 (Markenzeichen): Töpfe laufen wie der Monat.** `6-toepfe`, `30-gross-toepfe`, `40-dunkel-toepfe`
- Stört: Balken und Marke zählen Restgeld und Resttage von links. „Heute“ liest sich dadurch wie der 8. statt der 24.
- Lösung: Jeder Topf wird eine kleine Restlinie auf der Zeitachse des Monats (links 1., rechts 31.). Schiene 10 pt hoch, #EFEFF4. Restgeld rechtsbündig füllen, #6440CC (dunkel #A48CF5): Breite = Rest / Topf. Heute-Marke 2 × 18 pt bei Tag 24 von 31, an derselben Stelle wie „Heute“ auf dem Monat. Beginnt die Füllung links der Marke, reicht das Geld; beginnt sie rechts davon, ist der Topf zu schnell leer. Unter dem ersten Balken „1.“ und „31.“ in 12 pt, #5F6475.
- Abnahme: „Heute“ steht in `6-toepfe` und `3-monat` auf derselben Höhe der Bildschirmbreite (± 4 pt); Lebensmittel ist von rechts zu 42 % gefüllt.

**Monatsrest-D2: Überzogener Topf ist leer.** `6-toepfe`, `40-dunkel-toepfe`
- Stört: „Haushalt −29,00 €“ hat einen zu 48 % gefüllten roten Balken und sieht aus wie „noch halb voll“, weil Füllung sonst Rest bedeutet.
- Lösung: Schiene leer lassen, nur am rechten Ende ein roter Abschluss 10 × 10 pt, #C23B57 (dunkel #EF7F93). Heute-Marke auch hier zeigen. Rote Zahl und „überzogen“ bleiben.
- Abnahme: Der überzogene Topf ist der einzige ohne Füllung.

**Monatsrest-D3: Frage und Antwort zusammen.** `4b-tippen`, `4c-tippen-betrag`, `4d-tippen-minus`, `50-klein-tippen-betrag`, `30-gross-tippen`
- Stört: Neben „Wofür?“ steht das Datum „Heute“; die Antworten (Kategorien) folgen erst zwei Zeilen tiefer. Dass sie zugleich speichern, steht nur in kleinem Grau darüber.
- Lösung, von oben: Betrag, Linie, dann eine Zeile „danach pro Tag“ links und 106,36 € rechts, Trennlinie, dann „Wofür?“ 17 pt #1E2130 mit „Tippen speichert“ 13 pt #5F6475 direkt dahinter, sofort darunter die Kategorien. Datum nach oben in die Zeile „Betrag“, rechtsbündig („Heute ⌄“, Tippfläche 44 pt); auf kleinen Geräten, wo „Betrag“ fehlt, rechts auf Höhe der Zahl. Zeile „Tippen zum Speichern“ entfällt. Bei Betrag 0 steht „erst Betrag eingeben“ an ihrer Stelle.
- Abnahme: Zwischen „Wofür?“ und den Kategorien steht nichts mehr; „Heute ⌄“ steht oben beim Betrag; auf dem kleinen iPhone passt alles über die Tasten.

**Monatsrest-D4: Heute-Punkt sitzt auf der Linie.** `3c-monat-minus`, `1-begruessung`, leicht auch `3-monat`
- Stört: Die Linie endet etwa 9 pt über dem Punkt, mit weißer Lücke. Das wirkt wie ein Zeichenfehler, gerade beim Minus.
- Lösung: Letzter Linienpunkt = Mittelpunkt des Heute-Punkts, Fläche bis zum selben Wert ziehen. Weißer Ring 2 pt statt breiter Aussparung. Im Minus den Punkt und das Linienstück unter null in #C23B57 zeichnen, wie schon in `4d-tippen-minus`.
- Abnahme: Linie läuft ohne Lücke in die Punktmitte; unter der Nulllinie ist sie rot.

Weitere Aufgaben habe ich nicht: Fixkosten, Vergleich, Buchungen, Bon, Kontoauszug, Bezahlseite und größte Schrift stören nicht.


# Monatsrest (Quedo) – Funktionsprüfung Runde 4, 25.12.
Programmstand `f6399e239` gegen `bce0d6a45`. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Quelltext, Tests, Lauf und einzelne Fotos (04, 06, 28, 29, 41, probe-50) gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: NICHT BESTANDEN. Nichts Schweres, 2 mittlere und 4 kleine Punkte offen.** Beide mittleren sind kleine Änderungen; danach reicht ein Mac-Lauf mit Fotos.

## Mittel
- **M1 Die Restlinie kann auf dem Startbildschirm ganz fehlen** (Foto 06; V`RampView.swift:149,157,162,177-179,209,218,226,231`).
  - Eingrenzung: Es fehlen genau die vier Teile, die an `drawn` hängen (Linie, Fläche, Heute-Punkt, offene Punkte). Nulllinie und Achse hängen nicht daran und sind da. Daten und letzter Tag scheiden aus: probe-50 zeigt dieselben Daten auf Französisch mit Linie.
  - Ursache: `drawn` startet bei 0; sichtbar wird alles nur, wenn das einmalige Einblenden in `onAppear` läuft und zu Ende kommt. Ob `onAppear` ausblieb oder das Einblenden stehen blieb, lässt ein Foto nicht erkennen; die Lösung ist in beiden Fällen dieselbe.
  - iPhone: möglich, nicht bewiesen. Der Code ist kein Foto-Code und läuft bei jedem Öffnen. Reiter wechseln oder Auge antippen dürfte die Linie zurückholen (Schluss aus dem Code). Zahlen und Listen bleiben richtig. Die Stelle ist alt, nicht aus Runde 4.
  - Lösung: `drawn`, `reduceMotion` und den ganzen `onAppear`-Block in `RampView` löschen; `RampDrawing(geometry: g)` ohne `drawn` aufrufen; `.opacity(...)` am `RampDot` streichen. In `RampDrawing` `drawn` samt `.opacity` und `.trim` entfernen. Das Einblenden entfällt ersatzlos. Der Vorschlag des Bauers (Einblenden als Zugabe darüber) geht nur, wenn die Linie darunter immer voll steht. Test: `RampView` mit `ImageRenderer` zeichnen und prüfen, dass Linienfarbe im Bild ist.
- **M2 „Ja, gehört dazu“ bei schon Abgehaktem lässt den alten Betrag stehen, obwohl das Blatt das Gegenteil sagt** (`StatementImport.swift:434,453`, `BudgetStore+Views.swift:123-129`, V`StatementReviewView.swift:387`).
  - Ablauf: Strom 64,00 € von Hand abgehakt, die Bank bucht 72,10 €. Die App fragt, darunter steht „Was dazugehört, ersetzt den geplanten Betrag“. Nach „Ja“ bleibt die Buchung bei 64,00 €. Bei 2.000 € Einkommen: Rest 1.936,00 € statt 1.927,90 €. Ohne vorheriges Abhaken stimmt es.
  - Der falsche Betrag ist älter als Runde 4. Durch K4 ist die Zeile jetzt gemerkt und fragt nie wieder, der Fehler bleibt also still stehen. `testSlightlyDifferentFixedCostAsks` (66,10 gegen 64) prüft nur, dass der Haken aus ist, nicht den Betrag.
  - Lösung: `StatementDraft.paid` um `abs(row.amount)` ergänzen; `mark` setzt `entry.amount` darauf und gibt die alte Buchung zurück; „Rückgängig“ schreibt diese ganz zurück statt nur `bankKey = nil`. Test: 64 abgehakt, 72,10 mit „Ja“, Rest 1.927,90; danach „Rückgängig“ 1.936,00.

## Klein
- **K1 „im Vormonat nichts“ stimmt im laufenden Monat nicht immer** (V`ComparisonView.swift:73`, neuer Text). Verglichen wird nur bis zum gleichen Tag. Foto 29 zeigt es: Freizeit „im Vormonat nichts“, die Beispieldaten haben am 26.11. Theater 34,00 €. Oben steht „bis zum gleichen Tag, ohne Fixkosten“, darum klein. Lösung: im laufenden Monat „bis dahin nichts“ (eigener Text, 8 Sprachen), `c.through != nil` durchreichen.
- **K2 „vielleicht schon da“ wird beim Übernehmen nicht genannt** (V`StatementReviewView.swift:62`). Oben zählt die Zeile als „zu prüfen“, unter „Noch offen“ und „Nicht gebucht“ fehlt sie. Lösung: `.maybe` ohne Haken mitzählen.
- **K3 Zahlung am Monatsende kann beim falschen Vertrag landen** (`StatementImport.swift:539`): Spotify fällig 1.1., gebucht 31.12., dazu Netflix mit gleichem Preis offen am 28.12. Der eigene Monat (1000) schlägt den Namen (100), gebucht wird still „Netflix“. Kommt die Netflix-Zeile in derselben Datei, stimmt die Summe. Lösung: Namenstreffer im Umkreis von 6 Tagen vor den eigenen Monat stellen.
- **K4 „im Jahr“ zählt beendete Verträge mit** (V`FixedView.swift:88`; alt). Lösung: nur Zeilen mit `nextDue(from: today) != nil`.

## K1 bis K5 der Prüfung 11
- **K1 behoben:** Name schlägt Art, gleich gute Verträge stehen alle zur Wahl, Gewähltes fehlt in den anderen Zeilen (Rest: K3 oben). **K2 behoben:** Zeile bleibt antippbar, Zurücknehmen stellt sie exakt wieder her. **K3 behoben** für Fragen (Rest: K2 oben). **K4 behoben:** Kennung wird gemerkt und beim Rückgängigmachen gelöscht (Nebenwirkung: M2). **K5 behoben:** fester Maßstab, 23,40 € springt 4,1 pt, 240 € 41,7 pt.

## „Topf ändern“ fehlte einmal
Nur Foto-Eigenheit. In Runde 3 öffnete der Foto-Weg `-shotOpen pot` das Blatt in `onAppear`, während der Reiter noch umschaltete. Jetzt wartet er 1,2 s (V`PotsView.swift:33-38`). Nutzer öffnen es durch Antippen, dieser Weg ist unverändert. Das passt zum Bild, gemessen ist es nicht.

## Funktionen alt gegen neu
Eigene Liste aus allen Knöpfen, Menüs, Schaltern, Feldern, Gesten, Blättern und Rückfragen beider Stände: keine Funktion verloren. 14 Texte sind weg, alle haben einen Nachfolger oder waren Beschriftung (Heute-Strich im Topf und „schneller als der Monat“ entfallen, dafür „wird knapp“). „Abbrechen“ ist ein Kreuz, „Und künftig am …“ ein Schalter, Notiz ein Verweis. Eine Bauer-Zeile stimmt nicht: „Beispiel“ steht auch in der echten App, beim leeren Topf; das ist ehrlich.
**Alte Daten lesbar:** `Budget.swift`, `Backup.swift` und das Speicherformat sind unverändert, ebenso die Schlüssel für Sprache, Aussehen, Sperre, Verbergen, Erinnerung und Einrichtung.

## Nachgerechnet
- 40.908 Kombinationen aus Tag und Monatsbeginn (2026 bis 2029, Beginn 1 bis 28; Monate mit 28 bis 31 Tagen, letzter Tag, Schaltjahr, Fixkosten am 31.): kein Fehler. 20.000 Zufallsmonate: Rest, Kurve und Tagesbetrag gehen auf, im Minus ist der Tagesbetrag 0.
- Foto 04: 2.340 − 1.375,02 − 500,70 = 874,32, durch 8 = 109,29. Topf 25 − 22 bei 8 Tagen = 0,38. „wird knapp“ schaltet genau unter drei Vierteln, am ersten und letzten Tag auf den Cent.
- Am Quelltext geprüft: Zeitzone (Fälligkeiten mittags), andere Währung (nie buchbar), Einlesen CSV und CAMT, Doppelte, Komma und Punkt. Außer M2 und K3 kein Befund. Doppelte Punkte: 8 Sprachen im Test. Kein weiterer Satz behauptet etwas, das die App nicht weiß.

## Tests und Lauf
92 → 112: 90 Namen gleich, 2 ersetzt, 20 neu. `testCurveWindowOnlyMagnifies` → `testCurveShowsTheTrueSizeOfTheAmount`, `testPotBarMarkAndWarningAgree` → `testPotWarningAgreesWithTheAmountPerDay`: folgen der neuen Darstellung und Warnregel. Keine Erwartung abgeschwächt; Lücken: M1, M2, K1.
Lauf 51744268246 selbst gelesen: grün, 112 Tests, 0 Fehler. App-Ordner `725eede6b` und Packages `c7631cc2e` gleich dem Programmstand. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK, 380 Schlüssel; zu dieser App nur 59 Hinweise „unbenutzt“ (vorher ebenso viele), die gezeigten sind zusammengesetzte Schlüssel und in Benutzung.
**Nur am iPhone:** Restlinie beim ersten Start, Bewegung, Face ID, Mitteilungen, Kauf, VoiceOver, echte Bankdateien und Bons.

## Design Runde 4 (Mittel 9/9/9/8/8)

### Prüfer 1
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

Stark: eine große Zahl, eine Linie bis Monatsende, offene Ringe für die restlichen Tage. Kaum Kästen, keine Symbolkreise; Hell, Dunkel und kleines iPhone sitzen sauber.
Klarheit 8: `04-monat-mitte` sagt nicht, ob „Demnächst“ (15,00 € und 12,99 €) schon abgezogen ist. Man zieht es im Kopf ein zweites Mal ab.
Handwerk 8: `06-monat-letzter-tag` hat rund 190 pt Leere, wo sonst die Linie steht (wirkt wie ein Ladefehler). In `probe-44-lang-toepfe` sehen alle überzogenen Töpfe gleich aus.

#### Aufgaben nach Wirkung (Maße in pt, Bildbreite etwa 400 pt)

**Monatsrest-D1 · Markenzeichen „Den Tag ziehen“** · `04-monat-mitte`, `16-tippen-betrag`
- Stört: Die Linie ist das Gesicht der App, aber nur zum Ansehen. Bei 23,40 € liegen alte und neue Linie in `16` fast aufeinander, die Wirkung ist nicht zu sehen.
- Lösung: In „Monat“ lässt sich der Heute-Punkt nach unten ziehen (Punkt 14, beim Ziehen 22, Greiffläche 44 × 44). Die Ringe rutschen mit, die alte Linie bleibt 1,5 stark in #B9ABE8 stehen. Die Zeile unter der großen Zahl wechselt zu „Heute 60 € ausgeben: danach 101,79 € pro Tag“ (Betrag 24, #6342CC). Schritte von 1 €, bei jedem Schritt leichtes Tippen spürbar. Loslassen öffnet „Ausgabe“ mit diesem Betrag, gebucht wird nichts von selbst. In `16` bekommt der Sprung mindestens 12 Höhe und links am Punkt die Beschriftung „−23,40 €“ (13, #6342CC). Für VoiceOver: Regler mit denselben Schritten.
- Abnahme: Neues Bild „Monat, Punkt gezogen“ zeigt großen Punkt, zwei klar getrennte Linien und den Satz mit Betrag; in `16` ist der Sprung ohne Vergrößern zu sehen.

**Monatsrest-D2 · Letzter Tag ohne Linie** · `06-monat-letzter-tag`
- Stört: Zwischen „für heute, den letzten Tag“ und der Achse steht nichts.
- Lösung: Verlauf des ganzen Monats zeichnen, Linie 3 in #6342CC, Fläche #F1EEFD, gleiche Höhe wie in `04`. Der Heute-Punkt (14) sitzt am rechten Rand auf 24 Abstand, keine Ringe. Fehlen Verlaufsdaten, entfällt das Feld samt Achse und „Zuletzt“ rückt auf 32 unter den Satz.
- Abnahme: Linie reicht von links bis zum Punkt über „Heute“; nirgends mehr als 40 leere Höhe zwischen Satz und Inhalt.

**Monatsrest-D3 · „Demnächst“ ist schon abgezogen** · `04-monat-mitte`, `05-monat-anfang`, `07-monat-minus`, `10-monat-so-gerechnet`
- Stört: Offene Fixkosten stehen unter dem Rest, als gingen sie noch davon ab. Auch „So gerechnet“ löst es nicht auf.
- Lösung: Rechts neben „Demnächst“, 8 Abstand, gleiche Grundlinie: „schon abgezogen“ (13, #5F6272). In `10` heißt die Zeile „Fixkosten, auch die offenen“. Bei großer Schrift rutscht der Zusatz unter den Titel.
- Abnahme: „schon abgezogen“ steht auf allen Monatsbildern mit „Demnächst“ und bricht auf dem kleinen iPhone nicht um.

**Monatsrest-D4 · Überzogen ist nicht ablesbar** · `25-toepfe-ueberzogen`, `probe-44-lang-toepfe`
- Stört: −40,75 € von 20 € und −29,00 € von 60 € zeigen denselben leeren rosa Balken; das wirkt wie „noch nichts ausgegeben“.
- Lösung: Bei Überzug steht die ganze Breite für das Ausgegebene: bis zur Topfgrenze #E9E9F0, darüber #BF3B55, an der Grenze ein 2 breiter, 16 hoher Strich in #20212B. Höhe 10 bleibt. Links unten „40,75 € über dem Topf“ statt „überzogen“, rechts oben entfällt dafür die Wiederholung: dort „60,75 €“ in #BF3B55, darunter „von 20,00 €“.
- Abnahme: „Ausgehen“ ist zu etwa zwei Dritteln rot, „Haushalt“ zu etwa einem Drittel; der Grenzstrich ist sichtbar.

**Monatsrest-D5 · Buchungen zu weit auseinander** · `21-buchungen`
- Stört: Fast jede Buchung hat eine eigene Datumszeile; nur sechs passen auf den Schirm.
- Lösung: Datumszeilen entfallen. Links eine 48 breite Spalte mit Tag (20, #20212B) und Wochentag (12, #5F6272), nur bei der ersten Buchung des Tages. Text beginnt bei 80, Zeilenhöhe 60, zwischen zwei Tagen eine 1 starke Linie #ECECF1. Bei größter Schrift bleibt die heutige Anordnung.
- Abnahme: Mindestens neun Buchungen vollständig sichtbar, das Datum steht links statt dazwischen.

### Prüfer 2
Geprüft: Blatt und 38 Einzelbilder (hell, dunkel, größte Schrift, kleines Gerät, lange Werte, Französisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** weißer Grund, eine große Zahl, eine Farbe, fast keine Karten. **Menschlich 9:** die Restlinie erzählt etwas; kurze Sätze, keine Symbolkästchen. **Eigenständig 9:** Linie mit einem offenen Punkt je Resttag ist im Haus einmalig, auch im Menüsymbol, auf Bezahlseite und Sperre.
- **Klarheit 8:** „Demnächst“ (04) sagt nicht, ob 15,00 € und 12,99 € schon von den 874,32 € abgezogen sind; beim Minus (07) fehlt ein konkreter nächster Schritt.
- **Handwerk 8:** 06 zeigt statt der Kurve ein rund 190 pt hohes Loch; bei 18 deutet die Fläche Geld an, das weg ist.
#### Aufgaben nach Wirkung
### Monatsrest-D1 · Kurve fehlt am letzten Tag (06-monat-letzter-tag)
Stört: zwischen „für heute, den letzten Tag“ und der Achse ist alles leer. Dieselbe Lage auf Französisch (probe-50) zeigt die Kurve. Also Aussetzer oder zu früh aufgenommen; Ursache klären.
Lösung: Kurve sofort im Endzustand zeichnen; eine Einblendung darf nur zusätzlich laufen und nie Voraussetzung der Anzeige sein. Linie 3 pt #6541CC, Fläche #F1EEFD, Heute-Punkt 14 pt wie in probe-50.
Abnahme: 06 zeigt Linie, Fläche und Punkt wie probe-50; drei Aufnahmen hintereinander sind gleich.
### Monatsrest-D2 · Markenzeichen: zwei Monate, zwei Linien (29-vergleich)
Stört: ausgerechnet der Vergleich lässt die Restlinie weg und zeigt gewöhnliche Doppelbalken.
Lösung: unter dem Satz „87,35 € mehr als im Vormonat …“ die Restlinien beider Monate übereinander, randlos, 150 pt hoch: Dezember 3 pt #6541CC mit Heute-Punkt und offenen Tagespunkten, November 2 pt #C9CBD6 bis Monatsende, ohne Fläche. Beide auf derselben Euro-Skala. Am heutigen Tag senkrechter Strich 1 pt zwischen den Linien, daneben „87,35 €“ in 15 pt #1C1C28. Dafür nur Ausgaben ohne Fixkosten abtragen, von gleicher Starthöhe, damit der Abstand genau dem Satz entspricht. Legende direkt an die Linien, Legendenzeile entfällt. Kategorien darunter mit nur einem Balken (6 pt) plus Text „11,85 € mehr“; grauer zweiter Balken entfällt. Ohne Vormonat (30) nur die Dezemberlinie.
Abnahme: 29 zeigt zwei Linien mit beschriftetem Abstand 87,35 €, darunter mindestens drei Kategorien.
### Monatsrest-D3 · Doppelt abgezogen? (04-monat-mitte, 05, 07)
Stört: unter dem Rest stehen kommende Kosten ohne Hinweis; viele ziehen sie im Kopf noch einmal ab.
Lösung: rechts neben „Demnächst“, 8 pt Abstand, auf gleicher Grundlinie „schon abgezogen“ in 14 pt #636675. „Alle“ bleibt rechts. Bei größter Schrift darunter.
Abnahme: in 04 steht „Demnächst schon abgezogen“ in einer Zeile, „Alle“ unverändert.
### Monatsrest-D4 · Minus ohne Ausweg (07-monat-minus)
Stört: zuerst kommt der Rat zur Schuldnerberatung, dann nur „Töpfe ansehen“. Wie man auf null kommt, fehlt.
Lösung: an der Stelle von „pro Tag“ in 17 pt #1C1C28: „Noch 8 Tage. Für null fehlen 285,68 €.“ Darunter „Töpfe ansehen“ 16 pt #6541CC. Der Beratungssatz wandert unter die Kurvenachse, 14 pt #636675, mit antippbarem Wort „Schuldnerberatung“ in #6541CC.
Abnahme: in 07 steht direkt unter der roten Zahl der Satz mit Resttagen und Fehlbetrag; die Kurve beginnt mindestens 20 pt höher.
### Monatsrest-D5 · Fläche zeigt Geld, das weg ist (18-tippen-danach-im-minus)
Stört: überall heißt die violette Fläche „noch da“; hier füllt sie bei −25,68 € das ganze Dreieck. Der rote Punkt liegt fast auf der Nulllinie.
Lösung: Fläche weglassen, alte Linie nur als 1,5 pt #C9CBD6. Senkrechter Abfall bis null 3 pt #6541CC, darunter #BE3E57. Nulllinie mit „0,00 €“ rechts (13 pt #636675) und mindestens 16 pt Abstand zum roten Punkt.
Abnahme: 18 hat keine violette Fläche, der rote Punkt liegt klar unter der beschrifteten Nulllinie.
### Monatsrest-D6 · Kleine Ausgabe bleibt unsichtbar (16-tippen-betrag)
Stört: bei 23,40 € liegen alte und neue Linie fast aufeinander; der schönste Moment der App verpufft.
Lösung: Skala ehrlich lassen, Wirkung als Satz: links „Danach pro Tag“, darunter „8 Tage je 2,93 € weniger“ in 14 pt #636675; rechts 106,36 € in 22 pt #6541CC. „statt 109,29 €“ entfällt.
Abnahme: in 16 ist „8 Tage je 2,93 € weniger“ ohne Umbruch lesbar, nur eine Zahl steht rechts.

### Prüfer 3
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** Weiß, eine Farbe, große dünne Zahl, fast keine Kästen (04, 21, 25).
- **Menschlich 9:** Keine Karte-an-Karte-Optik, knappe Sätze; die Kurve hat in jedem Zustand eine Aufgabe.
- **Eigenständig 9:** Kurve plus ein Ring je Resttag gibt es bei keiner anderen App des Hauses; sie trägt Start, Tippen, Bezahlseite und Sperre.
- **Klarheit 9:** Betrag, Tagesbetrag und Plus sind sofort verstanden. Kleine Lücken: D3, D4.
- **Handwerk 8:** In 06-monat-letzter-tag fehlt die Kurve ganz, rund 170 pt leere Fläche. Französisch (probe-50) und Polnisch (probe-63) zeigen sie bei gleichen Daten. Sonst sauber, auch dunkel, klein und mit größter Schrift.

Geöffnet: Blatt, 2 Vergleichsblätter, 39 Einzelbilder (Start, Monat, Tippen, Buchungen, Töpfe, Vergleich, Fixkosten, Bon, Kontoauszug, Bezahlseite, Profil, Sperre, Proben).

#### Aufgaben nach Wirkung
**Monatsrest-D1 · 06-monat-letzter-tag** – Zwischen „für heute, den letzten Tag“ und der Grundlinie ist nichts zu sehen. Ob App-Fehler oder zu früh ausgelöste Aufnahme, ist am Bild nicht zu erkennen.
Lösung: Ursache klären. Die Kurve muss im ersten Bild vollständig stehen; eine Einblendung darf nur die Linie nachzeichnen, nie bei leerer Fläche beginnen. Aufnahme erst nach Ende der Bewegung.
Abnahme: 06 zeigt Linie, Fläche #F1EEFD und Heute-Punkt wie probe-50; drei Aufnahmen nacheinander sind gleich.

**Monatsrest-D2 · Markenzeichen „Der Monat landet“ · 06, probe-50, probe-63** – Der letzte Tag ist der Höhepunkt der App, sieht aber aus wie jeder andere; die Punktlinie stürzt fast senkrecht auf null, als wäre das Geld weg.
Lösung: Nur am letzten Tag die gepunktete Linie und den Ring auf der Grundlinie weglassen. Die Kurve läuft bis zum rechten Textrand (25 pt Abstand) und endet im gefüllten Punkt (16 pt, #6340CB). Von dort eine senkrechte Klammer, 2 pt, #6340CB, bis zur Grundlinie: Ihre Höhe ist der Rest. Links daneben auf der Fläche, rechtsbündig, 12 pt Abstand: „bleibt übrig“, 15 pt, #1C1B29. Den Betrag nicht wiederholen. Einmalige Bewegung: Punkt landet, Klammer wächst in 0,4 s; bei „Bewegung reduzieren“ sofort fertig. Bei Minus keine Klammer, Bild wie 07.
Abnahme: 06 zeigt Fläche bis zum Heute-Punkt, Klammer und „bleibt übrig“, keine Punktlinie; 04 und 05 unverändert.

**Monatsrest-D3 · 29-vergleich** – Über 500,70 € steht nicht, was die Zahl ist; in Töpfe bedeutet die Zahl an derselben Stelle „übrig“, hier „ausgegeben“.
Lösung: Der Satz unter der Zahl beginnt mit der Bedeutung: „ausgegeben, ohne Fixkosten“ (17 pt, #5F6475). Zweite Zeile: „87,35 € mehr als im Vormonat bis zum gleichen Tag“ (15 pt, #5F6475). Der alte Satz entfällt.
Abnahme: „ausgegeben“ steht direkt unter 500,70 €; Kopf höchstens drei Textzeilen.

**Monatsrest-D4 · 27-toepfe-leer** – „Lebensmittel“ steht als Beispiel und gleich darunter noch einmal als Vorschlag; fünf Plus-Zeichen, ein großer Knopf und das Plus der Leiste stehen nebeneinander, der erste Schritt ist unklar.
Lösung: Über die Vorschläge „Womit fängst du an?“ (20 pt, #1C1B29). Den gefüllten Knopf „Topf anlegen“ durch die letzte Zeile „Eigener Topf“ mit Plus ersetzen, gleiche Zeilenhöhe 56 pt. Das Beispiel auf 50 % Deckkraft nur beim Balken, Texte bleiben voll lesbar.
Abnahme: Kein gefüllter Knopf im Inhalt, eine Liste mit sechs gleichen Zeilen, Beispiel klar von der Liste getrennt.

Mehr Aufgaben wären Geschmack. Mit D1 steigt Handwerk auf 9; D2 ist der Schritt darüber hinaus.


# Monatsrest (Quedo) – Funktionsprüfung Runde 5, 26.12.
Programmstand `f1d4daca8` gegen `f6399e239`. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Quelltext, Tests, Laufprotokolle und Fotos 06, 07, 18, 19, 25, 29, 48, 49, 51 gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen; 3 kleine Punkte.**

## Offen (alle klein)
- **N1 Vertrag nach dem Abhaken geändert: Der Kontoauszug lässt den alten Betrag still stehen** (`StatementImport.swift:533`, `:629-632`; alt, Rest von M2).
  - Ablauf: Strom 64,00 € abgehakt, danach im Vertrag auf 72,10 € geändert. Die Bank bucht 72,10 €. Weil das zum Vertrag passt, fragt die App nicht, sondern meldet „schon gebucht: Strom“. Die Buchung bleibt bei 64,00 €, bei 2.000 € Einkommen steht der Rest auf 1.936,00 € statt 1.927,90 €.
  - Klein, weil drei Schritte in dieser Reihenfolge nötig sind und „Fix“ den gebuchten Betrag zeigt. Aus dem Code abgeleitet, kein Test dafür.
  - Lösung: in `fits` bei abgehakten Terminen nur `paid == (slot.paid ?? slot.cost.amount)` gelten lassen. Dann kommt die Frage, und „Ja“ übernimmt den Bankbetrag wie bei M2. Test: 64 abgehakt, Vertrag 72,10, Bank 72,10, Frage, nach „Ja“ Rest 1.927,90.
- **N2 Letzter Tag: „bleibt übrig“ und „0,00 €“ können übereinander stehen** (V`RampView.swift:67-77`, `:188`, `:216-219`; neu).
  - Nur, wenn der Monat zwischendurch im Minus war und am letzten Tag wieder im Plus ist, etwa durch eine Einnahme. Dann erscheinen beide Texte rechts über der Nulllinie.
  - Nachgerechnet bei 176 pt: Start 900, Tief −100, Rest 300: „bleibt übrig“ liegt bei 120 bis 140, „0,00 €“ bei 129 bis 147. In allen 5 gerechneten Fällen überlappt es. Die Zahlen darüber stimmen.
  - Lösung: „0,00 €“ weglassen, wenn `g.bracket != nil`; die Klammer zeigt die Nulllinie schon. Ein Foto dieses Falls ergänzen.
- **N3 Notiz: Tastatur kommt vielleicht nicht von selbst** (V`EntryPadView.swift`, `noteLine`, `.task { noteFocused = true }`).
  - Der Bauer meldet es selbst: In drei Läufen fehlte auf Bild 19 die Buchstaben-Tastatur, das Bild im Satz stammt aus Runde 4. Ob es am iPhone auch passiert, ist offen. Es ginge nichts verloren, vermutlich hilft ein Tipp ins Feld.
  - Für das gleiche Muster beim Einkommen (Bild 02) hat er eine kurze Wartezeit eingebaut (`MRKeyboard.settle()`), bei der Notiz nicht. Lösung: dort ebenso `await MRKeyboard.settle()` vor `noteFocused = true`, dann am iPhone ansehen.

## Punkte der letzten Prüfung
- **M1 behoben.** `drawn` und `onAppear` sind weg. Linie, Fläche, Punkt und offene Punkte hängen an keiner Bewegung mehr. In der ganzen App gesucht: Die drei verbliebenen `onAppear` steuern keine Anzeige, die zwei `withAnimation` blenden nur die Rückgängig-Zeile aus. Der Test zeichnet das Bild ohne Bildschirm und prüft jede Spalte.
- **M2 behoben.** „Ja“ setzt den Bankbetrag, „Rückgängig“ schreibt die ganze alte Buchung zurück, auch mit neuem Abbuchungstag. Rest 1.936,00 → 1.927,90 → 1.936,00, Topf 36,00 → 27,90 → 36,00. Die Antwort vor dem Übernehmen zurückzunehmen ändert nichts. Nochmaliges Einlesen meldet „schon übernommen“. Rest eines Nebenfalls: N1.
- **K1 behoben:** laufender Monat „bis dahin nichts“, ganzer Monat „im Vormonat nichts“, 8 Sprachen. **K2 behoben:** „vielleicht schon da“ ohne Haken zählt als offen, im Fuß und nach dem Buchen. **K3 behoben:** Name nah am Termin schlägt den Monat, das Gehalt bleibt in seinem Monat. **K4 behoben:** „im Jahr“ nur mit nächster Fälligkeit.

## Besonders geprüft
- **Vergleich zweier Monate:** 6.000 Zufallsfälle (Monatsbeginn 1 bis 28, kurzer Vormonat, laufender und frühere Monate, leer bis 60 Buchungen): Der Abstand der Linien ist immer genau der Betrag im Satz. Beide starten gleich hoch, gleicher Maßstab. Der Betrag am Abstand lag bei 393 und 375 pt nie auf einer Linie. Foto 29: 87,35 € im Satz und am Abstand.
- **„schon abgezogen“:** Die Liste enthält nur offene Fixkosten des laufenden Monats, und genau diese stecken im Rest. Ohne Einnahmen steht der Zusatz nicht da. „auch die offenen“ nur, wenn etwas offen ist.
- **Fehlbetrag im Minus:** immer der Rest ohne Vorzeichen, am letzten Tag „Letzter Tag.“ statt „1 Tage“. Mit verborgenen Beträgen „•••“. Fotos 07 und 48 stimmen.
- **Letzter Tag:** Punkt am rechten Rand, Klammer so hoch wie der Rest, bei genau null keine Klammer, im Minus wie an anderen Tagen, auch bei Monatsbeginn 25. Rest von N2 abgesehen kein Befund.
- **Tippen:** „8 Tage je …“ ist genau der Unterschied der angezeigten Tagesbeträge (40.000 Fälle). Buchung in einem anderen Monat: kein Satz.
- **Überzogener Topf:** Foto 25: 89,00 von 60,00, „29,00 € über dem Topf“, Grenze an der richtigen Stelle.
- Behauptungen: kein neuer Satz sagt etwas, das die App nicht weiß.

## Funktionen alt gegen neu
Eigener Abgleich aller Knöpfe, Menüs, Schalter, Blätter und Rückfragen: nichts verloren. Einziger geänderter Knopf: „Topf anlegen“ bei leeren Töpfen heißt jetzt „Eigener Topf“ mit demselben Weg. Entfallen sind nur Anzeigen: „statt 109,29 €“ (jetzt Unterschied in Worten), der graue Vormonatsbalken je Kategorie (Unterschied steht weiter als Zahl da), „überzogen“ (jetzt mit Betrag).
**Alte Daten lesbar:** Speicherformat, Sicherung und Schlüssel der Einstellungen unverändert.

## Tests und Lauf
112 → 129: alle 112 Namen noch da, 17 neu. Geänderte Erwartungen folgen der neuen Darstellung (letzter Tag ohne Schritt und Punkt bei 369, „1,00 € über dem Topf“, neue Angabe „laufender Monat“), nichts abgeschwächt.
Lauf 51830270313 selbst gelesen: grün, 129 Tests, 0 Fehler, Stand `55a1dc8a2`. App-Ordner `91fa4f077` und Packages `c7631cc2e` gleich dem Programmstand. Lauf 51788322988 ebenso grün mit 129; bei 51817211866 ist der Testschritt grün, eine Zahl war auch für mich nicht zu lesen. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.
**Nur am iPhone:** Notiz-Tastatur (N3), Bewegung, Face ID, Mitteilungen, Kauf, VoiceOver, echte Bankdateien und Bons.

## Design Runde 5 (Mittel 9/9/9/8/9)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

Geprüft: Blatt + 20 Einzelbilder (hell, dunkel, klein, größte Schrift).
Eindruck: Eine Zahl, eine Linie, die bis zum Monatsende hinabperlt. Die Perlen je Resttag sind ein eigenes Markenzeichen und ziehen sich bis in die Eingabe.
Klarheit 8, weil: In probe-05-dunkel-toepfe bedeutet die große Zahl viermal „noch übrig“, bei „Haushalt 89,00 €“ aber „ausgegeben“. In 29-vergleich steht „ausgegeben“, die Linie fällt aber, statt zu steigen, und nichts erklärt sie.

#### Aufgaben nach Wirkung
**Monatsrest-D1 – Töpfe: eine Zahl, eine Bedeutung** (probe-05-dunkel-toepfe, 25-toepfe-ueberzogen)
- Stört: Überzogener Topf zeigt die Ausgabe (89,00 €) an der Stelle, an der sonst der Rest steht.
- Lösung: Rechts „−29,00 €“ (22 pt, hell #B83A52, dunkel #F2758C). Links darunter „89,00 € ausgegeben“ 14 pt, rechts wie bisher „von 60,00 €“. Balken unverändert.
- Abnahme: Rechts steht in jeder Zeile der Rest, im überzogenen Topf mit Minus.

**Monatsrest-D2 – Vergleich: Linie und Zahl zusammenbringen** (29-vergleich, probe-06-dunkel-vergleich)
- Stört: Große Zahl „ausgegeben“, darunter eine fallende Linie; der Kern (87,35 € mehr) steckt in einer grauen dritten Zeile.
- Lösung: „87,35 € mehr“ als große Zahl (52 pt), darunter 17 pt „ausgegeben als im November bis zum 23.“; „500,70 € ohne Fixkosten“ als graue Zeile 15 pt. Kurve als Ausgabenkurve steigend zeichnen (Start unten links bei 0). Die Zeile mit den Punkten entfällt; „Dezember“ und „November“ 13 pt direkt an die Linienenden.
- Abnahme: Beide Linien steigen, die höhere ist der teurere Monat; keine Legende mehr.

**Monatsrest-D3 – Markenzeichen in der Eingabe spürbar machen** (16-tippen-betrag, probe-33-klein-tippen-betrag)
- Stört: Alte und neue Linie liegen bei 23 oder 60 € fast aufeinander; die Grafik belegt ein Viertel des Bildschirms und zeigt kaum etwas.
- Lösung: Statt der Gesamtlinie die Resttage als 8 Perlen nebeneinander (je 20 pt, #6540CC), die von oben um den Anteil geleert werden, den die Ausgabe vom Tagesgeld nimmt: Anteil = Minderung je Tag geteilt durch bisheriges Tagesgeld, mindestens 2 pt sichtbar. Bei mehr als 12 Resttagen je Perle kleiner (min. 8 pt). Direkt darunter „106,36 € pro Tag“ 28 pt, „je 2,93 € weniger“ 15 pt.
- Abnahme: Zwischen 23,40 € und 60 € ist der Unterschied in der Grafik mit bloßem Auge sichtbar; die Grafik ist höchstens 60 pt hoch.

**Monatsrest-D4 – Monatsende bei größter Schrift** (probe-14-groesste-schrift-monat, probe-19)
- Stört: „31. Dez.“ fehlt, die Linie läuft ins Unbenannte.
- Lösung: „1. Dez.“ weglassen, dafür links „Heute“ unter dem Punkt (rechtsbündig dazu) und rechts „31.“ am Rand, beide 20 pt.
- Abnahme: Unter dem Ende der Perlenlinie steht ein Datum, ohne Überlappung.

**Monatsrest-D5 – Bezahlseite entlasten** (43-bezahlseite, probe-40-klein-bezahlseite)
- Stört: Zwei graue Absätze plus dreizeiliger Fuß; die Vorteile oben sind nur zwei blasse Textzeilen.
- Lösung: Vorteile 20 pt, rechts „statt 3“ und „statt 10“ in 17 pt #6540CC. Absatz „Alles andere bleibt gratis“ als dritte Zeile „Alles andere bleibt gratis“ ohne Aufzählung. Erinnerungssatz und Abbuchungstext bleiben.
- Abnahme: Zwischen Preisfeldern und Links steht nur noch ein grauer Satz.

### Prüfer 2
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

Begründung
- Leicht, menschlich, eigenständig: Die Monatslinie, die ab heute in eine Perle je verbleibendem Tag übergeht (01-begruessung, 04-monat-mitte), macht den Monatsrest greifbar. Im Minus kippt sie unter null (07-monat-minus).
- Klarheit 8: In 16-tippen-betrag fehlt ein sichtbarer Abschluss. Dass eine Kategorie sofort speichert, steht nur klein und grau daneben; weitere Kategorien liegen abgeschnitten rechts.
- Handwerk 8: „Beispielpreise“ steht neben dem Titel der Bezahlseite (43-bezahlseite, probe-40) und wirkt unfertig. In probe-16-groesste-schrift-tippen sind die Zifferntasten kleiner als der übrige Text.

Aufgaben nach Wirkung
**Monatsrest-D1** · 16-tippen-betrag, probe-33-klein-tippen-betrag
- Stört: Man sucht nach dem Betrag einen Speichern-Knopf; die Kategorien sehen wie Filter aus.
- Lösung: Überschrift „Wofür? Antippen und fertig“ (17 pt, #1E1B2E, ohne grauen Zusatz). Kategorien zweizeilig, je 3 gleich breite Felder à 56 pt, letztes Feld „Mehr“. Fläche #F1EEFC, Schrift #1E1B2E. Der Platz kommt aus der Grafik: Höhe von etwa 160 auf 90 pt. Nach dem Antippen erscheint ein Haken im Feld, bevor sich die Seite schließt.
- Abnahme: Sechs Felder sind ohne Wischen ganz sichtbar, keines ist am Rand abgeschnitten.

**Monatsrest-D2** · 43-bezahlseite, probe-40-klein-bezahlseite
- Stört: „Beispielpreise“ neben „Quedo Premium“ verunsichert genau an der Stelle, an der Vertrauen zählt.
- Lösung: Wort in der Fassung für Kunden entfernen und echte Store-Preise zeigen; Titel allein in der Zeile.
- Abnahme: Rechts vom Titel steht nur das Schließen-Kreuz.

**Monatsrest-D3** · 04-monat-mitte (Markenzeichen)
- Stört: Die Perlen sind das eigene Bild der App, aber nur 8 pt klein und ohne Funktion.
- Lösung: Perlen auf 12 pt vergrößern, bei höchstens 10 Resttagen 16 pt. Jede Perle ist antippbar und zeigt Tag und Betrag („Sa. 26. Dez. · 109,29 €“). Tage mit Fixkosten sind gefüllt (#6341CC). Beim Buchen rutscht die heutige Perle auf die feste Linie.
- Abnahme: Acht Perlen sind einzeln zählbar, die Perlen am 27. und 28. Dezember sind gefüllt.

**Monatsrest-D4** · probe-16-groesste-schrift-tippen
- Stört: Ziffern im Tastenfeld etwa 22 pt, der Text darüber über 30 pt.
- Lösung: Ziffern bei Großschrift 34 pt, Zeilenhöhe 60 pt. „Danach pro Tag“ und Betrag in eine Zeile, die Zeile „8 Tage je …“ entfällt dort.
- Abnahme: Die Ziffern sind mindestens so groß wie „Danach pro Tag“.

**Monatsrest-D5** · 21-buchungen
- Stört: Vor fast jeder Buchung steht eine eigene Datumszeile; nur sechs Buchungen passen auf den Schirm.
- Lösung: Datum als linke Spalte (52 pt breit, „22. Dez.“, 13 pt, #6B6880) nur bei der ersten Buchung des Tages, Zeilenhöhe 60 pt, Tagesüberschriften entfallen.
- Abnahme: Mindestens neun Buchungen sind ohne Rollen sichtbar.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

Gesehen: Blatt und 33 Einzelbilder (hell, dunkel, klein, größte Schrift, lange Beträge).
Stark: Eine Zahl, eine fallende Linie, für jeden Resttag ein Ring. Beim Tippen bewegt sich die Linie mit; das hat kein anderes Haushaltsbuch so.
Klarheit 8 wegen 16-tippen-betrag (nach dem Betrag fehlt ein erkennbarer Weg zum Speichern) und 25-toepfe-ueberzogen (der rote Balken liest sich anders als alle übrigen).

#### Aufgaben nach Wirkung
**Monatsrest-D1 · 16-tippen-betrag, probe-33-klein-tippen-betrag**
- Stört: Wer 23,40 getippt hat, sucht „Speichern“. Dass die grauen Kästchen buchen, steht nur klein und grau daneben („Tippen speichert“).
- Lösung: Überschrift „Wofür? Tippen speichert“ ersetzen durch „23,40 € buchen auf“ (17 pt halbfett, #1D1B26). Sobald ein Betrag steht, werden die Kästchen Violett hell #F1EEFD mit Schrift #6541CC und einem Pluszeichen vor dem Namen; ohne Betrag bleiben sie weiß mit Rand.
- Abnahme: Mit Betrag sind die Kästchen als Knöpfe in Violett erkennbar, der Betrag steht in der Zeile darüber.

**Monatsrest-D2 · 25-toepfe-ueberzogen, probe-44-lang-toepfe**
- Stört: Violett heißt „noch da“, Rot läuft von rechts und heißt „zu viel“; links bleibt Grau, obwohl dieser Teil ausgegeben ist. Rechts steht „89,00 €“ ohne Wort, wo sonst „noch“ steht.
- Lösung: Überzogener Topf: Spur ganz leer (#EFEEF3), am linken Ende ein roter Strich 3 pt breit, 14 pt hoch (#C43D56). Rechts „29,00 € drüber“ in Rot, 22 pt, darunter „von 60,00 €“; links „89,00 € ausgegeben“ in Grau.
- Abnahme: Kein Balken füllt sich von rechts; die große rote Zahl nennt den Überzug.

**Monatsrest-D3 · probe-16-groesste-schrift-tippen**
- Stört: Es sind nur anderthalb Kategorien zu sehen, die übrigen muss man seitlich suchen.
- Lösung: Bei großen Schriftstufen „8 Tage je 2,93 € weniger“ streichen und „Danach pro Tag 106,36 €“ in eine Zeile setzen; im freien Platz die Kästchen zweireihig mit seitlichem Rollen.
- Abnahme: Mindestens drei Kategorien sind ohne Rollen sichtbar.

**Monatsrest-D4 · 07-monat-minus**
- Stört: „−285,68“ und direkt darunter „Für null fehlen 285,68 €“ sagen dasselbe.
- Lösung: Zeile ersetzen durch „Noch 8 Tage. Haushalt liegt 29,00 € drüber.“, der Topfname in #6541CC führt zum Topf; „Töpfe ansehen“ entfällt.
- Abnahme: Der Betrag steht nur noch einmal, die Zeile nennt eine Ursache.

**Monatsrest-D5 · 04-monat-mitte (Markenzeichen steigern)**
- Lösung: Ringe in der Linie antippbar: Finger auf einen Resttag, der Ring füllt sich (#6541CC, 12 pt), darüber steht „Sa. 27. Dez., noch 546,45 €“. Fällige Fixkosten sitzen als kleiner Querstrich am Ring ihres Tages. Kein neuer Kasten.
- Abnahme: Neues Bild mit gewähltem Ring, Betrag darüber und Strichen am 27. und 28. Dezember.


# Monatsrest (Quedo) – Funktionsprüfung Runde 6, 26.12. (zweite)
Programmstand `6372c9cc1` gegen `f1d4daca8`. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Quelltext, Tests, Laufprotokoll und Fotos 19, 20, 25, 29, 50, 52, 53, 54, probe-16, -32, -42, -78 gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen; 2 kleine Punkte.**

## Offen (beide klein)
- **K1 Töpfe hinter „Mehr“ zeigen beim Tippen keinen Rest mehr, auch keinen überzogenen** (V`EntryPadView.swift:240-244`, `:276`; neu).
  - Vorher trug jedes Feld der rollenden Reihe den Rest seines Topfs. Jetzt gibt es fünf Felder, und in der Liste „Mehr“ steht nur der Name.
  - Beleg in den Beispieldaten: Der Topf Haushalt ist um 29,00 € überzogen (Foto 25). Beim Tippen fehlt er unter den fünf Feldern (Foto 54), dafür steht dort „Kleidung“ ohne Topf. Wer „Mehr“, „Haushalt“ wählt, bucht ohne Hinweis.
  - Verstärkt wird es durch `BudgetStore.swift:131`: Die Liste „zuletzt benutzt“ wird mit sechs festen Vorschlägen aufgefüllt, und diese stehen vor den Töpfen. Nachgerechnet: neu angefangen, Töpfe für Kleidung, Gesundheit und Kinder, dann liegen alle drei hinter „Mehr“.
  - Klein, weil jede Kategorie erreichbar bleibt, richtig gebucht wird und der Stand unter „Töpfe“ richtig ist.
  - Lösung: in „Mehr“ den Rest als zweite Zeile zeigen (`Button { save(c) } label: { Text(c.title); Text(level.rest(…)) }`). Dazu Kategorien mit Topf vor die nie benutzten festen Vorschläge stellen.
- **K2 Doppelt buchen ist nur über die Oberfläche gesperrt, nicht in `save` selbst** (V`EntryPadView.swift:67`, `:313-338`).
  - Der normale schnelle Doppeltipp ist abgefangen: `done` wird sofort gesetzt, danach nimmt die Seite keinen neuen Tipp an.
  - Offen bleibt: zwei Finger lassen zwei Felder fast gleichzeitig los. `allowsHitTesting` stoppt eine schon begonnene Berührung nicht sicher. Dann entstünden zwei Buchungen, und „Rückgängig“ nähme nur die letzte zurück. Aus dem Code abgeleitet, nicht vorgeführt; im alten Stand ebenso möglich.
  - Lösung: erste Zeile in `save`: `guard done == nil else { return }`.

## Punkte der letzten Prüfung
- **N1 behoben** (`StatementImport.swift:534`). 64,00 abgehakt, Vertrag 72,10, Bank 72,10: Frage, nach „Ja“ Rest 1.927,90, „Rückgängig“ stellt alles her. Bucht die Bank 64,00, wird es ohne Frage erkannt. Noch offen gilt weiter der Vertragsbetrag. Ohne Namen in der Bankzeile wird ebenfalls gefragt. Nochmaliges Einlesen: „schon übernommen“.
- **N2 behoben** (V`RampView.swift:68`). „0,00 €“ und die Klammer schließen sich aus, Foto 53 stimmt. Bei genau null oder im Minus bleibt die Beschriftung.
- **N3 behoben, soweit ohne Gerät prüfbar.** Wartezeit, einmal nachfassen, die ganze Zeile antippbar. Der Test öffnet ein echtes Fenster; die Tastatur kommt und bleibt. Foto 19 zeigt sie.

## Besonders geprüft
- **Buchen mit einem Tipp:** Gespeichert wird vor dem Haken. Wird die App in den 0,35 s beendet, ist die Buchung da. ✕, Tasten, Tag und Notiz sind in dieser Zeit gesperrt, die Zahlen bleiben auf dem Stand der Vorschau und springen nicht.
- **Betrag leer, „0“ oder „0,00“:** kein Buchen, der Hinweis „erst Betrag eingeben“ wird rot, auch aus „Mehr“ heraus.
- **Falsche Kategorie:** Danach steht „23,40 € gebucht · Lebensmittel · Rückgängig“ 6 s da (VoiceOver 20 s). Alternativ die Buchung antippen und die Kategorie ändern. `EntryEditView` ist unverändert, das Bearbeiten alter Buchungen also auch.
- **Notiz und Tag** sind in beiden Schriftgrößen erreichbar; auch bei offener Notiz bucht der Tipp auf ein Feld samt Notiz.
- **„Mehr“:** 5.000 Zufallsfälle: alle 20 Ausgabe-Kategorien immer genau einmal da. Einnahme: zwei Felder, kein „Mehr“.
- **Töpfe:** Foto 25 stimmt: 89,00 von 60,00, „zu viel 29,00 €“. Der überzogene Balken ist leer mit rotem Strich. Ist die Summe aller Töpfe unter null, wechselt der Satz auf „Zu viel ausgegeben, von …“.
- **Vergleichslinien:** 19.002 Zufallsfälle, vier Breiten: Abstand gleich dem Betrag im Satz, die höhere Linie ist immer der teurere Monat, der Betrag liegt nie auf einer Linie und nie außerhalb des Bildes. Fotos 29 und 50 stimmen.
- **Kommende Tage:** 20.000 Fälle: Tag und geplanter Rest passen zu „pro Tag“, der letzte Tag endet bei null. Foto 52: 27. Dez. 437,16 € richtig. „schon abgezogen“ nennt nur offene Ausgaben, nie das Gehalt. Um Mitternacht springt die Auswahl auf heute zurück.
- **Behauptungen:** „Geplanter Rest“ ist als Plan benannt. Kein neuer Satz sagt etwas, das die App nicht weiß. „Beispielpreise“ steht nur auf Bildschirmfotos.
- **Bewegung:** Keine Anzeige hängt an einer laufenden Bewegung; der Haken wird direkt gesetzt.

## Funktionen alt gegen neu
Eigener Abgleich aller Knöpfe, Menüs, Schalter und Blätter: keiner verloren, neu nur „Mehr“. Entfallene Anzeigen: der Rest mancher Töpfe beim Tippen (K1) und bei größter Schrift „8 Tage je … weniger“ (VoiceOver liest es weiter).
**Alte Daten lesbar:** Speicherformat und Schlüssel der Kategorien unverändert; „Alimentari“ ist nur ein neuer Anzeigename.

## Tests und Lauf
129 → 135: 128 alte Namen noch da, 7 neue. `testOverspentBarShowsHowFarOver` heißt jetzt `testOverspentPotShowsHowFarOver` und prüft die neue Darstellung. Geänderte Erwartungen folgen dem neuen Aussehen, nichts abgeschwächt. Kein Test tippt ein Feld wirklich an.
Lauf 51873314439 selbst gelesen: grün, 135 Tests, 0 Fehler, Stand `d922c44c3`. App-Ordner `19494c4b6` und Packages `c7631cc2e` gleich dem Programmstand, auch unter dem Fotosatz. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.
**Nur am iPhone:** Haken und Schließen, „Mehr“ von Hand, Notiz-Tastatur, VoiceOver, Kauf, echte Bankdateien.

## Design Runde 6 (Mittel 9/9/9/9/8)

### Prüfer 1
Geöffnet: Blatt, beide Vergleichsblätter, 40 Einzelbilder (hell, dunkel, klein, größte Schrift, Französisch, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, eine große Zahl, eine Farbe, kaum Karten (04, 01).
- Menschlich 9: keine Symbolkästchen, kurze Sätze, ruhige Listen (36, 38).
- Eigenständig 9: Die fallende Linie mit Tagesperlen trägt Start, Eingabe, Sperre und sogar das Menüsymbol. Keine andere App im Vergleich hat das.
- Klarheit 9: Rest und Betrag pro Tag sind in einer Sekunde gelesen (04, 05). Eingabe erklärt sich selbst („Antippen bucht 23,40 €“, 16).
- Handwerk 8: Bei normalen Beträgen liegen alte und neue Linie fast aufeinander und wirken wie ein Doppeldruck (16-tippen-betrag, probe-33, probe-71). Der überzogene Topf ist fast unsichtbar (25). Bei größter Schrift verdeckt der Fuß die Liste (probe-23).

#### Aufgaben nach Wirkung

**Monatsrest-D1 · Markenzeichen: jeder Topf bekommt seine eigene Restlinie** (24-toepfe-normal, 25, 26)
- Stört: Die Töpfe zeigen Standardbalken, das Eigene der App fehlt hier. Dieselben violetten Balken bedeuten unter „Vergleich“ (29) das Gegenteil: dort ausgegeben, hier übrig.
- Lösung: Balken ersetzen durch eine kleine Restlinie, 36 pt hoch, volle Inhaltsbreite. Linie 2 pt #6340CC, Fläche darunter #F2EFFD, Punkt „heute“ 8 pt, danach hohle Perlen 4 pt bis Monatsende, höchstens 10 Perlen. Alle Töpfe mit gleicher Zeitachse, „heute“ steht senkrecht untereinander. Namenszeile und Unterzeile bleiben. Abstand zwischen Töpfen 24 pt. Balken nur noch in „Vergleich“.
- Abnahme: In 24 kein Balken mehr. Drei kleine Linien, deren Heute-Punkte auf einer Senkrechten liegen.

**Monatsrest-D2 · Vorher und Nachher beim Tippen trennen** (16-tippen-betrag, 54, probe-33, probe-71)
- Stört: Helle Linie und Perlenlinie überlappen auf ganzer Länge. Man sieht nicht, was die Ausgabe verändert.
- Lösung: Die durchgezogene Vorher-Linie entfällt. Stattdessen am Heute-Punkt ein hohler Ring 10 pt in #B9ACE8 auf der alten Höhe, senkrechter Strich 2 pt #6340CC zum neuen gefüllten Punkt. Abstand Ring zu Punkt mindestens 14 pt, auch bei kleinen Beträgen. Nur die neue Perlenlinie läuft bis Monatsende. Die Höhe ist damit ein Zeichen, kein Maßstab; die genaue Wirkung steht in „Danach pro Tag“.
- Abnahme: In 16 sind Ring und Punkt klar getrennt, nur eine Linie führt nach rechts.

**Monatsrest-D3 · Überzogen und knapp sofort sehen** (25-toepfe-ueberzogen, 26-topf-zu-schnell)
- Stört: „Haushalt“ ist 29 € überzogen und zeigt nur einen 3 pt breiten roten Strich im leeren Balken. „Wird knapp“ steht als kleine Unterzeile, der Balken sieht aus wie bei gesunden Töpfen.
- Lösung: Überzogen: Linie aus D1 kreuzt die Nulllinie (1 pt #E4E4EA) und läuft darunter in #C23B57 mit Fläche #FBEFF1 weiter, wie in 07. Dieser Topf steht ganz oben. Knapp: Perlen enden dort, wo der Topf beim bisherigen Tempo leer ist. Darunter „reicht bis etwa 26. Dez.“ in 15 pt #1C1B2A statt „wird knapp“.
- Abnahme: In 25 steht „Haushalt“ oben mit roter Fläche unter null. In 26 endet die Perlenreihe sichtbar vor dem Monatsende.

**Monatsrest-D4 · Fuß bei größter Schrift verkleinern** (probe-23-groesste-schrift-kontoauszug)
- Stört: Hinweis und Knopf belegen rund ein Viertel des Bildes, von den zwei offenen Fragen ist nur eine ganz lesbar.
- Lösung: Ab der ersten Bedienungshilfen-Größe scrollt der Hinweis „Noch offen: 2 …“ als letzte Zeile der Liste mit. Fest bleibt nur der Knopf (56 pt, je 12 pt Luft). Der Untertitel wird zu „6 neu, 2 zu prüfen“.
- Abnahme: In probe-23 sind beide Fragen samt Betrag vollständig sichtbar.

**Monatsrest-D5 · Im Minus einen echten nächsten Schritt geben** (07-monat-minus, probe-15, probe-77)
- Stört: 285,68 € steht zweimal direkt untereinander. Die Schuldnerberatung wird empfohlen, lässt sich aber nicht antippen.
- Lösung: Satz kürzen auf „Noch 8 Tage bis zum neuen Monat.“ (17 pt). Den grauen Hinweis auf eine Zeile bringen, „Passiert das öfter?“ in #5F6072, dahinter „Beratung finden“ in #6340CC, Tippfläche 44 pt hoch.
- Abnahme: In 07 steht der Betrag einmal, unter der Linie ist ein violetter Verweis erkennbar.

**Monatsrest-D6 · Bezahlseite zeigt, was man kauft** (43-bezahlseite, probe-11, probe-40)
- Stört: Die Kurve oben ist die kostenlose Startansicht. Töpfe und Bon-Fotos, also das Bezahlte, sieht man nicht.
- Lösung: Kurve ersetzen durch vier kleine Topflinien aus D1 (Lebensmittel, Ausgehen, Freizeit, Urlaub), je 24 pt hoch, Name links 15 pt. Die vierte läuft mit #6340CC, die ersten drei mit #B9ACE8. Gesamthöhe höchstens 130 pt. Preise und Knopf unverändert, „Beispielpreise“ vor dem Verkauf entfernen.
- Abnahme: In 43 erkennt man ohne Lesen „ein vierter Topf kommt dazu“, der Knopf bleibt auch in probe-40 sichtbar.

### Prüfer 2
Gesehen: Blatt und rund 55 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, lange Texte, Französisch, Polnisch). Bewertet sind Standbilder, keine Bewegung.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: weißer Grund, eine große Zahl, eine Farbe, kaum Kästen. Dunkel gleichwertig.
- Menschlich 9: kein Karte-an-Karte, keine Symbolkreise, kurze eigene Sätze („Für null fehlen 285,68 €“).
- Eigenständig 9: die auslaufende Monatslinie trägt Start, Tippen, Sperre, Bezahlseite und Menüsymbol; kein anderes Haus-Bild hat sie.
- Klarheit 9: Rest und Tagesbetrag sofort lesbar, ein Hauptknopf. Kleiner Rest: siehe D2.
- Handwerk 8, sichtbare Mängel: verborgene Beträge sitzen schief (12-monat-betraege-verborgen); beim Tippen kleiner Beträge verschmieren zwei Linien (54-tippen-gebucht, probe-71); abgeschnittener Vertragsname (probe-41, probe-45).

#### Aufgaben nach Wirkung
**Monatsrest-D1 · Markenzeichen: jede Ausgabe knickt die Linie sichtbar** · 54-tippen-gebucht, probe-33, probe-71
Stört: Bei 23,40 € und 60 € liegen alte und neue Linie fast aufeinander, das wirkt wie ein Zeichenfehler. Erst bei 900 € sieht man den schönen Absturz.
Lösung: Ab dem ersten Cent fällt der Punkt „Heute“ senkrecht um mindestens 14 pt (sonst maßstäblich, höchstens bis zur Nulllinie; Minus-Fall unverändert). Fallstrich 3 pt #6541CC, alte Linie 1,5 pt #B5A6E6 ohne Punkte, neue gepunktet mit Tagesringen, Fläche dazwischen #F2EFFD. Beide Linien enden im selben letzten Punkt. Grafik bleibt gleich hoch, Zahlen bleiben exakt.
Abnahme: Bei 23,40 € sind auf dem kleinen iPhone zwei getrennte Linien, eine Stufe und eine helle Fläche zu sehen; bei Betrag 0 nur eine Linie.

**Monatsrest-D2 · Balken bedeuten zweimal das Gegenteil** · 24-toepfe-normal, probe-34, 29-vergleich
Stört: In „Töpfe“ heißt voll „noch viel da“, in „Vergleich“ nebenan heißt derselbe violette Balken „viel ausgegeben“. Lebensmittel ist einmal knapp halb, einmal ganz voll.
Lösung: „Töpfe“ bleibt. In „Vergleich“ den Balken durch zwei dünne Striche je Kategorie ersetzen: Dezember 4 pt #6541CC, darunter mit 4 pt Abstand November bis zum gleichen Tag 4 pt #C9CCD6, gemeinsamer Maßstab, keine graue Restschiene. Dunkel: #A78BFA und #5A5E6B.
Abnahme: „Vergleich“ zeigt je Kategorie ein Strichpaar in den Farben der Kurve; Haushalt hat ohne Vormonat nur einen Strich.

**Monatsrest-D3 · Verborgene Beträge sitzen schief** · 12-monat-betraege-verborgen
Stört: Die drei großen Punkte hängen etwa 12 pt über dem Euro-Zeichen, die violetten über der Satzmitte. Sieht kaputt aus.
Lösung: Große Punkte 12 pt Durchmesser, Abstand 12 pt, Mitte auf der Mitte des Euro-Zeichens, Euro 10 pt rechts daneben. Im Satz 6-pt-Punkte, Abstand 6 pt, Mitte auf der Mitte der Kleinbuchstaben. Zeilenhöhe wie bei sichtbarem Betrag.
Abnahme: Punkte und Euro-Zeichen haben dieselbe Mittellinie; beim Umschalten springt nichts.

**Monatsrest-D4 · Langer Vertragsname abgeschnitten** · probe-41-lang-monat, probe-45-lang-fixkosten
Stört: „Hausratversicherung Familie Sch…“, obwohl darunter Platz ist.
Lösung: Name in „Demnächst“ und „Noch offen“ bis zu drei Zeilen, danach erst kürzen. Betrag auf Höhe der ersten Zeile, Datum unter dem Namen.
Abnahme: „Familie Schönleitner“ steht in beiden Listen vollständig da.

**Monatsrest-D5 · Große Beträge beim Eingeben ohne Punkt** · probe-42-lang-tippen, 02-einkommen
Stört: Oben „10340,50“, darunter „Antippen bucht 10.340,50 €“; beim Einkommen „2340“ statt „2.340“, der Strich klebt an der Null.
Lösung: Tausenderzeichen der gewählten Region schon beim Tippen setzen, Schreibstrich 4 pt hinter der letzten Ziffer, Einkommen im selben Violett #6541CC wie beim Tippen.
Abnahme: Bilder zeigen „10.340,50“ und „2.340“, Strich berührt keine Ziffer.

**Monatsrest-D6 · Gefüllte Punkte erklären sich nicht** · 04-monat-mitte, 05-monat-anfang
Stört: Manche Tagesringe sind gefüllt; dass dort Fixkosten abgehen, merkt man erst beim Antippen.
Lösung: In „Demnächst“ vor jedes Datum denselben gefüllten Punkt setzen (6 pt, #6541CC, 6 pt Abstand). Kein Zusatztext, keine Legende.
Abnahme: Vor „So. 27. Dez.“ und „Mo. 28. Dez.“ steht der Punkt aus der Linie, bei „Zuletzt“ keiner.

### Prüfer 3
Gesehen: 65 Einzelbilder (Einrichtung, Monat, Tippen, Buchungen, Töpfe, Vergleich, Fix, Bon, Kontoauszug, Bezahlseite, Profil, Sperre; dazu dunkel, klein, größte Schrift, lange Werte, Französisch, Polnisch), danach das Blatt.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht/modern 9:** weißer Grund, eine Farbe, Linien statt Kästen, eine große Zahl je Bildschirm. Dunkel gleichwertig.
- **Menschlich 9:** kurze, konkrete Sätze („Für null fehlen 285,68 €“), keine Symbolkreise, kein Kartenstapel.
- **Eigenständig 9:** Die fallende Monatslinie mit offenen Tagesperlen trägt Begrüßung, Monat, Tippen, Sperre und Bezahlseite. Im Haus hat das keine andere App.
- **Klarheit 9:** Rest und Betrag pro Tag sind sofort lesbar; beim Tippen sieht man die Folge vor dem Buchen.
- **Handwerk 8:** Mangel, den ein Nutzer sieht: In `50-vergleich-monatsanfang` läuft die Grundlinie durch die Zahl „16,50 €“. Dazu sitzen in `12-monat-betraege-verborgen` Punkte und €-Zeichen auf verschiedener Höhe.

#### Aufgaben nach Wirkung
**Monatsrest-D1 – `50-vergleich-monatsanfang`: Zahl liegt auf der Grundlinie.**
Lösung: Reicht der Platz zwischen Punkt und Grundlinie nicht (unter 28 pt), die Differenz über den violetten Punkt setzen: Unterkante 8 pt über dem Punkt, linke Kante bündig mit dem Punkt, mindestens 24 pt vom Rand. Auch die graue Linie darf die Zahl nicht berühren. Größe und Farbe bleiben.
Abnahme: „16,50 €“ steht frei auf Weiß, keine Linie berührt die Zahl. `29`, `51` und `probe-76` bleiben frei.

**Monatsrest-D2 – `12-monat-betraege-verborgen`: verborgene Beträge wirken verrutscht.**
Lösung: Das €-Zeichen fällt bei verborgenen Beträgen weg. Drei Punkte, 12 pt Durchmesser, 12 pt Abstand, #1C1B29, linksbündig bei 24 pt, senkrecht mittig in der Zeilenhöhe der großen Zahl. In der Zeile „pro Tag“ drei Punkte mit 6 pt, Abstand 6 pt, #6442CC, bündig am selben linken Rand und mittig zur Kleinbuchstabenhöhe des Textes.
Abnahme: kein €-Zeichen neben den Punkten, beide Punktreihen beginnen an derselben linken Kante, nichts darunter verschiebt sich.

**Monatsrest-D3 – `49-tippen-letzter-tag`: „Danach pro Tag 805,52 €“, obwohl nur noch ein Tag bleibt.**
Lösung: Am letzten Tag heißt die Zeile „Danach übrig“, darunter „heute ist der letzte Tag“. Statt der fallenden Punktlinie das Zeichen aus `06` zeigen: Punkt mit senkrechtem Strich bis zur Grundlinie.
Abnahme: am letzten Tag nirgends „pro Tag“; Zeichnung und Wortlaut passen zu `06-monat-letzter-tag`.

**Monatsrest-D4 – `09-monat-rueckgaengig`, `13-monat-nach-dem-kontoauszug`: „Demnächst“ fehlt, solange der Rückgängig-Streifen steht.** Streaming ist noch offen (gefüllte Perle am 28.), die Liste darunter sagt nichts dazu.
Lösung: „Demnächst“ bleibt an seinem Platz, in diesem Zustand auf eine Zeile gekürzt: links „Demnächst“ 20 pt, daneben „Streaming, Mo. 28. Dez.“ 14 pt #5F6175, rechts „12,99 €“. Bei mehreren „2 Abbuchungen“ und die Summe. „Zuletzt“ folgt 28 pt darunter.
Abnahme: In `09` und `13` stehen „Demnächst“ und die neueste Buchung zugleich sichtbar über dem Streifen.

**Monatsrest-D5 (Markenzeichen) – `24`, `25`, `26` Töpfe: Die Tagesperle fehlt hier, die Balken sind die üblichen.**
Lösung: Auf jeden Balken EINE offene Perle setzen, dort, wo der Topf bei gleichmäßigem Ausgeben heute stünde (Resttage ÷ Monatstage, hier 8 ÷ 31 = 26 % der Breite von links). Perle 12 pt, Füllung #FFFFFF, Rand 2 pt #6442CC (dunkel: Füllung #14171E, Rand #A78BFA). Reicht der Balken über die Perle hinaus, liegt man gut; endet er davor, wird es knapp. Einmal unter der Summe erklären: kleine Perle und „so viel sollte heute noch da sein“, 14 pt #5F6175. Sonst kommt nichts dazu.
Abnahme: In `24` liegen alle Perlen innerhalb der Füllung, in `26` steht sie bei „Freizeit“ rechts vom Balkenende, passend zu „wird knapp“.

**Monatsrest-D6 – `probe-24-groesste-schrift-bezahlseite`: Bei größter Schrift ist nicht zu sehen, was man kauft.**
Lösung: Direkt unter dem Titel zwei Zeilen: „Beliebig viele Töpfe“ und „150 Bon-Fotos im Monat“, ohne „gratis“-Spalte, danach erst die Preise. Der Hauptknopf heißt in dieser Größe „7 Tage gratis“ und bleibt einzeilig.
Abnahme: Beide Vorteile, beide Preise und der Knopf sind ohne Rollen sichtbar.


# Monatsrest (Quedo) – Funktionsprüfung Runde 7, 26.12. (dritte)
Programmstand `96dd53395` gegen `6372c9cc1`. Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Gesamten Unterschied im Quelltext, Tests, Laufprotokoll und 16 Fotos gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen; 1 kleiner Punkt.**

## Offen (klein)
- **K1 Kleines iPhone: Die Zeichnung beim Tippen übertreibt kleine Beträge stark** (V`SpendCurve.swift:36`, `:48`; neu).
  - Der Mindestabstand ist 20 pt, das kleine iPhone hat auf dem Foto nur etwa 37 pt nutzbare Höhe. Die Nulllinie steht im selben Bild.
  - Beleg probe-33: 60 € von 874,32 € getippt, es bleiben 93 %. Der neue Punkt liegt aber nur noch auf etwa 44 % der Höhe über null. Schon bei 1 Cent sind es rund 46 %. Auf dem großen iPhone (Foto 16, 23,40 €) bleiben 76 % der Höhe bei 97 % Rest.
  - Klein, weil Richtung, Reihenfolge, null und Minus immer stimmen und der richtige Betrag direkt darunter steht („8 Tage je 7,50 € weniger“).
  - Lösung: `minimumStep` auf `min(14, height * 0.6)`. Ring (Radius 5) und Punkt (Radius 7) bleiben getrennt, und der vorhandene Test verlangt genau diese 14. Besser noch dazu die Kurve auf dem kleinen iPhone etwas höher machen.

## Punkte der letzten Prüfung
- **K1 behoben** (V`EntryPadView.swift:283-287`, `BudgetStore.swift:145`). Jede Kategorie mit Topf nennt hinter „Mehr“ ihren Rest, aus derselben Rechnung wie auf den Feldern und unter „Töpfe“. Töpfe stehen vor nie benutzten Vorschlägen. 20.000 Zufallsfälle: alle 20 Kategorien genau einmal da, kein Topf verloren. Die offene Liste zeigt kein Foto.
- **K2 behoben** (V`EntryPadView.swift:327`). Der Test ruft das Buchen auf der echten Seite zweimal hintereinander auf: eine Buchung, eine Meldung.

## Besonders geprüft
- **Zeichnung gegen Zahl:** 217.000 Fälle, sechs Höhen, von 1 Cent bis 999.999,99. Ausgabe geht immer nach unten, Einnahme nach oben. Rest über null liegt nie unter der Nulllinie, Minus nie darüber, genau null genau darauf. Nichts ragt aus dem Bild. Sehr kleine Reste neben riesigen Beträgen fallen optisch auf die Nulllinie, wie im alten Maßstab. Letzter Tag (Fotos 49, probe-79): Punkt rechts, Klammer bis null, „Danach übrig 805,52 €“, richtig.
- **Ersetzter Maßstab-Test: berechtigt.** Der genaue Maßstab wurde bewusst aufgegeben, der alte Test konnte nicht bleiben. Neu geprüft werden Mindestabstand, Richtung, Lage zu null und „größer liegt nicht näher“; dazu ein gezeichnetes Bild. Nicht geprüft wird, wie stark ein kleiner Betrag übertrieben wird (K1).
- **Sperre gegen doppeltes Buchen bleibt nicht hängen.** Sie lebt nur in der geöffneten Seite und wird erst gesetzt, wenn gebucht ist (V`EntryPadView.swift:345-346`). Ohne Betrag wird sie nicht gesetzt. Nach 0,35 s schließt die Seite (V`RootView.swift:207-209`); jedes neue Öffnen beginnt leer, auch nach „Rückgängig“. Zwei gleiche Buchungen nacheinander gehen.
- **Überzogener Topf oben:** Nur die Anzeige wird sortiert, die gespeicherte Reihenfolge bleibt; innerhalb der Gruppen wie angelegt. Genau aufgebraucht gilt nicht als überzogen. Foto 25: 29 von 60 = 48 % Balken, stimmt. Kleine Überzüge haben eine Mindestlänge (24 pt), ab dem Doppelten ist der Balken voll; die Zahl steht jeweils darüber.
- **Notiz:** Der Text liegt getrennt vom Feld. Klappt die Zeile zu, bleibt er als Verweis neben „Antippen bucht“ stehen und wird mitgebucht. Auch bei offener Tastatur bucht ein Feld samt Notiz. Das Feld bleibt die erste gute Sekunde offen, selbst wenn die Tastatur ausbleibt; „Fertig“ schließt es sofort. Verloren geht eine Notiz nur mit ✕, wie bisher. Foto 19 stimmt.
- **Bezahlseite, größte Schrift** (probe-24): Beide Preise, erste Abbuchung mit Datum und Jahrespreis, Verlängerung und Kündigung sind ohne Rollen zu sehen, darunter fest „7 Tage gratis“. Erinnerung, Gratis-Grenzen, Wiederherstellen, Bedingungen und Datenschutz rollen mit (V`Bezahlseite.swift:157-172`). Auf kleinem Gerät oder in längeren Sprachen muss man für den Abbuchungssatz eventuell rollen; er bleibt erreichbar. Ohne Probezeit steht „Jetzt starten“.
- **Vergleich:** 19.700 Fälle nachgebaut: Der Betrag berührt keine Linie und nicht die Grundlinie, auch am Monatsanfang. Beide Striche je Kategorie nutzen dieselben Zahlen wie der Satz und einen gemeinsamen Maßstab.
- **Kontoauszug, größte Schrift** (probe-23): „6 neu, 2 zu prüfen“ oben, der Hinweis steht unter den Fragen. VoiceOver liest weiter den ganzen Satz.
- **Verborgene Beträge** (Foto 55): keine Zahl sichtbar, auch nicht hinter „Mehr“ oder für VoiceOver.
- **Behauptungen:** Kein neuer Satz sagt etwas, das die App nicht weiß.
- **Bewegung:** Keine Anzeige hängt an einer laufenden Bewegung.

## Funktionen alt gegen neu
Alle Knöpfe, Menüs, Schalter und Blätter je Datei gezählt und im Unterschied nachgelesen: keiner verloren, keiner neu. Entfallen sind nur Anzeigen: „Heute 23,40 € weniger“ am letzten Tag (jetzt „heute ist der letzte Tag“) und die alte Linie nach rechts, beides bewusst.
**Alte Daten lesbar:** Speicherformat nicht geändert.

## Tests und Lauf
135 → 143: ein Name entfallen (`testCurveShowsTheTrueSizeOfTheAmount`), neun neu. Geänderte Erwartungen (Balken, letzter Tag, Minus) folgen dem neuen Aussehen. Kein Test tippt ein Feld wirklich an.
Lauf 51926712271 selbst gelesen: grün, 143 Tests, 0 Fehler, Stand `f68e442e0`. App-Ordner `30fb17a5f` und Packages `c7631cc2e` gleich dem Programmstand, auch unter dem Fotosatz. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK (am Programmstand gestartet).
**Nur am iPhone:** „Mehr“ offen, zwei Finger, Notiz-Tastatur, VoiceOver, Kauf.

## Design Runde 7 (Mittel 9/9/9/8/8)

### Prüfer 1
Gesehen: Blatt plus 44 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, ein französisches Bild). Polnisch und „lang“ nicht geöffnet.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** Weiß, eine Farbe, eine große Zahl, kaum Kästen. Dunkel (probe-01, -04, -05, -06) gleich ruhig.
- **Menschlich 9:** Keine Kartenstapel, keine Symbolkreise, knappe Sätze.
- **Eigenständig 9:** Die fallende Monatslinie mit Tagesperlen trägt Begrüßung, Monat, Tippen, Bezahlseite und Menüsymbol. Keine andere App des Hauses hat das.
- **Klarheit 8:** 25-toepfe-ueberzogen: Der überzogene Topf „Haushalt“ hat einen halb vollen Balken. Bei allen anderen heißt halb voll „halb noch da“.
- **Handwerk 8:** 16-tippen-betrag und probe-33-klein-tippen-betrag: Die Stufe ist viel zu tief. 60 € von 874 € nehmen auf dem kleinen iPhone über die Hälfte der Höhe weg.

#### Aufgaben nach Wirkung
**Monatsrest-D1 – Stufe maßstabsgetreu** (16-tippen-betrag, 17-tippen-grosser-betrag, probe-33-klein-tippen-betrag). Stört: 23,40 € (knapp 3 % vom Rest) senken die Linie um rund ein Viertel, 240 € (27 %) um rund 44 %. Es sieht aus, als sei das Geld fast weg.
Lösung: Stufe = Betrag ÷ Rest × Höhe über der Nulllinie, ohne Mindesthöhe. Damit kleine Beträge sichtbar bleiben: alte Perlenlinie als Schatten stehen lassen (1,5 pt, #C9BCF0, ohne Perlen), neue Linie #6442CC darüber. Leeren Ring erst ab 12 pt Stufe zeigen.
Abnahme: 23,40 € = etwa 3 %, 240 € = etwa 27 % der Höhe, auf beiden Gerätegrößen gleich; alte und neue Linie laufen am 31. zusammen.
**Monatsrest-D2 – Überzogener Topf** (25-toepfe-ueberzogen, probe-05-dunkel-toepfe, probe-18-groesste-schrift-toepfe). Stört: Rot gefüllt sind 48 % (29 von 60 €), rechts bleibt Platz. Das liest sich als „noch Luft“.
Lösung: Nur bei Überzug steht die ganze Breite für das Ausgegebene (89 €): links 67 % #C9BCF0 (Topf), 2 pt Lücke, rechts 33 % #C23B55 (zu viel). Kein leerer Rest. Höhe und Texte bleiben.
Abnahme: Balken ist bis zum rechten Rand gefüllt, nur das letzte Drittel ist rot.
**Monatsrest-D3 – Markenzeichen: Jede Buchung bewegt den Monat** (09-monat-rueckgaengig, 13-monat-nach-dem-kontoauszug). Stört: Nach dem Buchen steht nur eine Textleiste da. Die Linie, das Beste an der App, zeigt nicht, was sich geändert hat.
Lösung: Beim Zurückkehren liegt die alte Perlenlinie als Schatten (#C9BCF0, 1,5 pt), der Heute-Punkt sinkt in 0,6 s auf den neuen Stand, die Perlen folgen von links nach rechts, die Zahl pro Tag zählt mit. Schatten bleibt, solange „Rückgängig“ sichtbar ist. Zweite Zeile der Leiste: „Lebensmittel · 0,57 € weniger pro Tag“. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: Bild 13 zeigt zwei Linien (blass alt, kräftig neu) mit gemeinsamem Ende am 31.; Bild 09 nennt die Wirkung pro Tag.
**Monatsrest-D4 – Heute-Marke im Topf** (24-toepfe-normal, 26-topf-zu-schnell). Stört: „wird knapp“ steht klein unter einem Balken in gleicher Farbe wie die gesunden. Ob das Geld reicht, muss man lesen.
Lösung: In jeden Balken ein senkrechter Strich 2 × 16 pt, #1E1E2A (dunkel #F2F2F7), bei Resttage ÷ Monatstage (8 von 31 = 26 %). Endet die Füllung links davon, wird sie #B45309 und „wird knapp“ gleich gefärbt. Einmal unter der Summe: „Strich: so viel sollte heute noch da sein“ (13 pt).
Abnahme: In Bild 26 endet nur „Freizeit“ (12 %) vor dem Strich und ist als einziger Topf bernsteinfarben.
**Monatsrest-D5 – Kategorie warnt vor dem Buchen** (17-tippen-grosser-betrag, 18-tippen-danach-im-minus). Stört: Bei 240 € steht unter Lebensmittel weiter ruhig „noch 176,25 €“, obwohl der Topf damit überzogen wird.
Lösung: Sobald der Betrag größer ist als der Topfrest, zweite Zeile „63,75 € zu viel“ in #C23B55, 13 pt. Fläche und Name bleiben violett, die Kachel bleibt antippbar.
Abnahme: In Bild 17 zeigen alle vier Kacheln mit Topf die rote Zeile, in Bild 16 keine.
**Monatsrest-D6 – Ein Weg statt zwei** (34-fixkosten-leer). Stört: Sieben Zeilen mit Plus und darunter ein großer Knopf für dasselbe. Man weiß nicht, was zuerst.
Lösung: Großen Knopf entfernen. Letzte Zeile „Eigene Fixkosten“ mit Plus, wie „Eigener Topf“ in 27-toepfe-leer.
Abnahme: Acht gleiche Zeilen, kein gefüllter Knopf außer dem Plus in der Menüleiste.

### Prüfer 2
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht/modern 9:** weißer Grund, eine große Zahl, eine Farbe, fast keine Kästen. Dunkel gleichwertig (probe-01, probe-05).
- **Menschlich 9:** keine Symbolkästchen, keine Karte an Karte, kurze klare Sätze (07-monat-minus).
- **Eigenständig 9:** Die Restlinie mit Tagespunkten trägt Monat, Tippen, Sperre und Bezahlseite; keine andere App des Hauses sieht so aus.
- **Klarheit 8:** 25-toepfe-ueberzogen: Der überzogene Topf „Haushalt“ zeigt einen halb vollen Balken und wirkt halb verbraucht. Der Balken bedeutet dort „zu viel“, bei allen anderen „noch da“.
- **Handwerk 8:** probe-33-klein-tippen-betrag und probe-71-polnisch-klein-tippen: 60 € und 23,40 € lassen die Linie fast gleich tief fallen, gut die Hälfte der Höhe, obwohl es nur 7 % und 3 % vom Rest sind.

Gesehen: Blatt, beide Vergleichsblätter, 61 Einzelbilder (klein, dunkel, größte Schrift, lange Texte, Französisch, Polnisch). Darin überlappt nichts; Text ist nur am Rollrand angeschnitten.

#### Aufgaben nach Wirkung
**Monatsrest-D1, Markenzeichen „Der Schritt“** (16-tippen-betrag, 17-tippen-grosser-betrag, 49-tippen-letzter-tag, probe-33, probe-71)
- Stört: Der Fall der Linie passt nicht zum Betrag. 23,40 € von 874,32 € fallen um rund ein Viertel der Höhe, 240 € um knapp die Hälfte statt gut ein Viertel. Das erschreckt, und das stärkste Bild der App stimmt nicht.
- Lösung: Fallhöhe = Kurvenhöhe × Betrag ÷ Rest, mindestens 8 pt, damit alter Ring und neuer Punkt erkennbar bleiben. Kurvenhöhen bleiben (groß etwa 90 pt, klein etwa 37 pt), der Fall ins Minus bleibt wie heute. Beim Buchen gleitet der Punkt in 0,35 s auf die neue Höhe, der Ring verblasst; bei „Bewegung reduzieren“ ohne Gleiten.
- Abnahme: Groß fällt 23,40 € um 8 pt, 240 € um etwa 25 pt. Klein fällt 60 € um 8 pt, der Punkt bleibt klar in der oberen Hälfte.

**Monatsrest-D2, Überzogener Topf** (25-toepfe-ueberzogen, probe-05, probe-34, probe-44)
- Stört: siehe Klarheit. 89 von 60 € sieht aus wie „noch Platz“.
- Lösung: Balken über die volle Breite = 89 € ausgegeben. Bis zur Grenze (60 ÷ 89 = 67 %) blasses Rot #F3C9D0, danach kräftig #C43E57; dazwischen 2 pt Lücke in Grundfarbe. Dunkel: #5A2B36 und #EE7F93. Texte bleiben. Der kräftige Teil ist mindestens 8 pt breit.
- Abnahme: Haushalt ist ganz gefüllt, das letzte Drittel kräftig rot. Ausgehen in probe-44 (60,75 von 20 €) ist zu zwei Dritteln kräftig rot.

**Monatsrest-D3, Knapper Topf** (26-topf-zu-schnell)
- Stört: „wird knapp“ steht klein in der Unterzeile, der Balken sieht aus wie jeder andere.
- Lösung: „wird knapp“ 13 pt halbfett in #A85A00 (dunkel #F0B35A), Balken in derselben Farbe. Sonst nichts Neues.
- Abnahme: Freizeit ist auf den ersten Blick der einzige andersfarbige Topf.

**Monatsrest-D4, Bezahlseite** (43-bezahlseite, probe-11)
- Stört: Das Wort „Beispielpreise“ steht allein unter den Links und weckt Zweifel am Preis.
- Lösung: Zeile entfernen, sobald echte Preise geladen sind; in den Prüfbildern ebenfalls weglassen.
- Abnahme: Nach „Datenschutz“ folgt bis zur Trennlinie nur freier Raum.

### Prüfer 3
Gesehen: 85 von 134 Einzelbildern (01–55 vollständig, dazu 30 Proben: dunkel, größte Schrift, kleines iPhone, lange Texte, Französisch, Polnisch), dann das Blatt. Bewegung ist auf Standbildern nicht beurteilbar.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- **Leicht/modern 9:** weißer Grund, eine Zahl, eine Kurve, eine Farbe; dunkel gleichwertig (probe-01).
- **Menschlich 9:** keine Kartenstapel, kaum Symbole, knappe Sätze („Für null fehlen 285,68 €“, 07).
- **Eigenständig 9:** Die Kurve, die mit Tagespunkten auf null läuft, trägt Begrüßung, Monat, Tippen, Bezahlseite, Sperre und Menüsymbol.
- **Klarheit 8:** Mangel in 25-toepfe-ueberzogen: Der lila Balken zeigt den Rest, der rote die Überziehung. Haushalt mit 89 € von 60 € ist darum nur halb voll und sieht aus, als wäre noch die Hälfte da.
- **Handwerk 9:** Größte Schrift, kleines iPhone und lange Beträge halten. D3 und D4 sind Kleinigkeiten und kosten keine Note.

#### Aufgaben nach Wirkung

**Monatsrest-D1 · 25-toepfe-ueberzogen, probe-05, probe-18, probe-44: roter Balken liest sich falsch**
Lösung: Bei Überziehung steht die ganze Balkenbreite für das Ausgegebene (89 €). Links der Topfbetrag (60 von 89 = 67 %) in #EFEFF4, rechts der Überschuss (33 %) in #BF3F57. An der Grenze ein senkrechter Strich 2 × 16 pt in #1E1E2A. Balkenhöhe und Texte bleiben, der rosa Grund entfällt. Dunkel: links wie die übrigen Balkengründe, Strich weiß.
Abnahme: Bei Haushalt ist nur das rechte Drittel rot, der Strich steht bei 67 %, kein leerer Rest rechts. Bei Ausgehen (probe-44, 60,75 € von 20 €) steht der Strich bei 33 %.

**Monatsrest-D2 · 17-tippen-grosser-betrag, 18, 54-tippen-gebucht: Kachel verschweigt die Folge für den Topf**
Bei 240 € steht unter Lebensmittel weiter „noch 176,25 €“, obwohl die Buchung den Topf sprengt. Nach dem Buchen steht dort nur ein Haken.
Lösung: Sobald der Betrag größer als der Topfrest ist, zweite Zeile „63,75 € zu viel“ in #BF3F57, gleiche Schriftgröße. Reicht der Topf, bleibt „noch …“. Nach dem Buchen in der gefüllten Kachel Haken und neuer Rest in einer Zeile, weiß: „✓ noch 152,85 €“. Kachelgröße unverändert.
Abnahme: Bild 17 zeigt bei allen vier Töpfen eine rote zweite Zeile, Bild 16 keine, Bild 54 „✓ noch 152,85 €“.

**Monatsrest-D3 · 48-letzter-tag-im-minus: Punkt endet vor dem Rand**
Am letzten Tag endet die Kurve etwa 11 pt vor dem rechten Rand, „Heute“ steht aber am Rand. In 06 und 53 sitzt der Punkt richtig.
Lösung: Tagesachse im Minus wie im Plus rechnen, letzter Tag auf der rechten Textkante (25 pt vom Bildrand), rote Fläche bis dorthin.
Abnahme: In 48 liegt der Punkt über dem Ende von „Heute“, an derselben Stelle wie in 53.

**Monatsrest-D4 · 02-einkommen, probe-42-lang-tippen: Tausenderpunkt fehlt beim Tippen**
„2340“ und „10340,50“ stehen neben „10.340,50 €“ in derselben Ansicht.
Lösung: Beim Tippen sofort nach Landesart gliedern (2.340 / 10.340,50), Schreibmarke bleibt hinter der letzten Ziffer.
Abnahme: 02 zeigt „2.340“, probe-42 zeigt „10.340,50“ ohne Umbruch oder Verkleinerung.

**Monatsrest-D5 · 09-monat-rueckgaengig: Markenzeichen zu Ende führen, die Stufe der letzten Buchung**
Beim Tippen fällt der Punkt sichtbar um eine Stufe (16, 17). Zurück im Monat ist dieser Moment verschwunden.
Lösung: Solange die Leiste „Rückgängig“ steht, bleibt am Heute-Punkt die alte Höhe als offener Ring (10 pt, Strich 2 pt, #B5A6E6), verbunden durch eine senkrechte Linie 3 pt in #6541CC. Mindestabstand der Mittelpunkte 14 pt, damit auch 4,60 € sichtbar sind. In der Leiste zweite Zeile „Lebensmittel · 0,57 € weniger pro Tag“. Verschwindet die Leiste, schließt sich der Ring in den Punkt; bei „Rückgängig“ steigt der Punkt zum Ring zurück.
Abnahme: 09 zeigt Ring über Punkt mit Verbindung und den Satz in der Leiste; 04 bleibt unverändert.


# Monatsrest (Quedo) – Funktionsprüfung Runde 8, 26.12. (vierte)
Programmstand `34578b8ec` gegen `96dd53395`, darüber nur Fotos (`947b53980`). Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Gesamten Unterschied in Quelltext, Texten und Tests, das Laufprotokoll und 19 Fotos gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres offen; 1 kleiner Punkt.**

## Offen (klein)
- **K1 Rote Warnung auf den Feldern knapp zu blass** (V`EntryPadView.swift:314`, `:323`; Farbe V`MRStyle.swift:48`).
  - Beleg: `C2405A` auf `F2EFFF` ergibt 4,45 zu 1, die übliche Grenze für kleine Schrift ist 4,5. Nur im hellen Aussehen.
  - Ablauf: 240 € tippen, auf vier von fünf Feldern steht kleine rote Schrift (Foto 17). Die Farbe gab es schon, sie erscheint jetzt aber viel öfter.
  - Lösung: helles Rot auf `BD3C56` setzen, ergibt nachgerechnet 4,71 zu 1. `Tests/WirkungTests.swift:710` nutzt den alten Wert und muss mit.

## Punkt der letzten Prüfung
- **K1 behoben** (V`SpendCurve.swift:35-59`). Der Fall entspricht dem Anteil des Betrags am Rest, mindestens 8 pt. Kleines iPhone: 60 € fallen jetzt um 8 von 51 pt statt um mehr als die Hälfte (probe-33); 240 € von 874,32 € um 27 %, am Bild nachgemessen (Foto 17, probe-80).

## Besonders geprüft
- **Fallhöhe gegen Betrag:** 240.000 Fälle, acht Höhen, 1 Cent bis 1 Million, 0 falsch. Ausgabe immer nach unten, Einnahme nach oben; Plus nie unter, Minus nie über der Nulllinie, null genau darauf; nichts ragt heraus. Abweichung vom wahren Verhältnis höchstens 8 pt.
  - Einnahme: Foto 20, 120 € heben um 12 %, stimmt. Letzter Tag: Punkt rechts, Klammer bis null (probe-79).
  - Ausnahme wie bisher: Geht es durch null, wird ein kleines Minus größer gezeichnet, als es ist, damit man es sieht (−25,68 €, Foto 18). Der Betrag steht direkt darunter.
- **Überzogener Topf** (V`PotsView.swift:117`, `:240`): ganze Breite = ausgegeben, rot = zu viel. 200.000 Fälle: beide Teile immer mindestens 8 pt, nie über den Rand. Abweichung höchstens 10 pt, nur bei winzigem oder riesigem Überzug. 29 von 89 (Foto 25) und 40,75 von 60,75 (probe-44) stimmen am Bild. Ohne Topfbetrag ganz rot, genau aufgebraucht leer.
- **Knapper Topf:** Balken weiter der Rest (3 von 25, Foto 26), Farbe und Wort hängen an derselben Regel; die Regel selbst ist unverändert.
- **„… zu viel“ auf den Feldern** (`BudgetStore+Views.swift:149`, V`PotsView.swift:132`): 200.000 Fälle, immer genau der Stand nach dem Buchen.
  - Schon überzogen: beides zusammen. Auf den Cent: genau aufgebraucht warnt nicht, 1 Cent mehr warnt.
  - Anderer Tag im selben Monat zählt; Vormonat nicht, auch bei eigenem Monatsbeginn und wenn der Monat bei offener Seite wechselt.
  - Einnahme: keine Warnung, und eine Einnahme entlastet den Topf auch beim Buchen nicht. Ohne Topf: keine zweite Zeile.
  - Nach dem Buchen zeigt das Feld nur den Haken, nichts wird doppelt gezählt (Foto 54).
  - Reicht der Topf, steht weiter der Rest vor dem Kauf da, wie bisher.
- **Letzter Tag im Minus** (V`RampView.swift:35`): Punkt am rechten Rand, Linie endet darin, „Heute“ darunter, keine Klammer (Foto 48). Antippen der Tage unverändert.
- **Fixkosten leer** (V`FixedView.swift:60-63`, `:188-200`): alle Wege da. „Eigene Fixkosten“ öffnet dasselbe leere Blatt wie vorher der große Knopf, die Vorschläge sind gleich. Mit Einträgen bleibt der große Knopf.
- **Beispielpreise: Ein echter Nutzer kann sie nicht sehen** (V`Bezahlseite.swift:46-53`). Die Stelle ist nur im Prüfbau enthalten und verlangt dort zusätzlich den Foto-Schalter. Der Versand baut die Verkaufsfassung (`testflight.yml:80`), auch für TestFlight. Ohne Preise von Apple stehen dort Ladekreis oder Fehlermeldung, der Kaufknopf ist gesperrt.
- **Größte Schrift: wie bisher.** Die Felder zeigten dort schon vorher keine zweite Zeile (alter Stand, dieselbe Bedingung). Neu ist nur, dass „Mehr“ dort auch warnt. Kein neuer Verlust, kein Punkt.
- **Behauptungen:** Kein neuer Satz sagt etwas, das die App nicht weiß.
- **Bewegung:** Keine neue Anzeige hängt an einer laufenden Bewegung.

## Funktionen alt gegen neu
Alle Knöpfe, Menüs, Schalter und Blätter der geänderten Dateien verglichen: keiner verloren. Entfallen sind nur der Hinweis „Beispielpreise“ und der große Knopf auf leeren Fixkosten (jetzt Zeile). **Alte Daten lesbar:** Speicherformat nicht geändert.

## Tests und Lauf
143 → 147, kein Name entfallen, vier neu. Der Mindestabstand im Test sank von 14 auf 8 pt; berechtigt, denn neu prüft ein Test das wahre Verhältnis. Balken und letzter Tag im Minus folgen dem neuen Aussehen.
Lauf 51955916852 selbst gelesen: grün, 147 Tests, 0 Fehler. App-Ordner `61b1162dd` und Packages `c7631cc2e` gleich dem Programmstand, auch unter dem Fotosatz. „Kern-Tests“ übersprungen, Kern unverändert. Die Fotos stammen aus dem roten Lauf davor; danach änderte sich nur die Testdatei. `check_strings.py`: Übersetzungen OK.
**Nur am iPhone:** „Mehr“ geöffnet (Warnung dort wohl grau statt rot), Bewegung beim Tippen, VoiceOver, Kauf.

## Design Runde 8 (Mittel 9/9/9/8/9)

### Prüfer 1
Grundlage: Blatt und 44 Einzelbilder, davon 3 dunkel, 5 größte Schrift, 7 kleines iPhone (2 davon polnisch), 2 lange Texte. Französisch nicht geöffnet.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- **Leicht/modern 9:** Weißer Grund, eine Farbe, eine große Zahl, kaum Kästen. Auch dunkel sauber (probe-01, probe-05).
- **Menschlich 9:** Ruhige Listen statt Karten, knappe Sätze, keine Symbolkästchen.
- **Eigenständig 9:** Die fallende Linie mit einem Punkt je Resttag gehört nur dieser App und trägt Einstieg, Monat, Tippen und Sperre.
- **Klarheit 8:** Monat und Tippen sind sofort klar. Mängel: Topf-Balken lesen sich falsch herum (25-toepfe-ueberzogen); ein angetippter Tag sagt nicht, wofür das Geld wegging (11-monat-frueherer-tag).
- **Handwerk 9:** Kein störender Fehler in den geöffneten Bildern; größte Schrift und kleines iPhone sind eigens geordnet.

#### Aufgaben nach Wirkung

**Monatsrest-D1 – Topf-Balken eindeutig machen** (25-toepfe-ueberzogen, 26-topf-zu-schnell, 27-toepfe-leer, probe-05, probe-18)
- Stört: Violett zeigt den Rest, viele lesen einen vollen Balken aber als „fast aufgebraucht“. Drogerie (noch 38,65 von 50 €) wirkt so knapper als Lebensmittel (noch 176,25 von 420 €). Beim überzogenen Topf zeigt derselbe Balken plötzlich das Ausgegebene.
- Lösung: Balken leert sich von links, der Rest steht rechtsbündig unter „noch 38,65 €“. Links das Ausgegebene in #C9CDD6 (dunkel #4A4D5C), rechts der Rest in #6540CC (dunkel #A78BFA), 2 pt Lücke, Höhe 10 pt wie bisher. „Wird knapp“: Rest in #A85A00. Überzogen bleibt wie heute: links grau, rechts rot. Keine neue Beschriftung.
- Abnahme: Bei Drogerie sind links 23 % grau und rechts 77 % violett; in allen Töpfen, auch bei Haushalt, heißt Grau „ausgegeben“.

**Monatsrest-D2 – Markenzeichen: Die Linie erzählt den Tag** (11-monat-frueherer-tag, 52-monat-kommender-tag)
- Stört: Am 11. Dez. stehen „142,45 € an diesem Tag ausgegeben“, darunter aber weiter „Demnächst“ und die Buchung von heute. Die naheliegende Frage „wofür?“ bleibt offen.
- Lösung: Solange ein Tag gewählt ist, ersetzt seine Liste beide Abschnitte. Überschrift „Fr. 11. Dez.“ (20 pt), darunter die Buchungen dieses Tages in den vorhandenen Zeilen (Name 17 pt, Kategorie 14 pt, Betrag rechts). Beim Ziehen über die Linie wechselt die Liste mit; je Tag ein leichtes Tippgefühl. Kommender Tag: nur dessen Fixkosten. Leerer Tag: „Nichts ausgegeben“ oder „Nichts geplant“.
- Abnahme: Bild 11 zeigt nur Buchungen vom 11. Dez., ihre Summe ist 142,45 €. Bild 52 zeigt nur den Handyvertrag. „Demnächst“ und „Zuletzt“ fehlen in beiden.

**Monatsrest-D3 – Weg zurück zu heute** (11-monat-frueherer-tag, 52-monat-kommender-tag)
- Stört: Nach dem Antippen verschwinden „Heute“ und „So gerechnet“. Die große Zahl gilt für einen anderen Tag, ein sichtbarer Rückweg fehlt.
- Lösung: An der frei gewordenen Stelle rechts neben „Rest am 11. Dez.“ der Textknopf „Zurück zu heute“, 16 pt, #6540CC (dunkel #A78BFA), Tippfläche 44 pt hoch. Bei größter Schrift in eigener Zeile darunter, wie „So gerechnet“ in probe-14.
- Abnahme: Beide Bilder zeigen den Knopf rechts auf Höhe der grauen Zeile, ohne Umbruch und ohne Verschiebung der großen Zahl.

**Monatsrest-D4 – Hilfe im Minus antippbar machen** (07-monat-minus, 48-letzter-tag-im-minus, probe-30)
- Stört: Der Hinweis auf kostenlose Schuldnerberatung ist nur grauer Text. Wer Hilfe braucht, muss selbst suchen.
- Lösung: Satz kürzen auf „Passiert das öfter?“ (15 pt, #5F6472), darunter der Link „Kostenlose Schuldnerberatung finden“ (15 pt, #6540CC, dunkel #A78BFA, Tippfläche 44 pt) zu einer gemeinnützigen Beratungsstelle des jeweiligen Landes. Ohne geprüfte Adresse bleibt der heutige Satz stehen.
- Abnahme: Unter der Linie steht eine graue Zeile und eine violette Linkzeile, zusammen nicht höher als heute plus 16 pt.

Mehr Aufgaben wären Geschmack. Unverändert lassen: große Zahl, Linie mit Tagespunkten, Tippen mit Sofort-Vorschau, Bezahlseite.

### Prüfer 2
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- **Leicht 9:** weißer Grund, eine große Zahl, eine Linie, ein Akzent. Dunkel gleichwertig (probe-01, 02, 07).
- **Menschlich 9:** keine Kartenstapel, keine Symbolkästchen, klare kurze Sätze.
- **Eigenständig 9:** Die Monatslinie mit den Tagespunkten bis null trägt Start, Tippen, Sperre und Bezahlseite; keine andere App auf den Vergleichsblättern hat sie.
- **Klarheit 8:** Monat und Tippen sofort verständlich. Mangel: Die Balken in „Töpfe“ wechseln ihre Bedeutung (probe-34-klein-toepfe, siehe D1).
- **Handwerk 9:** Kleines iPhone, größte Schrift, lange Beträge, Französisch und Polnisch ohne Überlappung oder abgeschnittene Beträge in den geöffneten Bildern.

#### Aufgaben nach Wirkung (D1 ist der Mangel; D2 bis D4 sind Feinschliff, D5 Ausbau)

**Monatsrest-D1, Töpfe** (probe-34-klein-toepfe, probe-05-dunkel-toepfe, probe-44-lang-toepfe, 26-topf-zu-schnell)
- Stört: Violett zeigt, was übrig ist (Drogerie noch 38,65 von 50 = 77 % voll). Grau/Rot bei Haushalt zeigt, was ausgegeben ist. Ein fast voller Balken heißt also einmal „gut“ und direkt darüber „überzogen“.
- Lösung: Alle Balken zeigen das Ausgegebene, von links, volle Breite = Topfbetrag. Höhe, Farben und Texte bleiben. „Wird knapp“ füllt sich entsprechend fast ganz. Überzogen bleibt wie jetzt (grau bis zur Grenze, rot darüber). Links darunter überall zuerst „11,35 € ausgegeben“; der Tagesbetrag folgt nach „ · “, bei Platzmangel in eigener Zeile. Beispiel in 27-toepfe-leer mitziehen.
- Abnahme: Drogerie ist zu 23 % gefüllt, Lebensmittel zu 58 %, Freizeit in Bild 26 zu 88 %; je voller, desto weniger übrig, ohne Ausnahme.

**Monatsrest-D2, Monat** (04-monat-mitte, probe-29-klein-monat)
- Stört: Zwei der offenen Tagespunkte sind gefüllt, nichts erklärt warum. Erst Antippen (52-monat-kommender-tag) verrät: Tag mit Abbuchung.
- Lösung: In „Demnächst“ vor das Datum denselben gefüllten Punkt setzen, 7 pt, #6440CC (dunkel #A58BFA), 6 pt Abstand. Kein Erklärtext, keine Legende.
- Abnahme: Punkt in der Liste und Punkt auf der Linie sehen gleich aus; zwei Zeilen, zwei gefüllte Punkte.

**Monatsrest-D3, letzter Tag** (06-monat-letzter-tag, probe-73-groesste-schrift-letzter-tag)
- Stört: „Übrig bis 24. Dez.“, „für heute, den letzten Tag“ und „bleibt übrig“ sagen dreimal Ähnliches; unklar, ob das Geld für heute gedacht ist oder bleibt.
- Lösung: Über der Zahl „Bleibt übrig“, darunter nur „Heute ist der letzte Tag.“ (17 pt, #1D1B26). Beschriftung in der Fläche entfällt, der senkrechte Strich bleibt.
- Abnahme: „übrig“ steht genau einmal im Bild, die Fläche ist frei von Text.

**Monatsrest-D4, Tippen mit größter Schrift** (probe-16-groesste-schrift-tippen)
- Stört: Die Kacheln zeigen nur Namen; „noch 176,25 €“ und die Warnung „zu viel“ fehlen genau dort, wo gebucht wird.
- Lösung: Kacheln einspaltig in voller Breite, mindestens 56 pt hoch, Name links, Rest rechts („noch 176,25 €“, überzogen in #C23B55). Zwei Kacheln sichtbar, der Bereich rollt über dem festen Ziffernfeld.
- Abnahme: Jede sichtbare Kachel mit Topf nennt den Rest, nichts ist gekürzt.

**Monatsrest-D5, Markenzeichen: den Tag herunterziehen** (04-monat-mitte, 16-tippen-betrag)
- Chance: Die Linie reagiert beim Tippen schon auf den Betrag. Auf „Monat“ lässt sich bisher nur ein Tag ansehen.
- Lösung: Den Heute-Punkt (Griffläche 44 pt) senkrecht nach unten ziehen, in 5-€-Schritten mit leichtem Klopfen. Die alte Lage bleibt als heller Punkt #B9A8EC stehen, die Tagespunkte schwenken mit, die Zeile darüber wird live zu „60 € heute, danach 101,79 € pro Tag“. Loslassen öffnet Tippen mit 60 €; zurück auf die Ausgangshöhe bricht ab. Waagerecht wischen zeigt weiter Tage. Für VoiceOver dieselbe Funktion als einstellbarer Wert.
- Abnahme: Ein Bild mitten im Ziehen zeigt hellen und vollen Punkt, geschwenkte Tagespunkte und den neuen Tagesbetrag; das Bild danach zeigt Tippen mit 60 €.

### Prüfer 3
Geöffnet: 76 Einzelbilder (hell, dunkel, klein, größte Schrift, lange Werte, FR, PL), dann das Blatt und die Vergleichsblätter.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht/modern 9: weißer Grund, eine Farbe, eine große Zahl, kaum Kästen. Dunkel gleich gut.
- Menschlich 9: keine Symbolkreise, keine Kartenstapel, klare Sätze ("8 Tage je 2,93 € weniger").
- Eigenständig 9: Die Restlinie mit einem Punkt je verbleibendem Tag trägt Begrüßung, Monat, Tippen, Sperre und Bezahlseite; keine andere App auf den Vergleichsblättern hat das.
- Klarheit 9: "874,32 € übrig, 109,29 € pro Tag" sitzt in 2 Sekunden.
- Handwerk 8: Nach jedem Buchen fehlt der Abschnitt "Demnächst" (09-monat-rueckgaengig, 13-monat-nach-dem-kontoauszug), obwohl die gefüllten Fixkosten-Punkte in der Linie bleiben. Gegenüber 04-monat-mitte wechselt dabei der Inhalt unter der Linie.

Kein Abschneiden, keine Überlappung in den geöffneten Bildern; größte Schrift und kleines iPhone sind sauber gelöst.

#### Aufgaben nach Wirkung

**Monatsrest-D1** · 09-monat-rueckgaengig, 13-monat-nach-dem-kontoauszug
Stört: "Demnächst" verschwindet, solange die Rückgängig-Zeile steht; es sieht aus, als wären Handyvertrag und Streaming weg.
Lösung: Reihenfolge immer Demnächst, dann Zuletzt, auch mit Rückgängig-Zeile. Die Zeile legt sich nur unten darüber (volle Breite, 68 pt, direkt über der Menüleiste) und verschiebt nichts; der Rollbereich bekommt unten 68 pt mehr Platz. Die Bestätigung leistet die Zeile selbst ("4,60 € gebucht").
Abnahme: 09 zeigt unter der Linie "Demnächst" mit Handyvertrag und Streaming auf derselben Höhe wie 04. In 13 steht dort nur Streaming.

**Monatsrest-D2** (Markenzeichen) · 16-tippen-betrag, 54-tippen-gebucht, probe-33-klein-tippen-betrag
Stört: Bei Alltagsbeträgen rutscht der Punkt nur rund 8 pt, alter und neuer Punkt überlappen. Der beste Einfall der App ist gerade beim häufigsten Fall kaum zu sehen.
Lösung: Den bisherigen Weg als zweite Punktreihe stehen lassen (Ringe 6 pt, Linie 1 pt, #B9A9E6), der neue Weg darunter in #6442CC. Abstand am Heute-Punkt mindestens 14 pt, sobald ein Betrag steht; beide Wege laufen am 31. auf denselben Punkt zu. Beim Buchen gleitet der alte Weg in 0,35 s auf den neuen (bei "Bewegung reduzieren" sofort). Kein zusätzlicher Text.
Abnahme: In 16 sind zwei getrennte Wege vom Heute-Rand zum 31. Dez. zu sehen, die Heute-Punkte berühren sich nicht; in 54 steht nur noch der neue.

**Monatsrest-D3** · 07-monat-minus, 48-letzter-tag-im-minus
Stört: Der Hinweis auf die Schuldnerberatung ist grauer Text ohne erkennbaren Weg dorthin.
Lösung: Satz lassen, darunter eine Textzeile "Beratung finden" (15 pt, #6442CC, Tippfläche 44 pt) mit Link auf eine geprüfte, kostenlose Stelle je Land. Ohne geprüfte Stelle für ein Land entfällt nur der Link.
Abnahme: In 07 und 48 steht unter dem grauen Satz ein violetter Link.

#### Bewusst keine Aufgabe
Freie Fläche unter drei Töpfen (24), einfache Balken bei Töpfen, Wegfall der Symbolnamen in der Menüleiste bei größter Schrift: stimmig oder Geschmack.


# Monatsrest (Quedo) – Funktionsprüfung Runde 9, 26.12. (fünfte)
Programmstand `cf899d6c2` gegen `34578b8ec`, darüber nur Fotos (`67a6ee37e`). Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Gesamten Unterschied in Quelltext, Texten und Tests, das Laufprotokoll und 17 Fotos gelesen, Rechnung in Python nachgebaut. Auf keinem Gerät bedient.

**Urteil: NICHT BESTANDEN. Nichts Schweres; 1 mittlerer Punkt (kleine Änderung), 2 kleine.** Alle Beträge stimmen.

## Offen
- **M1 (mittel) Am Gehaltstag steht „Keine Buchung“, obwohl das Gehalt gebucht ist** (V`MonthView.swift:293-295`, `BudgetStore+Views.swift:175-180`).
  - Ablauf: Einkommen eingetragen, Kontoauszug mit dem Gehalt übernommen. Es wird der festen Einnahme zugeordnet (`StatementImport.swift:469-473`). Auf der Linie den Gehaltstag antippen, an dem sonst nichts war: „An diesem Tag nichts ausgegeben“, darunter „Keine Buchung“. Unter „Buchungen“ steht an demselben Tag das Gehalt.
  - Ursache: `entries(at:)` lässt Zugeordnetes weg (richtig, es steckt schon im Startwert), `hasFixed` zählt aber nur Ausgaben (`!$0.isIncome`). Für bezahlte Fixkosten gibt es einen eigenen Satz, für das Gehalt nicht.
  - Warum mittel: neue, falsche Aussage im normalen Gebrauch. Wer ihr glaubt, trägt das Gehalt noch einmal ein; dann zählt es doppelt.
  - Lösung: eigener Satz wie „Feste Einnahme, schon eingerechnet“ in 8 Sprachen, wenn an dem Tag eine zugeordnete Einnahme liegt; mit Fixkosten am selben Tag beides nennen. Dazu ein Test mit einem Gehalt aus dem Auszug.
- **K1 (klein) Tag mit Ausgabe und Einnahme: der Satz passt nicht zu den Zeilen** (V`MonthView.swift:181-185`).
  - Ablauf: 50 € ausgegeben, 20 € eingenommen. Oben „30,00 € an diesem Tag ausgegeben“, darunter −50,00 € und +20,00 €. Bei 20 € gegen 20 €: „0,00 € an diesem Tag dazugekommen“. Den Satz gab es schon, neben den neuen Zeilen fällt er nun auf.
  - Lösung: Ausgaben und Einnahmen des Tages getrennt zusammenzählen und beide nennen, wenn es beide gibt.
- **K2 (klein, am iPhone bestätigen) Rollen über der Linie verstellt den gewählten Tag** (V`RampView.swift:221-226`).
  - Ablauf: Tag mit vielen Buchungen antippen, dann mit dem Finger auf der Linie nach oben schieben, um die Liste zu sehen. Ist ein Tag gewählt, gilt auch senkrechtes Ziehen (`|| picked != nil`): Der Tag unter dem Finger wird gewählt, beim Loslassen ist wieder heute da und die Liste weg. Die Regel ist alt, stört aber erst, seit unter der Linie eine Liste steht. Neben der Linie rollt es normal.
  - Lösung: nur weiter mitziehen, wenn dieser Zug waagerecht begonnen hat (eigener Merker statt `picked != nil`).

## Punkt der letzten Prüfung
- **K1 behoben:** Rot ist `BD3C56` (V`MRStyle.swift:48`), 4,71 zu 1 auf den Feldern. Der Test verlangt mindestens 4,5 auf vier Untergründen, hell und dunkel.

## Besonders geprüft
- **Topf-Balken** (V`PotsView.swift:204-234`): 1,2 Millionen Fälle, 0 falsch. Nichts ausgegeben ganz violett, genau aufgebraucht ganz grau, sonst jeder Teil mindestens 8 pt, nie über den Rand. Abweichung höchstens 10 pt, nur ganz am Anfang oder Ende.
  - 176,25 von 420, 3 von 25 knapp, 29 zu viel von 89 und 40,75 zu viel von 60,75 passen zu den Fotos 24 bis 27 und probe-44.
  - Topf ohne Betrag lässt sich nicht speichern; mit Ausgaben wäre er ganz rot. Eine Gutschrift entlastet den Topf wie bisher nicht.
- **Angetippter Tag, Summe:** 392.430 Tage in fünf Zeitzonen mit Sommerzeit und jedem Monatsbeginn, 0 falsch: Die Zeilen ergeben immer den Unterschied der Linie, jede Buchung steht an genau einem Tag. Foto 11: 89,00 + 53,45 = 142,45 €.
  - Vor Monatsbeginn zählt nichts mit. Vorgebuchtes zählt bis zu seinem Tag bei heute und trägt dort sein Datum. Bezahlte Fixkosten fehlen in der Liste zu Recht. Letzter Tag stimmt.
  - Neuer Tag oder Zeitzone mit anderem Datum: zurück zu heute. Verborgene Beträge: Zeilen und Satz nutzen dieselbe verdeckte Anzeige; das Auge zu tippen führt zurück zu heute, wie vorher.
- **Bearbeiten und Löschen von dort:** dasselbe Blatt wie bei „Zuletzt“. Gelöscht: Zeile und Betrag gehen zusammen weg, Rückgängig holt beides zurück, der Tag bleibt gewählt. Datum geändert: Die Buchung wandert, der Tag bleibt.
- **Neue Buchung bei gewähltem Tag** (V`MonthView.swift:49-56`), nur gelesen: Neues wird hinten angehängt, die Regel sieht also die richtigen Buchungen. Anderer Tag: zurück zu heute. Selber Tag: bleibt und zeigt sie. Weiter ohne Test und Foto.
- **„Zurück zu heute“** steht bei jedem gewählten Tag da, auch im Minus, klein, dunkel und bei größter Schrift (Fotos 52, 56, 57, probe-82 bis -84).
- **„Demnächst“ mit Rückgängig-Zeile:** Reihenfolge bleibt stehen. Die Zeile steht unter dem Rollbereich, nicht darüber; alles bleibt erreichbar (Fotos 09, 13, probe-85). Auf dem kleinen iPhone liegt „Zuletzt“ dann weiter unten.
- **Punkt vor dem Datum:** kommt aus derselben Menge wie die gefüllten Punkte der Linie. Im Minus, am letzten Tag und ohne Einkommen keiner; Foto 07 bestätigt es.
- **Bewegung:** Keine neue Anzeige hängt an einer laufenden Bewegung.

## Funktionen alt gegen neu
Alle Knöpfe, Wege und Blätter der geänderten Dateien verglichen: keiner verloren. Entfallen ist nur das Umsortieren nach dem Buchen, gewollt. **Alte Daten lesbar:** Speicherformat nicht geändert.

## Tests und Lauf
147 → 152, kein Name entfallen, fünf neu, keine Erwartung abgeschwächt (Balken folgen dem neuen Aussehen). Der Test der Tagesliste enthält kein gebuchtes Gehalt, darum fiel M1 nicht auf.
Lauf 51967691746 selbst gelesen: grün, 152 Tests, 0 Fehler. App-Ordner `7668d828c` und Packages `c7631cc2e` gleich dem Programmstand, auch unter dem Fotosatz. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.

## Design Runde 9 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt, beide Haus-Übersichten, 56 Einzelbilder (hell, dunkel, klein, größte Schrift, lange Texte, Französisch, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

- Leicht 9: weißer Grund, eine große Zahl, eine Kurve, fast keine Kästen. Hell und dunkel gleich gut.
- Menschlich 9: Linien statt Karten, knappe Sätze, keine Symbole im Kreis.
- Eigenständig 9: Die Kurve mit den Punkten bis Monatsende trägt Begrüßung, Start, Tippen, Bezahlseite, Sperre und Menüsymbol. Nur die Töpfe fallen auf übliche Balken zurück.
- Klarheit 9: Rest und Betrag pro Tag sofort lesbar; „Antippen bucht 23,40 €“ erklärt sich selbst.
- Handwerk 9: kein Text gequetscht oder überlappend, auch bei größter Schrift. Eine kleine Unsauberkeit direkt nach dem Buchen (D2).

Keine Note unter 9, also kein Pflichtmangel. Die Aufgaben sind der Weg von 9 Richtung 10. pt-Werte für 402 pt Breite.

**Monatsrest-D1 (Markenzeichen: der Punkt fällt)** – 54-tippen-gebucht, 09-monat-rueckgaengig
Stört: Nach dem Buchen sieht die Startseite aus wie vorher; der stärkste Moment der App bleibt ungenutzt.
Lösung: Nach der Rückkehr zu „Monat“ steht der alte Stand als Punkt 10 pt in #B7A8E6 über dem Heute-Punkt. Der Heute-Punkt (14 pt, #6541CC) fällt in 0,5 s senkrecht auf den neuen Stand, die Zahl zählt mit, die offenen Punkte schwenken nach. Fallstrecke maßstabsgetreu, mindestens 6 pt sichtbar. Alter Punkt bleibt, solange „Rückgängig“ steht. Bei „Bewegung reduzieren“ nur Endbild. Gleiche Form wie in 17-tippen-grosser-betrag.
Abnahme: Auf Bild 09 sind heller alter und voller neuer Punkt getrennt, mit kurzer senkrechter Linie verbunden.

**Monatsrest-D2** – 09-monat-rueckgaengig
Stört: Die Leiste „4,60 € gebucht“ verdeckt die Liste; „Zuletzt / Alle“ steht als Überschrift ohne Inhalt darüber.
Lösung: Solange die Leiste steht, „Zuletzt“ direkt unter die Kurve setzen, vor „Demnächst“. Neue Buchung als erste Zeile, „Rückgängig“ (15 pt, #6541CC) unter ihrem Betrag; die eigene Leiste entfällt. Danach wieder normale Reihenfolge beim nächsten Öffnen. Gilt auch für 13 (dort „Übernommen: 6“ als Zeile).
Abnahme: Bild 09 zeigt unter „Zuletzt“ die Zeile −4,60 € mit „Rückgängig“; keine Überschrift ohne Zeile.

**Monatsrest-D3** – 24-toepfe-normal, 26-topf-zu-schnell
Stört: Übliche Balken; ob ein Topf bis Monatsende reicht, muss man aus „pro Tag“ selbst schließen.
Lösung: Balken bleibt 10 pt hoch. Dazu ein Tagesstrich (2 × 18 pt, #1E1F2B, dunkel #F2F3F7) an der Stelle, bis zu der heute ausgegeben sein dürfte (vergangene Tage : Monatstage). Nur am ersten Balken darüber „heute“, 12 pt, #6541CC. Kein weiterer Text.
Abnahme: Auf 24 steht in allen Balken der Strich an derselben Stelle; auf 26 reicht bei „Freizeit“ das Grau über den Strich hinaus.

**Monatsrest-D4** – 43-bezahlseite, probe-40-klein-bezahlseite
Stört: Die Kurve ist hier nur Bild; sie hat nichts mit dem zu tun, was man kauft (Töpfe, Bon-Fotos).
Lösung: Kurve durch drei Topf-Zeilen im Stil von 24 ersetzen (Name 15 pt, Balken 8 pt, Abstand 28 pt), die vierte Zeile „Kleidung“ mit gestricheltem Umriss 1 pt #6541CC. Gesamthöhe wie heute (etwa 100 pt). Preise, Hinweise, Knopf unverändert.
Abnahme: Oben auf 43 sind drei volle und ein gestrichelter Topf zu sehen; auf probe-40 bleibt „Datenschutz“ über dem Knopf.

**Monatsrest-D5** – 54-tippen-gebucht
Stört: Die gebuchte Kategorie zeigt nur einen Haken; der neue Topfstand, den man wissen will, verschwindet.
Lösung: Unter „Lebensmittel“ „✓ noch 152,85 €“, 13 pt, #FFFFFF auf #6541CC. Ohne Topf nur Haken.
Abnahme: Auf 54 steht der neue Rest im gefüllten Feld.

### Prüfer 2
Gesehen: Blatt, Vergleichsbilder start-1/start-2 und gut 55 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, lange Werte, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht/modern: weißer Grund, eine Farbe, eine große Zahl, kaum Kästen. Dunkel gleichwertig.
- Menschlich: keine Kartenstapel, keine Symbolkreise, kurze Sätze („Für null fehlen 285,68 €“).
- Eigenständig: Die Restlinie, die in Tagesringen auf null läuft, trägt Start, Tippen, Bezahlseite, Sperre und Menüzeichen. Keine andere App des Hauses sieht so aus.
- Klarheit: Rest, Betrag pro Tag und Plus-Knopf sind sofort klar, auch im Minus, am letzten Tag und in größter Schrift.
- Handwerk 8, drei bemerkbare Mängel: Betrag ohne Tausenderpunkt (probe-42, 02), Zwischentitel fast ohne Wortabstand (51, 43), Linie beim Tippen reagiert auf 23,40 € und 60 € gleich (probe-71, probe-33).

#### Aufgaben nach Wirkung

**Monatsrest-D1 – Markenzeichen: Die Linie antwortet auf jeden Betrag** (16-tippen-betrag, probe-33, probe-71)
Stört: Bei 23,40 € und bei 60 € liegt der Punkt auf dem kleinen iPhone an derselben Stelle. Der beste Einfall der App wirkt dort wie ein festes Bild.
Lösung: Bisherigen Plan als blasse Punktlinie stehen lassen (#B9A9E8, 1,5 pt, ohne Ringe), neuen Plan in #6442CC mit Ringen darunter; beide treffen sich am Monatsende bei null. Abstand am Heute-Punkt = 8 pt + 32 pt × Wurzel(Betrag ÷ Rest), höchstens 40 pt. Beim Tippen fährt der Punkt in 0,25 s nach (bei „Bewegung reduzieren“ sofort). Einnahme spiegelbildlich nach oben. Minus-Ansicht (18) bleibt. Kein neuer Text.
Abnahme: Bilder mit 23,40 €, 60 € und 400 € zeigen drei klar verschiedene Punkthöhen (rund 13, 16 und 30 pt), alte und neue Linie sind beide sichtbar.

**Monatsrest-D2 – Tausenderpunkt beim Eintippen** (probe-42-lang-tippen, 02-einkommen)
Stört: Oben steht „10340,50“, darunter „10.340,50 €“; im Einstieg „2340“, sonst überall „2.340,00 €“.
Lösung: Große Zahl beim Tippen laufend nach Region gruppieren, nur die Anzeige ändern; Schreibmarke bleibt hinter der letzten Ziffer. Passt die Zahl nicht, Schrift bis 60 % verkleinern, nie umbrechen.
Abnahme: probe-42 zeigt „10.340,50“, 02 zeigt „2.340“, auf Polnisch „10 340,50“; das €-Zeichen bleibt auch auf dem kleinen iPhone ganz im Bild.

**Monatsrest-D3 – Wortabstand in Titeln** (51-vergleich-monatsende, 43-bezahlseite, 02-einkommen)
Stört: „Nach Kategorie“ und „Quedo Premium“ lesen sich fast wie ein Wort, weil die enge Laufweite auch die Leerzeichen zusammenzieht.
Lösung: Laufweite der Zwischentitel (20 pt) auf 0, der Titel (28–30 pt) auf höchstens −0,3 pt. Reicht das nicht, dem Leerzeichen allein +2 pt geben. Große Geldbeträge unverändert.
Abnahme: In 51, 43 und 02 ist jede Wortlücke so breit wie ein kleines „n“; kein Titel bricht neu um.

**Monatsrest-D4 – Nach dem Buchen den neuen Topfrest zeigen** (54-tippen-gebucht)
Stört: Die gewählte Kachel zeigt nur einen Haken, der Rest verschwindet genau dann, wenn er interessiert.
Lösung: Zweite Zeile „✓ noch 152,85 €“ in Weiß, 13 pt, auf #6442CC. Bei Überziehung „✓ 0,75 € zu viel“, ebenfalls Weiß. Ohne Topf nur der Haken. Kachelhöhe bleibt.
Abnahme: Bild 54 zeigt in „Lebensmittel“ Haken und 152,85 €, keine Kachel verrutscht.

**Monatsrest-D5 – Unsichere Angabe der KI abheben** (36-bon-pruefen)
Stört: „bitte prüfen“ trägt denselben violetten Punkt wie „Beispiel“ und fällt nicht als offene Stelle auf.
Lösung: Punkt und Text „bitte prüfen“ in #A85A00 (dunkel #F0A24A), 13 pt halbfett; Punkt vor „Beispiel“ entfällt, Text grau #5F6472. Nach Antippen der Kategorie verschwindet der Hinweis.
Abnahme: Auf 36 gibt es genau eine bernsteinfarbene Stelle und keinen violetten Punkt mehr.

Behalten: Hauptbildschirm, Minus-Ansicht, letzter Tag, Bezahlseite, Menüleiste und Umbau bei größter Schrift.

### Prüfer 3
Gesehen: 84 Einzelbilder (Einstieg, Monat, Tippen, Buchungen, Töpfe, Vergleich, Fixkosten, Bon, Kontoauszug, Bezahlseite, Profil; dunkel, klein, größte Schrift, lange Werte, Französisch, Polnisch), Blatt und beide Hausvergleiche. Nicht jedes Bild des Ordners geöffnet. Bewegung ist auf Bildern nicht prüfbar.

| Kriterium | Note | Grund |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, eine Farbe, eine große Zahl, kaum Kästen. |
| menschlich statt KI | 9 | Kurze, genaue Sätze („8 Tage je 2,93 € weniger“), keine Symbol-Kästchen, keine Karten-Stapel. |
| eigenständig | 9 | Die Restlinie mit den Tagespunkten bis Monatsende trägt Einstieg, Monat, Tippen und Tab-Zeichen; im Haus hat das keine andere App. |
| Klarheit | 9 | Betrag, Tagesbetrag und Plus sind in 2 Sekunden erfasst; auch Minus und letzter Tag sind eindeutig. |
| Handwerk | 8 | Getippte Beträge ohne Tausenderpunkt (probe-42-lang-tippen, 02-einkommen); bei gewähltem Tag zwei gleich große Punkte, „Heute“ verschwindet (11, 52, 56, 57). |

#### Aufgaben nach Wirkung

**Monatsrest-D1: Gewählter Tag und Heute verwechselbar** (11-monat-frueherer-tag, 52, 56, 57)
Stört: zwei gleich große volle violette Punkte, der heutige ohne Beschriftung.
Lösung: gewählter Tag bleibt voll, 14 pt, #6440CC. Heute wird, solange ein anderer Tag gewählt ist, zum Ring 10 pt, Rand 2 pt #6440CC, Füllung #FFFFFF (dunkel: Grundfarbe). „Heute“ bleibt in Grau #5F6475 unter der Achse; bei weniger als 8 pt Abstand zum gewählten Datum entfällt zuerst das Enddatum, dann „Heute“.
Abnahme: Bild 11 zeigt genau einen großen vollen Punkt bei „11. Dez.“ und einen Ring über grauem „Heute“; Bild 57 ohne Überlappung.

**Monatsrest-D2: Tausenderpunkt beim Tippen** (probe-42-lang-tippen, 02-einkommen)
Stört: oben „10340,50“, darunter „10.340,50 €“; große Beträge liest man beim Tippen falsch.
Lösung: Eingabe laufend nach Landesformat gruppieren (2.340 / 10.340,50), Schreibmarke bleibt an ihrer Ziffer, Löschen überspringt den Punkt. Passt die Zahl nicht, Schrift stufenlos bis 44 pt verkleinern.
Abnahme: probe-42 zeigt oben „10.340,50 €“, Bild 02 „2.340 €“; nichts abgeschnitten.

**Monatsrest-D3: Markenzeichen in die Töpfe tragen** (24-toepfe-normal, 26-topf-zu-schnell, 25)
Stört: Hier endet die eigene Bildsprache; graue und violette Balken könnten aus jeder Haushalts-App stammen. „wird knapp“ sagt nicht, wann.
Lösung: statt des Balkens je Topf eine kleine Restlinie, 44 pt hoch, volle Breite, Linie 2,5 pt #6440CC, Fläche darunter #F1EEFD, Punkt 8 pt bei Heute. Danach Tagespunkte 4 pt im bisherigen Ausgabetempo; erreicht die Linie vor Monatsende null, endet sie dort in #A65A00 und links steht „reicht bis 27. Dez.“ statt „wird knapp“. Überzogen: Linie unter null in #BE3A55. Name, Restbetrag und „von 420,00 €“ bleiben; Zeilenabstand 28 pt. Bei größter Schrift Linie 32 pt hoch.
Abnahme: Bild 26 zeigt drei verschiedene Linien; bei Freizeit ist ein Datum ablesbar, an dem der Topf leer ist. Fünf Töpfe bleiben über einmaliges Rollen erreichbar.

**Monatsrest-D4: „bitte prüfen“ geht unter** (36-bon-pruefen, 37, probe-37)
Stört: derselbe violette Punkt steht für „bitte prüfen“, „Beispiel“ und kommende Fixkosten; der Hinweis wirkt nicht wie einer.
Lösung: „bitte prüfen“ in #A65A00, 13 pt halbfett, ohne Punkt; „Beispiel“ als grauer Text #5F6475 ohne Punkt. Der violette Punkt bleibt allein den Fixkosten der Restlinie.
Abnahme: Auf Bild 36 ist „bitte prüfen“ die einzige bernsteinfarbene Stelle; kein violetter Punkt mehr.

**Monatsrest-D5: Zu frühe Zeilenumbrüche** (34-fixkosten-leer, 37-bon-pruefen-gerollt, probe-23)
Stört: vorletzte Zeile bricht mitten im Satz weit vor dem Rand um („gleich vom / Monatsrest ab.“, „bleibt es bei / der Buchung.“).
Lösung: feste Leerzeichen am Satzende nur dort setzen, wo sonst ein Wort unter 5 Buchstaben allein stünde; sonst volle Breite von 24 pt Rand zu 24 pt Rand.
Abnahme: Bild 34 hat höchstens eine kurze Zeile, und das ist die letzte.


# Monatsrest (Quedo) – Funktionsprüfung Runde 10, 27.12.
Programmstand `1e9aac0fd` gegen `cf899d6c2`, darüber nur Fotos (`75c9d12fd`). Pfade ab `Apps/Monatsrest/Sources/`, V = `Views/`. Gesamten Unterschied in Quelltext, Texten und Tests, das Laufprotokoll und 11 Fotos gelesen. Zahleneingabe und Tagessatz mit dem echten Swift-Code der App unter Linux ausgeführt. Auf keinem Gerät bedient.

**Urteil: BESTANDEN. Nichts Schweres, nichts Mittleres; 1 kleiner Punkt (Sonderfall).**

## Offen
- **K1 (klein, am iPhone nicht nachgestellt) Wechselt das Dezimalzeichen, während das Einkommensfeld offen ist, kann der Betrag kippen** (`AmountTyping.swift:19,23,56`).
  - Ablauf: In der Einrichtung „2340,50“ tippen, ohne „Weiter“ in den iPhone-Einstellungen die Region auf USA stellen, zurück in die App und eine Ziffer löschen. Die Regel kennt dann nur noch den Punkt und wirft das Komma weg.
  - Mit dem echten Code: aus „2340,50“ wird 23405. Steht im Feld noch „2.340,50“, wird daraus 2,34. Die falsche Zahl steht sichtbar da, bevor gespeichert wird.
  - Offen ist, ob iOS die App bei diesem Wechsel ohnehin neu startet; dann tritt es nie auf. Der Sprachwechsel in der App ist nicht betroffen: Dabei ist das Feld nie offen.
  - Lösung: Das Dezimalzeichen beim Öffnen des Feldes einmal festlegen und bis zum Verlassen behalten (Merker im `Coordinator` und in `MoneyPage`), oder den Text bei geändertem Zeichen über `Decimal.parse` und `typed` neu schreiben. Dazu ein Test.

## Punkte der letzten Prüfung
- **M1 behoben:** Am Gehaltstag steht „Feste Einnahme, schon eingerechnet“, neben Fixkosten beide Zeilen (Foto 58). Der Ablauf mit dem Kontoauszug ist jetzt ein Test.
- **K1 behoben:** „50,00 € ausgegeben, 20,00 € dazugekommen“, auch bei gleich hohen Beträgen.
- **K2 behoben:** Die erste Bewegung entscheidet (V`RampView.swift`, `RampDrag`). Ein vom Rollen abgebrochener Zug stört den nächsten nicht. Von Hand am iPhone nicht geprüft.

## Besonders geprüft
- **Satz je Tag:** 1.500 Zufallsmonate, 43.473 Tage, drei Zeitzonen, Monatsbeginn 1., 15. und 25., gegen eigenen Nachbau: 0 falsch.
  - Dabei bezahlt, offen, früher oder später bezahlt, für einen anderen Monat bezahlt, Vorgebuchtes, Ausgaben und Einnahmen gemischt.
  - „Keine Buchung“ steht nur da, wenn an dem Tag wirklich nichts war. Ausgaben und Einnahmen ergeben immer die Stufe der Linie. Alle Texte in 8 Sprachen vorhanden.
- **Tausenderzeichen:** 8 Sprachen mal alle Regionen (2.072 Schreibweisen), je 9 Beträge: gespeichert, Zeichen für Zeichen getippt (Punkt und Komma) und eingefügt (EUR, CHF, PLN, ohne Zeichen): 0 falsch, nie Faktor 100 oder 1000.
  - Dazu 300.000 zufällige Eingaben, Löschungen und Ersetzungen an beliebiger Stelle in 8 Regionen: 0 falsch.
  - Einfügen von „2.340,50 €“, „2,340.50“ und „2'340.50“ ergibt überall 2340,50; „2.340“ ergibt 2340. Kein Betrag („Miete“): Das Feld bleibt, wie es war.
  - Anzeige: de, de_AT 10.340,50; de_CH 10’340.50; en 10,340.50; fr 10 340,50; pl 2340 und 10 340,50, wie bei den Beträgen daneben.
  - Unberührtes Feld behält den gespeicherten Betrag bis zur letzten Stelle. Eine zehnte Stelle vor dem Komma wird nicht angenommen.
- **Ausgaben tippen:** Nur die Anzeige ist neu, gebucht wird derselbe Text wie vorher. Höchstens 6 Stellen vor dem Komma, wie bisher.
- **Nicht umgestellte Formularfelder** (Topf, Fixkosten, Buchung ändern, „Dein Monat“): Code nicht geändert. Sie lesen Getipptes und Eingefügtes über dieselbe Lesefunktion, Vorfüllung oben mitgeprüft.
- **0,9 Sekunden nach dem Buchen** (V`EntryPadView.swift:338-367`): Gespeichert wird vor der Pause, es geht also nichts verloren, auch wenn die App dabei beendet wird.
  - Doppelt buchen geht nicht: Die Seite ist gesperrt, und ein zweiter Tipp wird zusätzlich abgewiesen.
  - Die nächste Buchung lässt sich danach normal starten, nur gut eine halbe Sekunde später als bisher. Ohne Topf, bei Einnahmen und bei größter Schrift bleibt es bei 0,35 Sekunden.
  - „Rückgängig“ zählt seine Zeit erst ab dem Schließen.
- **Rest in der Kachel:** Stimmt mit dem Topf nach dem Buchen überein (Fotos 54 und 59: 152,85 € übrig, 63,75 € zu viel). Anderer Tag im Monat zählt, Vormonat ändert den Topf von jetzt nicht, hinter „Mehr“ steht der Rest auch.
- **Neue Buchung bei gewähltem Tag:** bleibt nur stehen, wenn dort alles Neue zu sehen ist; Vormonat führt jetzt richtig zu heute.

## Funktionen alt gegen neu
Alle Knöpfe, Wege und Blätter der geänderten Dateien verglichen: keiner verloren. Tippen auf die Zahl, Tastatur beim Öffnen, „Weiter“ und Wischen zum Schließen der Tastatur sind beim neuen Feld verdrahtet. Speicherformat nicht geändert, alte Daten lesbar. Keine neue Anzeige hängt an einer laufenden Bewegung.

## Tests und Lauf
152 → 168, kein Name entfallen, 16 neu. Eine Prüfung wurde umgestellt (`hasFixed` entfiel, jetzt der angezeigte Satz), sie ist nicht schwächer.
Lauf 51987855829 selbst gelesen: grün, 168 Tests, 0 Fehler. App-Ordner `341471501` und Packages `c7631cc2e` gleich dem Programmstand, auch unter dem Fotosatz. „Kern-Tests“ übersprungen, Kern unverändert. `check_strings.py`: Übersetzungen OK.

## Design Runde 10 (Mittel 9/9/9/9/9)

### Prüfer 1
Geprüft: Blatt, Vergleichsblätter und 40 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, lange Texte, Polnisch; Französisch nicht geöffnet).

| Merkmal | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Weißer Grund, eine Farbe, eine große Zahl, Linien statt Karten (04, 21, 24) |
| menschlich statt KI | 9 | Keine Kartenstapel, keine Symbolkreise, knappe eigene Sprache |
| eigenständig | 9 | Die Restlinie mit den Tagespunkten trägt Start, Eingabe, Bezahlseite und Sperre; im Haus einmalig |
| Klarheit | 9 | Rest und Betrag pro Tag sofort lesbar; „Antippen bucht 23,40 €“ erklärt die Eingabe (16) |
| Handwerk | 9 | Nichts abgeschnitten oder überlappend, auch klein, dunkel und in größter Schrift |

Kein Mangel drückt eine Note unter 9. Die Aufgaben sind Feinschliff. Das Markenzeichen ist schon da und braucht kein zweites; D1 macht es stärker.

#### Aufgaben nach Wirkung

**Monatsrest-D1, Markenzeichen: Die Buchung bewegt die Linie** (09-monat-rueckgaengig)
- Stört: Beim Tippen sieht man den Punkt fallen (16). Zurück auf „Monat“ ist davon nichts mehr zu sehen, die Leiste sagt nur „4,60 € gebucht / Lebensmittel“.
- Lösung: Solange die Rückgängig-Leiste steht, bleibt der alte Heute-Punkt blass stehen (12 pt, #B9A9E8), der neue sitzt darunter (14 pt, #6741CC), dazwischen ein 3 pt starker Strich. Mindestabstand der Punktmitten 10 pt, damit auch kleine Beträge sichtbar sind. Beim Erscheinen fällt der Punkt in 0,4 s; bei „Bewegung reduzieren“ steht er sofort. Zweite Zeile der Leiste: „Lebensmittel · 0,57 € pro Tag weniger“. Mit der Leiste verschwindet der blasse Punkt.
- Abnahme: Bild 09 zeigt zwei Punkte über „Heute“ mit Strich und in der Leiste die Wirkung pro Tag.

**Monatsrest-D2, Minus ohne Blick nach vorn** (07-monat-minus, probe-30-klein-minus, probe-15)
- Stört: Derselbe Betrag steht zweimal untereinander („−285,68 €“, „Für null fehlen 285,68 €“). Rechts von „Heute“ ist die Kurve leer, obwohl noch 8 Tage kommen; die Eingabe zeigt dort eine Linie (probe-04).
- Lösung: Text nur noch „Noch 8 Tage bis 31. Dez.“ (17 pt), „Töpfe ansehen“ bleibt. Vom roten Punkt läuft eine waagerechte Punktlinie (2 pt, Rot des Punktes) bis zum 31. Dez., gleiche Machart wie in der Eingabe, ohne Tagesringe. Die rote Fläche endet weiter bei „Heute“.
- Abnahme: 285,68 steht genau einmal auf dem Bild; die Punktlinie endet über „31. Dez.“.

**Monatsrest-D3, Zeilen ohne Betrag** (58-monat-gehaltstag)
- Stört: „Fixkosten, schon abgezogen“ und „Feste Einnahme, schon eingerechnet“ sind graue Sätze ohne Zahl. Wer den 1. antippt, will Miete und Gehalt sehen; darunter ist Platz frei.
- Lösung: Beide Sätze durch normale Buchungszeilen ersetzen (Name 17 pt #1C1B29, darunter 14 pt grau, Betrag rechts 18 pt): „Miete / Fixkosten, schon abgezogen / 780,00 €“, „Monatsticket / … / 58,00 €“, „Geld im Monat / schon eingerechnet / 2.340,00 €“. Beträge ohne Vorzeichen wie in Bild 52, weil sie im Rest schon stecken.
- Abnahme: Jede Zeile unter „Di. 1. Dez.“ hat rechts einen Betrag; kein loser grauer Satz mehr.

### Prüfer 2
Gesehen: Blatt, Vergleichsblätter start-1 und start-2, 68 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, lange Werte, Französisch, Polnisch). Pt-Angaben: großes iPhone, vom Bild geschätzt.

#### Noten
| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- **Leicht/modern 9:** weißer Grund, eine Zahl, eine Kurve, ein Hauptknopf; kaum Kästen. Auch dunkel ruhig.
- **Menschlich 9:** Listen ohne Karten, knappe Sätze, keine Symbolkästchen, keine Verläufe.
- **Eigenständig 9:** Die Kurve mit einer Perle je Resttag gibt es in keiner anderen App der Vergleichsblätter. Sie trägt Begrüßung, Monat, Tippen, Bezahlseite, Sperre und das Menüsymbol.
- **Klarheit 8:** Normalfall in 2 Sekunden klar. Mängel: Im Minus steht dieselbe Zahl zweimal und kein greifbarer nächster Schritt (07-monat-minus, probe-30-klein-minus). „CAMT.053 oder CSV“ versteht ein normaler Nutzer nicht (14-neu).
- **Handwerk 9:** Auf keinem der gesehenen Bilder Überlappung oder abgeschnittene Zahl; größte Schrift ist eigens umgebaut. Reste (D3, D4) fallen kaum auf.

#### Aufgaben nach Wirkung
**Monatsrest-D1 · Minus sagt, wo es hakt** (07-monat-minus, 48-letzter-tag-im-minus, probe-02, -15, -30, -77)
- Stört: „Für null fehlen 285,68 €“ wiederholt die große Zahl; „Töpfe ansehen“ bleibt allgemein.
- Lösung: Satz ersetzen durch „Noch 8 Tage. Am meisten drüber: Haushalt, 29,00 €.“ (17 pt, #1E1E28, Betrag #C03A55). Link darunter „Haushalt ansehen“ (#6541CC, Tippfläche 44 pt) öffnet genau diesen Topf. Ist kein Topf überzogen: „Größte Ausgabe: <Geschäft>, <Betrag>“, Link öffnet die Buchung. Am letzten Tag „Letzter Tag.“ statt „Noch 8 Tage.“ Schuldnerberatung bleibt.
- Abnahme: Der Minusbetrag steht nur einmal auf dem Bild; Satz und Link nennen denselben Topf oder dieselbe Buchung.

**Monatsrest-D2 · Markenzeichen: „Deine Monate“ als Kurvenreihe** (29-vergleich, 51-vergleich-monatsende, probe-06, -19, -76)
- Stört: Die eigene Kurve verschwindet nach dem Monatsende; Vergleich zeigt nur zwei Linien und übliche Balken. Hier liegt der Schritt von sehr gut zu außergewöhnlich.
- Lösung: Unter „Nach Kategorie“ Abschnitt „Deine Monate“ (20 pt). Je abgeschlossenem Monat eine Zeile, 64 pt hoch, ohne Karte: links Monatsname 17 pt, Mitte echte Restkurve 120 x 36 pt (Linie 2 pt #6541CC, Fläche #F2EEFD, unter null #C03A55/#FBEFF0) mit Endpunkt 8 pt, rechts Endbetrag 17 pt. Gleicher Maßstab in allen Zeilen, höchstens 6, dann „Alle“. Antippen öffnet den Monat. Erst ab einem abgeschlossenen Monat zeigen. Größte Schrift: Kurve unter den Namen, volle Breite.
- Abnahme: Gerolltes Bild mit mindestens drei Monaten; ein Minusmonat ist ohne Lesen an der Kurve erkennbar.

**Monatsrest-D3 · Kleiner und mittlerer Betrag sehen gleich aus** (probe-33-klein-tippen-betrag, probe-71-polnisch-klein-tippen)
- Stört: Bei 60 € und bei 23,40 € sinkt der Punkt gleich tief. Die Kurve zeigt also nicht, was der Betrag bewirkt.
- Lösung: Feste Mindeststufe entfernen, Höhe streng aus Betrag geteilt durch Rest. Damit Kleines sichtbar bleibt: alter Punkt als offener Ring 12 pt, Linie 2 pt #B9A9EA; neuer Punkt gefüllt 8 pt #6541CC, darf im Ring liegen.
- Abnahme: Bilder mit 23,40 €, 60 € und 240 € nebeneinander zeigen drei verschiedene Tiefen.

**Monatsrest-D4 · Bezahlseite auf kleinem iPhone** (probe-59-franzoesisch-klein-bezahlseite, probe-72-polnisch-klein-bezahlseite)
- Stört: Der graue Text wird von der Fußleiste zerschnitten; Wiederherstellen, Bedingungen und Datenschutz sind ohne Rollen nicht zu sehen.
- Lösung: Unter 700 pt Bildschirmhöhe Kurve von rund 85 auf 48 pt, Abstand darunter auf 16 pt. Den Satz „Alles andere bleibt gratis …“ hinter die drei Links setzen. Der Erinnerungssatz bleibt vor den Links.
- Abnahme: Auf beiden Bildern sind Preise, Erinnerung und alle drei Links ganz über der Trennlinie sichtbar.

**Monatsrest-D5 · Fachwort im Plus-Menü** (14-neu)
- Stört: „CAMT.053 oder CSV, gelesen auf dem iPhone“.
- Lösung: „Datei aus deinem Online-Banking, bleibt auf dem iPhone“ (14 pt, wie bisher). Dateiformate erst im nächsten Schritt bei der Dateiauswahl nennen.
- Abnahme: Im Menü „Neu“ steht kein Dateiformat mehr.

### Prüfer 3
Gesehen: 70 Einzelbilder in Nutzungsreihenfolge (hell, dunkel, klein, größte Schrift, lange Beträge, FR/PL), danach das Blatt und start-1/start-2.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht 9:** weißer Grund, eine Farbe, eine große Zahl, kaum Kästen.
- **Menschlich 9:** ruhige Listen statt Karten, klare Sätze, keine Symbolkästchen.
- **Eigenständig 9:** Die Restlinie mit einem Punkt je Tag gehört nur dieser App. Sie trägt Start, Monat, Tippen, Bezahlseite und Sperre.
- **Klarheit 9:** Rest und Betrag pro Tag sind sofort lesbar; „Antippen bucht 23,40 €“ sagt genau, was passiert.
- **Handwerk 8:** In der größten Zahl der App klebt das Komma an der Folgeziffer: „437,16“ (52-monat-kommender-tag, probe-84-klein-kommender-tag), „799,12“ (13-monat-nach-dem-kontoauszug), „13.983,15“ (probe-44-lang-toepfe). Bei „874,32“ (04) sitzt es richtig.

#### Aufgaben nach Wirkung

**Monatsrest-D1 – Komma in großen Beträgen** (52, 13, 25, probe-44, probe-84)
Stört: Komma und folgende 1 berühren sich fast, die Zahl wirkt „437̦16“ statt „437,16“.
Lösung: In allen Beträgen ab 34 pt die Paar-Unterschneidung der Schrift abschalten und nach dem Komma 3 pt Zusatzabstand setzen (bei 48 pt und kleiner 2 pt). Ziffernabstand sonst unverändert. Passt die Zahl nicht, wie bisher verkleinern.
Abnahme: In 52, 13 und probe-44 ist zwischen Komma und 1 klar Weiß zu sehen, etwa so viel wie bei „874,32“ in 04.

**Monatsrest-D2 – Markenzeichen: Der Tagesschritt wird spürbar** (16-tippen-betrag, 54-tippen-gebucht, probe-33)
Stört: Beim Alltagsbetrag 23,40 € liegen alter und neuer Punkt übereinander; der stärkste Einfall der App ist nur bei großen Beträgen (17, 18) zu sehen.
Lösung: Mindestabstand der beiden Punktmitten 18 pt, sobald ein Betrag über 0 steht; größere Beträge maßstäblich darüber. Alte Restlinie als feine Punktlinie #B9ABE6, 1,5 pt, bis zum Monatsende stehen lassen, neue Linie #6540CC davor. Beim Buchen fällt der Punkt in 0,35 s mit leichtem Tippgefühl herunter. Die Zahl „Danach pro Tag“ bleibt exakt.
Abnahme: In 16 sind zwei getrennte Punkte, ein Verbindungsstrich und zwei Linien zu sehen; in 17 ist der Schritt weiterhin deutlich größer.

**Monatsrest-D3 – Hilfe im Minus antippbar** (07-monat-minus, 48, probe-02, probe-30)
Stört: „hilft eine kostenlose, vertrauliche Schuldnerberatung“ ist grauer Text ohne erkennbaren Weg dorthin.
Lösung: Text auf „Passiert das öfter?“ kürzen (15 pt, #5F6475), darunter „Schuldnerberatung finden“ in 16 pt #6540CC mit Pfeil 12 pt, Tippfläche 44 pt, öffnet eine passende Beratungssuche des Landes. Der alte Satz entfällt.
Abnahme: In 07 steht genau eine graue Zeile und darunter ein violetter Link mit Pfeil.

**Monatsrest-D4 – Buchungen dichter** (21-buchungen)
Stört: Fast jede Buchung hat eine eigene Datumszeile; nur sechs passen auf den Bildschirm.
Lösung: Hat ein Tag nur eine Buchung, Datumszeile weglassen und in die graue Zeile setzen: „Di. 22. Dez. · Lebensmittel“. Ab zwei Buchungen bleibt die Tageszeile. Zeilenhöhe 64 pt.
Abnahme: In 21 sind mindestens acht Buchungen über der Menüleiste zu sehen.
