# Farbsaison, Lauf 1: Bericht des Bauers

Stand: `claude/pruefung-farbsaison`, Commit `5b4589f9e750bc0cf538877512ca427b742cb1c1` (Basis 6fd835b55), [skip ci]. Auftrag: nachpruefung/Farbsaison.md, M1–M4 und K1–K8.

## Prüflauf
- **Mit Xcode steht noch kein Ergebnis fest.** Prüfzweig `claude/pruef-farbsaison1`, Commit `bcccee63313dd5dd004718a3a7d42e4bf75ff80f` (geändert nur Intel-Mac, 150 Minuten, App-Liste). Der Push soll Bau und Tests starten, „[fotos]“ im Commit-Text den vollen Fotosatz (66 Fotos).
- **Lauf-Nummern fehlen, und ob die Läufe wirklich gestartet sind, ist nicht nachgesehen.** Das Lesen der GitHub-Läufe wurde mir verweigert (Schutzregel der Umgebung); ich habe es nicht auf anderem Weg versucht.
- **Die drei alten roten Läufe: Ursache nicht belegt**, aus demselben Grund. Nur ein Hinweis aus den Commit-Texten: `8c38309e3` „Farbmessung eindeutig benannt“ und `df5f4c2cb` „lange Rechenausdrücke zerlegt, damit der Bau durchläuft“ sprechen für Baufehler. Danach folgte der ganze Umbau. Ob etwas davon noch besteht, zeigt erst der neue Lauf.
- Hier unter Linux: alle Swift-Dateien auf Schreibfehler gelesen (keine), **Oberfläche und Speicher nicht auf Typfehler geprüft**. Rechenteile (Typ, Sicherheit, Verlauf) mit Ersatzteilen übersetzt und in einem eigenen Prüfprogramm mit denselben Fällen gerechnet: 0 Fehler. Die XCTest-Datei selbst lief noch nie.
- Gegenprobe: fünf Änderungen einzeln zurückgenommen (M1, M2, K1, K6, K7), jedes Mal meldete das Prüfprogramm Fehler.
- `check_strings.py`: Übersetzungen OK. Rezept `colortype`: 5 von 5 Tests. 18 andere Proxy-Testdateien scheitern hier, weil die Pakete nicht eingerichtet sind.
- Vorhandene 65 Tests unverändert, neue in `Tests/FarbsaisonLauf1Tests.swift`. Kern, Proxy-Kern und gemeinsame Skripte unverändert.

## Je Punkt
„(offen)“ = Test geschrieben, aber noch nie gelaufen. „(Linux)“ = derselbe Fall hier gerechnet.

| Nr. | Änderung | Test |
|---|---|---|
| M1 | Ergebnis zeigt immer ganz den Typ des Fotos (Name, Farben, Begründung, Merkmale, Nachbar). Weicht er ab, steht darüber „Dein Typ bleibt X. Dieses Foto sieht eher so aus:“, darunter Wechseln und Vergleichen. Typ, Farben und Anprobe nehmen denselben Vergleichstyp; ein Satz über einen dritten Typ erscheint nicht mehr | testDeviatingSelfieKeepsTypeAndOffersTheOther, testDifferenceOfAThirdTypeIsNotShown, testCompanionIsNeverTheValidType (Linux, alle 144 Paare); testOldKnownPhotoDoesNotDecideTheValidType, testDeviationIsSaidWithBothNamesInEveryLanguage (offen). **Anordnung der Seite nur über Fotos prüfbar** |
| M2 | „hoch“ ab zwei Tagen und höchstens einem Viertel dagegen; mindestens die Hälfte dagegen: „gering“; sonst höchstens „mittel“. „An 3 von 6 Tagen erkannt“. Anderer Typ mit mindestens 60 % und zwei Tagen: Wechsel wird angeboten, nie selbst ausgeführt. Bezahlseite und Abzeichen folgen derselben Regel | testEverySequenceUpToEightSelfies (Linux: 9.840 Folgen mit je drei KI-Stufen), testContradictionLowersCertainty, testClearMajorityIsOfferedButNeverTaken, testBothTypesOnOneDayCountForAndAgainst (Linux); testContestedTypeAsksToSettle (offen); **Abzeichen ohne Test** |
| M3 | Beispiel nur für Bildschirmfotos. Ohne KI-Adresse sagt die App es schon beim Tippen auf „Selfie“, spätestens im Ablauf; nichts gesendet, gespeichert, gezählt | testExampleOnlyForScreenshots, testScanWithoutServiceCountsAndSavesNothing (entfällt ohne Fenster), testMissingServiceIsSaidPlainlyInEveryLanguage (alle offen); **Hinweis beim Tippen ohne Test** |
| M4 | C617.1, Geräte-Kennung und eigene Angaben eingetragen | testPrivacyFileNamesWhatIsSentAndRead (offen) |
| K1 | Vor dem Selfie „Für jemand anderen“: eigene Angaben gehen nicht mit, nichts wird gespeichert. Danach „Das bin nicht ich“: Typ, Zähler und Foto wie vorher | testRemovingASelfieRestoresEverything, testRemovingAfterSwitchingRestoresTheOwnType, testRemovedSelfieTakesItsOwnPhotoAlong (Linux); testOwnAnswersStayOutOfAnotherPersonsSelfie (offen) |
| K2 | Rezept: Tiefe der Haut entscheidet nicht, dunkle Haut ist kein schlechtes Licht, Brille, farbige Linsen, gefärbtes Haar, Schminke, mehrere Gesichter. „Für jeden Hautton“ gestrichen | Rezept-Test (gelaufen), testNoUnprovenPromiseAboutSkinTones (offen) |
| K3 | „¿Con cuál se ve tu cara más fresca y definida?“ | testSpanishQuestionDoesNotAskForLighterSkin (offen) |
| K4 | Land und zufällige Kennung genannt, auch in der Zustimmung; Löschen sagt, dass die Kennung bleibt; Datenschutzseite nachgezogen | testCountryAndIdentifierAreNamed (offen) |
| K5 | Überall der feste Schmuck-Rat der Jahreszeit | testMetalFollowsTheSeason (offen; **prüft den Rat, nicht die Seite**) |
| K6 | Gewählter Typ bleibt beim Berichtigen, auch bei einem dritten Ergebnis | testCorrectingHairKeepsTheChosenType, testFirstSelfieFollowsItsCorrection (Linux) |
| K7 | „Selfie behalten“ wirkt erst beim Schließen | testSwitchingKeepOnAndOffLosesNoPhoto (Linux) |
| K8 | Nur der Hinweistext: Ist das Gesicht gut zu sehen und nur der Hintergrund dunkel, trotzdem auswerten | testDarkPhotoHintFitsASelfie (offen) |

Texte in 8 Sprachen; außer Deutsch und Englisch hat sie kein Muttersprachler gelesen, auch die spanische Frage nicht.

## Entscheidungen
- Ein einzelner Widerspruch neben zwei passenden Tagen bleibt „bestätigt, ein Tag fehlt“; ein dritter passender Tag macht „hoch“.
- Zeigt ein Tag beide Typen, zählt er für und gegen den Typ.
- Der Typ wechselt nie von selbst, auch nicht bei 7 von 8 Tagen dagegen; die App bietet es nur an.
- „Für jemand anderen“ kostet auch ein Gratis-Selfie; das steht dabei. Nur mit Einverständnis und ab 16.
- Bei einem schon bekannten Foto löscht „Das bin nicht ich“ das Selfie im Arbeitsspeicher, statt ein vielleicht fremdes zurückzuholen.

## Fotos
Neu in `screenshots.txt`: abweichendes Selfie (auch mit Mehrheit, dunkel, groß, polnisch), Typ mit Wechsel-Angebot, zwei Farben am Foto, sehr dunkle Haut mit dunklem Tuch, Bezahlseite nach zwei Tagen, ohne Dienst, dazu fehlende Hauptseiten in Dunkel und Groß.
- **„klein“ ist die kleinste Schrift, nicht ein kleines iPhone:** Das gemeinsame Skript kennt nur ein Gerät.
- „Eigenes Foto“ ist ein Beispielmensch, die Ergebnisse sind Beispieldaten, keine KI-Antworten.

## Vor dem Hochladen
1. **Rezept `proxy/src/recipes/colortype.ts` veröffentlichen.** Es liegt laut Nachprüfung nicht auf dem Sammelzweig `hebc7k`; ohne das fehlen K2 und niederländische und polnische Antworten.
2. App-Datenschutz im Laden wie im Manifest: Fotos, andere Nutzerinhalte, Geräte-Kennung; nicht verknüpft, kein Verfolgen.
3. Name und Anschrift in `docs/farbsaison/privacy.html` (Inhaber).

## Offen
- **Kern (nur gemeldet):** „Zu dunkel“ misst die Bildmitte statt des Gesichts; sehr dunkle Haut vor dunkler Wand wird weiter gemeldet.
- Güte der KI je Hautton, mit Brille, Schminke und gefärbtem Haar: nicht gemessen, nur angewiesen.
- Kamera, Gesichtssuche am echten Gesicht und Käufe: nur am Gerät prüfbar.
