# Schaltpult (Zapuno) · claude/fernbedienung-leitbild · 87dd53415
**Urteil:** Steuert über echte Protokolle echter Marken (kein Attrappen-Netz), aber nie an einem Fernseher geprüft; Philips-Neugeräte, Einschalten, Geräte-Erkennung und LG haben im Code erkennbare Fehler.
Nur Quelltext gelesen. Pfade relativ zu Apps/Schaltpult/Sources/.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Roku (ECP 8060): Tasten, Text, Apps | P3, P5, P6 | geht im Code | TV/Clients.swift:80-143 |
| Google TV (Protokoll v2, 6466/6467, Code) | P3 | geht im Code | TV/AndroidTV.swift; Tests vergleichen Bytes |
| Sony Bravia (IRCC + Schlüssel) | P3 | geht im Code | Clients.swift:312-347; Text geht nicht (:345) |
| Samsung (WSS 8002 + Token) | P3 | halb | Clients.swift:147-205; Wartezeit siehe P2 |
| LG webOS (SSAP 3001 + Zeiger-Kanal) | P3 | halb | Clients.swift:209-308; siehe P2, P5 |
| Philips | P3, UEBERGABE nennt Port 1926 | halb | Clients.swift:351-373 nur Port 1925 /6/; 401 wird verschluckt |
| Einschalten | P4 „Ein/Aus“, Tafel „Ein / Aus“ | Schein (LG), sonst nur solange der TV im Bereitschaftsnetz ist | Clients.swift:237 nur turnOff; kein Wake-on-LAN im Code; guide.lg.2 / guide.philips.2 lassen „per App/WLAN einschalten“ aktivieren |
| Suche im WLAN | P11 | halb | Discovery.swift:85-138; Bonjour-Dienste nur in project.yml, kein NWBrowser |
| IP von Hand | P11 | geht | DevicesView.swift:165 |
| Kopplung / 1-Tipp-Wechsel | P2, P9 | geht im Code | Store.swift:102; PultView.swift:62 |
| Tastatur | P5 | halb | Sony/Philips: „Gesendet“ obwohl nie gesendet (KeyboardView.swift send() setzt sent = true sofort) |
| Touchpad (Wischen = Pfeil) | P5 | geht | KeyboardView.swift pad |
| App-Starter | P6 (Roku/LG/Samsung) | halb | AppsView.swift: nur Roku + Google TV; Fehler verschluckt (`try?`) |
| Verbindungs-Prüfung | V2 | halb | Store.swift:122-140: „Zugriff erlaubt“ = Schlüssel vorhanden; „abgelehnt“ kann nie erscheinen; Philips immer grün |
| Typenschild-Foto → Modell + Anleitung | P7, V1 | geht im Code | LabelScanView.swift; proxy/src/recipes/schaltpult.ts; Anleitung je Marke, nicht „für genau dieses Modell“ |
| Großtasten-Tafel mit Sperre | V3 | geht | TafelView.swift; Sperre schützt nur das Ändern der Sender |
| Lautstärke-Rad | V4 | geht | PultView.swift:232-287; zählt auch bei Fehler weiter |
| Bezahlseite „Voll gibt dazu: Tafel, Tastatur“ | P8 | Schein | hasAccess nur in DevicesView.swift:173 geprüft → Tafel/Tastatur sind schon gratis |
| Beispiel-Fernseher | Annahme A2 | als Beispiel gekennzeichnet | PultView.swift:192 feste 12 ms |

**Zählung (ohne Beispiel-Fernseher):** geht 9 (nur im Code belegt) · halb 7 · Schein 2 · fehlt 0

**Tests:** prüfen Tastentabellen, Nachrichten-Bytes, Auswertung der Prüfung. Kein Test spricht mit einem (auch nachgebauten) Fernseher; connect/send/openPointer/confirm ungetestet.

## Aufgaben
**Schaltpult-P1 Router, Drucker, NAS werden „Sony Bravia“** · Problem: confirm(.sony) nimmt jede HTTP-Antwort (`statusCode > 0`, Discovery.swift:130), auch 404. Jedes Gerät mit offenem Port 80 landet in der Liste. LG gilt schon bei offenem Port 3000 (:122). · Änderung: Sony: POST /sony/system getInterfaceInformation, nur bei JSON mit productName/„BRAVIA“; LG: WebSocket-Antwort prüfen; Philips: JSON-Feld verlangen. · Abnahme: Test mit nachgebautem HTTP-Server (404) → nil; Suche zu Hause ohne Sony zeigt keinen. · nein

**Schaltpult-P2 Nur 4 s Zeit zum „Zulassen“ und Abbruch bei Ruhe (Samsung, LG)** · Problem: LocalTrust.session hat timeoutIntervalForRequest = 4 (Clients.swift:63), dieselbe Sitzung trägt die WebSockets; Kommentar verspricht 30 s. Nach Abbruch geht die erste Taste mit Fehler verloren (:201). **Wirkung unsicher, sehr wahrscheinlich.** · Änderung: eigene WebSocket-Sitzung mit langer Frist; in Samsung.write und LG.send einmal neu verbinden und wiederholen. · Abnahme: Test gegen lokalen WebSocket-Server, der erst nach 10 s antwortet bzw. nach 60 s Ruhe trennt → Kopplung und Taste klappen. · nein

**Schaltpult-P3 Neuere Philips: verbunden, aber keine Taste wirkt** · Problem: ab ca. 2016 verlangt JointSpace Port 1926 mit PIN; App koppelt nie (pairing .none, DevicesView.swift:192), send ignoriert den Status (Clients.swift:368). Philips mit Google TV werden zuerst als Philips erkannt (probes, Discovery.swift:54). · Änderung: Status prüfen (401 → needsPairing); bei Port 6466 offen Google TV vorziehen; sonst 1926-Kopplung bauen oder „geht nicht“ sagen. · Abnahme: Nachbau-Server antwortet 401 → Fehlerleiste statt Stille. · nein

**Schaltpult-P4 Einschalten versprochen, bei LG unmöglich** · Änderung: Wake-on-LAN beim Koppeln vorbereiten (MAC speichern, Paket senden; Rundruf braucht Multicast-Berechtigung) oder Tafel-Taste „Aus“ nennen, guide.lg.2/guide.philips.2 streichen und bei ausgeschaltetem TV sagen, dass Einschalten nicht geht. · Abnahme: LG aus → Taste schaltet ein oder klarer Satz. · ja, nur für Weg 1 (Apple-Antrag)

**Schaltpult-P5 LG: Pfeile scheitern nach 5 Lautstärke-Tipps; Ablehnungen bleiben unsichtbar** · Problem: request() liest nie Antworten (Clients.swift:280); openPointer liest höchstens 5 Nachrichten (:289), alte Antworten verstopfen → „unerwartet geantwortet“. Befehlsfehler (401/404) sieht niemand. Zusätzlich leere Signatur im signierten Manifest (:228): ob LG die Rechte für Tasten/Text gibt, ist unsicher. · Änderung: Dauer-Empfang mit Zuordnung über id; Fehlerantwort → TVError. · Abnahme: Nachbau-Server: 6× lauter, dann Pfeil → Pfeil kommt an. · nein

**Schaltpult-P6 Beispiel-Fernseher verbraucht den Gratis-Platz** · Problem: „Ohne Fernseher ausprobieren“ zählt mit (DevicesView.swift:172-176) → der echte Fernseher führt zur Bezahlseite. · Änderung: Demo aus der Zählung nehmen. · Abnahme: Demo anlegen, dann echten hinzufügen → keine Bezahlseite. · nein

**Schaltpult-P7 Bezahlseite verkauft Gratisfunktionen; „Gesendet“ ohne Senden** · Änderung: Tafel/Tastatur sperren oder aus Recipe.paywall nehmen; store.type gibt Ergebnis zurück, KeyboardView zeigt „Gesendet“ nur bei Erfolg, bei Sony/Philips Feld aus. · Abnahme: Text je Marke stimmt mit Verhalten überein. · ja (welche Funktion kostet)

**Schaltpult-P8 Test an echten Geräten** · mindestens Samsung, LG, Google TV; je: suchen, koppeln, 20 Tasten, 5 Min. Ruhe, Taste. Bis dahin die Marke im Store nicht nennen. · Inhaber: **ja**
