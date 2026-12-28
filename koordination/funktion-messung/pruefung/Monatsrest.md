# Monatsrest – Gegenprüfung (75c9d12fd → 6828c17ef)
**Nicht bestanden** · schwer 0 / mittel 1 / klein 0
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (regelmäßige Abbuchungen): bestanden. Ohne Antippen geschieht nichts; übernommene Zahlungen hängen an ihrem Termin und zählen nicht doppelt; Rückgängig stellt den alten Stand her.
- FM2 (eigene Kategorien): siehe Mangel 1, sonst in Ordnung.
- FM3 (Widget): bestanden. Mit App-Sperre oder „Beträge verbergen“ steht kein Betrag in der Datei; ein offener Bon oder Auszug bleibt; „Alle Daten löschen“ entfernt die Datei.

## Datenverlust durch enum → struct
- Alte Daten und alte Sicherungen laden weiter: Gespeichert ist wie bisher nur der Schlüssel (Sources/Budget.swift:31-44), das neue Feld darf fehlen (BudgetStore.swift:34), alle 21 festen Schlüssel sind gleich geblieben.
- Sicherungen mit eigenen Kategorien tragen Fassung 2; ältere App-Fassungen lehnen sie als „neuer“ ab, statt sie falsch zu lesen.
- Löschen einer Kategorie: Buchungen und Fixkosten bleiben unter „Sonstiges“, der Topf fällt weg; die Rückfrage sagt das.

## Mittel
1. **Ein bestimmter Kategoriename macht alle Daten unlesbar.** `Category.own` (Budget.swift:54-58) setzt „own|Zeichen|Name“ zusammen, ohne zu prüfen, ob `parts` (:63-67) es wieder lesen kann. Beginnt der Name mit einem anhängenden Zeichen (Akzent ohne Buchstabe, unsichtbarer Verbinder U+200D, Variantenzeichen U+FE0F), verschmilzt es mit dem „|“ zu einem Swift-`Character`; die Trennung ergibt dann nur zwei Teile. Ablauf: solchen Namen aus einem anderen Text einfügen, speichern → beim nächsten Start scheitert das Lesen der ganzen Datei, sie wird nach `.defekt` verschoben (BudgetStore.swift:71-77) und die App beginnt leer. Eine danach erstellte Sicherung ist ebenso unlesbar. Sehr selten, beim normalen Tippen kaum möglich, aber es trifft alle Buchungen. Abhilfe: in `own` nur annehmen, was `Category(rawValue:)` wieder liest; dazu ein Test. Hergeleitet aus den Regeln für Swift-Zeichen, nicht ausgeführt.

Offen vor TestFlight (in UEBERGABE.md vermerkt): Widget-Kennung und App-Gruppe bei Apple.
