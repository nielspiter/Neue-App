# Schaltpult (Zapuno) – Ergebnis 8
- Zweig `claude/fernbedienung-leitbild`. Kern (`Packages/`) und Proxy nicht geändert.
- Programmstand: **c0056d0a5**. Danach nur Bildschirmfotos (Kopf 99fd0f200).
- **Bau und Tests:** Lauf 51614537582, dritter Anlauf grün: 145 Tests, 0 Fehler, 1 übersprungen (`testLoeschenNimmtVerwaisteSchluessel`, der Testlauf hat keinen Schlüsselbund). Prüfstand 5d5ff2567 auf `claude/pruef-schaltpult8f`; anders als der App-Stand sind nur `aktive_apps.txt` und die Mac-Sorte in zwei Ablaufdateien (Intel-Mac).
  - Anlauf 1: Der Mac verlor die Verbindung. **Anlauf 2 rot:** nur `testAbrissNachDemSenden`, viermal Zeit abgelaufen (Netzanfragen im Test antworteten über 8 s nicht, auch die an einen geschlossenen Anschluss). Derselbe Test war in den Läufen 51533336634 und 51555017614 grün, sein Programmteil ist seitdem unverändert. Vermutlich stockte der Mac; bewiesen ist das nicht.
- **Fotos:** 145, alle angesehen, meist in Übersichten. Zusammengesetzt aus vier Läufen, weil nur berührte Bilder neu kamen: 51504445766 (voller Satz, e999e588b), 51533486838 (23 Bilder, 1e3cd2cb0), 51593560426 (9 Bilder Bezahlseite, 30d44e3b5), 51614734911 (4 Bilder, c0056d0a5). Spätere Läufe gehen vor.
  - Bild 10 (Code) stammt aus Runde 7: Im neuen lag ein Hinweis der iOS-Tastatur darüber. Die Seite selbst ist unverändert.

T = Test, F = Foto, Q = nur am Quelltext. Pfade unter `Apps/Schaltpult/Sources/`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| R1 | umgesetzt | Untertitel „Ehrlich, ohne Wochenabo“, ebenso FR, ES, IT, PT, NL, PL, alle höchstens 30 Zeichen (gezählt) | nicht von Muttersprachlern gelesen |
| R2 | umgesetzt | `PrivacyInfo.xcprivacy`: Fotos (nicht verknüpft) und Geräte-ID (verknüpft), beide App-Funktion, kein Tracking. Dieselbe Tabelle in `STORE.md`. Quellen siehe unten | Rechtlich prüfen lassen |
| R3 | umgesetzt, ohne Programmänderung | Test verlangt jetzt genau 1. Neu: `testEinAusGehtGenauEinmalHinaus` für Roku und Sony, auch über eine noch offene Leitung. Er scheiterte nicht, darum keine eigene Verbindung | Nur im Simulator, kein echter Roku |
| R4 | umgesetzt | `LocalData.wipe` beendet Kopplung und Suche. T `testNachDemLoeschenBeginntDieSucheNeu` | – |
| R5 | umgesetzt | `PairingStore.removeAll`; drei Zähler des Kerns gelöscht, danach entstehen die Dienste des Kerns neu. T `testAllesLoeschen` für die Zähler | Löschen alter Kopplungs-Schlüssel nur Q: der Test dafür wurde übersprungen, am Gerät prüfen |
| R6 | umgesetzt | „Prüfen“ sucht einmal unter neuer Adresse. T `testPruefenFindetDieNeueAdresse` | Höchstens eine Suche je Minute. Die 10-s-Frage sucht weiter nicht: sie fragte sonst dauernd das ganze WLAN ab |
| R7 | umgesetzt | Satz unter dem Schreibfeld, untere Tasten grau; Text an einen Ausgeschalteten gilt nicht als gesendet. T `testTextAnAusgeschaltetenIstNichtGesendet`; F 13a | – |
| R8 | umgesetzt, ohne Kernänderung | Der Kern bekommt nach dem Wechsel alle seine Sätze in der gewählten Sprache, nicht nur die elf. T `testKernSprichtDieGewaehlteSprache` | Die KI schreibt ihre Gründe weiter in der Sprache des iPhones; das steht im Kern |
| D1 | umgesetzt | Rand mit Satz statt leerem Balken, OK grau und nicht tippbar, oben wieder „Wohnzimmer“. T `testEinschaltSatzAufDerTafel`; F 22a–22f, 50a, 50b, 70a, 70b, 82b, 82c, 82g, 93a, 93d. VoiceOver liest den Satz einmal, auch auf „Apps“ (Q) | VoiceOver nicht gehört |
| D2 | umgesetzt | Farben wie vorgegeben, T `testZeichenAufFlaechen`; F 90–93b | Der Lautstand (90b) bleibt dunkel, weil die Zahl auf Füllung und Grund lesbar sein muss |
| D3 | umgesetzt | Farbig nur der gewählte und nur nach einer Antwort. T `testListeBehauptetNichts`, `testZeileEinesFernsehers`; F 04–04d, 27, 55, 68d, 70c, 82d, 96 | Bei größter Schrift steht der gestrichelte Fernseher neben dem Text, sonst passte die Zeile nicht. Das Wandern der Fläche nicht gesehen |
| D4 | umgesetzt | F 07, 69, 73, 77, 97 | Auf 375 × 667 stehen die drei Fernseher kleiner rechts neben dem Kreuz, sonst passten die Preise nicht |
| D5 | umgesetzt | F 29, 60a, 68b, 82e | – |
| D6 | **teilweise** | Genau ein Anleitungsschild, Tipps entfernt; F 30a | Rahmen in Fernseher-Form und Abdunkeln fehlen, das Schild steht oben statt unter dem Rahmen (siehe unten) |

## D6: warum nicht ganz
Die Kamera gehört dem Kern, und er meldet der App nicht, wann sie zu sehen ist (nach „Neues Foto“ oder Abbruch erfährt sie nichts). Ein Rahmen darüber läge auch auf Auswertung und Fehlerseiten oder fehlte beim zweiten Foto. In der echten Kamera stehen weiter die vier Ecken des Kerns. Auf Bild 30a fehlen sie, weil der Simulator keine Kamera hat: Dort nennt der Satz einen Rahmen, den das Bild nicht zeigt.
Nötig im Kern: eine Rahmenform zum Übergeben und ein Platz für das Schild darunter. Entfallen ist der Tipp, dass auch die alte Fernbedienung geht.

## R2: Quellen
- developer.apple.com/app-store/app-privacy-details: „Collect“ heißt übertragen und länger zugänglich, als die Antwort braucht. Das trifft auf das Foto zu (der KI-Dienst kann es vorhalten) und auf die Kennung (der Vermittlungsserver zählt damit eine Minute lang Anfragen).
- developer.apple.com, NSPrivacyCollectedDataType und …Purposes: Schreibweise der Schlüssel.
- „Verknüpft“ bei der Kennung ist die vorsichtige Wahl: Apple nennt das Gerät als möglichen Bezug.
- Sprache und Land sind nicht eingetragen: Die Sprache steuert nur die Antwort, das Land geht nicht an den KI-Dienst.

## Beim Ansehen gefunden und behoben
- „LG webOS · LG“ steht nur noch einmal da (39).
- Bezahlseite auf 320 pt: Preis war angeschnitten, „Sans abonnement“ abgeschnitten; dort jetzt niedrigere Preisfelder (84 statt 104) und der Gratis-Satz unter den Preisen (82f, 82h, 82i).
- Marke auf 320 × 568 und Luft bei größter Schrift (82e, 60a).
- Italienisch: „Disdica“ statt „Disdici“, passend zur Höflichkeitsform.

## Geänderte Tests
134 → 145: 11 neue, keiner entfernt. Strenger: `testAbrissNachDemSenden`. Geändert wegen D2: `testZeichenAufFlaechen` verlangte dunkle Antwortflächen; jetzt müssen Sender und Stumm heller sein als OK, alle übrigen bleiben dunkel. Alle Kontraste weiter mindestens 4,5 : 1.

## Nicht geprüft
Kein echter Fernseher, kein echtes iPhone, kein VoiceOver, kein Tastgefühl, keine Bewegung (Wandern der Fläche, „Bewegung reduzieren“), kein echter Kauf, kein Sprachwechsel in der laufenden App (nur im Test). Neue Übersetzungen nicht von Muttersprachlern gelesen.
