# Übergabe Autolupe (Projekt fahrzeugcheck) – Konto 2

Stand 14.12.2026 abends. Chat „1 App-Programmierung › Fahrzeug-Check“ (Konto 2), Wecker „Wecker › Fahrzeug-Check (stündlich)“ (von der Steuerung angelegt).
Zweig `claude/fahrzeugcheck-leitbild` (von `hebc7k`). Projektseite: `koordination/projektseite/projekte/fahrzeugcheck.json` (cznay1).

## Erledigt
- Steckbrief `APP.md`, Gesprächsbuch `VERLAUF.md`, Annahmen in `koordination/entscheidungen/fahrzeugcheck.md`, Hürden in `koordination/HUERDEN.md`.
- `LEITBILD.md` (carVertical; US CARFAX). Lücke: App-Store-Bildschirmfotos/Tabs nicht abrufbar (Netz) → Video-Auftrag an den Video-Chat gestellt.
- `SOLL.md` mit Menü, Abläufen, Nische, Aufbau-Variante (Abstand ≥ 8), Preis-Vorschlag, Kein KI-Look.

## In Arbeit
- Entwürfe in `entwuerfe/` (5 Grundstile, 7 Bildschirme × 5 Varianten, Zweitbewertung blind, bewertung.md, theme-platz1.md).
- Astra-Entwurfsauftrag `docs/qualitaet/gegenlesen/eingabe/design-autolupe-entwurf-auftrag.md` (cznay1) + Zeile in anfrage.txt.

## Nächste Schritte
1. Astra-Ergebnis `docs/qualitaet/gegenlesen/frage-design-autolupe-entwurf-1.md` rendern (`entwuerfe/astra/`), alle Entwürfe gemeinsam bewerten (bis 3 Runden), Platz 1 bauen.
2. Bau: App-Ordner nach `docs/NEUE_APP_HINZUFUEGEN.md` (project.yml, Recipe.swift, L10n mit Sprachauswahl, 8 Sprachen), Proxy-Rezept `proxy/src/recipes/autolupe.ts`
   (Foto-Befunde, Fahrgestellnummer nur offline in der App), Tests, ein Prüflauf, TestFlight.
3. Variante in `docs/VARIANTEN.md` über die Meldungsdatei an die Steuerung melden.

## Meilensteine (Schätzung)
Leitbild+Soll 15.12. · Entwürfe+Astra 16.12. · Testversion 1 19.12. · Testversion 2 23.12. · Store-Texte 30.12. · Einreichen (nach Ja) 8.1.2027 · Veröffentlichung 15.1.2027
