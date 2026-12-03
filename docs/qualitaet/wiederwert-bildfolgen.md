# Wiederwert: Drehbuch der Bildfolgen echter Aufgaben

Stand 3.12.2026. Pflicht Nr. 3 aus `wiederwert-luecken-2026-12-03.md`, vorbereitet ohne Bau. Lehre aus GainPlate: Abgenommen
wird an lückenlosen Bildfolgen echter Aufgaben mit demselben Datenbestand, vom Einstieg bis zum Rücksprung.

## Kurzfassung

1. Die fünf Aufgaben a bis e sind als Folgen 10a bis 14c in `Apps/Wiederwert/screenshots.txt` eingetragen, im selben Format wie bei GainPlate (Startschalter `-taskShot`).
2. Der Lauf startet nach einem grünen Bau ohne Nacharbeit: Commit-Nachricht mit `[fotos:10,11,12,13,14]` oder der Ablauf „Bildschirmfotos“ mit der Auswahl `10,11,12,13,14`. Er kostet keine KI (Beispiel-Ergebnis).
3. Jede Szene setzt den Bestand zuerst auf den Beispielstand zurück. So zeigen alle Bilder einer Folge dieselben Teile, auch bei Wiederholung.
4. Nicht per Startschalter zeigbar sind drei Dinge: das Teilen-Menü des iPhones, das Menü „Mehr › Als Tabelle teilen“ und der Zustand „3 Gratis-Teile verbraucht“. Sie stehen unten als Schritte für den Roboter mit echter Auswertung oder für die Hand.
5. Der neue Code für die Szenen ist nicht übersetzt. Er ist erst nach dem ersten Bau belegt.

## So ist es gebaut

- Format: je Bild eine Zeile in `Apps/Wiederwert/screenshots.txt` (Name, dann Startschalter). `scripts/screenshots.sh` startet die App je Zeile neu und fotografiert.
- Szenen: `Apps/Wiederwert/Sources/TaskScreenshots.swift`. `-taskShot start` ist der unveränderte Beispielbestand, die anderen Namen bringen den Bestand in den Zustand „nach dem Tipp“. Getestet ist die Zuordnung in `Tests/AfterShareTests.swift` (`TaskSceneTests`).
- Derselbe Datenbestand in allen Folgen: Pullover mit Zopfmuster (online), Braune Schnürschuhe (Preis aus Orientierung, offen), Schwarze Sneaker (verkauft 28 €), Stiefel mit Kroko-Prägung (verkauft 55 €), Dunkles Sakko (Angaben prüfen); drei gemerkte Angebots-Prüfungen; Sparziel 150 €. Das fotografierte Teil ist immer das Beispielfoto `demo-photo.jpg` mit der Auswertung `DemoItem.json`.
- Nach einer Folge räumt der nächste Start von selbst auf. Die bisherigen 42 Belegbilder bleiben; neu dazu kommen `4-ergebnis-versand-rechnung` (Rechnung aufgeklappt) und die 25 Bilder der Folgen.

## Aufgabe a: Teil fotografieren, mit eigenem Preis teilen, im Stapel wiederfinden

| Bild | Schritt und genaues Tipp-Ziel | Erwartete Anzeige | Startschalter |
| --- | --- | --- | --- |
| 10a-stapel-vorher | Einstieg: Reiter „Stapel“. Tipp-Ziel: die runde Kamera-Taste in der Mitte der Menüleiste („Erfassen“). | Oben „2 Teile brauchen dich“, darunter 5 Teile. | `-startTab home -taskShot start` |
| 10b-zustimmung | Nur beim ersten Mal. Tipp-Ziel: „Einverstanden, weiter zur Kamera“. | Zustimmung zur KI-Auswertung mit dem Hinweis zu eBay. | `-shotScan YES -shotConsent YES -taskShot start` |
| (Kamera) | Tipp-Ziel: Auslöser „Foto aufnehmen“. | Im Simulator nicht zeigbar, das Foto ist vorgegeben. | Roboter oder Hand |
| 10c-ergebnis | Lesen. Tipp-Ziel: in der Karte „Größe fehlt“ M eintippen, dann „Größe ergänzen“. | Foto, Name, „Dein Inserat“ mit Plattformreitern, darunter die Frage nach der Größe; unten ein fester Knopf „Inserat ohne Preis teilen“. | `-shotScan YES -taskShot start` |
| 10d-ergebnis-preis-gewaehlt | Karte „Preis“: ins Feld „Eigener Preis“ 30 tippen, dann „Übernehmen“. | „Von dir festgelegt“, „30 €“, eine Zeile „… Dir bleiben …“, darunter zugeklappt „Rechnung, Porto und andere Plattformen“. Unten „Angaben bestätigen und teilen“, darüber „Du bestätigst: … · Preis 30 €“. | `-shotScan YES -shotSize M -shotOwnPrice 30 -shotScrollTo price -taskShot start` |
| (Teilen-Menü) | Tipp-Ziel: fester Knopf „Angaben bestätigen und teilen“. Im Teilen-Menü Vinted wählen oder schließen. | Teilen-Menü des iPhones mit Foto und Text. | Roboter oder Hand |
| 10e-ergebnis-geteilt | Zurück aus dem Teilen-Menü. Tipp-Ziel danach: „Schließen“ oben links. | Oben Karte „Im Stapel abgelegt. Noch nicht online.“ mit „Foto sichern und Vinted öffnen“; unten „Nächstes Teil fotografieren“. | `-shotScan YES -shotSize M -shotOwnPrice 30 -taskShot a-shared` |
| 10f-stapel-danach | Rücksprung: Reiter „Stapel“. Tipp-Ziel: die neue oberste Zeile. | 6 Teile; das neue Teil steht unter „Inserat fertig“ mit „Online stellen · 30 €“. Die Summe „Bestätigte Inseratspreise“ ist um 30 € höher. | `-startTab home -taskShot a-stack` |
| 10g-teil-im-stapel | Am Teil nach unten. Tipp-Ziel erst, wenn es wirklich veröffentlicht ist: „Ja, ist online“. | „Einzeln an Vinted übergeben“ und die Karte „Ist das Inserat online?“. | `-startTab home -taskShot a-item` |

## Aufgabe b: Ohne Preis teilen, Preis bei der Plattform ergänzen, „Ja, ist online“

| Bild | Schritt und genaues Tipp-Ziel | Erwartete Anzeige | Startschalter |
| --- | --- | --- | --- |
| 11a-ergebnis-preis-offen | Größe M ist eingetippt. Karte „Preis“ lesen, nichts wählen. Tipp-Ziel: fester Knopf „Inserat ohne Preis teilen“. | Vier Möglichkeiten gleich leise; über dem Knopf „Bei Vinted fehlt dann noch: Preis …“. | `-shotScan YES -shotSize M -shotHandoverAsk YES -taskShot start` |
| 11b-ergebnis-ohne-preis-geteilt | Zurück aus dem Teilen-Menü. Tipp-Ziel: „Schließen“. | „Im Stapel abgelegt. Noch nicht online.“ und in Orange „Bei Vinted noch ergänzen: Preis. Erst dann ist die Übergabe vollständig.“ | `-shotScan YES -shotSize M -taskShot b-shared` |
| 11c-stapel-bei-plattform | Reiter „Stapel“. Tipp-Ziel: das Teil im Abschnitt „In Wiederwert fertig, bei der Plattform ergänzen“. | Kopf: „… in Wiederwert fertig, bei der Plattform fehlt noch eine Angabe“; Zeile „Preis bei Vinted ergänzen“, ohne Zahl. | `-startTab home -taskShot b-stack` |
| 11d-teil-bei-plattform | Preis bei Vinted selbst eintragen (außerhalb der App). Danach Tipp-Ziel: „Ja, ist online“. | Karte „In Wiederwert fertig“ mit „Bei Vinted noch ergänzen: Preis“. | `-startTab home -taskShot b-item` |
| 11e-stapel-online | Rücksprung zum Stapel. | Das Teil steht unter „Online“; die Zahl „Online“ im Kopf ist um 1 höher; kein oranger Hinweis mehr für dieses Teil. | `-startTab home -taskShot b-online` |
| 11f-teil-online | Das Teil antippen. | Keine Preis- und Teilen-Karte mehr; „Verkauf weiter begleiten“ mit der Zeile, was im Fahrplan liegt. | `-startTab home -taskShot b-online-item` |

## Aufgabe c: Verkauf eintragen und in den Einnahmen wiederfinden

| Bild | Schritt und genaues Tipp-Ziel | Erwartete Anzeige | Startschalter |
| --- | --- | --- | --- |
| 12a-teil-online | Stapel, Abschnitt „Online“, „Pullover mit Zopfmuster“. Tipp-Ziel: „Verkauf weiter begleiten“. | Teil ohne Preis- und Teilen-Karte; darunter „Im Fahrplan nach dem Online-Stellen: Preis senken, Verkauf eintragen, Versand abhaken.“ | `-startTab home -taskShot c-item` |
| 12b-fahrplan-warten | Tipp-Ziel: „Als verkauft eintragen“. | Fahrplan, Schritt 3 aktiv, „Im Verkauf seit 0 Tag(en)“. | `-startTab home -taskShot c-plan` |
| 12c-verkauf-eintragen | Betrag 26 tippen. Tipp-Ziel: „Verkauf eintragen“. | Blatt „Für wie viel hast du verkauft?“ mit 26 €. | `-startTab home -taskShot c-sheet` |
| 12d-fahrplan-verkauft | Tipp-Ziel später: „Ist verschickt“. | Kopf „Verkauft für 26 €“, Schritt 4 aktiv, Versand-Tipps. | `-startTab home -taskShot c-sold` |
| 12e-einnahmen-danach | Reiter „Einnahmen“. | „Bisher eingenommen 109“ (vorher 83), der Pullover oben unter „Deine Verkäufe als Richtwert“ mit „Für 26 € verkauft“. | `-startTab earnings -taskShot c-earnings` |
| 12f-stapel-danach | Rücksprung: Reiter „Stapel“. | Der Pullover steht mit „Verschicken · 26 €“ da, nicht mehr unter „Online“. | `-startTab home -taskShot c-earnings` |

## Aufgabe d: Angebot prüfen und unter „Zuletzt geprüft“ wiederfinden

| Bild | Schritt und genaues Tipp-Ziel | Erwartete Anzeige | Startschalter |
| --- | --- | --- | --- |
| 13a-angebot-vorher | Reiter „Angebot prüfen“. Tipp-Ziel: „Foto oder Screenshot wählen“. | Drei frühere Prüfungen unter „Zuletzt geprüft“. | `-startTab bargain -taskShot start` |
| 13b-angebot-ergebnis | „Verlangter Preis“ 45 und „Vergleichspreis“ 38 tippen. Tipp-Ziel: „Unter „Zuletzt geprüft“ merken“. | Urteil mit Gegenangebot; ohne Vergleichspreis gäbe es kein Urteil. | `-shotScan YES -shotBargain YES -shotAsking 45 -shotCompare 38 -taskShot start` |
| 13c-zuletzt-geprueft | Rücksprung: Reiter „Angebot prüfen“. | Vier Einträge; oben das eben geprüfte Teil mit 45 € und „7 € über deinem Vergleich“. | `-startTab bargain -taskShot d-saved` |

## Aufgabe e: Nach drei Gratis-Teilen: Bezahlseite, schließen, Bestand lesen, als Tabelle teilen

| Bild | Schritt und genaues Tipp-Ziel | Erwartete Anzeige | Startschalter |
| --- | --- | --- | --- |
| 14a-bezahlseite | Auslöser: Kamera-Taste beim vierten Teil. Tipp-Ziel: „Schließen“ auf der Bezahlseite. | Bezahlseite mit beiden Tarifen, Preis, Testzeit und was ohne Abo bleibt. | `-showPaywall YES -taskShot start` |
| 14b-stapel-lesen | Nach dem Schließen: Reiter „Stapel“. Tipp-Ziel: oben rechts „Mehr“, dann „Als Tabelle teilen“. | Alle 5 Teile lesbar, die Zeile „Gratis-Teile übrig: …“. | `-startTab home -taskShot start` |
| 14c-profil-gratis-teile | Reiter „Profil“. | Stand der Gratis-Teile und die Einstellungen. | `-startTab profile -taskShot start` |
| (Tabelle teilen) | Tipp-Ziel: „Mehr › Als Tabelle teilen“, dann das Teilen-Menü. | Tabelle „Meine Teile (Tabelle)“ mit 5 Zeilen. | Roboter oder Hand |

Ehrliche Grenze dieser Folge: Der Zähler der Gratis-Teile liegt im Schlüsselbund des iPhones und hat keinen Startschalter.
Bild 14b zeigt deshalb den Stand, den der Simulator gerade hat, nicht sicher „0 übrig“. Den echten Ablauf (viertes Teil,
Bezahlseite erscheint von selbst, nach dem Schließen bleibt alles lesbar) prüft der Inhaber im Gerätetest oder der Roboter
mit drei echten Auswertungen (rund 2 Cent, im Testplan unter T4 nicht enthalten).

## Rundgang-Roboter mit echter Auswertung (Hauptablauf)

Der Roboter (`qa/UIAblauf/HauptablaufTests.swift`, Ablauf „Hauptablauf“) tippt Knöpfe nach einer Liste von Beschriftungen und
endet am Ziel-Knopf. Er startet die App mit `-shotStage 2 -qaPhoto <Foto>` auf einem leeren Stapel. Er kann nicht tippen
(keine Zahlen) und kennt keine weiteren Startschalter. Damit schafft er heute die Aufgaben a und b, nicht c, d und e.

Fertige Zeilen für `qa/hauptablauf-anfrage.txt` auf dem Test-Zweig (Format: App, Fotos mit `|`, dann `;;` Knöpfe in
Vorrang-Reihenfolge, dann `;;` Ziel-Knöpfe). Kosten: je Foto eine Auswertung, zusammen 4 Auswertungen, rund 4 Cent (Testplan T4).

Aufgabe b (ohne Preis teilen):

```
Wiederwert Denimjeans2.JPG|A pair of white shoes.jpg ;; Inserat ohne Preis teilen|Einverstanden|Erstes Teil fotografieren|Nächstes Teil fotografieren|Erfassen ;; Inserat ohne Preis teilen
```

Aufgabe a (Mitte der Orientierung als eigenen Preis setzen, dann teilen):

```
Wiederwert Denimjeans2.JPG|A pair of white shoes.jpg ;; Angaben bestätigen und teilen|Inserat teilen|als meinen Preis setzen|Einverstanden|Erstes Teil fotografieren|Nächstes Teil fotografieren|Erfassen ;; Angaben bestätigen und teilen|Inserat teilen
```

Zwei Vorbehalte, die erst der Lauf zeigt: Der Knopf „… als meinen Preis setzen“ liegt in der dritten Karte und kann
außerhalb des sichtbaren Bereichs sein; der Roboter tippt nur, was sichtbar ist. Und die Beschriftungen müssen zum
gebauten Stand passen (seit dem 28.11. zweimal geändert; die Zeilen oben folgen dem Stand vom 3.12.).

Vorschlag für den Test-Strang (nicht umgesetzt, weil `qa/` und `scripts/` hier nicht geändert werden): Der Roboter bekommt
zusätzliche Startschalter aus der Anfrage (dann laufen c und e mit `-seedDemo YES`) und einen Schritt „Zahl tippen“ (für
Preis, Verkauf und Angebot).

## Was nach dem ersten Lauf zu prüfen ist

- Öffnet jede Szene das richtige Teil (10g, 11d, 11f, 12a bis 12d)? Die Szenen legen den Bestand beim Start neu an und öffnen das Teil, sobald er da ist.
- Steht 10e und 11b ohne offenes Teilen-Menü da, und liegt kein Abzeichen-Hinweis darüber?
- Stimmen die Zahlen der Folge c (83 vorher, 109 nachher) und der Folge a (Summe um 30 € höher)?
- Zeigt 13c vier Einträge mit dem neuen oben?
- Bleiben die bisherigen Bilder 3-… bis 8-… gleich (kein Rest aus einer Folge)?

## Stand 3.12. abends
Bau mit Nach-dem-Teilen-Karte und Schließen-Nachfrage grün (CI 47174234725). Gezielter Fotolauf der Aufgaben-Zeilen 10–14 angestoßen.
