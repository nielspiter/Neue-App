# Notenpult (NotaVolta) – Ergebnis Runde 3
- Zweig `claude/instrument-leitbild`, Programmstand **47afb8b787b997639686e5107a4c1e414237f588** (Start d1662e327). Kern und Proxy nicht geändert, Proxy nicht veröffentlicht.
- **Bau und Tests:** Lauf 51629567617, Prüfstand 6764212ddbdd1440b447646ceaca913ed0564b7a, 123 Tests, 0 Fehler (vorher 108, keiner gelöscht oder geändert). Der Schritt „Kern-Tests“ ist nicht nachgesehen.
- **Fotos:** 63 Bilder aus diesem einen Programmstand, alle angesehen, abgelegt als Commit e089545355d29119af4ab7e4bdcf87fdd9a021c1 unter `docs/screenshots`; der alte Satz wurde ersetzt. 57 aus Lauf 51629716619, 6 nachgeholt in Lauf 51661601751 (Prüfstand 2087c4539df0bacc0879af4a4515c5839f39167e, App und Kern gleich, nur längere Wartezeit beim Fotografieren).
- 3 von 4 Mac-Läufen verbraucht. Lauf 1 (Stand 983c672ca, CI 51606545473) war rot: 2 Fehlschläge in einem neuen Test zur Papierfarbe, danach behoben.
- Texte in 8 Sprachen: `scripts/check_strings.py` ohne Fehler.

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| K1 Apple-Angabe | umgesetzt | `PrivacyInfo.xcprivacy` mit C617.1 | Q; Apple prüft es erst beim Hochladen |
| K2 Original bleibt | umgesetzt | Wird gerichtet, liegt das Original daneben; „Original zeigen“ oben rechts. Es verschwindet mit Seite, Stück und „Alle Daten löschen“. T `testOriginalIsKeptAndGoesWithItsPage`, `testAnalysedPhotoKeepsItsOriginalToo`; F 5c | Speicherplatz siehe unten |
| K3 Alle Daten löschen | umgesetzt | Setzt auch die Sprache zurück. Es bleiben Kennung, Erinnerung an den Gratis-Test und Abo; der Text nennt alle drei. T `testDeletingEverythingLeavesNoKeyNoFileAndNoNotice` | – |
| K4 Urteil ohne Klick | umgesetzt | Urteil auch nach einer Aufnahme; „Ohne Metronom“ leise unter „Start“. F 5-ueben, 5b | Bedienfolge nicht am Gerät ausprobiert |
| K5 „Klick auf“ | umgesetzt | Zahl wird umgerechnet (60 → 180, Grenzen 30 bis 240); gleiche Wahl ändert nichts. T `testOtherUnitKeepsTheSpeed`, `testChoosingTheSameAgainChangesNothing` | – |
| K6 Seite entfernen | umgesetzt | Text nennt jetzt nur die Seite in NotaVolta | Q; Rückfrage auf keinem Foto |
| K7 Geraderichten | umgesetzt | läuft im Hintergrund | Q |
| K8 5c, Begrüßung, Komma | umgesetzt | F 5c („Seite entfernen“ vollständig), F 30-gross-begruessung (Satz frei über dem Knopf), Komma in `docs/notenpult/privacy.html` | Tauschen der Seiten auf keinem Foto |
| D1 Note springt | umgesetzt | Kein eigener Zeitgeber: Die Note folgt der Uhr der Tonausgabe samt deren gemeldeter Verzögerung. „Bewegung reduzieren“ wechselt ohne Sprung. T `testNoteFollowsTheSoundAndNoOtherClock`, `testNoteStaysOnTheClickForHalfAnHour`, `testStairsFitForEveryMeter`; F 6, 6c (Schlag 3 auf der dritten Stufe), 5, 40, 50 | Gleichlauf mit hörbarem Ton, besonders über Bluetooth, nur am iPhone prüfbar |
| D2 Folge auf dem Knopf | umgesetzt | T `testButtonsNameTheTempoThatFollows`; F 5e, 20-urteil-pl, 30, 40, 50 | – |
| D3 Pult | umgesetzt | F 3, 20-pult-pl, 40, 50 | – |
| D4 Notenblatt | teilweise | Papier in Seitenfarbe, hell und dunkel; im Zweifel bleibt das Foto (dunkel 85 % Helligkeit). T `testEveryStaffLineSurvivesEvenInPalePrint`, `testUnsurePaperKeepsThePhoto`; F 5, 4, 7b, 40-dunkel-ueben, 40-dunkel-stueck, 40-dunkel-ergebnis | Nur am Beispielblatt gesehen, nicht mit echten Notenfotos. In der Vollansicht bleibt das Foto auch nachts hell |
| D5 Stimmgerät | umgesetzt | T `testTunerWordAndPointAgree`; F 6b | „etwas zu hoch/tief“ auf keinem Foto |

## Speicherplatz durch das Original (K2)
Nur wenn gerichtet wurde, höchstens 2000 Bildpunkte lang, Qualität 70 %, höchstens 4 Seiten je Stück. Beispielblatt 90 KB, auf volle Größe hochgerechnet rund 250 KB. Für echte Handyfotos **geschätzt** 0,5 bis 1 MB je Seite, also höchstens etwa 4 MB je Stück; nicht gemessen.

## Selbst gefunden und behoben
- Eng bedruckte Ausschnitte blieben beige (Lauf 1).
- Zahlen und Einheiten brachen auseinander, Titel und Tagebuchzeilen brachen unschön um.
- Trennlinie über dem festen Fuß fehlte.
- Zwei Fotos entstanden mitten in der Bewegung.

## Auffällig beim Fotografieren
In Lauf 51629716619 blieb 3-pult weiß, 50-klein-ueben erst nach Neustart gefüllt, und drei Ergebnis-Bilder zeigten noch die Auswertung. Die App ruhte dabei, der Leih-Mac war stark überlastet. Mit längerer Wartezeit kamen alle Bilder ohne Warnung. Wahrscheinlich lag es am Mac; ganz ausschließen lässt sich eine langsame Anzeige der App nur am iPhone.

## Nicht geprüft
Echtes iPhone (Ton, Bluetooth, Sperre, Anruf, Aufnahme, Kauf, VoiceOver beim Benutzen), echte Notenfotos, Übersetzungen durch Muttersprachler.

## Braucht den Inhaber
Ja zum Veröffentlichen des Proxys (vor oder mit der App, sonst klickt ein fotografiertes 6/8-Stück sechsmal je Takt), Guthaben für echte Noten, Preise, Kontaktangaben.
