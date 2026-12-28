# Nachprüfung Zutatenklar (Listinta) · Zweig claude/zutatenklar-leitbild

## 28.12., Funktion nach Umbau
Frischer Prüfer, nichts gebaut, kein Mac-Lauf. Pfade ohne Zusatz: `Apps/Zutatenklar/Sources`. Ein früherer Funktionsbericht (`pruefung-apps/Zutatenklar.md`) liegt nicht vor.

| Stand | Commit | Beleg |
|---|---|---|
| Geprüft (jüngster Stand) | `8dd60fdf5`, 26.12., 17:14 UTC | kein Prüflauf zu diesem Stand (`[skip ci]`) |
| Letzter grüner CI-Lauf | `6ac03008c`, 18.12. | Lauf 50259845319 |
| Letzter grüner Mac-Lauf | `40faa92d1`, 25.12. | 228 Tests grün, nur laut Commit-Text; danach mehr als 12 Commits, einige ausdrücklich „ungetestet“ |

**Urteil: nicht bestanden.** Keine Hauptfunktion ging verloren, und bei Zweifel bleibt das Ergebnis fast immer offen. Es gibt aber Wege zu einer falschen Entwarnung (N1 bis N4), und Blätterteig gilt für Veganer neuerdings fälschlich als „passt nicht“ (N5).

**Zum Auftrag:** Listinta prüft halal, koscher, vegetarisch und vegan. Sie ist keine Allergie-App, hat keine Einstellung für Unverträglichkeiten und keinen Strichcode. Beides wird nirgends versprochen (Strichcode: SOLL F10, bewusst weggelassen). Diese Prüfpunkte habe ich sinngemäß auf Ernährungsweise und Foto angewandt.

### 1. Funktionen vorher und heute
| Funktion | Ergebnis | Beleg |
|---|---|---|
| Kamera zuerst, Urteil groß oben, Verlauf zweiter Reiter, keine Punktzahl | bestanden | `Views/RootView.swift:22-37`, `ResultVerdict` |
| Ernährungsweise und Strenge wirken überall sofort | bestanden | Start, Ergebnis, Verlauf, Lexikon, Liste und Export rechnen mit demselben Profil |
| Teilweise lesbares Foto: „Das Ende fehlt“, keine Entwarnung | bestanden | `Rules.status`, `testOnlyTheUserCanConfirmAnIncompleteList` |
| Rest fotografieren | **nicht bestanden** | N1, N2, N6 |
| Vermutung der KI nie als „passt“ | bestanden | `NoFalseClearanceTests`; Probe mit unbekannten Zutaten: immer „offen“ |
| Zusatzstoffe und E-Nummern | bestanden, Tabelle lückenhaft | rund 130 E-Nummern geprobt: keine falsche Zuordnung gefunden; viele häufige fehlen und bleiben offen (N8) |
| Zutaten-Namen richtig zugeordnet | **nicht bestanden** | N4, N5 |
| Urteil passt zu den gezeigten Gründen | bestanden | beide kommen aus denselben Ergebnissen (`Rules.results`) |
| Quelle und Stand, keine Panikmache, keine Gesundheitsversprechen | bestanden | Tabelle Stand 2026-11, gültig bis 2027-11; danach keine Entwarnung mehr |
| „Kann Spuren enthalten“ | halb | steht im Ergebnis, fehlt beim Teilen und im Verlauf (N7) |
| Andere Sprachen | halb | Tabelle kennt acht Sprachen; Fremdes bleibt offen; echte Lesung nicht prüfbar |
| Kein Netz oder Fehler: nichts erfunden, nichts gezählt | bestanden | Fehlerseite des Kerns; ohne Proxy-Adresse siehe N9 |
| Herstellerfrage, Erinnerung, Antwort eintragen | bestanden, kleiner Mangel | N11 |
| Text berichtigen, Nachfragen, Lexikon, Einkaufsliste, Export, Löschen | bestanden im Quelltext | `ListintaResultTests`, `DataSheetTests` |
| Verlauf bleibt erhalten | bestanden im Quelltext | neue Felder haben Vorgabewerte; Umstieg am Gerät nicht geprüft; Speicherfehler siehe N11 |
| 10 Gratis-Prüfungen, Bezahlseite, Wiederherstellen | bestanden, ein Mangel | Preise von Apple, Tag und Betrag der Abbuchung stehen da; N6 |
| Was an die KI geht, steht im Datenblatt | bestanden | `docs/zutatenklar/privacy.html`: Foto, Sprache, Land, Nachfragen, Kennung; das Profil bleibt auf dem iPhone |

**Beim Umbau weggefallen, ohne Schaden:** Feld „E-Nummer nachschlagen“ auf dem Start (Suche weiter im Lexikon), Anzeige der Strenge auf dem Start, die vierte „letzte Prüfung“, die Kamera in der Leiste (jetzt nur auf dem Start).

### 2. Neue Mängel
**N1, schwer: Nach „Rest fotografieren“ entwarnt die App ohne Bestätigung.** Häufigkeit: bei langen oder gewölbten Etiketten.
- Ablauf: erstes Foto unvollständig. Das zweite Foto zeigt nur das Ende, die Mitte fehlt auf beiden. Nennt die KI das zweite Foto „vollständig“, steht „Nichts Fragliches“ da.
- Ursache: `Models.swift:47` setzt die ganze Liste auf vollständig, sobald das Restfoto es für sich ist. APP.md Zeile 39-40 verspricht das Gegenteil: Der Nutzer bestätigt, bis dahin bleibt es offen. `ListintaResultTests` (`testRestIsAppendedWithoutLosingAnything`, letzte Zeile) schreibt das falsche Verhalten fest.
- Lösung: nach dem Anhängen immer unvollständig, bis der Nutzer „Ja, alles da“ tippt.
- Test: `first.appending(reading([Salz], full)).readable == .partial`, Status `.incomplete`; erst nach `confirmedComplete` `.fits`.

**N2, mittel: Nach einem unlesbaren Restfoto wird das nächste Foto eine eigene Prüfung.** Häufigkeit: gelegentlich.
- Ablauf: Rest fotografieren, unscharf, „Neu fotografieren“. Das neue Foto hängt nicht mehr an der alten Prüfung. Das Ende allein kann „Nichts Fragliches“ ergeben.
- Ursache: `Views/RootView.swift:86-89` löscht `restOf`.
- Lösung: `restOf` behalten, solange das Foto unbrauchbar war. Test: nach unlesbarem Rest und neuem Foto gibt es eine Prüfung mit allen Zutaten.

**N3, mittel: Übersieht die KI eine Zutat in ihrer Aufzählung, merkt die App es nicht.** Häufigkeit: unbekannt, hängt von der KI ab.
- Ablauf: Im gelesenen Volltext steht „Gelatine“, in der Aufzählung fehlt sie. Die App entwarnt.
- Ursache: Die Regeln lesen nur `ingredients`, nie `raw_text`.
- Lösung: die Tabelle auch über den Volltext laufen lassen; ein Treffer ohne Zutat ergibt „unvollständig“ mit Hinweis. Test: Volltext mit Gelatine, Aufzählung ohne, Status nicht `.fits`.

**N4, mittel: Einzelne Zutaten werden falsch entwarnt.** Nachgerechnet mit den echten Regeln der App, Herkunft unbekannt. Häufigkeit: selten bis gelegentlich. Bestand schon vor dem Umbau.
- „Eierlikör“ gilt als vegan passend, weil nur „Likör“ erkannt wird. Nur wenn die KI selbst „Ei, steht auf der Packung“ meldet, stimmt es.
- „Honigwein“ und „Rumaroma“ gelten bei halal als passend, ohne Hinweis auf Alkohol.
- Lösung: eigene Schreibweisen in der Tabelle (Eierlikör = Ei und Alkohol, Honigwein/Met = Honig und Alkohol, Rumaroma = offen). Test: je Zutat das Ergebnis für alle vier Ernährungsweisen.

**N5, mittel: Häufige Zutaten gelten fälschlich als „passt nicht“.** Häufigkeit: oft, vor allem bei Backwaren und veganen Ersatzprodukten.
- **Neu durch den Umbau:** Blätterteig, Lorbeerblätter, Minzblätter, Teeblätter, Salatblätter und Weinblätter gelten als Milch, also als nicht vegan. Ursache: Das neue Suchwort „latte“ steckt in „b-latte-r“ (Blätter ohne Umlautpunkte). Vorher waren sie offen oder passend.
- **Neu:** „mantequilla de maní“ und „panna di soia“ gelten als Milch.
- **Schon vorher:** Butterschmalz, Entenschmalz, Pflanzenschmalz und Zwiebelschmalz gelten als Schwein, also für alle vier als „passt nicht“. Sojasahne, Hafersahne, Kokossahne, Sojajoghurt, „vegane Butter“, „veganer Käse“ und Butternusskürbis gelten als Milch.
- Lösung: „latte“ nur als ganzes Wort; Ausnahmen für pflanzliche Zusätze (Soja, Hafer, Kokos, Reis, vegan, pflanzlich); „Schmalz“ allein als Schwein, zusammengesetzt nach dem Vorderwort oder offen.
- Test: jede genannte Zutat einzeln, dazu eine Liste mit 200 häufigen Zutaten je Sprache gegen erwartete Ergebnisse.

**N6, mittel: Jedes brauchbare Restfoto kostet eine weitere der 10 Gratis-Prüfungen, ohne dass es dasteht.** Häufigkeit: bei jeder angehängten Liste.
- Ist das Kontingent leer, kommt beim Vollenden einer begonnenen Prüfung die Bezahlseite (`Views/RootView.swift:77`).
- Lösung: Restfotos nicht zählen und nicht sperren. Test: Prüfung plus Restfoto ergibt genau eine gezählte Prüfung; bei 10 von 10 bleibt der Rest möglich.

**N7, mittel: Der Spuren-Hinweis geht beim Teilen verloren.** Häufigkeit: bei jedem geteilten Produkt mit Spuren.
- „Kann Spuren enthalten“ steht nur im Ergebnis (`Views/ResultViews.swift:374-376`), nicht im geteilten Text, auf der Bildkarte, im Verlauf oder in der Einkaufsliste.
- Lösung: Zeile in Text und Bildkarte übernehmen. Test: Export einer Prüfung mit Spuren enthält sie.

**N8, mittel: Viele harmlose, häufige Zusatzstoffe bleiben „offen“.** Häufigkeit: sehr oft bei verpackten Lebensmitteln. Nicht gefährlich, macht aber viele Ergebnisse unentschieden.
- Die Tabelle hat 97 Einträge. Es fehlen unter anderem E220, E223, E296, E338, E392, E401, E418, E420, E460, E503, E509, E551, E952 und E954, dazu Kochsalz, Backpulver, Essig, Koffein und Vitamin B6/B12.
- Schreibweisen ohne „E“ („INS 120“, „Farbstoff (120)“) werden nicht der Tabelle zugeordnet; das Ergebnis bleibt richtig offen.
- Lösung: die vorbereiteten Einträge aus `docs/lexikon-kandidaten.md` nach fachkundigem Gegenlesen aufnehmen; „INS“ und „SIN“ erkennen.

**N9, klein bis mittel: Ohne eingerichteten KI-Dienst zeigt die App zu jedem Foto das Beispiel-Etikett und speichert es als echte Prüfung.** Betrifft nur falsch gebaute Fassungen. Kennzeichnung nur ganz unten im Ergebnis, im Verlauf keine.
- Lösung: Beispiele nicht speichern, Kennzeichnung nach oben, Hochladen ohne Proxy-Adresse abbrechen lassen.

**N10, klein bis mittel: Nirgends steht, dass die App nicht für Allergien gedacht ist.** Wer vegan und milchfrei gleichsetzt, könnte sich darauf verlassen.
- Lösung: ein Satz im Ergebnis und im Store-Text: „Nicht für Allergien: Lies dafür immer die Packung.“

**N11, klein:**
- Pflichtangabe C617.1 fehlt in `Resources/PrivacyInfo.xcprivacy` (nur CA92.1). Der Kern liest Dateizeiten in `AI/ResultCache.swift:40` und `:62`.
- Eine eingetragene Hersteller-Antwort gilt als Antwort auf alle Fragen und löscht die Erinnerung (`Views/ResultViews.swift:297`).
- Wird der Text einer Zutat berichtigt, geht eine eigene Angabe dazu still verloren.
- Scheitert das Speichern einer neuen Prüfung, erfährt es der Nutzer nicht (`Views/ResultViews.swift:59` und `:66`).

### 3. Übersetzung und Tests
- `scripts/check_strings.py`: fehlerfrei, acht Sprachen vollständig (je 357 Zeilen).
- Tests im Quelltext: 178 (18.12.), 228 (25.12.), heute 235. Entfernt wurden vier reine Gestaltungstests, zwei neue ersetzen sie. Keiner wurde abgeschwächt, mehrere sind strenger. Falsch ist nur die Erwartung unter N1.
- Regeln und Tabelle unter Linux übersetzt und mit mehreren hundert Zutaten geprobt, alte und neue Fassung verglichen. Die ganze App habe ich nicht übersetzt.

### 4. Offene Punkte der letzten Nachprüfung
Keine: Dies ist die erste Funktionsprüfung.

### 5. Funde für alle Apps
- C617.1 fehlt nicht nur hier: Der Kern liest Dateizeiten, unter den App-Angaben auf diesem Zweig hat sie nur GainPlate.
- Suche nach Wortteilen ohne Umlautpunkte trifft falsche Wörter („Blätter“ enthält „latte“). Betrifft jede App mit eingebauter Wortliste.

### 6. Nicht prüfbar
- Echte Lesung durch die KI (unscharf, gewölbt, fremde Schrift), Kauf, Erinnerungen, Umstieg alter Daten am Gerät.
- Ob der heutige Stand sich bauen lässt und alle Tests grün sind.
- Fachliche Richtigkeit der religiösen Einstufung (Gegenlesen steht aus).
- Wartet auf Fotos: Ergebnis je Zustand, Rest-Ablauf, Bezahlseite, größte Schrift.

## 28.12., Funktion nach Lauf 1
Frischer Prüfer, nichts gebaut, kein Mac-Lauf. Geprüft: `a99991ae9` gegen `8dd60fdf5`. Pfade ohne Zusatz: `Apps/Zutatenklar/Sources`.

**Urteil: nicht bestanden.** Kein schwerer Mangel mehr; N1, N2, N4, N6, N7, N8, N10 und N11 sind behoben. Offen sind vier mittlere Mängel: ein verbliebener Weg zu einer falschen Entwarnung (M1) und drei, bei denen Harmloses offen bleibt oder „passt nicht“ heißt (M2 bis M4).

| Beleg | Stand |
|---|---|
| GitHub-Lauf 52190026069 (Bau und Tests, gleicher App-Stand) | 27.12., 23:58 UTC: „Übersetzungen und Proxy“ grün, „App bauen“ wartet noch |
| GitHub-Lauf 52190354081 (Fotos) | wartet |
| Tests unter Linux nachgelaufen (Regeln, Tabelle, reine Logik) | 212, 0 Fehler; 22 Tests und 6 Testdateien brauchen den Mac |
| Eigene Liste, nicht die des Bauers | 4.500 Namen in 8 Sprachen, alter und neuer Stand verglichen |
| `scripts/check_strings.py`, C617.1 | fehlerfrei, vorhanden; alle neuen Texte in 8 Sprachen da |

### 1. Kein Weg zu einem falschen „passt“?
| Weg | Ergebnis | Beleg |
|---|---|---|
| Teilfotos ohne Überlappung, fehlende Mitte | bestanden | `Models.swift` `fromPhotos`, `appending`: offen bis zur Bestätigung; eigene Probe |
| Rest einer anderen Packung | bestanden | bleibt offen; der Mensch bestätigt nach Vergleich. Die App vergleicht die Produktnamen nicht (K1) |
| Unlesbares Restfoto | bestanden | `RestPhoto.pending`, `Views/RootView.swift` `onRetake` |
| Zutat nur im Volltext | bestanden | „Gelatine“ und Unbekanntes halten das Ergebnis offen |
| Nachträgliches Berichtigen | **nicht bestanden** | M1 |
| KI ohne die drei neuen Felder | bestanden | ein und zwei Fotos: „Ist die Liste jetzt vollständig?“ |
| Verlauf, Start, Einkaufsliste, Teilen | bestanden | alle rechnen mit `Rules.status` und `Rules.product`; Spuren und Allergie-Satz sind dabei |
| Versteckt Tierisches, Schwein, Alkohol | bestanden | kein Schweine-, Fisch- oder Alkoholname wird fälschlich entwarnt; Randfälle K2 |
| Religiöse Freigabe | bestanden | „Kein religiöses Urteil“, „koscher bestätigt nur ein Siegel“; Verbot auch in der KI-Anweisung |

### 2. Mängel
**M1, mittel: Eine Korrektur im Text löscht die Warnung „Fehlt eine Zutat?“.** Häufigkeit: jedes Mal, wenn die KI eine Zutat nicht aufzählt und die Person etwas anderes berichtigt; wie oft die KI etwas auslässt, ist ungemessen.
- Nachgestellt: Volltext „Zucker, Schweinegelatine, Sa1z“, Aufzählung ohne die Gelatine. Die App warnt richtig. Die Person verbessert nur „Sa1z“ zu „Salz“, ohne „Die Liste ist vollständig“ einzuschalten. Danach: „nichts Fragliches“, auch für halal.
- Ursache: `Views/Sheets.swift`, `TextEdit.apply`, letzte Zeilen: Der gelesene Volltext wird durch die eigene Aufzählung ersetzt, der Vergleich hat nichts mehr zu finden.
- Lösung: vor dem Ersetzen die noch offenen Fundstellen festhalten und offen lassen, bis die Person sie übernimmt, verneint oder den Schalter einschaltet.
- Test: genau dieser Ablauf; Status bleibt `.incomplete`, mit Schalter `.fits`.

**M2, mittel, neu durch Lauf 1: Grundzutaten bleiben offen, die vorher richtig erkannt wurden.** Häufigkeit: mit italienischer App-Sprache fast jede Liste, Deutsch bei Ketchup, Senf, Mayonnaise und Gurken.
- Italienisch „sale“ (Salz) ist offen. Ursache: „salé“ (französisch, gesalzen) steht neu unter den Wörtern, die nichts beweisen, und wird ohne Akzent zu „sale“. Die Liste „farina di frumento, zucchero, olio di girasole, sale“ ergibt „fraglich“, mit „Vorsorglich ausschließen“ sogar „passt nicht“ wegen Salz.
- „Branntweinessig“ ist offen, weil „brannt“ als unbekannter Namensteil gilt; vegetarisch und vegan streng „passt nicht“. Ebenso „vinagre de vino tinto/blanco“, „vinagre de vinho branco/tinto“, „witte/rode wijnazijn“, „Rapskernöl“.
- Das gilt, wenn die KI die Herkunft nicht als „steht auf der Packung“ meldet; bei Salz und Essig verlangt die Anweisung das auch nicht.
- Der Test des Bauers enthält „sale“ und „Branntweinessig“, übersieht beides aber, weil 12 % offen erlaubt sind.
- Lösung: „salé“ nur mit Akzent oder „sale“ als sicheres Wort; Essig-Wörter und Farben ergänzen.
- Test: feste Liste der 40 häufigsten Grundzutaten je Sprache, jede einzeln „passt“, ohne Spielraum.

**M3, mittel: Übliche Fußnoten gelten als fehlende Zutat.** Häufigkeit: bei Bio-Ware und fett gedruckten Allergenen sehr oft, sofern die KI die Fußnote mitliest (nicht messbar).
- Offen, obwohl alles gelesen ist: „*aus kontrolliert biologischem Anbau“, „Allergene sind fett gedruckt“, „Kakao: 60 % mindestens“, „(aus Italien)“, „*Certified organic“, „*issus de l'agriculture biologique“, „*De agricultura ecológica“, auch „pflanzliche Öle (Palm, Raps)“, wenn nur Palm und Raps aufgezählt sind.
- Folge: „Fehlt eine Zutat?“ und „nicht vollständig gelesen“ bei harmloser Ware. Wer oft „Gehört nicht zu den Zutaten“ tippen muss, tippt es auch bei Gelatine.
- Lösung: Fußnoten zu Bio, Allergenen, Herkunftsland und Mindestgehalt in acht Sprachen kennen; Gattungswörter vor einer Klammer nicht melden. Tierisches darin weiter melden.
- Test: zehn echte Bio-Etiketten je Sprache ohne Lücke; dieselben mit „Gelatine“ in der Fußnote mit Lücke.

**M4, mittel, Rest von N5 (bestand schon vorher): Pflanzliches gilt weiter als „passt nicht“.** Häufigkeit: oft bei Suppen, Currys, eingelegtem Gemüse.
- „Kokosmilchpulver“, „Sojamilchpulver“, „Reismilchpulver“, „kokosmelkpoeder“, „sojamelkpoeder“: Milch, also nicht vegan. Italienisch „aceto di alcool“ / „aceto d'alcool“ (Branntweinessig): Alkohol, also nicht halal; nur „alcol“ mit einem o ist bekannt. „Vleestomaten“: Fleisch.
- Auch die Angabe „pflanzlich“ der KI ändert daran nichts, weil der Tabelleneintrag eindeutig ist.
- Lösung: Pflanzenmilch auch vor „-pulver/-poeder/-extrakt“ überdecken; die zweite Schreibweise ergänzen. Test: jede genannte Zutat einzeln.

**Klein**
- K1: Restfotos sind ohne Grenze frei. Wer eine angefangene Prüfung offen lässt, kann damit weitere Packungen auswerten. Mühsam, alles landet in einer Liste; der Proxy begrenzt Anfragen je Gerät. Lösung: höchstens fünf freie Restfotos je Prüfung.
- K2: Seltene falsche Entwarnungen: „Haselnusscreme“, „hazelnut cream“, „crème d'amandes“, „crema di nocciole“, „Erbsenrahm“ gelten als vegan (oft mit Milch, dann aber meist einzeln aufgezählt); „kidney“ allein (Niere) und „gehakt met ui“ gelten als schlicht, wenn auch die KI die Herkunft nicht erkennt. Besser offen.
- K3: Tabelle: Blut steht bei halal und koscher auf „fraglich“ wegen Tierart und Schlachtung, ist aber in beiden Fällen ausgeschlossen. E1518 (aus Glycerin) gilt als passend, Glycerin selbst als offen. Sonst keine sachlich falsche Einordnung gefunden.
- K4: Der Abgleich mit dem Volltext übersieht Zutaten nach „Lagerung“ und nach „contains traces of …“ bzw. „peut contenir: …“ in Klammern ohne Punkt. Zählt nur, wenn die KI sie zugleich auslässt.
- K5: Ohne eingebaute Dienst-Adresse zeigt die App weiter ein Beispiel auf das eigene Foto, jetzt klar benannt und nicht gespeichert. Die Regel in `ABLAUF.md` verlangt „Zurzeit nicht möglich“. Betrifft nur falsch gebaute Fassungen.

### 3. Ist die App noch nützlich?
- Harmlose Namen meiner Liste, die für halal und vegan „passt“ ergeben: vorher 824, jetzt 917 von 1.391 (66 %). Falsche „passt nicht“ gingen von 78 auf 43 zurück, die meisten davon ausgefallene Namen.
- 36 nachgestellte harmlose Alltagslisten: 16 ergeben für vegan „nichts Fragliches“, 20 bleiben offen, meist wegen einer einzigen Zutat (Tahini, Natural flavors, pepino, Natursauerteig, sale, Branntweinessig). Gerechnet ohne Herkunftsangabe der KI, also eher vorsichtig. Der Bauer nennt höchstens 12 % offene Zutaten; bei meiner Liste sind es 24 bis 39 % je Sprache; sie enthält auch seltenere Namen.
- Vorsichtig, nicht falsch, aber für den Alltag knapp. Nach M2 bis M4 wird es deutlich besser.

### 4. Offene Punkte der letzten Nachprüfung
| Nr. | Stand |
|---|---|
| N1, N2 | behoben |
| N3 | behoben bis auf M1; neue Fehlalarme M3 |
| N4 | behoben (Eierlikör, Honigwein, Rumaroma) |
| N5 | Blätterteig, Butterschmalz, Pflanzensahne behoben; Rest M4 |
| N6 | behoben: Restfoto zählt nicht und geht auch bei 10 von 10; K1 |
| N7, N8, N10, N11 | behoben |
| N9 | behoben bis auf K5 und den Abbruch beim Hochladen (gemeinsame Datei) |

### 5. Oberfläche, auf Übersetzungsfehler gelesen
Kein sicherer Fehler gefunden (Closures, Vorgabewerte, optionale Knöpfe, neue Texte, Swift 5). Die lange Kette in `CheckResultContent.body` hat ein weiteres Hinweisfenster; ob der Übersetzer sie in der Zeit schafft, zeigt erst der Lauf. Verlorene Funktionen: keine.
Geänderte Tests: Die neue Erwartung bei `testRestIsAppendedWithoutLosingAnything` ist richtig. `testNoAllergyWordInAnyLanguage` nimmt nur den einen Absage-Satz aus und prüft ihn eigens. Nichts abgeschwächt.

### 6. Nicht prüfbar
- Bau mit Xcode, die Tests für Oberfläche und Speicher, Fotos (neue Zeilen im Ergebnis, große Schrift).
- Echte Lesung durch die KI, besonders ob sie Anfang, Ende und Überlappung ehrlich meldet, Fußnoten mitliest und Zutaten auslässt.
- Religiöse Einordnung und Übersetzungen der Tabelle: Gegenlesen steht aus.
- **Vor dem Hochladen:** Das geänderte Halal-Rezept im Proxy zuerst veröffentlichen.

## 28.12., Funktion nach Lauf 2
Frischer Prüfer, nichts gebaut, kein Mac-Lauf gestartet. Geprüft: `4e0f08b2d8551b17f4f689adc398fdb829db9506` gegen `a99991ae96d837de63e57997acb20d91990d7ec0`. Pfade ohne Zusatz: `Apps/Zutatenklar/Sources`.

**Urteil: nicht bestanden, aber knapp.** Kein schwerer Mangel. M1, M3 und M4 sind im Kern behoben. Offen sind zwei Namen mit falscher Entwarnung (R1 neu, R2 alt) und ein Test, der auf dem Mac sicher scheitert (T1). Alle drei sind kleine Änderungen.

| Beleg | Stand |
|---|---|
| GitHub-Lauf 52193739183 (Bau, Tests) und 52194825065 (Fotos) | warten beide noch auf den Mac |
| Tests unter Linux (Regeln, Tabelle, Logik) | 227, 0 Fehler; 23 Tests und 6 Testdateien brauchen den Mac |
| Eigene Listen, nicht die des Bauers | 69, davon 63 in acht Sprachen und 6 gemischte, jede für alle vier Profile, mit Tippfehlern, Zeilenumbrüchen und ausgelassenen Zutaten |
| Eigene Einzelnamen | rund 1.360, jeweils alle vier Profile; die meisten auch mit dem alten Stand verglichen |
| `scripts/check_strings.py`, C617.1 | fehlerfrei, vorhanden |

Gerechnet ist ohne Herkunftsangabe der KI, Strenge „normal“.

### 1. Mängel
**R1, mittel, neu durch Lauf 2: „peperoni“ gilt für alle vier Profile als „passt“.** Häufigkeit: Tiefkühlpizza und Snacks, vor allem Spanisch und Niederländisch.
- Italienisch und deutsch ist es Gemüse. Auf spanischen und niederländischen Packungen ist „peperoni“ oft die Schweinesalami (Sprachwissen, nicht an echten Packungen belegt). Liste „harina de trigo, tomate, aceite, peperoni, sal“: „nichts Fragliches“, auch halal und koscher. Vorher war der Name offen.
- Milderung: Steht das Fleisch in der Klammer dahinter, stimmt das Gesamturteil. Meldet die KI „Schwein“, wird es „passt nicht“. „pepperoni“ mit zwei p ist offen.
- Ursache: `tools/alltag.py`, italienische Liste, gilt in jeder Sprache.
- Lösung: „peperoni“ offen lassen; „peperoni rossi“, „Peperoncini“ und Ähnliches bleiben.
- Test: „peperoni“ in keinem Profil „passt“. Der Name muss dafür aus `Everyday.json` heraus.

**R2, mittel, bestand schon vorher: spanisch „anís“ gilt für halal als „passt“, ohne jeden Hinweis.** Häufigkeit: spanisches Gebäck (Rosquillas, Roscos).
- „anís“ heißt Gewürz und Schnaps. Die gefundenen Rezepte nehmen teils Anislikör oder „anís seco“, teils Samen; Etiketten fand ich nicht. Liste „harina de trigo, azúcar, aceite de girasol, anís, sal“: „nichts Fragliches“.
- Nur wenn die KI selbst Alkohol meldet, stimmt es.
- Lösung: „anís“ (auch ohne Akzent, wenn die Packung spanisch ist) für halal „fraglich“ mit Frage „Gewürz oder Likör?“. „semillas de anís“, „anís en grano“ und deutsch „Anis“ bleiben „passt“.
- Test: „anís“ halal offen, vegan „passt“; „semillas de anís“ überall „passt“.

**T1, mittel für den Ablauf, kein Schaden für Nutzer: Ein alter Test scheitert auf dem Mac sicher.**
- `Tests/NachpruefungTests.swift:69` sucht `T("scan.rest.free")` ohne Zahl. Der Text hat jetzt einen Platzhalter `%d`, die Kamera zeigt „höchstens 5 Fotos“. Beides ist nie gleich.
- Unter Linux fiel es nicht auf, weil der Test dort ausgelassen wird. Der wartende Lauf 52193739183 wird deshalb rot werden, auch wenn der Bau gelingt.
- Lösung: `T("scan.rest.free", RestPhoto.freePerCheck)`.

**Klein**
- k1: Ein vages Wort wird verschluckt, wenn in derselben Zeile etwas Bekanntes steht: „Weizenmehl, Fett“, „farina, grassi“, „Öl (Fett)“, „Hack, Zwiebeln, Salz“, „Filet mit Pfeffer“, „Proteinpulver Vanille“ ergeben „passt“. Allein sind sie offen. Tritt auf, wenn die KI eine Klammer nicht aufteilt oder jemand mehrere Zutaten in eine Zeile tippt. Teils alt, für „farina, grassi“, „bloem, vet, zout“ und „Öl (Fett)“ neu. Lösung: „Fett“, „Hack“, „Filet“, „Haut“, „Protein“, „Eiweiß“ und „Emulgator“ halten einen Abschnitt offen, wenn sie dort allein stehen, bei Hack und Filet auch daneben.
- k2: Kurze verlesene Wörter mit Ziffer meldet der Abgleich nicht: „M1lch“, „Spe0k“, „jam6n“, „R1nd“ nur im Volltext ergeben keine Lücke. Die Ziffer zerteilt das Wort in Stücke unter vier Buchstaben (`LabelText.find`, `own`). Zählt nur, wenn die KI sie zugleich auslässt. Lösung: an Ziffern nicht trennen.
- k3: Zwei Reste von M1. Streicht jemand eine Zeile, deren Name harmlos klingt, die KI aber Alkohol oder Rind gemeldet hat („anís“ mit Alkohol), wird aus „passt nicht“ ein „passt“ ohne Vermerk, weil `TextEdit.apply` nur den Namen prüft. Streicht jemand ein unbekanntes Wort aus einer langen Klammer, gilt das als Lesefehler, ebenfalls ohne Vermerk. Lösung: Vermerk immer, wenn die alte Zeile nicht „passt“ war.
- k4: Nach „Steht doch drauf“ fehlen Alkohol- und Herkunftsangabe der KI; die Zutat wird neu nach dem Namen beurteilt.
- k5: Fehlt im Spanischen das Komma, zählt „vegetales“ (Gemüse) als „pflanzlich“: „jamón vegetales“ gilt als pflanzlich. Lösung: nur „vegetal“ gelten lassen.
- k6: „curry paste“, „red curry paste“ (oft mit Garnelenpaste) und „crema de champiñones“ (oft mit Sahne) gelten als vegan. Schon vorher so. Besser offen.
- k7: „Lab-Austauschstoff“ mit Bindestrich gilt als tierisches Lab, „Labaustauschstoff“ als mikrobiell.

### 2. Die drei Namen, nach denen gefragt war
| Name | Bewertung für halal |
|---|---|
| Labaustauschstoff | **„passt“ ist vertretbar.** Die Käseverordnung führt Labaustauschstoffe getrennt von Lab-Pepsin-Zubereitungen (mit Schweinepepsin); ein Fachlexikon beschreibt sie als Enzyme aus Mikroorganismen. Quelle: Suchauszüge, der Verordnungstext selbst war gesperrt. Wer sichergehen will, ergänzt den Hinweis „meist mikrobiell“. |
| aceto balsamico | **„passt“ mit Hinweis ist vertretbar.** Die Tabelle führt es als strittig, streng wird es „fraglich“. Die meisten gefundenen Rechtsgutachten erlauben es, eine Minderheit nicht. Koscher bleibt richtig offen. |
| anís | **„passt“ ist falsch**, siehe R2. Hier muss die App nachfragen. |

### 3. Offene Punkte der letzten Nachprüfung
| Nr. | Stand |
|---|---|
| M1 | behoben bis auf k3: Der Ablauf des letzten Prüfers bleibt offen; Zurückgenommenes steht am Ergebnis und in den drei Textfassungen, übersteht weitere Berichtigungen und Restfotos und lässt sich umkehren. Für Start, Verlauf, Liste und Bildkarte nur im Quelltext geprüft |
| M2 | behoben bis auf R1; außer Essig (koscher offen) keine weitere unpassende Grundzutat gefunden |
| M3 | behoben; Tierisches vor, in und hinter Hinweisen wird gemeldet |
| M4 | behoben; „pflanzlich“ verschluckt keine echte Warnung bei gemischten Fetten, Verneinung, Lab, Milch mit Pflanzenfett; Rest k5 |
| K1 | behoben, aber T1 |
| K2 bis K5 | behoben (K4 bis auf k2; K5 nur im Quelltext geprüft) |

Von 446 Namen für Fleisch, Fisch, Milch, Ei, Honig, Insekten und Alkohol wurde keiner fälschlich entwarnt. Acht harmlose Listen ergaben in allen vier Profilen „nichts Fragliches“.

### 4. Oberfläche und Tests
- Auf Typ- und Übersetzungsfehler gelesen (`page`, `scanFlow`, `ScanUnavailableView`, neue Knöpfe, `scanConfig`): kein Fehler gefunden. Neue Texte in acht Sprachen vorhanden, Platzhalter passen.
- Geänderte Tests: `testAllOtherPlantFoodsAreCleared` ist strenger als vorher; „Blutplasma“ ist durch eine strengere Prüfung ersetzt. Nichts abgeschwächt. Verlorene Funktionen: keine.

### 5. Nicht prüfbar
- Bau mit Xcode, Tests für Oberfläche und Speicher, Fotos, echte Lesung durch die KI.
- Wortlaut der Verordnungen und echte Etiketten (Seiten gesperrt); religiöses und sprachliches Gegenlesen steht aus.
- **Vor dem Hochladen:** Das Halal-Rezept im Proxy zuerst veröffentlichen.

## 28.12., Nachbesserung Lauf 2
Derselbe Prüfer, nur die Änderungen. Geprüft: `ddd6a89cc3ad301b1f2bb0e93b796f7390378716` gegen `4e0f08b2d8551b17f4f689adc398fdb829db9506`.

**Urteil: bestanden, vorbehaltlich des Mac-Laufs.** R1, R2 und T1 sind behoben. Es bleiben nur kleine Reste, keiner schwer oder mittel.

Belege: 43 neue Listen, 24 Streich-Abläufe und 245 Einzelabfragen mit und ohne Sprachangabe, normal und streng. 241 Tests unter Linux ohne Fehler, Übersetzungen in Ordnung. **Lauf 52197377614:** beim Nachsehen (28.12., 00:51 UTC) noch nicht fertig, „Übersetzungen und Proxy“ grün, „App bauen“ wartet auf einen Mac.

### Gefragte Wörter
| Wort | Ergebnis |
|---|---|
| peperoni | **sicher.** Allein in jeder Sprache offen, auch ohne oder mit unbekannter Sprachangabe, gemischt, großgeschrieben, verlesen und nur im Volltext. Meldet die KI Schwein: „passt nicht“ |
| Eindeutige Formen ohne Sprachangabe | **vertretbar.** „peperoni rossi“ und „rote Peperoni“ sind italienisch und deutsch und meinen Gemüse; die niederländische Form „rode peperoni“ bleibt offen. „rote Peperoni-Salami“ und „frische Peperoni Salami“ passen nie |
| anís, anice | **richtig.** Für halal offen mit Frage, sonst „passt“. „anice“ ist für koscher, vegetarisch und vegan jetzt frei: vertretbar, streng bleibt koscher offen. Samen und Sternanis passen. Rest r1 |
| panela | **richtig**, offen in jeder Form (Rohrzucker oder Käse), auch nur im Volltext |
| Korn | allein und mit Prozent offen, Reste r2 und r3 |
| Balsamico, streng | halal „fraglich“ mit Frage, normal „passt“ mit Hinweis |

### Je Punkt
| Nr. | Stand |
|---|---|
| R1, R2, T1 | behoben; T1 im Quelltext, der Lauf auf dem Mac steht aus |
| k1 | teilweise: mit Komma behoben, siehe r3 |
| k2 | behoben für Wörter ab vier Zeichen; „h4m“ und „k1p“ werden weiter nicht gemeldet |
| k3 | behoben bis auf r4 |
| k4 | behoben: „Steht doch drauf“ stellte in allen Abläufen mit Vermerk das alte Ergebnis samt Alkohol und Herkunft wieder her |
| k5, k6, k7 | behoben; „crema de cacao“ gilt weiter als vegan |

### Reste, alle klein
- **r1:** „anis“ ohne Akzent passt für halal, wenn die Sprache fehlt, unbekannt ist oder eine andere genannt wird: „harina de trigo, azúcar, anis, sal“ ohne Sprachangabe, oder ein deutsch-spanisches Etikett mit Angabe „de“. Die KI muss die Sprache immer nennen, darum selten. Lösung: „anis“ nur bei erkannter Sprache de, fr, nl, en oder pl freigeben, und nicht, wenn spanische oder portugiesische Wörter im Volltext stehen.
- **r2:** Stehen „Hack“, „Filet“, „Korn“, „Emulgator“, „curry paste“, „Speisefett“ oder „Fett 10 %“ nur im Volltext, warnt die App nicht und sagt „nichts Fragliches“. „Fett“ und „Protein“ ohne Prozent meldet sie jetzt. Schon vorher so; zählt nur, wenn die KI das Wort auslässt. Lösung: im Abgleich alles melden, was als einzelne Zutat offen wäre.
- **r3:** In einem Stück ohne Komma wird Vages weiter verschluckt: „Zucker und Fett“, „Kartoffeln in Fett gebraten“, „harina con grasa“, „Korn und Zucker“. Ebenso „Mehl, Fett 10 %“ (die Prozentzahl hebt die Prüfung auf) und „Zucker, Speisefett“.
- **r4:** Der Vermerk fehlt, wenn das gestrichene Wort in einer anderen Zeile noch vorkommt: „Lab“ gestrichen, „mikrobielles Lab“ bleibt, aus „passt nicht“ wird für Vegetarier „passt“ ohne Vermerk. Ebenso „Fett“ neben „pflanzliches Fett“ und „anís“ neben „semillas de anís“. Ursache: der Vergleich in `TextEdit.apply`, letzte Zeile. Lösung: nur weglassen, wenn die verbliebene Zeile mindestens so streng beurteilt wird.

Keine Tests abgeschwächt: „peperoni“ ist in `Everyday.json` durch „peperoni rossi“ ersetzt, das ist richtig. Oberfläche unverändert, geändert ist dort nur die Rechenlogik der Text-Berichtigung.


---

# 28.12., Nachtrag: Kern-Pakete, FM1 und FM2

Stand `f567fa2c2` gegen `d3c7491dc`. **Am Quelltext bestanden: JA.**

- **FM1:** Nach dem ersten Foto wird gleich ausgewertet, Prüfen und Auslöser sind zwei Tipper.
- **Nichts passt zu Unrecht:** Die Regeln sind unverändert. „Vollständig“ gilt weiter nur, wenn Anfang und Ende der Liste belegt sind (`fromPhotos`), sonst steht „Rest fotografieren“ am Ergebnis. Ob die KI das Ende richtig erkennt, ist nicht prüfbar.
- **FM2:** „Erste Zutatenliste prüfen“ öffnet Zustimmung oder Kamera (`RootView` liest den Wunsch schon beim Erscheinen).
- Neue und geänderte Dateien auf Übersetzungsfehler gelesen: nichts gefunden.
- **Kern-Pakete:** vollständig übernommen, Antworten werden nie wiederverwendet. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Klein:** Rest- und Siegelfoto gehen weiter, aber nur, wenn man **vor** dem Auslösen die Optionen öffnet und „Weitere Fotos“ wählt. Vorher bot die Kamera beides nach dem ersten Foto an. Ein Siegel auf der Vorderseite wird so leichter vergessen; das Ergebnis wird dadurch strenger, nie milder. Lösung: am Ergebnis „Siegel fotografieren“ anbieten.

**Nicht geprüft:** Bau mit Xcode, App-Tests, Oberfläche.
