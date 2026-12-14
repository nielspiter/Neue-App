# Übergabe Schaltpult (TV-Fernbedienung, Projekt-id fernbedienung)

Stand 14.12.2026 ca. 20:00 Wien · Konto 2 · Chat „1 App-Programmierung › TV-Fernbedienung“ · Zweig `claude/fernbedienung-leitbild`
Wecker „Wecker › TV-Fernbedienung (stündlich)“ legt die Steuerung an; keinen eigenen anlegen.

## Erledigt
- Leitbild Smart Fernbedienung Universal (Rangliste US-Führer, DE 5.600 Bewertungen Ø 4,05), Abgleich TV Remote - Universal Control – `LEITBILD.md`
  (Aufgaben 1, 3, 4, 7, 8; 2 nur über Suchauszüge, App Store aus der Umgebung gesperrt).
- Soll-Konzept mit eigener Nische gegen Apple 4.3 – `SOLL.md` (Aufgabe 9). Name „Schaltpult“ ist Arbeitsname (Annahme A1).
- Video-Auftrag gestellt (Aufgabe 5), ohne Links (Websuche fand keine echten Videolinks).

## Technische Annahmen für den Bau
- Protokolle: Samsung WebSocket wss://<ip>:8002/api/v2/channels/samsung.remote.control (Token nach „Zulassen“); LG webOS SSAP wss://<ip>:3001 (client-key);
  Roku ECP http://<ip>:8060/keypress/<Taste> (ohne Kopplung); Google/Android TV Remote-Protokoll v2 (TLS, Port 6466/6467, PIN); Sony IRCC-IP (PSK);
  Philips JointSpace (Port 1926). Apple TV ausgenommen (eigene Apple-Fernbedienung).
- Suche ohne Multicast-Berechtigung: NWBrowser für Bonjour-Dienste (_googlecast._tcp, _androidtvremote2._tcp, _airplay._tcp als Hinweis) + Unicast-Abfrage
  der bekannten Ports im eigenen /24-Netz + IP von Hand. Info.plist: NSLocalNetworkUsageDescription, NSBonjourServices.
- Ohne echten Fernseher in der CI: Beispiel-Fernseher auf dem Gerät (Simulator-Modus), damit alle Abläufe testbar sind (Annahme A2).

## Nächste Schritte (in dieser Reihenfolge)
1. Aufbau-Variante festlegen (docs/VARIANTEN.md) – Aufgabe 10.
2. Entwürfe: Stilregister lesen; 5 eigene Grundstile; je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm, ≥ 1 Grundstil)
   über qa/gegenlesen.py (Zeile in docs/qualitaet/gegenlesen/anfrage.txt); Abstimmung bis 3 Runden; Platz 1 sofort bauen.
   Bildschirme: Pult (Start), Großtasten-Tafel, Geräte/Verbinden, Typenschild-Foto + Ergebnis, Verbindungs-Prüfung, Tastatur/Touchpad, Bezahlseite.
3. Bau: App-Ordner nach Paketlotse-/Restlos-Muster (XcodeGen, Recipe, L10n mit Sprachauswahl, 8 Sprachen), Netzwerk-Schicht je Marke,
   Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen), `Schaltpult` in die eigene aktive_apps-Liste (Fundwert-Lehre).
4. Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 17.12.2026 | ja |
| Erste Testversion (TestFlight, Beispiel-Fernseher + Roku/Samsung/LG) | 22.12.2026 | ja |
| Alle 6 Marken im Test am echten Fernseher (Inhaber, Rückmeldung) | 10.01.2027 | ja |
| Einreichen bei Apple (nach Hürden H1–H5 und Ja) | 25.01.2027 | ja |
| Veröffentlichung im App Store | 08.02.2027 | ja |
