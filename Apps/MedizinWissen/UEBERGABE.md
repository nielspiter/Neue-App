# Übergabe Medizin-Wissen (für Nachfolger-Chat oder Konto 1)

Stand 14.12.2026 ~21:05 Wien (Übergabe an „1 App-Programmierung › Medizin-Wissen (Teil 2)“, Wecker auf Teil 2 umgestellt), Konto 2, Chat „1 App-Programmierung › Medizin-Wissen“.
Zweig: claude/medizinwissen-leitbild (von claude/project-thread-hebc7k). Ordner Apps/MedizinWissen. Projektseite: koordination/projektseite/projekte/medizinwissen.json (cznay1).
Wecker „Wecker › Medizin-Wissen (stündlich)“ besteht (von der Steuerung angelegt) – keinen weiteren anlegen.

## Erledigt
- Leitbild AMBOSS bestimmt (LEITBILD.md, Quellen mit Datum), Funktionsliste F1–F10.
- Soll Fassung 1 (SOLL.md): Nische „aus dem eigenen Skript werden Prüfungsfragen“, Grenzen (keine Diagnose, Quellen), Kein KI-Look, Abstand, Markenzeichen.
- Video-Auftrag gestellt (docs/leitbild/videos/auftraege.md auf cznay1).
- Entwürfe v1: entwuerfe/v1.json, quellen/, bilder/ (gen_v1.py, render_v1.js); Bewertung zweier Bewerter in entwuerfe/bewertung.md.
  Platz 1 vorläufig: Grundstil 4 „Antwortbogen“; Start 2, Ablauf 2, Lernen 2, Menü 3 (Lernen·Skripte·Ich), Analyse 2, Profil 2.
- Stilregister eingetragen; Astra-Entwurfsauftrag: docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-entwurf-auftrag.md, Zeile in anfrage.txt (Lauf startet per Push).
- Entwurfs-Frage koordination/projektseite/fragen/medizinwissen-entwuerfe.json (nur zum Ansehen, vorab freigegeben).
- Proxy-Rezept proxy/src/recipes/medizinwissen.ts + test/medizinwissen.test.ts (5 grün, tsc sauber).

- Name: „Lernvisite“ fällt nach Nachtrag 19:50 durch (deutsch). 8 Vorschläge in marke/namen.md, vorläufig „Recallo“; Astra-Namensauftrag
  docs/qualitaet/gegenlesen/eingabe/name-medizinwissen-auftrag.md (Zeile frage-name-medizinwissen-1 in anfrage.txt). SOLL.md Abschnitt 9 „Marke und Gestaltung“.
- Läufe „Konzept-Gegenlesen“ nie parallel: nur per gh api dispatch starten, wenn keiner läuft und offene Zeilen da sind (Nachtrag 20:20, Guthaben ca. 215 $).

## Nächste Schritte (in dieser Reihenfolge)
0. Astra-Ergebnisse abholen: frage-design-medizinwissen-entwurf-1 und frage-name-medizinwissen-1 (docs/qualitaet/gegenlesen/ auf cznay1). Name abstimmen (bis 3 Runden)
   → marke/ (Name, Markenidee, Logo-SVG Claude ≥ 3 + Astra), Grundstile aus der Markenidee ableiten (Antwortbogen passt zu „Recallo“).
1. Astra-Ergebnis abholen (docs/qualitaet/gegenlesen/ auf cznay1, frage-design-medizinwissen-entwurf-1*), HTML nach entwuerfe/astra/ rendern (Astra-Variablen --ink/--sub auf --fg/--mute abbilden).
2. Umsetzpunkte aus bewertung.md (v2: Blister-Stil ersetzen, Lernen-Bildschirm weiter weg vom Marktführer).
3. Bewertung A–F, Abstand, KI-Look-Prüfung (Unter-Agent), Abstimmung bis 3 Runden → entwuerfe/bewertung.md, abstimmung.md; Entwurfs-Frage fragen/medizinwissen-entwuerfe.json.
4. Aufbau-Zeile vorschlagen (docs/VARIANTEN.md, ≥ 7/15 anders) → Meldung an Konto 1.
5. Bau nach Vorlage Apps/SchlafTagebuch (Zweig claude/schlaf-leitbild): project.yml, Recipe.swift, L10n.swift (8 Sprachen + Sprachauswahl), Palette, Views; Proxy-Rezept medizinwissen.ts.
6. Prüfungen ohne Mac, ein Prüflauf, TestFlight.

## Meilensteine (Schätzungen)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 16.12.2026 | ja |
| Bau erste Fassung (8 Sprachen) | 20.12.2026 | ja |
| Testversion auf TestFlight | 22.12.2026 | ja |
| Rückmeldung eingearbeitet | 05.01.2027 | ja |
| App-Store-Texte, Bilder, Datenblatt | 09.01.2027 | ja |
| Hürden erledigt (Medizinprodukt/Haftung, Name, Preise) | 12.01.2027 | ja |
| Veröffentlichung im App Store (Endziel) | 19.01.2027 | ja |
