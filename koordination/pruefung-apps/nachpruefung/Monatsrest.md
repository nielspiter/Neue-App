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
