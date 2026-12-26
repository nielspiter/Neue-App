# Restlos – Nachprüfungen

# Restlos Nachprüfung Lauf 1 · Funktion (frischer Prüfer, Stand 661b3affa, CI 51925667649: 28 Tests grün, Proxy 167/167)
| ID | Urteil | Kern |
|---|---|---|
| P1 | teilweise | Namen aus mehreren Wörtern: kürzeres Wort reicht („butter“→„peanut butter“, „milk“→„coconut milk“, „rice“→„rice noodles“, „lait“→„lait de coco“, „Sahne“→„Hafer Sahne“, „Käse“→„veganer Käse“); Bindestrich zieht zusammen → „Eier“≠„Bio-Eier“, „Feta“≠„Feta-Käse“, „Tomaten“≠„Cherry-Tomaten“ (Models.swift:202-225) |
| P2 | teilweise | Fehlalarme: Fleischtomaten/Rinderherz (vegetarisch), Butterbohnen (vegan/Laktose), Butterkopfsalat, Butterpilze, Milchdistel, Lammsalat; verpasst: Eischnee, Bier, Graupen, Pumpernickel, Croutons, Wraps, Udon, Nutella, Worcestersauce, Rollmops, Hackbraten, Leber, Wild, Hirsch, Reh, Lyoner, Hackepeter, nl gehakt; vegetarisch zählt animal_products ohne Suchwort nicht (FoodWords.swift:337); kein Test für Zählung/„Andere Rezepte vorschlagen“ |
| P3 | bestanden | fridge.ts:59 + 3 Proxy-Tests (wirkt erst nach Veröffentlichung von hebc7k) |
| P4 | teilweise | F1: nach 17 Uhr plant Kern auf nächste volle Stunde → bei jedem Öffnen neue Mitteilung, auch nachts (0:00 „Heute verbrauchen“), nach Ablauf weiter „Heute“ (Models.swift:382-397, DueReminders.swift:41-45); nach Ablehnung tut „Erinnern einschalten“ still nichts (FridgeResultView.swift:291-300) |
| P5 | bestanden | testStaplesNeverGoOnTheShoppingList (Schwäche wie P1: „Salz“ entfernt „Salz und Pfeffer“) |
| P6 | bestanden | wipeDefaults + Mitteilungen, testDeleteAllWipesEveryOwnKey |
| P7 | bestanden | Beispielpreise 14,99 / 2,99 |
| P8 | bestanden | 8 Sprachen, 255 Schlüssel je Sprache |
Neu: F2 iPhone-Sprache außerhalb der 8 (z. B. sv) → keine Suchwörter, Allergieprüfung fällt weg (FoodWords.swift:127-129); F3 Konflikte klein geschrieben („speck“) in rulesText; kein Test für Neustart/Speichern.
Änderungen: P1 zusätzliche Wörter nur Füllwörter (Sperrliste aus exempt), Bindestrich-Teile einzeln; P2 Fehlfreunde + Suchwörter ergänzen, vegetarisch animal_products zählen außer Ei/Milch/Honig; P4 Nachholen nur für Neues seit letzter Erinnerung, nie 21–8 Uhr, nach Ablauf kein „Heute“, nach Ablehnung Hinweis + Einstellungen-Knopf; F2 Rückfall auf Englisch-Suchwörter; F3 Anzeige mit Originalschreibweise. Tests je Fall.
