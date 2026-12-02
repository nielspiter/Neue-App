# Kennzahlen GainPlate

Stand: 2026-12-02 20:16 UTC. 10 von 18 gemessen, 4 unter der Schwelle.
Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.

| Kennzahl | Wert | Schwelle | Stand | Hinweis |
| --- | --- | --- | --- | --- |
| Sperrfehler im verdeckten Freigabesatz | 3 | 0 | Befund | ein einziger sperrt die Einreichung (Messlatte 3.0) |
| Richtige Fälle im Freigabesatz | 88 % (29 von 33) | ≥ 85 % | erfüllt | Anzahl siehe Wert |
| Erkennungsrate Testfotos | 100 % (16 von 16) | ≥ 85 % | erfüllt |  |
| Wiederholbarkeit (gleiches Foto 5×) | 5 von 5 gleich, Streuung 31 %, kcal 8 %, Eiweiß 6 % | 5 von 5 gleich, Streuung ≤ 10 % | Befund |  |
| Ablehnung von Fehlfotos | 100 % (4 von 4) | ≥ 90 % | erfüllt |  |
| Dauer je Auswertung (Mittel) | 12.2 s | < 8 s | Befund | gemessen ab CI-Server inkl. Netz |
| Dauer je Auswertung (längste) | 23.2 s | ≤ 15 s | Befund |  |
| Kosten je Auswertung | 0.43 Cent | < 1 Cent | erfüllt | aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py |
| Startzeit im Simulator | noch nicht gemessen | < 2 s | offen | enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s |
| Tipps vom Start bis Hauptbereich | noch nicht gemessen | ≤ 12 | offen | Konkurrenz-Wert noch offen; ohne Foto-Schritt |
| Zeit vom Öffnen bis Hauptbereich | noch nicht gemessen | < 90 s | offen | Roboter tippt schneller als Menschen |
| Abstürze im Rundgang | noch nicht gemessen | 0 | offen |  |
| Kontrast-Verstöße | noch nicht gemessen | 0 (≥ 4,5 : 1) | offen | „knapp verfehlt“ nicht mitgezählt |
| Abgeschnitten bei größter Schrift | noch nicht gemessen | 0 | offen |  |
| Knöpfe ohne Vorlese-Beschriftung | noch nicht gemessen | 0 | offen |  |
| App-Größe | noch nicht gemessen | < 30 MB | offen | Simulator-Debug-Bau, Trendwert |
| Bild-Ähnlichkeit zur ähnlichsten Schwester-App | 70 % (mit Pfotencheck) | < 90 % (vorläufig) | erfüllt | Grenzwert nach erster Messung festlegen |
| Gleiche Sätze wie die ähnlichste Schwester-App | 0 % (mit Ketoblick) | < 15 % (vorläufig) | erfüllt |  |
