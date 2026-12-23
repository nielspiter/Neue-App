# Heimtunnel (Homevia) – Ergebnis Runde 4
- Zweig `claude/vpn-leitbild`, Commit `fa0214784` (Kern unverändert)
- Bau und Tests: Lauf 51300324200 grün, 93 Tests, 0 Fehler, auf genau diesem Stand
- Fotos: volle Serie Lauf 51267430350 (Stand `c083bd908`), danach nur 2, 4b, 7, 9b, 11c neu, Lauf 51300495719 (letzter Stand). Alle angesehen, keine leeren Fotos. Zweig `claude/pruef-heimtunnel`
- `scripts/screenshots.sh` von hebc7k (73469fc0a) übernommen

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| T1 Mitteilung trotz Ausschalten | umgesetzt | `TunnelController.pauseAbgleichen`, von Laden, Übernehmen und Entfernen genutzt. Test `testAusschaltenInDerPauseLoeschtIhrEnde` | Der Test prüft das gelöschte Pausenende; die iOS-Mitteilung wird in derselben Funktion gelöscht, aber nicht am Gerät geprüft |
| T2 VoiceOver widerspricht dem Punkt | umgesetzt | `StartAnsicht.pruefVorlesen`, abgeleitet aus dem Punkt. Test `testVorlesenPasstZumPunkt` | VoiceOver nicht angehört |
| T3 Test zu M1 prüft nur Teile | umgesetzt | Schreibstelle austauschbar (`RegelSchreiber`). Test `testAusschaltenSchreibtNullRegeln`: Zuhause A, 0 Regeln, obwohl B gewählt ist; auch der Fall ohne Plus | iOS selbst nur am Gerät |
| D1 Tunnel fest und groß | umgesetzt | Bilder 1, 1b, 1c, 1d, 1e, 8, 8b: gleiche Stelle, von Rand zu Rand, iPhone und Haus in einer Linienart; höchstens rund 80 pt leer unter der letzten Zeile | Abweichung unten |
| D2 Fehlerfall | umgesetzt | Bilder 1d, 8d, 10f: abgebrochene Röhre, rotes Kreuz, gestricheltes Haus, „Zuhause antwortet nicht“, „Nochmal versuchen“, „Zugang prüfen“. Test `testFehlerfallIstKeinStart` | Andere Fehler: Titel „Kein Tunnel“ und der passende Satz, nicht fotografiert |
| D3 Größte Schrift | umgesetzt | Bilder 10, 10b, 10c, 10e, 10f: Name ganz, kein loses „›“, Preis unter dem Titel, „Du bist geschützt“ ganz | Beim Öffnen läuft langer Text weiter unter den Knopf, ist aber rollbar. Der Gratis-Umfang steht auf 10c erst nach dem Rollen |
| D4 Angeschnittenes | umgesetzt | Bilder 2, 4b, 4e, 7, 9b, 11c: jede Zeile vollständig | iOS-Vorschau nicht verkleinert, sie passt jetzt ganz |
| D5 Farbe sagt dasselbe | umgesetzt | Menümarke ist ein dunkler Strich; Grün nur bei stehendem Tunnel oder als Haken. Test `testGruenNurMitTunnel` über alle Zustände | Im Tagebuch steht Grün für vergangene Zeit mit Tunnel |
| D6 Zuhause und Tagebuch | umgesetzt | Bilder 3, 5, 6, 8c: gleicher Titel an gleicher Stelle, ein Knopf, normale Ziffern, Tagesleiste als kleine Röhre | Verbindungen unter etwa 50 Minuten werden als Punkt gezeigt, damit sie sichtbar bleiben |

**Bewusste Abweichung bei D1/D2:** Der Bericht wollte schon beim Verbinden und im Fehlerfall Grün. Das hätte Schutz gezeigt, der nicht steht. Beim Aufbau wächst die Wand jetzt in Grafit, der Riss bleibt offen. Grün und das Zuklappen (0,9 s, kurzes Vibrieren) kommen erst, wenn iOS „verbunden“ meldet; reißt der Tunnel ab, ist das Grün sofort weg.
**Zusätzlich:** „Nur Heimnetz“ zeigt neben der schmalen Röhre den offenen Weg des Internets. Die Röhre auf der Bezahlseite heißt am Bild „Beispiel: Café“.
**Nicht angesehen oder geprüft:** Bewegung, Vibrieren, „Bewegung reduzieren“, „Nur Heimnetz“ und die Pause als Bild, kleine iPhones, die Sprachen fr, es, it, pt, nl als Bild; kein Gerät, kein Router.
**Offen beim Inhaber:** P1 echter Router (FRITZ!Box), P6 andere VPN-App, Auto-Schutz ausschalten am iPhone.
