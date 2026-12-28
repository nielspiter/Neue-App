# Briefklar, Lauf 9

**Stand:** 0638dc67c3e07e5bd48d2387d6adee8b6bd69525. Kein Prüflauf gestartet, kein Mac-Bau; unter Linux gerechnet.

- **N22:** Die Adresswörter aus Lauf 8 sind in allen acht Sprachen wieder heraus, die Wortliste ist gleich der aus Lauf 7. Kern unverändert. Datenschutzseite und APP.md sagen, dass Adressen sichtbar bleiben, bis man sie selbst abdeckt. Der Hinweis am Foto sagte das schon in acht Sprachen und blieb unverändert. Test: `testDeadlinesBesideAddressWordsStayReadable` (13 Fristzeilen, 8 Sprachen).
- **Klein, behoben:** „Den Antrag bekommst du auf …“ und „Il tuo ordine su … è partito“ bleiben stehen. „Dein Geld bekommst du auf …“ wird weiter ersetzt. Test: `testWhereToGetSomethingIsInformation`.
- **Klein, gelassen:** Schritt „Rückgabe bei schuhe24.de anmelden“. Die Regel zu „anmelden“ schützt auch vor falschen Anmeldeseiten.
- **Gerechnet:** 87 Nachprüf-Tests 0 Fehler (Tafel auf beiden Seiten 0), 20.000 Fristen 0 Abweichungen, 20.840 Briefe wie in Lauf 8 und nichts milder als Lauf 7. Zwei Rückänderungen lassen die neuen Tests scheitern.
- **Offen:** wie in Briefklar-8.md; dazu im Kern: Ein Satz ohne Abstand direkt unter einem Adressblock wird laut Prüfer mit verdeckt.
