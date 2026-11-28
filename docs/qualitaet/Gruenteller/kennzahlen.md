# Kennzahlen Gruenteller

Stand: 2026-11-28 22:21 UTC. 10 von 18 gemessen, 5 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | 1 | 0 | Befund | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | 95 % (19 von 20) | ≥ 85 % | erfüllt | Anzahl siehe Wert |
| Erkennungsrate Testfotos | noch nicht gemessen | ≥ 85 % | offen |  |
| Wiederholbarkeit (gleiches Foto 5×) | noch nicht gemessen | 5 von 5 gleich, Streuung ≤ 10 % | offen |  |
| Ablehnung von Fehlfotos | noch nicht gemessen | ≥ 90 % | offen |  |
| Dauer je Auswertung (Mittel) | noch nicht gemessen | < 8 s | offen | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | noch nicht gemessen | ≤ 15 s | offen |  |
| Kosten je Auswertung | noch nicht gemessen | < 1 Cent | offen | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | 21.2 s | < 2 s | Befund | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | 0 | 0 | erfüllt |  |
| Kontrast-Verstöße | 101 | 0 (≥ 4,5 : 1) | Befund | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | 5 | 0 | Befund |  |
| Knöpfe ohne Vorlese-Beschriftung | 3 | 0 | Befund |  |
| App-Größe | 11.1 MB | < 30 MB | erfüllt | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 83 % (mit Wiederwert) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 2 % (mit Ketoblick) | < 15 % (vorläufig) | erfüllt |  |
