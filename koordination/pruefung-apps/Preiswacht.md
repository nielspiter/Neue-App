# Preiswacht (LimitBell) · claude/preisalarme-leitbild · ea3a19cb6 (letzter gebauter Stand -lauf b1ddb0f4f)
**Urteil:** Die Preisabfrage ist echt und braucht keinen Vertrag, aber der Preisalarm – der Kern der App – wird wegen eines Zeitfehlers fast nie zugestellt.
Datenquelle: das iPhone lädt die gespeicherte Shop-Seite selbst (PriceFetcher.swift:163) und liest Strukturdaten. Foto-Weg braucht den KI-Dienst. Pfade ab `Apps/Preiswacht/Sources/`.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Wunschpreis-Mitteilung | SOLL P3 | Schein | WatchService.swift:58 plant „jetzt + 2 s“; Kern Reminders.swift:66 streicht die Sekunden → Zeitpunkt liegt in der Vergangenheit. Kommt nur, wenn die Prüfung in Sek. 58/59 fällt (ca. 3 %); Preis gilt danach als gemeldet (:49), also keine Wiederholung |
| Nachkauf-Mitteilung bei Preissenkung | SOLL P6 | Schein | gleicher Weg |
| Preis aus Shop-Link | SOLL P1/P2 | halb | echt, aber nur erfundene HTML-Schnipsel getestet, kein echter Shop; Seiten ohne Strukturdaten oder mit Bot-Schutz → „kein Preis“/„blockiert“ |
| Richtige Variante | LEITBILD 4 | halb | nimmt billigstes Angebot bzw. erste Variante, nicht die des Links (PriceFetcher.swift:58-61,97): falsche Treffer möglich; „lieferbar“ wird nicht gelesen |
| Prüfung im Hintergrund (Plus) | SOLL P3 | halb | BGAppRefresh richtig angemeldet (PreiswachtApp.swift:35-53, project.yml:40); nacheinander mit 20 s je Seite, feste Reihenfolge ohne „älteste zuerst“; iOS bestimmt Zeitpunkt, nach Wegwischen der App gar nicht |
| Prüfung beim Öffnen | SOLL P3 | geht | RootView.swift:111-118 |
| Foto auslesen | SOLL P1 | halb | Code fertig; Dienst antwortet derzeit 423 „paused“ (Probelauf 50921348570, 21.12. 23:07 UTC: 49 von 49 Rezepten) |
| Mehrere Shops je Produkt | SOLL P2 | fehlt | Models.swift:29: ein `urlString` |
| Link aus Safari teilen | SOLL P1, VORSTELLUNG | fehlt | keine Teilen-Erweiterung in project.yml |
| Von Hand, Preis korrigieren, Messpunkt löschen | SOLL P1/P7 | geht | WatchDetailView.swift:160-181,382 |
| Preistreppe, Kennzahlen | SOLL P4 | geht | WatchDetailView.swift:303; Durchschnitt je Preisstufe, nicht je Zeit |
| Liste nach Abstand, Versand | SOLL P5 | geht | WatchListView.swift:18 |
| Frist-Erinnerung 2 Tage vorher | SOLL P6 | halb | erst beim nächsten Aktivwerden geplant (RootView.swift:117), nicht beim Speichern; gelöschte Käufe und „Alles löschen“ lassen Erinnerungen stehen (WatchService.swift:64) |
| Erstattungstext | SOLL P6 | geht | BoughtView.swift:87-121 |
| Nachkauf-Wache nur mit Plus | SOLL 8, Bezahlseite | halb | als Plus verkauft (Recipe.swift:64), im Code frei; Käufe zählen nicht zur Gratis-Grenze |
| Gratis-Umfang ehrlich | SOLL 8 | halb | 5 Fotos frei (`freeScans: 5`), Bezahlseite nennt nur 3 Wachen |

Tests: Regeln und Parser gut; Zustellung, Hintergrundlauf und echte Shops ungeprüft.

## Aufgaben
- **Preiswacht-P1** Alarm kommt nicht. Änderung: in `WatchService.notifyIfNeeded` sofort zustellen (`UNNotificationRequest` mit `trigger: nil`), `notifiedPrice` erst nach erfolgreichem Hinzufügen setzen. Zusätzlich Kern-Meldung: `scheduleOnce` braucht `.second`. Abnahme: Test mit eingehängtem Mitteilungsdienst; Simulator: Wunschpreis 100, Preis 90 eintragen → Mitteilung binnen 5 s, 5-mal nacheinander. Inhaber: nein
- **Preiswacht-P2** Prüfung an echten Shops. Änderung: 20 gespeicherte Seiten großer DE-Shops als Testdaten; je Shop „liest/blockiert/kein Preis“; Text „aus einem beliebigen Shop“ (`add.link.hint`, STORE.md) ehrlich fassen; bei Blockade Weg über eingebettete Webansicht prüfen. Abnahme: Tabelle 20 Shops, Preis = Seite. Inhaber: ja (Recht: Shop-AGB)
- **Preiswacht-P3** KI-Dienst pausiert. Änderung: DISABLED_APPS ist leer, der Dienst meldet damit laut Code leeres Guthaben beim Anbieter; aufladen, Probelauf neu. Abnahme: Rezept `preiswacht` OK. Inhaber: **ja** (Guthaben)
- **Preiswacht-P4** Falsche Variante: Angebot passend zu URL/SKU wählen, bei mehreren Preisen nachfragen; `availability` lesen, Alarm nur bei lieferbar. Abnahme: Test mit 2 Varianten + „OutOfStock“. Inhaber: nein
- **Preiswacht-P5** Hintergrund: nach `lastCheck` aufsteigend, 3 gleichzeitig, 8 s Grenze, nach jeder Seite speichern, Abbruch nicht als Netzfehler werten. Abnahme: Test mit 20 Wachen und Abbruch. Inhaber: nein
- **Preiswacht-P6** Fristen: `planDeadlines` beim Speichern/Löschen rufen, alle `preis.frist.*` erst entfernen. Abnahme: Kauf speichern → sofort geplant; Alles löschen → 0 offen. Inhaber: nein
- **Preiswacht-P7** Mehrere Links je Produkt und Teilen-Erweiterung. Abnahme: 2 Shops, günstigster oben; Safari → Teilen legt Wache an. Inhaber: nein
- **Preiswacht-P8** Bezahlseite an Code angleichen (Nachkauf-Wache frei oder sperren; 5 Fotos nennen). Abnahme: jede Zeile gegen Verhalten geprüft. Inhaber: ja (was gratis ist)
