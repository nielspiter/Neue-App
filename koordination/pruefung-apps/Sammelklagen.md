# Sammelklagen (Restitu) · claude/sammelklagen-leitbild · 2bc2f352
**Code liegt in `Apps/Restitu`** (15 Swift-Dateien, 2.432 Zeilen, 2 Testdateien); `Apps/Sammelklagen` enthält nur Papiere und Entwürfe.
**Urteil:** Fahrgastrechte rechnen echt; der Sammelklagen-Teil ist fehlerhaft: 7 echte Verfahren, aber bei mindestens 3 falsche Angaben, und „Anmeldung vorbereiten“ erzeugt einen sinnlosen Brief.
Pfade unten relativ zu Apps/Restitu. Quellenlage: vzbv.de/verbraucherzentrale.de sind hier gesperrt, Abgleich nur über Suchergebnisse (21.12.2026); vor Änderung im BfJ-Register nachsehen.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Bordkarte per Strichcode lesen | VORSTELLUNG | geht (Gerät ungeprüft) | CheckView.swift:296-336, Claims.swift:34; falscher Code öffnet Eingabe ohne Erklärung (:41-44) |
| Flug-Anspruch 250/400/600 € | SOLL 14 | geht | Rules.swift FlightRules; 52 Flughäfen, sonst km von Hand |
| Bahn, Fernbus | SOLL 14 | geht | Rules.swift RailRules/BusRules |
| Brief Flug/Bahn, teilen/kopieren | VORSTELLUNG | geht | Claims.swift:272, CaseDetailView.swift:142 (IBAN bleibt Platzhalter) |
| Klagen-Liste „laufend“, mit Stand | SOLL 5 | halb | Resources/verfahren.json: 7 Einträge, alle `verified:false`, asOf 17.12.2026 |
| Aktualisierung der Liste | SOLL 8 „wird geladen“ | fehlt | Claims.swift:211 liest nur die mitgelieferte Datei |
| Anmeldung vorbereiten, kopierfertige Registerfelder | SOLL 6.3 | Schein | ProceedingsView.swift:131 legt nur leere Akte an; Brief s. P1 |
| Frist je Verfahren | SOLL 5 | halb | fester Satz „3 Wochen nach …“ (proc.deadline.rule), kein Datum |
| Fristen-Erinnerung | VORSTELLUNG | halb | Schalter steht auf an, Erlaubnis wird nur beim Aus-/Einschalten erfragt: ProfileView.swift:38; RestituApp.swift ReminderPlanner bricht sonst still ab |
| Fristfaden, Geld ist da, Treppe | VORSTELLUNG | geht | Models.swift, DeadlinesView, FilesView |
| Bei Überfälligkeit „Geld ist da“/„abgelehnt“ in der Akte | – | halb | CaseDetailView.swift:74-90: Knöpfe fehlen bei overdue (nur auf Start für die oberste Akte) |
| Schlichtung | VORSTELLUNG | halb | nur Link auf Startseite, Stand von Hand |
| Foto-Prüfung Beleg gegen Klagen | SOLL 6.1 | fehlt | kein KI-Rezept, kein Abgleich |
| Beleg-Mappe als PDF | SOLL 6.2 | fehlt | – |
| Flugdaten automatisch aus Flugnummer | SOLL P11 | fehlt | Verspätung von Hand |
| 8 Sprachen | SOLL 15 | halb | Klagentexte nur Deutsch (verfahren.json) |

Zählung: geht 5 · halb 6 · Schein 1 · fehlt 4

**Klagen-Abgleich**
| Eintrag | App sagt | Fund |
|---|---|---|
| Vodafone | Anmeldung `closed` (Knopf weg) | laut vzbv/VZ NRW weiter möglich (über 121.000 bis Nov. 2026); Az. I-12 VKl 1/23. Widerspruch: ein test.de-Text nennt 23.3.2026 |
| HanseWerk | OLG Hamburg, Abhilfeklage | Schleswig-Holsteinisches OLG, 5 VKl 1/23, seit April 2025 Musterfeststellungsklage |
| Debeka | Stand `unknown` | Register seit 29.1.2026 offen |
| Avacon | ohne Gericht/Az. | OLG Celle 13 VKl 1/25, offen seit 9.1.2026 |
| 1&1 | „bald“ | stimmt (voraussichtlich Frühjahr 2027) |
| Meta | Musterfeststellung, OLG Hamburg, offen | Art und Gericht stimmen, Az. 11 VKl 1/24 fehlt; ob noch offen: unsicher |
| Neubrandenburg | offen | nicht geprüft |

Tests: Rechnen gut geprüft (RulesTests). Der Katalog-Test prüft nur, dass Felder da sind (RestituTests.swift:171), nicht ihre Richtigkeit. Kein Test für den Brief bei `.proceeding`.

## Aufgaben
- **Sammelklagen-P1** Bei einer Klage zeigt „Angaben für die Anmeldung“ einen Brief: „ich möchte mich zum Verfahren gegen X anmelden … Bitte zahlen Sie bis … Konto: [IBAN]“ (Claims.swift:288-294 hängt Zahlfrist und Konto immer an). „Als gesendet“ startet dann „X hat noch 30 Tage, um auf Ihre Forderung über 0 € zu antworten“. Eine Anmeldung geht nur über das Register. Änderung: eigener Bildschirm für `.proceeding` mit Registerfeldern zum Kopieren und Registerlink, Stand „angemeldet“ ohne Zahlfrist (Claims, CaseDetailView, Models). Abnahme: Test, dass kein `.proceeding`-Text „zahlen“/„Konto“ enthält und `activeDeadline` nil ist. Inhaber: nein
- **Sammelklagen-P2** verfahren.json nach der Tabelle oben am BfJ-Register berichtigen, Az. ergänzen, `verified` setzen. Abnahme: jeder Eintrag mit Registerlink und Prüfdatum, Vodafone nur `closed`, wenn das Register es sagt. Inhaber: nein (Netzfreigabe nötig)
- **Sammelklagen-P3** Mitteilungs-Erlaubnis beim ersten „Als gesendet“ erfragen; bei Ablehnung Hinweis. Abnahme: frische App, Brief senden, iOS-Abfrage erscheint, geplante Mitteilung vorhanden. Inhaber: nein
- **Sammelklagen-P4** Liste aus dem Netz nachladen (Datei ohne Nutzerdaten), Stand älter als 30 Tage deutlich zeigen. Abnahme: geänderte Datei erscheint ohne App-Update, offline gilt die mitgelieferte. Inhaber: nein
- **Sammelklagen-P5** In überfälligen Akten auch „Geld ist da“ und „abgelehnt“ zeigen. Abnahme: Akte mit abgelaufener Frist abschließbar. Inhaber: nein
- **Sammelklagen-P6** Vorstellung „7 laufende Verbandsklagen … Stand der Anmeldung“ erst nach P2 behaupten; Klagentexte übersetzen. Inhaber: nein
- **Sammelklagen-P7** Rechtsprüfung Briefe/RDG, App-Eintrag bei Apple. Inhaber: ja
