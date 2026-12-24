# Preiswacht (LimitBell): Ergebnis Runde 8

- Zweig `claude/preisalarme-leitbild` · Code-Stand `41c69b411ce5b936db755c902334ace226a25837`, danach nur Fotos: `c7606e286beb36ba780151696345d94e9fc9c535`
- Bau und Tests: Lauf 51610414843, grün, 89 Tests, 0 Fehler, Prüfstand `8911839a6259c8099808d14f5756a118dfbbb37a` (App-Ordner und `Packages` gleich; anders nur Prüf-Einstellungen für den Mac-Lauf).
- Fotos: Lauf 51610619053, derselbe Prüfstand, voller Satz mit 49 Bildern unter `docs/screenshots/Preiswacht-*.jpg`, alte Bilder der App ersetzt. Angesehen: alle in diesem Lauf veränderten Bilder und alle Link- und Zustimmungsbilder; die unveränderten im Lauf davor.
- Davor: CI 51523582242, 51542303293, 51582920841 (je grün, 89 Tests); Fotos 51523729022 und 51583089605 (grün, daran Mängel gefunden), 51542466040 (Teil 1 hing beim Start des kleinen iPhones bis zur Zeitgrenze; eigener Lauf, von mir beendet, weil überholt).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O10 Satz zum Foto | umgesetzt | „kann es kurz zur Missbrauchsabwehr vorhalten“ in Zustimmung und Datenblatt, 8 Sprachen, `STORE.md`, `docs/preiswacht/privacy.html`; `testPhotoSentenceIsTheSameEverywhere`; Fotos 3f, 10-, 11-zustimmung | – |
| O11 PrivacyInfo | umgesetzt | Kennung (DeviceID) und Datei-Zeitstempel (C617.1) eingetragen, Tabelle „App-Datenschutz“ in `STORE.md`; `testPrivacyManifestNamesWhatIsSent` | Geräte-ID auch in App Store Connect eintragen (Inhaber) |
| O12 Alles löschen | umgesetzt | Alle Schlüssel, Zwischenspeicher der Shop-Seiten, Cookies, zugestellte Mitteilungen; `testDeleteAllLeavesNoKeyBehind` | Kennung und Zahl der Gratis-Fotos bleiben im Schlüsselbund (Schutz gegen Missbrauch). Die Löschfrage und die Webseite sagen das |
| O13 Zweiter Link | umgesetzt | Eine andere Seite nimmt nichts von der ersten mit, von Hand Getipptes bleibt; geänderter Link wird vor dem Sichern geholt; `testSecondLinkTakesNothingFromTheFirstPage` | – |
| O14 Drei Nachkommastellen | umgesetzt | Komma und Punkt nach Region; `testThreeDigitsFollowTheRegion` | – |
| O15 „Öffnen“ auf der Tastatur | umgesetzt | Taste und Knopf rufen dasselbe `submitLink()`; Hinweis in 3e, 11-link-hinweis | Kein eigener Test für die Taste |
| D1 Preisschild auf dem Link-Reiter | umgesetzt | Schild an derselben Stelle wie beim Foto, Feld und Knopf im Fuß; Fotos 3, 3c, 3d, 8-, 9-, 10-, 11-link | Abweichung: Schild zeigt „shop.example/…“ statt „shop.de/…“, damit kein echter Shop gemeint ist |
| D2 Rückgabe-Datum | umgesetzt | „Rückgabe bis Fr. 1. Jan.“; `testReturnDateIsNamedInWords`; Foto 10-gekauft | – |
| D3 Größte Schrift, Ich und Treffer | umgesetzt | Haken und Schalter rechts, kein loser Punkt; `testPlaceLineHasNoLooseDot`; Fotos 10-ich, 10-treffer | – |

Beim Fotovergleich zusätzlich behoben: Zustimmungsblatt genau so hoch wie sein Inhalt; „Vermittlungsdie/nst“ bei größter Schrift getrennt (Schriftgröße dort begrenzt, das Blatt rollt); „Beispiel“ klebte auf dem kleinen iPhone am Feld; Streifen „Rückgängig“ fehlte auf Foto 4d; Fotos warten jetzt, bis das Blatt offen ist.

## Tests
82 → 89, neu 7, keiner gelöscht. Geändert: zwei alte Erwartungen `number("1.299")` nennen jetzt die Region (`decimal: ","`), weil „1.299“ seit O14 ohne Region zwei Bedeutungen hat.

## Auffällig
Im Fotolauf 51583089605 war 2-wache beim ersten Start leer und nach frischem Start gefüllt. Ursache ungeklärt (App im Leerlauf, kein Absturz).

## Nicht geprüft
Echtes iPhone; VoiceOver gehört; Einfügen, Wischen und Tastatur von Hand; echte Shops; Kauf und Abo; zugestellte Mitteilungen; Übersetzungen durch Muttersprachler. Kern-Tests im Lauf übersprungen (Kern unverändert). Läufe auf Intel-Macs.

## Braucht den Inhaber
Kontaktangaben, Rechtsprüfung der Texte, Abo in App Store Connect, Angaben zum App-Datenschutz, Freigabe.
