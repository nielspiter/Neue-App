# Übergabe Lichtprobe (Foto-/Video-Bearbeitung, Projekt-id fotobearbeitung)

Stand 14.12.2026 ca. 17:15 Wien · Konto 2 · Chat „1 App-Programmierung › Foto-/Video-Bearbeitung“ · Zweig `claude/fotobearbeitung-leitbild` (von hebc7k).

## Erledigt
- Leitbild CapCut (LEITBILD.md), Soll mit Nische und „Kein KI-Look“ (SOLL.md), APP.md.
- Entwürfe Runde 1: 5 Grundstile, 5 Bildschirme × 5 Varianten (entwuerfe/auswahl.html, frage.json, bilder/, Generator werkzeug/bauen.py).
- Zweitbewertung blind, Platz 1 je Bildschirm = Variante 2 (entwuerfe/bewertung.md), Verbesserungen eingearbeitet.
- cznay1: Projektseite-Datei, Entwurfs-Frage (erledigt, vorab freigegeben), Entscheidungen, Hürden, Stilregister, Video-Auftrag, Astra-Entwurfs-Auftrag in anfrage.txt.

- Bau begonnen: `Sources/Befund.swift` (Messung mit Vision/Core Image, feste Befund-Regeln, Korrektur-Vorschlag, Probestreifen 5 Stufen, Anwenden per CIFilter)
  und `Tests/BefundTests.swift` (8 Tests der Regeln). Noch nicht kompiliert (kein Mac; erst mit project.yml im Prüflauf). Schwelle Unschärfe (0,035) ist Annahme, mit Beispielfotos eichen.

## Nächste Schritte (in dieser Reihenfolge)
1. Astra-Ergebnis abholen (docs/qualitaet/gegenlesen/frage-design-lichtprobe-entwurf-1*.md auf cznay1), HTML rendern nach entwuerfe/astra/, gemeinsame Bewertung bis 3 Runden, abstimmung.md.
2. Bau weiter (Vorlage: Apps/SchlafTagebuch auf claude/schlaf-leitbild – project.yml, Config/Base.xcconfig, L10n.swift mit AppSprache, Recipe.swift, App-Einstieg mit CoreRoot, ProfileScreen mit Sprache): Apps/Lichtprobe nach docs/NEUE_APP_HINZUFUEGEN.md (XcodeGen, Recipe.swift, T()), Theme „Farmischkopf“ zentral; Bildschirme Start, Befund, Probestreifen, Serie, Archiv, Profil (Sprache), Bezahlseite.
   Befund auf dem Gerät: Vision (VNDetectHorizonRequest, Gesichter), Core Image (Histogramm/Belichtung, Weißabgleich, Laplace-Schärfe). Kein Proxy-Rezept nötig.
3. 8 Sprachen, check_strings, Wächter; ein Prüflauf, TestFlight.

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Platz 1 (Runde 1) | 14.12.2026 (erledigt) |
| Astra-Abstimmung | 16.12.2026 |
| Erste Testversion (TestFlight) | 21.12.2026 |
| Alle 8 Sprachen + Rückmeldung eingearbeitet | 08.01.2027 |
| Einreichen bei Apple (nach Ja des Inhabers) | 20.01.2027 |
| Veröffentlichung im App Store | 27.01.2027 |
