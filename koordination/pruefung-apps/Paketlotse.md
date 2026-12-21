# Paketlotse (Pakuno) · claude/paket-leitbild · 194c2fd42
**Urteil:** Ehrliche Merkliste ohne Sendungsabfrage: Stand und Termin tippt der Nutzer selbst; mehrere Erinnerungen werden durch fehlendes Neuplanen nicht gestellt.
Datenquelle: keine. Kein Netzaufruf im Code; „Bei DHL ansehen“ öffnet nur die Webseite. Funktioniert ohne Schlüssel, aber eben nicht automatisch. Pfade ab `Apps/Paketlotse/Sources/`.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Automatischer Sendungsstand | SOLL P8, LEITBILD F4 | fehlt | keine Stelle schreibt `source: .carrier`; Datenblatt sagt offen „kommt später“ |
| Mitteilung bei Statuswechsel | LEITBILD F5 | fehlt | kein Hintergrundmodus, kein Push |
| Nummer einfügen/eintippen | SOLL P2 | geht | AddShipmentView.swift:45-57,131 |
| Etikett scannen | SOLL P2 | halb | übernimmt ohne Tippen jede 11-stellige Zahl als „GLS erkannt“, z. B. Telefon 0171 2345678 (AddShipmentView.swift:198-205, Carriers.swift:106); Kamera-Erlaubnis wird nie ausdrücklich erfragt |
| Dienst erkennen, bei Zweifel fragen | SOLL P3, Freigabetest | halb | Muster nachgerechnet: Hermes „H“+19 Ziffern und Amazon „DE“+10 Ziffern → nichts erkannt; 11/15/20 Ziffern gelten als sicher (Carriers.swift:101-112) |
| „Beim Paketdienst ansehen“ | SOLL P4 | halb | Adressen gebaut (Carriers.swift:29-64), aber nie gegen echte Seiten geprüft; Hermes-Weg `#nummer` unsicher; Test prüft nur, ob die Nummer im Text steht |
| Stand per Fingertipp + Verlauf | SOLL P4 | geht | ShipmentDetailView.swift:55-87 |
| „Heute erwartet“ | SOLL 1 | halb | überfällige Termine bleiben endlos unter „Heute“ (Models.swift:240) |
| Archiv, Wiederherstellen, Löschen | SOLL P5 | geht | ShipmentsView.swift:122-133 |
| Erinnerung Liefertag | SOLL P6 | halb | `expectedDate` fehlt in der Neuplanung (Views/RootView.swift:55): erst nach App-Neustart geplant |
| Erinnerung Abholfrist | SOLL P6 | halb | Frist wird überwacht; Code vor dem Stand eingetragen (`pickupCode`) und reines Umbenennen lösen keine Neuplanung aus |
| Erinnerung Rücksendefrist/Erstattung | SOLL P6, V1 | halb | erste Rücksendung: geplant wird vor dem Erlaubnis-Dialog → verworfen, danach kein `refresh` (ReturnsView.swift:219-222, PaketlotseApp.swift:65) |
| Rücksende-Wächter mit Summen | SOLL V1 | geht | Models.swift:186-218, Tests echt |
| Abholcode Vollbild | SOLL V2 | geht | PickupView.swift:83-132; DHL-App-Codes gehen nicht (SOLL-Nachtrag), Hinweis fehlt in der App |
| Bezahlseite ehrlich | SOLL P7 | halb | Erinnerungen und „keine Werbung“ stehen als Plus-Vorteil ohne Gratis-Haken (Recipe.swift:66-67), sind aber gratis (kein Zugangstest in `refresh`) |

Tests: Muster, Summen, Planer echt; Neuplanung, Erlaubnis und echte Webseiten ungeprüft.

## Aufgaben
- **Paketlotse-P1** Erinnerungen fehlen. Änderung: RootView `onChange` um `expectedDate`, `pickupCode`, `title`, `amount` ergänzen; nach `requestPermission()` in AddShipmentView:145 und ReturnsView:221 `ReminderPlanner.refresh` aufrufen. Abnahme: Neuinstallation, erste Rücksendung mit Frist in 10 Tagen, erlauben → 1 geplante Mitteilung `paket.ret.`; Liefertag eintragen → sofort `paket.exp.`. Inhaber: nein
- **Paketlotse-P2** Scanner übernimmt Telefonnummern. Änderung: automatisch nur Strichcode oder eindeutiger Buchstaben-/Präfix-Treffer; 11/15/20 Ziffern nie „sicher“, Nutzer tippt. Abnahme: Test „Tel. 0171 2345678“ → `isCertain` falsch. Inhaber: nein
- **Paketlotse-P3** Fehlende Nummernformate: Hermes H+19 Ziffern, Amazon DE+10, GLS 8-stellig als Rückfrage. Abnahme: Tests mit diesen Mustern plus je 1 echtes Etikett. Inhaber: nein (Etiketten hilfreich)
- **Paketlotse-P4** Webadressen je Dienst mit echter Nummer im Simulator öffnen, tote Wege ersetzen, sonst Startseite + Nummer in Zwischenablage. Abnahme: Bildschirmfoto je Dienst (12) mit eingetragener Nummer. Inhaber: echte Nummern hilfreich
- **Paketlotse-P5** Automatische Abfrage: Sammeldienst über Proxy, Ergebnis `record(source: .carrier)`, Push bei Wechsel. Abnahme: echte Nummer ändert Stand ohne Tippen, Mitteilung bei geschlossener App. Inhaber: **ja** (Vertrag/Schlüssel, Kosten)
- **Paketlotse-P6** Bezahlseite: Erinnerungen und Werbefreiheit mit freeValue „✓“ (Recipe.swift:66-67). Abnahme: Gratis-Spalte zeigt Haken. Inhaber: nein
- **Paketlotse-P7** Überfällige Termine als eigene Gruppe „Überfällig – Stand prüfen“ (Models.swift:240). Abnahme: Termin gestern zählt nicht als heute. Inhaber: nein
- **Paketlotse-P8** Kamera: vor `isAvailable` `AVCaptureDevice.requestAccess`; bei Ablehnung Weg in die Einstellungen statt „geht auf diesem Gerät nicht“. Gilt auch für Startbahn. Abnahme: frisches iPhone zeigt Dialog, dann Scanner. Inhaber: nein
