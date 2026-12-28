# Rezeptheft – Gegenprüfung (dd5c66aa5 → b0d6f8f2d)

**Nicht bestanden** · schwer 0 / mittel 1 / klein 2

Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Teilen-Erweiterung): nicht bestanden (ein mittlerer, zwei kleine Mängel). Ablegen, Gratis-Grenze, Löschen, Sprachen und Datenschutz-Texte sind in Ordnung. Kennung, App-Gruppe und Profil bei Apple sind noch offen (steht in der UEBERGABE).
- FM2 (Einstieg kürzen): bestanden. Eine Frage, keine Zwischenseite, höchstens 6 Antippen; Haushalt steht mit 2 im Profil; alte Antworten laden weiter.

Mängel
- mittel: Ein geteilter Link, der sich dauerhaft nicht laden lässt, blockiert alle späteren. `Sources/Logic/Importer.swift:88` macht aus jedem Ladefehler `.network` (auch toter Server, Zeitüberschreitung, Seite ohne https, denn `secure` erzwingt https). Dann bleibt der Eintrag liegen (`Sources/Views/AddRecipeSheet.swift:641`, `Components.swift:100`), und `SharedInbox.next` liefert immer den ältesten. Ablauf: solchen Link A teilen, danach B teilen, App öffnen: Blatt mit Fehler zu A; schließen (wegen `waits` kommt B nicht dran, `RootView.swift:53-56`); App wieder öffnen: wieder A. B wird nie gelesen, das Blatt geht bei jedem Öffnen von selbst auf und lässt sich während des Ladens (Zeitgrenze 20 bis 45 s) nicht schließen. Eine Taste zum Verwerfen gibt es nicht. Auch bei schlechtem Netz im Laden drängt sich das Blatt so vor den Einkaufszettel. Kein Test deckt das ab.
- klein: Ein wartender Link kann ungelesen verloren gehen. A ohne Netz geöffnet (`sharedID` = A), im selben Blatt zurück, unter „Text einfügen“ Rezept B übernehmen und sichern: `handle` setzt `sharedWaits = false` (`AddRecipeSheet.swift:633`), `save` ruft `finishShared` (`:672`) und löscht A. `sharedID` wird beim Wechsel des Wegs nicht gelöst (`startImport`, `pasteAndImport`).
- klein: Steht im offenen Blatt unter „Text einfügen“ schon getippter Text, und man teilt aus einer anderen App ein Rezept als Text, überschreibt `readShared` (`AddRecipeSheet.swift:478-495`) das Getippte ohne Nachfrage; geschützt ist nur die Prüfansicht.

## Nachkontrolle 28.12. abends
**Bestanden: JA** · geprüfter Commit 4d78de4e0 (nur Quelltext und Tests gelesen; nichts übersetzt oder ausgeführt, kein Gerät)
- Mangel behoben: Ein nicht ladbarer Link wird als gescheitert gemerkt, öffnet sich nicht mehr von selbst und hält die übrigen nicht auf. Er steht in „Neues Rezept holen“ zum Antippen oder Löschen.
- Bei Netzfehler oder Zeitüberschreitung kommt der nächste beim nächsten Öffnen der App, sonst gleich nach dem Schließen. Laden lässt sich abbrechen.
- Beide kleinen Mängel behoben: Ein wartender Link geht durch ein anderes Rezept nicht verloren, Getipptes kehrt zurück.
- Alte Ablage ohne das neue Feld lädt weiter. Nichts anderes beschädigt gefunden.
