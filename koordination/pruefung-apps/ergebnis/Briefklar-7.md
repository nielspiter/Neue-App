# Briefklar, Lauf 7

Stand: `claude/pruefung-briefklar`, Commit `812f65ff7c1bb8792ed4f24e61990568b720a9fb` ([skip ci]). Kein Lauf gestartet. Auf keinem Mac übersetzt; Ansichten nur auf Schreibfehler geprüft.

## Änderungen (Tests in `Nachpruefung6Tests.swift`, Fälle in `Prueftafel.swift`)
- N20: E-Mail-Adressen werden vor der Prüfung herausgenommen. „shop.de“ zählt nur mit aufrufen, öffnen, besuchen, eingeben, anmelden oder „unter/auf … zahlen“ im selben Satz, in 8 Sprachen. „www.“, „http“ und .top, .xyz, .click, .icu, .buzz, .cyou zählen immer, auch als E-Mail-Endung.
- Betreff: nur Link, Code, Klick. Abweichung vom Auftrag: .top und Ähnliches zählt auch dort, sonst stünde „www.amt.top“ groß als Titel.
- Klein: Haftbefehl, „ziet er vals uit“, „spedire la carta“, „odesłanie karty“ und Entsprechungen: Alarm, Forderung verdeckt. „Bußgeld über die Seite im Code zahlen“ wird „Bußgeld zahlen“, „28 € mit Smartphone und Code zahlen“ wird „28 € zahlen“.
- Kündigung: Das Wort ohne anderen Vertrag fragt bei Firma und „sonstige“ groß, auch im Betreff. „Unser Mitarbeiter hat gekündigt“ fragt nicht (mit KI-Meldung weiter ja).

## Messung (nur Linux)
- Tafel vor der Änderung geschrieben: 40 gewöhnliche Briefe (12 vom Prüfer), 84 Entsprechungen in sieben Sprachen, dazu Wege, Warnsätze, Kündigungen. Vorher 553 Abweichungen, jetzt 0.
- 83 Nachprüf-Tests ohne Fehler; 55 ältere mit 1 bekannten Fehler des Linux-Ersatzes; 20.000 Fristen ohne Abweichung.
- 24.000 Zufallsbriefe mit Adressen gegen Lauf 6: 3.281 milder, jeder enthält eine E-Mail-Adresse oder einen Namen mit .de/.com; 1.467 strenger. 8.000 zur Kündigung: 240-mal neue Frage; milder nur bei gekündigten Kollegen und anderen Verträgen.
- Rückänderungsproben: 9 von 9 lassen Tests scheitern. Eine tat es erst, nachdem der Test zum Betreff um die KI-Meldung ergänzt war.

## Tafel nach dem Schreiben berichtigt
- Anmelden auf der Seite eines Amts ist wie in Lauf 6 Alarm, nicht nur Hinweis (7 Zeilen).
- Handlungen über 48 Zeichen oder mit unbelegter Zahl („Check24“) zeigt die Überschrift wie schon früher allgemein; der Schritt behält den Wortlaut. Betrifft auch vier der 12 Prüfersätze, z. B. „Unterlagen schicken“ beim Jobcenter.

## Grenzen
- „Paket von Zalando.de öffnen“ gilt durch das Wort „öffnen“ weiter als Link. „Formular auf stadt.de/x ausfüllen“ ohne eines der Wörter gilt nicht mehr als Link.
- Bank, Versicherung, Amt, Schule mit dem bloßen Wort „Kündigung“ fragen weiter nur mit Thema Arbeit/Wohnung oder KI-Meldung.
- Aus Lauf 6 offen: Rezept Fassung 7 vor der App veröffentlichen und mit echter KI messen, rechtskundige Prüfung, K27, K14, SOLL.md, neue Bilder.
