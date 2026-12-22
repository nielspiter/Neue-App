# Wiederwert (Etikami) – Ergebnis
Zweig `claude/project-thread-e4wcma`, Commit 4ccde28efb241abb9afd02c273ddd8121824273d · Mac-Lauf CI 50927794960 **grün** (1111 Tests, 0 Fehler, 1 übersprungen) · Bilder 50935640169

- Lauf 50922007132 (Einstellen bei den Börsen) war rot, aber **ohne Ergebnis**: Er bekam keinen Mac-Rechner. Kein Fehler im Code gefunden. Der neue Lauf enthält denselben Stand und ist grün.
- Die geprüften Bilder vom 9.12. zeigen die alte violette Oberfläche. TestFlight zeigt seit 15.12. „Orchidee“; die Bilder der neuen Oberfläche liegen verschlüsselt im Repo und wurden von mir nicht angesehen.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 Start mit Fotoraster | weggelassen (überholt) | SurfaceStackRow.swift: Foto 72 pt, Preis rechts groß | – |
| D2 Preisetikett, Grün statt Violett | weggelassen (überholt) | SurfaceStyle.swift `orchid`: Etiketten am 15.12. bewusst ausgeschaltet, Grün verworfen | – |
| D3 Ergebnis | weggelassen (überholt) | neue Oberfläche hat ein anderes Formular (ResultForm) | an aktuellen Bildern neu prüfen |
| D4 Drei Schritte | weggelassen (überholt) | geführte Reihe beim Veröffentlichen seit 14.12. | an aktuellen Bildern neu prüfen |
| D5 Zwei Zahlen und Skala | umgesetzt | BargainView.swift `BargainScale`; Test testScalePointsOnlyWithComparison; Bilder 4-angebot-ergebnis, -vergleich | – |
| D6 „Prüfen“ einzeilig | umgesetzt | tab.bargain, 8 Sprachen; Bild 4-angebot | – |

D5 und D6 wirken nur, wo der Reiter sichtbar ist (alte Oberfläche); in TestFlight liegt er auf Wunsch des Inhabers im Archiv.
Zusätzlich: zwei fehlende Kern-Texte (Geburtsjahr) in DE/EN ergänzt, sonst scheitert die Übersetzungsprüfung.
