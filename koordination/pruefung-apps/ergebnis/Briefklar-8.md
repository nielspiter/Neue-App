# Briefklar, Lauf 8

**Stand vor den Kern-Paketen:** 592c1ebadd043b4db8c8a32772a9b64eafe31d11
**Stand nach den Kern-Paketen:** b669cec8cc557c5fccc60ccfe8435483a323b83a (Paket 1 fdd3b24a221be15b4d5ccd873388d542227517c3, Paket 2 0236d23cc8c589201a6c77fcf537872d643f8a1f, danach App-Anpassungen)
**Prüflauf:** keiner gestartet. Nichts auf einem Mac gebaut. Unter Linux gerechnet: Regeln, Tafeln, Schwärzung, Beträge; alles Übrige nur auf Schreibweise geprüft.

## N21
- `LinkTask`: In Aufgabe und Schritt-Titel gilt auf, unter, über, via + Adresse als Link, dazu „auf der Seite X“ und „X: Antrag stellen“. „bei“ nur bei Amt, Polizei, Gericht, Kasse, Bank. Acht Sprachen. Die Regeln aus Lauf 7 gelten weiter.
- Erklärungen: Adresse wird ersetzt, wenn der Satz etwas verlangt. Beim Amt kommt dann auch ein Hinweis.
- Klein: Handykamera am Code ergibt „28 € zahlen“. PIN, Passwort, TAN, Kartendaten per E-Mail stehen nie als Aufgabe da.

## Tests
- Tafel vor der Änderung erweitert, `Prueftafel.adressen` unverändert. Am Stand Lauf 7: 970 Abweichungen, jetzt 0 auf beiden Seiten.
- Je Sprache 21 Aufgaben mit wechselnden Tätigkeiten und 20 Namen/E-Mails, jeweils mit drei Adressen (mindestens 60 Fälle, aber nur 20 bis 21 verschiedene Sätze). Dazu 72 Betrugssätze des Prüfers aus Lauf 6 und 7 mit und ohne KI-Zeichen.
- 86 Nachprüf-Tests 0 Fehler, 20.000 Fristen 0 Abweichungen. 55 ältere Tests, 1 Fehler: `testChosenLanguageDrivesTextDateAndExplanation`, bekannter Fehler des Linux-Ersatzteils.
- 20.840 gebildete Briefe: gegen Lauf 7 0 milder. Gegen Lauf 6 milder bei Namen, E-Mail-Adressen und bloßer Auskunft („Mehr steht auf …“).
- 13 Rückänderungen, jede lässt einen Test scheitern.

## Kern-Pakete
- Paket 1: zwei Konflikte, Paketfassung. Paket 2: Weg A, kein Konflikt.
- `reusesAnswers: false`; Löschtexte (8 Sprachen), Datenschutzseite und APP.md ohne Zwischenspeicher.
- Preise über `textPrice` und `Money.store`, Beträge über `AppLang.numbers`.
- Schwärzungs-Test angepasst wie in KERN-PAKET.md.
- Importe aller geänderten Dateien durchgesehen, keiner fehlt.

## Entscheidungen
- „Anschrift:“ nur mit Doppelpunkt. Das bloße Wort hätte Fristsätze wie „bis zum 14.12. an die oben genannte Anschrift“ geschwärzt. Folge: „Anschrift“ ohne Doppelpunkt über einem Adressblock wird nicht überdeckt.
- Erklärungen, die auf einer Seite etwas tun lassen, zählen auch ohne Reizwort („Verlängere das Verfahren auf …“), sonst wäre es milder als Lauf 6.

## Offen
- `docs/briefklar/privacy.html` ist geändert und muss mit dieser App-Fassung online gehen.
- Rezept Fassung 7 vor der App veröffentlichen und mit echter KI messen.
- Rechtskundige Prüfung, K14, K27, SOLL.md, neue Bilder.
- „Paket von Zalando.de öffnen“ gilt weiter als Link.
