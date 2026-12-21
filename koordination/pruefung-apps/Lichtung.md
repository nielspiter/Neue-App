# Lichtung (FotoSaldo) · claude/speicher-leitbild · 7166eb297
Urteil: Findet exakte Kopien wirklich und löscht nur über die iOS-Rückfrage in „Zuletzt gelöscht“; die Vorschläge selbst sind aber nicht sicher genug (falsch „Abgelaufenes“ unter „Sicher weg“, veraltete Liste kann das letzte Bild einer Serie treffen).
Pfade: S = Apps/Lichtung/Sources. Nur Quelltext geprüft.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Mediathek lesen, echte Dateigrößen | SOLL P2/4 | halb | Engine/LibraryScanner.swift:11,155-164: nur neueste 5000 Bilder, nicht gesagt; Größe über nicht öffentliches Feld fileSize |
| Exakte Duplikate | P4 | geht | LibraryScanner:95-115, SeriesGrouping:107 (gleiche Pixel + Dateigröße + Bildmerkmal ≤ 0,02). Neu komprimierte Kopien (z. B. aus Messengern) nicht; Text sagt „exakte Kopien“ |
| Serien mit bestem Bild | P4 | geht | SeriesGrouping:41-95 (≤ 10 s, Ähnlichkeit 0,55); höchstens 1500 Kandidaten; Schwellen nie an echten Fotos geprüft |
| Grund-Etikett | V2 | halb | SeriesGrouping:93 nennt „am schärfsten“ auch dann, wenn es nicht stimmt; Augen-Schwelle 0,2 unbelegt |
| Abgelaufene Screenshots | V1 | halb | ExpiryParser:29-41,91-97,137-142, siehe P1 |
| Alte Screenshots | P2 | halb | LibraryScanner:12,56-68: ab dem 401. nie gelesen, trotzdem „ohne erkanntes Datum“ und alle vorgewählt |
| Große Videos | P5 | halb | AreaViews.swift:6-101: auswählen und löschen, aber nicht abspielbar |
| Bild groß ansehen vor dem Löschen | – | fehlt | nirgends Vollbild/Zoom; Serie nur Dreier-Raster |
| Durchgang wischen, sammeln, zurück | P6 | geht | PassView.swift:126-134,177-204 |
| Durchgang „einen Monat“ | P6, SOLL 3.4, Mitteilung | halb | LibraryScanner:137: nur laufender Monat, siehe P3 |
| Löschen mit iOS-Rückfrage, 30 Tage zurück | SOLL 4 | geht | LibraryStore.swift:126-136, BalanceView |
| Schutz des bleibenden Bilds | „das beste Bild bleibt“ | fehlt | LibraryStore:117-135, kein Abgleich, siehe P2 |
| Favoriten schützen | – | fehlt | isFavorite kommt im Quelltext nicht vor |
| Fehlermeldung Löschen | delete.failed.* | Schein | deleteFailed wird nie true (LibraryStore:25,132-135; Shared:147) |
| Bilanz, 6 Monate | P7/V3 | geht | Ledger.swift, BalanceView + Test |
| Erinnerung am 1. | V4 | geht | LibraryStore:193-208 (Inhalt siehe P3) |
| Gratis 150/Monat | SOLL 11 | geht | FreeAllowance + Tests; > 150 auf einmal: ganz gesperrt, kein „150 davon“ |
| Begrenzter/abgelehnter Zugriff | P9 | geht | AccessView, StartView:160 |

Tests: 35, gute Logikprüfung (Parser, Gruppen, Zähler), Abstände aber erfunden, Löschen und Durchsicht nie ausgeführt; V1 („20 Beispiel-Screenshots ≥ 80 %“) nicht vorhanden.

## Aufgaben
- Lichtung-P1 Falsch „sicher“ abgelaufen und vorgewählt. Preise und Versionen gelten als Datum: „Konzertkarte Preis 12.10 EUR“ → 12. Oktober; „Ticket 1.10 CHF“; „1 Mail“ → Mai. Wörter zählen als Teilstück („gate“ in „investigate“, „otp“). Jedes gelesene Datum (auch Kauf-/Buchungsdatum) ergibt Sicherheit 0,9.
  Änderung: Engine/ExpiryParser.swift: Wortgrenzen; Punkt-Datum ohne Jahr nur mit Schlusspunkt und ohne Währung/„iOS“; ganze Monatsnamen; .sure nur bei Datum nahe Veranstaltungs-/Gültig-bis-Wort, sonst „vermutlich“. Vorwahl aus, wenn nur ein Kaufdatum da ist.
  Abnahme: Tests mit diesen Sätzen → nil oder nicht isSure; 20 echte Screenshots, 0 falsche in „Sicher weg“. Inhaber: nein
- Lichtung-P2 Letztes Bild einer Serie kann gelöscht werden: Liste wird nur beim Start/Herunterziehen erneuert, kein PHPhotoLibraryChangeObserver. Löscht man das „bleibende“ Bild in der Fotos-App, schickt die App danach alle übrigen zum Löschen. Gleiches bei Duplikaten.
  Änderung: LibraryStore.swift: direkt vor dem Löschen prüfen, ob das bleibende Bild noch existiert, sonst abbrechen und neu durchsehen; Beobachter anmelden; Favoriten nie vorschlagen.
  Abnahme: Simulator: Serie aus 3, bestes extern löschen, zurück, „löschen“ → Abbruch mit Hinweis; Test: Favorit nie in proposal. Inhaber: nein
- Lichtung-P3 Mitteilung am 1. um 9:00 verspricht „Der letzte Monat in fünf Minuten“, der Durchgang zeigt am 1. aber nur Bilder von heute.
  Änderung: LibraryScanner:136-140 + PassView: Monat wählbar, in den ersten 7 Tagen Vormonat voreingestellt.
  Abnahme: Test mit now = 1.1.2027 → Bilder aus Dezember. Inhaber: nein
- Lichtung-P4 Alte Screenshots: nichts vorwählen; ungelesene kennzeichnen oder nachlesen (Grenze 400 stufenweise). Abnahme: 401. Screenshot nicht vorgewählt. Inhaber: nein
- Lichtung-P5 Vollbild/Zoom und Video abspielen (Antippen halten) in Serie, Duplikaten, Videos, Abgelaufen. Abnahme: Video > 100 MB vor dem Löschen abspielbar. Inhaber: nein
- Lichtung-P6 Große Mediathek: Grenze 5000 aufheben (blockweise) oder sagen „neueste 5000 angesehen“. Abnahme: 6000 Bilder → Hinweis oder alle. Inhaber: nein
- Lichtung-P7 Durchsicht kann hängen (unsicher, am Gerät mit „Speicher optimieren“ prüfen): cgImage wartet bei nur verkleinert vorhandenem Bild auf einen zweiten Rückruf (LibraryScanner:178-185), keine Zeitgrenze. Änderung: 10 s Grenze, verkleinertes Bild annehmen. Abnahme: Durchsicht endet immer. Inhaber: nein
- Lichtung-P8 deleteFailed bei echten Fehlern setzen (nicht bei Abbruch durch Nutzer); „150 davon löschen“ anbieten; Bild ohne belegten Grund „ähnlich“ statt „am schärfsten“. Inhaber: nein
