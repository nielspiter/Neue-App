# Übergabe Zeilenweise (Übersetzer, Projekt-id uebersetzer)

Stand 14.12.2026 ca. 21:00 Wien · Konto 2 · Chat „1 App-Programmierung › Übersetzer“ · Zweig `claude/uebersetzer-leitbild` (von hebc7k)

## Erledigt
- Leitbild iTranslate + Nischen-Abgleich Transkribus – `LEITBILD.md` (Aufgaben 1–4, 7, 8; App-Store-Seite nur über Suchauszüge).
- Nische „alte Handschrift lesen und übersetzen“ gewählt (Annahme A1, gegen Apple 4.3; Briefklar = Behördenbriefe und Menüwahl = Speisekarten sind schon belegt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9). Name „Zeilenweise“ ist Arbeitsname (A2).
- Aufbau-Variante in `APP.md` (Aufgabe 10; Eintrag in docs/VARIANTEN.md bei der Steuerung beantragt).
- Proxy-Rezept `proxy/src/recipes/zeilenweise.ts` + `proxy/test/zeilenweise.test.ts` (npm test 94/94 grün).
- Eigene Entwürfe: `entwuerfe/auswahl.html`, `bewertung.md`, `bilder/1-1.jpg … 7-5.jpg` (x-1 = Marktführer, x-2 = Empfehlung), 5 Grundstile,
  Empfehlung „Lichttisch“ (Zinnober #D9401B auf #E3E7E9, Alegreya Sans / Alegreya Sans SC, Sometype Mono für Zahlen).
  Entwurfs-Frage `koordination/projektseite/fragen/uebersetzer-entwuerfe.json` (cznay1), Stilregister ergänzt.
  Erzeuger-Skripte nur im Scratchpad (nicht dauerhaft): bei Änderungen HTML direkt in der JSON/auswahl.html bearbeiten.
- Astra-Entwurfsauftrag: `docs/qualitaet/gegenlesen/eingabe/design-zeilenweise-entwurf-auftrag.md`, Zeile `frage-design-zeilenweise-entwurf-1`
  in anfrage.txt (cznay1). Ergebnis erscheint als `docs/qualitaet/gegenlesen/frage-design-zeilenweise-entwurf-1*.md`.
- Blinde Zweitbewertung durch Claude-Unter-Agent: siehe `entwuerfe/abstimmung.md` (sobald da).

## Nächste Schritte
1. Astra-Ergebnis lesen, Astras HTML zu Bildern rendern (entwuerfe/astra/), alle Entwürfe gemeinsam bewerten, bis 3 Runden → Platz 1 (vorab freigegeben).
2. (erledigt bis auf Astra) Entwürfe: STILREGISTER lesen; 5 eigene Grundstile (kein Sepia/Creme-Klischee); Bildschirme: Lesen (Start/Mappe-Übersicht), Fotografieren,
   Ergebnis zeilenweise, Wort-Detail, Wörterbuch, Ich/Sprache, Bezahlseite; je Bildschirm Marktführer-Nachzeichnung + 4 eigene;
   Astra-Entwürfe + Abstimmung (qa/gegenlesen.py, Workflow „Konzept-Gegenlesen“ – Zeile in docs/qualitaet/gegenlesen/anfrage.txt); Platz 1 bauen.
3. Bau mit Platz 1 sofort beginnen (Stil Lichttisch, Empfehlungen x-2), nicht auf Astra warten: `cp -R Apps/Restlos Apps/Zeilenweise/…`-Muster
   nach docs/NEUE_APP_HINZUFUEGEN.md (Restlos als Vorlage, `.premium` + `.textRole`), appID `zeilenweise`, Models.swift passend zum Proxy-Schema
   (lines[].top/bottom für den Zeilen-Streifen), Views: Lesen, Ergebnis zeilenweise, Wort-Detail, Mappe, Wörterbuch (lokale JSON-Liste), Ich mit
   Sprachauswahl (L10n.swift, 8 Sprachen), Demo-JSON (Feldpost 1916). Theme zentral, damit Grundstil/Varianten austauschbar bleiben.
4. Erkennungs-Probe mit gemeinfreien Kurrent-/Latein-Seiten (H3), Kosten je Seite messen (H4).
5. check_strings, Prüflauf (CI), TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 17.12.2026 | ja |
| Erkennungs-Probe Kurrent/Latein | 18.12.2026 | ja |
| Erste Testversion (TestFlight) | 22.12.2026 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 15.01.2027 | ja |
| Veröffentlichung im App Store | 25.01.2027 | ja |
