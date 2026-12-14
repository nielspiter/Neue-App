# Übergabe Hausakte (Scanner & PDF, Projekt-id scanner)

Stand 14.12.2026 ca. 20:00 Wien · Konto 2 · Chat „1 App-Programmierung › Scanner & PDF“ · Zweig `claude/scanner-leitbild`

## Erledigt
- Leitbild CamScanner (Aufgaben 1, 2 über Store-Auszüge, 3 teilweise, 4, 7, 8) – `LEITBILD.md`.
- Soll mit eigener Nische gegen Apple 4.3 („Hausakte“: Ablage + Fristen + Notfallmappe, alles auf dem Gerät) – `SOLL.md` (Aufgabe 9).
- Video-Auftrag gestellt (Aufgabe 5).
- Aufbau-Variante (Aufgabe 10), Hürden in koordination/HUERDEN.md.
- Astra-Entwurfsauftrag eingereiht (frage-design-hausakte-entwurf-1, Lauf Konzept-Gegenlesen per Hand gestartet 14.12. ~20:10 Wien); Ergebnis erscheint in docs/qualitaet/gegenlesen/ auf cznay1.
- Eigene Entwürfe v1 fertig: Apps/Hausakte/entwuerfe/ (entwuerfe.json, auswahl.html, bewertung.md, bilder/, generator/*.py zum Neu-Erzeugen). Empfehlung Stil „Registratur“ (Graphit + Zinnober-Reiter, Hanken Grotesk / Big Shoulders Display / JetBrains Mono). Platz 1: Akte „Regal mit Fristenleiste“ 92, Scannen „Kamera mit Seitenstreifen“ 89, Ablegen „Laufzettel“ 94, Dokument „Deckblatt“ 90, Fristen „Senkrechter Zeitstrahl“ 90, Notfallmappe „Ankreuzen mit Inhaltsverzeichnis“ 88, Ich „Haushaltsblatt“ 87. Frage koordination/projektseite/fragen/scanner-entwuerfe.json (offen). Stilregister eingetragen.
- Offen aus den Entwürfen: zweiter Bewerter ohne Vorwissen + Graustufen-Gegenprobe (in bewertung.md „steht aus“).

## Nächste Schritte
1. (erledigt) Aufbau-Variante: classic · counter · rows · straightToScan · calm · stepper · serif.
2. Astra-Ergebnis frage-design-hausakte-entwurf-1 in docs/qualitaet/gegenlesen/ (cznay1) holen, HTML nach Apps/Hausakte/entwuerfe/astra/ rendern, gemeinsame Bewertung (Auftrag design-hausakte-abstimmung, bis 3 Runden), Platz 1 sofort bauen. (Ursprünglich: STILREGISTER lesen, 5 Grundstile (Registratur, …), je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm, ≥ 1 Grundstil)
   über qa/gegenlesen.py; Abstimmung bis 3 Runden; Platz 1 sofort bauen. Bildschirme: Akte (Start), Scannen, Ablegen, Dokument, Fristen, Notfallmappe, Ich, Bezahlseite.
3. Bau nach Paketlotse-/Verabredet-Muster (XcodeGen, Recipe, L10n + Sprachauswahl, 8 Sprachen), VisionKit-Dokumentkamera, Vision-Texterkennung, Proxy-Rezept `hausakte`.
4. Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 16.12.2026 | ja |
| Erste Testversion (TestFlight) | 21.12.2026 | ja |
| Rückmeldung eingearbeitet | 08.01.2027 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 25.01.2027 | ja |
| Veröffentlichung im App Store | 05.02.2027 | ja |
