# Übergabe Lichtprobe (Foto-/Video-Bearbeitung, Projekt-id fotobearbeitung)

Stand 14.12.2026 ca. 23:15 Wien · Konto 2 · Chat „1 App-Programmierung › Foto-/Video-Bearbeitung (Teil 2)“ · Zweig `claude/fotobearbeitung-leitbild` (von hebc7k).

## Erledigt
- Leitbild CapCut (LEITBILD.md), Soll mit Nische und „Kein KI-Look“ (SOLL.md), APP.md.
- Entwürfe Runde 1: 5 Grundstile, 5 Bildschirme × 5 Varianten (entwuerfe/auswahl.html, frage.json, bilder/, Generator werkzeug/bauen.py).
- Zweitbewertung blind, Platz 1 je Bildschirm = Variante 2 (entwuerfe/bewertung.md), Verbesserungen eingearbeitet.
- cznay1: Projektseite-Datei, Entwurfs-Frage (erledigt, vorab freigegeben), Entscheidungen, Hürden, Stilregister, Video-Auftrag, Astra-Entwurfs-Auftrag in anfrage.txt.

- Bau begonnen: `Sources/Befund.swift` (Messung mit Vision/Core Image, feste Befund-Regeln, Korrektur-Vorschlag, Probestreifen 5 Stufen, Anwenden per CIFilter)
  und `Tests/BefundTests.swift` (8 Tests der Regeln). Noch nicht kompiliert (kein Mac; erst mit project.yml im Prüflauf). Schwelle Unschärfe (0,035) ist Annahme, mit Beispielfotos eichen.

- Teil 2 (14.12. abends): App gebaut – project.yml, Config, Recipe.swift (Kern-Varianten quiet/straightToScan/comparison), LichtprobeApp.swift (CoreRoot),
  Farbmischkopf.swift (alle Stilwerte zentral), Werkstatt.swift (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell Abzug, Beispielbild),
  Views: Licht (Befund-Zettel), Probestreifen, Serie (Filmstreifen bis 50, nur Voll), Archiv, Profil (Sprache). 128 Texte in 8 Sprachen, check_strings grün.
  Tests: BefundTests + WerkstattTests. `scripts/aktive_apps.txt` auf diesem Zweig um Lichtprobe ergänzt (sonst baut die CI die App nicht!).
- Prüflauf: GRÜN – CI-Lauf 49345355539 (Commit f9ff45e7, 2. Versuch), 13 Tests ohne Fehler. Vorher: Filtername straighten() berichtigt.
- TestFlight: Lauf 49398806171 scheiterte („Error Downloading App Information“): App-Eintrag bei Apple fehlt. Frage an den Inhaber koordination/projektseite/fragen/fotobearbeitung-appstore-eintrag.json + Hürde. apple-setup.yml auf diesem Zweig gestartet (legt die App-ID an). Sobald Antwort „Erledigt“: testflight.yml mit app=Lichtprobe erneut starten (gh api …/workflows/testflight.yml/dispatches, ref=claude/fotobearbeitung-leitbild).
- NAME GEWECHSELT: App heißt jetzt **Gradino** (marke/ENTSCHEIDUNG.md, Einigung Claude + Astra Runde 1), Symbol Stufen-G. Ordner/Bundle-ID bleiben „lichtprobe“. Früher: „Lichtprobe“ fiel nach SOLL.md 19:50 durch. Claude-Liste: marke/namen-claude.md (Platz 1 Aplomb). Astra-Auftrag frage-name-lichtprobe-1 in anfrage.txt (cznay1).
- Astra: OpenAI-Guthaben leer (HUERDEN.md „alle Apps (Astra)“) – Entwurfs- und Namensläufe brechen ab. Nach Aufladen: gegenlesen.yml per workflow_dispatch auf cznay1 starten.

## Nächste Schritte (in dieser Reihenfolge)
1. TestFlight erneut, sobald der App-Eintrag da ist (koordination/projektseite/antworten/ prüfen). Höchstens 1 Upload je Tag.
2. Eigene Bezahlseite „Preiszettel“ (Platz 1, entwuerfe/bilder/5-2.jpg) statt Kern-Bezahlseite; Schriften Sometype Mono + Hanken Grotesk mit OFL-Lizenz einbinden.
3. (erledigt 14.12.: Gradino) – offen nur: formale Marken-/App-Store-/Domain-Prüfung. Alt: sobald Astra wieder läuft, Ergebnis frage-name-lichtprobe-1 abholen, blind gemeinsam bewerten (bis 3 Runden), Marken-/App-Store-/Domain-Prüfung,
   dann Name zentral tauschen (AppRecipe.displayName, project.yml CFBundleDisplayName, InfoPlist.strings, Texte mit „Lichtprobe“), Symbol (icon_motif.py) neu.
   Bis dahin ersatzweise Blindbewertung durch einen Claude-Unter-Agenten möglich (als Annahme in entscheidungen/fotobearbeitung.md).
4. Astra-Entwürfe (frage-design-lichtprobe-entwurf-1) sobald Guthaben da; Abstimmung bis 3 Runden; Platz 1 ist vorab freigegeben.
5. Recherche nachholen (SOLL.md 19:30): ≥ 15 Videos, App Store DE/US, Hilfe, ≥ 40 Bewertungen, Foren; Funktionsliste vollständig.
6. Video bis 60 s (Version 1.1), Übersetzungen gegenlesen lassen, App-Store-Texte je Sprache, Bildschirmfotos (-seedDemo YES).

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwürfe + Platz 1 (Runde 1) | 14.12.2026 (erledigt) |
| Astra-Abstimmung | 16.12.2026 |
| Erste Testversion (TestFlight) | 18.12.2026 |
| Alle 8 Sprachen + Rückmeldung eingearbeitet | 08.01.2027 |
| Einreichen bei Apple (nach Ja des Inhabers) | 20.01.2027 |
| Veröffentlichung im App Store | 27.01.2027 |
