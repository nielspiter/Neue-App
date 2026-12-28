# Briefklar, Lauf 6

Stand: Zweig `claude/pruefung-briefklar`, Commit `3dee8c363f34bf213f6694d049aff218386bde53` ([skip ci]).
Prüflauf: keiner gestartet, keine Fotos (Auftrag). 52285628430 und 52285640543 unberührt; sie prüfen Lauf 5, nicht diesen Stand.
Ob das genügt, entscheidet der Prüfer. Auf einem Mac ist dieser Stand nicht übersetzt; die Ansichten sind nur auf Schreibfehler geprüft (`-parse`).

## Änderungen und Tests
Tafel `Tests/Prueftafel.swift`, vor der Änderung geschrieben, dazu `Tests/Nachpruefung6Tests.swift`. Die neuen Tests am Stand von Lauf 5: 343 Abweichungen (vor den nachgetragenen Zeilen `frisch` gemessen). Jetzt: 0.

- N17: Ruhig nur, wenn der Satz kein Wort außerhalb einer festen Liste enthält (bloße Vorladung, Sperrung der Karte). Alles andere mit Vorladung alarmiert. Dazu „gefälscht/unecht“, Verhaftung/Haft (vom Gericht nur Warnung), Karte abgeben, schicken, Foto, Bote. Die Forderung ist dabei verdeckt, auch „zum Termin gehen“.
- N18: Firma, Praxis, Verein: Frage nur mit Wort zu Arbeit/Wohnung oder Meldung der KI. Alle 20 Firmenbriefe ohne Meldung: keine Frage. Kündigung eines anderen Vertrags (Handy, Strom, Fitness, Abo) fragt nie, auch nicht mit Meldung.
- K24-Rest: Arbeit/Miete ohne Anzeichen: kleinere Frage, nicht in der Liste. Harmlos nur, wenn jeder Satz harmlos ist.
- N19/K29: „35 € über den Code zahlen“ wird „35 € zahlen“; Termin über Code wird „zum Termin gehen“; „Seite aufrufen“ und Webadressen werden beim Amt „Seite selbst öffnen“, sonst der allgemeine Text. Neuer Satz `scam.officialPay` in 8 Sprachen, auch beim Vorlesen.
- K28: ruhig sind nur feste Sätze: Terminbuchung, Führerscheinumtausch, Seite der Rentenversicherung, Zählerstand (nur Versorger), Kundenportal (nur Versicherung). Nie bei einer Zahlung.

## Messung (nur Linux)
- 79 Nachprüf-Tests ohne Fehler. 55 ältere mit 1 Fehler (`testChosenLanguageDrivesTextDateAndExplanation`, bekannt, liegt am Linux-Ersatz). 20.000 Fristen ohne Abweichung. Texte OK.
- 26.000 Zufallsbriefe gegen Lauf 5: 63 milder, alle durch K28. Gegen Lauf 4 zusätzlich nur bloße Vorladung, Kartensperrung und die Formular-/Hochlade-Sätze aus Lauf 5.
- 8.000 Zufallsbriefe zur Kündigung gegen Lauf 5: 338-mal keine Frage mehr (N18), 2.631-mal Frage nicht mehr in der Liste (K24), 645-mal neu groß.
- Rückänderungsproben: 13 von 14 lassen Tests scheitern. Die 14. (nur eine von zwei gleichen Sperren bei der Vorladung entfernt) nicht, weil die zweite hält; beide entfernt scheitert. Gemessen vor der letzten kleinen Verschärfung (Termin bei „gefälscht“ und Haft verdeckt); für diese gibt es Tafelzeilen, aber keine eigene Probe.
- Frische Sätze: Die erste Fassung verfehlte u. a. „Bankkarte schicken“, „Bote holt die Karte ab“, „Haft“, „unecht“, „Zahlungslink“. Nachgebessert und als `frisch` in der Tafel. Weitere Lücken dieser Art sind wahrscheinlich.

## Offen dargelegt
- Tafel nach dem Schreiben berichtigt: „www.beispiel.top“ beim Amt ist Alarm statt Hinweis; Zeile mit „.de“ ergänzt. Zitat der Widerspruchs-Fälle im Test angepasst (sonst fragt die App „Welcher Weg gilt?“).
- Ältere Tests an N18/K24 angepasst: `testEveryJobOrHomeLetterHasAWayToSayTermination` (kein Listenhinweis), `testTerminationQuestionNamesTheReason` (Firma/„sonstige“ jetzt mit Meldung), `testHarmlessLettersStayCalm` (alle Sätze harmlos; Möbelhaus-Zeile entfernt, fragt jetzt nie).

## Grenzen
- Umschriebene Kündigung einer Firma ohne Arbeitswort und ohne Meldung („Wir gehen ab März ohne dich weiter“) führt zu keiner Frage. Folge von N18.
- Betrug ohne Meldung der KI bleibt meist ohne Alarm (z. B. „Formular ausfüllen“); die App sieht dann kein Zeichen.
- „Auf der Internetseite anmelden“ ohne Link bleibt stehen, damit echte Ämter nicht als Betrug gelten.
- Weiter offen: Rezept Fassung 7 und types.ts veröffentlichen und mit echter KI messen; rechtskundige Prüfung der Kündigungstexte; K27 (Kern); K14 (Inhaber); SOLL.md veraltet; neue Bilder.
