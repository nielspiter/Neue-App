# Grünteller (Arbeitsname, Ordner `Gruenteller`)

**Zweck:** Teller fotografieren und sehen, ob die sechs Nährstoffe stimmen, auf die man bei veganer Ernährung achten
muss: Protein, Eisen, Calcium, Jod, Vitamin B12 und Omega-3. Schätzung, keine Diagnose.

**Zielgruppe:** Menschen ab 16, die vegan leben oder gerade umsteigen (Deutschland, Österreich, Schweiz zuerst).

| Was | Wert |
|---|---|
| Anzeigename | Grünteller |
| Bundle-ID | `com.nielspiter.gruenteller` |
| Proxy-ID | `vegan` (`proxy/src/recipes/vegan.ts`) |
| Abos | `gruenteller.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `gruenteller.premium.monthly` (Vorschlag 5,99 €; die Beispielpreise auf Bildschirmfotos zeigen 4,99 €, bitte einen Preis festlegen); kein Wochenabo (Messlatte A4) |
| Gratis | 3 Teller-Fotos; Wochenteller, Einkaufsliste, Eintragen ohne Foto, Ergänzungen, Erinnerungen und Verlauf immer frei |
| Aufbau | Leitbild „Der Teller“, siehe `LEITBILD.md`: eigene Einstiegsseite, Menüleiste mit vier Punkten ohne Mittelknopf, Kamera mit rundem Rahmen, Ergebnis und Woche als Teller, eigene Bezahlseite (`PlatePaywall`), Fragen → Ziele → App (Bezahlseite einmal schließbar nach dem ersten gesicherten Teller, sonst nach den 3 Gratis-Fotos; das erste Ergebnis kommt immer davor, Messlatte A1) |
| Farben | Porzellan und Tinte `#14161B`, einzige Buntfarbe Grün `#74B72B` / `#BFE08F` für „von dir angegeben“ |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL: Texte, Wortlisten (`FoodLexicon`), Beispiel, Hilfeseiten, Store-Texte (`docs/store-texte-*.md`) |
| Datenschutz | `docs/gruenteller/privacy.html`, `docs/gruenteller/support.html` |

## Eigener Nutzen (anders als GainPlate und Restlos)
- **Wochenteller** für Protein, B12, Jod, Calcium, Omega-3 und Eisen: Schnitt der erfassten Tage der Woche, Stufen „gut“
  ab 90 % (Feld voll), „etwas“ ab 60 % (kleineres Stück), sonst „noch Platz“ (nie „Mangel“). Ein einzelner Tag zählt höchstens
  mit 150 %, damit ein Ausreißer keine Lücke verdeckt. Das Feld zeigt das Foto der Mahlzeit mit dem größten Beitrag; Grün heißt „von dir
  angegeben“. Tippen auf ein Feld nennt die Mahlzeit und ihren Beitrag, erklärt den Nährstoff und zeigt gute vegane Quellen.
- **Der laufende Tag zählt erst ab zwei Mahlzeiten** im Schnitt mit, sonst sähe jeder Morgen nach einer Lücke aus; bis dahin steht ein
  Hinweis unter dem Teller. Ausnahme: Ist heute der einzige Tag der Woche mit einer Mahlzeit, zählt er sofort. Vergangene Tage zählen immer.
- **Ergänzungen abhaken** (B12, Jod-Tablette, Algenöl). B12 wahlweise als Tages- oder Wochen-Dosis; die Wochen-Dosis gilt sieben
  Kalendertage ab der Einnahme (`SupplementCover`), nicht bis Sonntag. Vergessene Haken der letzten sechs Tage lassen sich im
  Nährstoffblatt nachtragen. Ein Tag nur mit Haken ist kein Esstag.
  Jeder Haken merkt sich, ob er eine Tages- oder Wochen-Dosis war (`SupplementLog.weekly`); Umschalten ändert frühere Haken nicht.
  Haken aus alten Fassungen ohne Angabe zählen nur an ihrem Tag.
  Läuft eine Wochen-Dosis noch, trägt „Neu genommen“ die nächste ein, ohne die alte zu löschen.
- **B12 aus einem Foto zählt nie allein:** erst nach „Steht B12 auf der Packung?“ oder mit abgehaktem Präparat.
- **Algen und viel Jod:** Das Jod-Feld heißt dann „unklar“, dazu ein ruhiger Hinweis. Grenze 500 µg am Tag; Eisen-Hinweis über 40 mg.
  Feld, Satz darunter, Hinweis, gespeicherter Teller, Export und Woche fragen dieselbe Regel (`SafetyLimit.isIodineUnclear`, `DayCover`):
  Der Teller rechnet Haken und übrige Mahlzeiten desselben Tages mit.
- **Zusätze am Drink** („Hafermilch mit Calcium und B12“) liest `DrinkExtras`; ein Zusatz ohne Drink steht unter „Nicht gefunden“.
- **Ergebnis als Teller:** Das Foto teilt sich in sechs Felder, die Überschrift nennt das Stärkste und den leeren Platz. „Was das Foto nicht
  sieht“ (Jodsalz, Drink, Leinöl) füllt Felder mit einem Tipp. Dazu **Vegan-Check** (z. B. Honig, Käse) und Tipp zur Aufnahme.
- **Tausch-Ideen aus dem Foto** (auf dem iPhone nach den Lücken der Woche geordnet), mit einem Tipp auf die Einkaufsliste.
- **Einkaufsliste der Lücken:** Vorschläge aus einer festen, geprüften Liste je Nährstoff, eigene Einträge, teilen
  per Teilen-Menü. Erinnerung am Abend vor dem Einkaufstag.
- **Verlauf:** vier Wochenteller nebeneinander, der dauerhaft leere Platz ist umrandet; alle Teller nach Tagen, Weg zum vollen Teller
  inklusive Blutwerte-Check beim Arzt, Abzeichen, Export als Text und Tabelle.

## Besonderheiten
- Mindestalter 16, Essstörungs-Hilfe und Gesundheitshinweis aktiv. Kalorien werden nur klein angezeigt, es gibt kein
  Kalorienziel.
- Ziele angelehnt an die Referenzwerte von DGE und ÖGE (Jod 150 µg, B12 4 µg, Calcium 1000 mg, unter 19 Jahren 1200 mg, Eisen
  Frauen 16 mg, ab 51 Jahren 14 mg, Männer 11 mg, Protein 1,0 g je kg) und für Omega-3 an US-Werte (ALA 1,1 bis 1,6 g).
  Schwangerschaft: Eisen 27 mg, Jod 220 µg, B12 4,5 µg, ALA 1,4 g. Stillzeit: 16 mg, 230 µg, 5,5 µg, 1,3 g, Protein 1,2 g je kg.
  Dazu immer der Rat, das mit Ärztin, Arzt oder Hebamme zu besprechen. Alle Werte stammen aus Suchauszügen, nicht aus den
  Originalen; eine Fachperson soll sie vor dem Start bestätigen (Quellen in `SOLL.md`).
- KI-Anleitung: keine Medikamente, keine Eisentabletten, keine Algen als Jodquelle (zu viel Jod möglich).

## Fotos vor dem Store
- Drei weitere vegane Teller mit freier Lizenz oder selbst fotografiert, senkrecht von oben, runder Teller, mindestens 1200 Pixel:
  Haferbrei mit Walnüssen, Linsen mit Spinat, Nudeln oder Ofengemüse. Bisher teilen sich alle Beispiele drei Fotos.
- Neues App-Symbol: Das jetzige (grün) passt nicht mehr zu Porzellan und Tinte. Vorschlag: weißer Teller mit sechs Feldern, eines leer.
- Bildnachweise: `BILDNACHWEISE.md`.

## Bildschirmfotos
`screenshots.txt`. `-seedDemo YES` ersetzt die Daten der Testfassung durch die Beispielperson und stellt die Uhr der App auf Donnerstag,
14. Januar 2027, 19:05 Uhr. `-seedStand` wählt den Stand: `leer`, `morgen` (die erste Mahlzeit dieser Woche), `nachher` (mit Abendessen),
`frei` (Gratis-Fotos aufgebraucht), `wochendosis`, `schwanger`, `algen`, `algenjod`. Weitere: `-shotSalt YES`, `-shotPage reminders|person|settings`, `-scrollTo nutrients|plates|road`,
`-shotAlgen YES` (Ergebnis mit Algen und B12-Frage), `-shotOhneKI YES` (ohne Adresse der Auswertung), `-shotBreite 320` (schmales iPhone).

## Neue Gestaltung zum Testen
Die Woche gibt es zusätzlich mit großem Teller (`Sources/Views/SetPlate.swift`, Anordnung der Schrift `Sources/PlateLabels.swift`): Die Namen stehen
waagerecht neben dem Teller, vier in den Ecken, Protein darüber, Calcium darunter, jeweils mit Zeichen und Wort für den Stand (`LevelSign`: Haken = gut, halb voll = etwas,
leerer Kreis = noch Platz, Fragezeichen = unklar). Passt „noch Platz“ nicht daneben (lange Sprachen, kleines iPhone), steht das Wort bei allen leeren Feldern im Feld. Vor der
ersten Mahlzeit ist der Teller leer: gestrichelte Umrisse und die sechs Namen, kein Essensfoto. Die gebogene Schrift auf dem Tellerrand war zu klein und ist entfernt. Der Teller nimmt den
Platz, den Überschrift und Zeilen frei lassen, damit Vorschlag und Ergänzung (auch die Wochendosis mit „Neu genommen“) ganz über dem Knopf stehen. Ab sehr großer
Schrift steht statt der Namen die Liste der sechs Nährstoffe gleich unter dem Teller. Die Menge Jod je Gramm Salz steht im Blatt zu Jod bei den Quellen. Auf dem
kleinen iPhone steht der Zeitraum unter den Zeilen. Vor der ersten Mahlzeit zeigen Verlauf und Einkauf in beiden Fassungen den Beispielteller mit Namen auf den Feldern (`ExamplePlate`). „Schätzung, keine Diagnose“ steht in beiden Fassungen direkt am Teller. Umschalten: Ich, letzte Zeile, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Grünteller“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos anlegen (wie in `docs/EINRICHTUNG.md`).
- Vor dem Start: Schätzungen mit echten Fotos prüfen, ideal ein kurzer Blick einer Ernährungsfachkraft auf
  die Zielwerte (`Sources/Nutrition.swift`) und die Lebensmittel-Liste (Texte `food.*`).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung gehen erst nach der Zustimmung und nur beim Tippen auf
„Auswerten“ an unseren Vermittler (Cloudflare) und von dort an den KI-Dienst (OpenAI):

| Feld | Inhalt | Wozu |
| --- | --- | --- |
| Foto(s) | bis zu 4 Tellerfotos als JPEG | Auswertung |
| Beschreibung | nur wenn selbst eingetippt (z. B. „mit Hafermilch“) | Auswertung |
| App, Sprache, Region | `vegan`, z. B. `de`, `DE` | Antwortsprache |
| Geräte-Kennung | zufällige Kennung ohne Namen (Kern) | Missbrauchsschutz am Vermittler |

Nicht gesendet: Gewicht, Alter, Geschlecht, Schwangerschaft, Lücken der Woche, Ergänzungen, Verlauf, Einkaufsliste. Bis 27.12.2026
gingen Lücken (`focus`) und Ergänzungen (`supplements`) mit; das Rezept nimmt sie für ältere Fassungen weiter an. Die Zustimmung nennt
jedes Feld sichtbar. Ohne Adresse der Auswertung geht nichts raus, es gibt kein Beispiel als Ergebnis und nichts zählt. Beleg: `Tests/DataSheetTests.swift` fängt jede Anfrage im Simulator ab und vergleicht
sie Feld für Feld mit dieser Liste (Foto, bis 4 Fotos, Beschreibung, Eintragen ohne Foto sendet nichts). Noch zu prüfen am gebauten Stand (Fassung 3.0): kein Aufruf vor der Zustimmung,
keiner nach Ablehnung, keine Ortsangaben im Foto.

## Wünsche an den Kern
- ~~Zustimmung vor dem ersten Foto (A21)~~: erledigt in Kern-Runde 1.
- ~~Bezahlseite mit eigenem Teller~~: gelöst über `\.paywallPage` (Kern, additiv), ebenso der runde Kamerarahmen `.plate`.
- ~~Teller aus dem Verlauf erneut einfügen~~: in der App gelöst („Schon mal gegessen“ beim Eintragen ohne Foto).
- Ergebnis-Ansicht: „Zutat ergänzen und neu auswerten“ (Messlatte A11, Vorlagen-Blatt): Text der Ergänzung als
  `description` mit demselben Foto erneut schicken; das Ergebnis aus dem Speicher darf dabei nicht greifen.
- Nachfragen zum Ergebnis (Messlatte 3.2 Nr. 32): ein Frage-Feld unter dem Ergebnis, das Foto und bisheriges Ergebnis
  als Zusammenhang mitschickt; Antworten nur in Worten, ohne neue Nährwert-Zahlen.
