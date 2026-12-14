# Übergabe Pendelplan (Getrennte Eltern, Projekt-id eltern)

Stand 14.12.2026 ca. 17:40 Wien · Konto 1 (sparsam, Hauptarbeit bis 16.12. 9:00 bei Konto 2) · Zweig `claude/eltern-leitbild` (von hebc7k)

## Erledigt
- Leitbild OurFamilyWizard + Abgleich TalkingParents, 2houses, deutsche Apps – `LEITBILD.md` (Aufgaben 1–4, 7, 8; Store-Seiten nur über Suchauszüge, apps.apple.com gesperrt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9), Steckbrief + Aufbau-Vorschlag – `APP.md` (Aufgabe 10 vorläufig). Name „Pendelplan“ = Arbeitsname (A2).
- Video-Auftrag in docs/leitbild/videos/auftraege.md (cznay1), Hürden H1–H6 in koordination/HUERDEN.md.

## Stand Konto 2 (14.12.2026 ca. 21:50 Wien, Chat „1 App-Programmierung › Getrennte Eltern“, Konto 2 Hauptarbeit)
- Recherche nachgeholt: `recherche/` (76 Bewertungen, ~100 Quellen, Funktionsliste 45 OFW-Funktionen, Bedienwege, Chancen). Videos: 10/75; Auftrag Variante C (45 OFW + 15 TalkingParents + 15 AppClose) in docs/leitbild/videos/auftraege.md (cznay1).
- Name: `marke/NAMENSPRUEFUNG.md` – Claude 1 „Tando“, 2 „Bicasa“, 3 „Ambilo“ (vorläufig). Astra: `frage-name-eltern-1` → Ergebnis docs/qualitaet/gegenlesen/frage-name-eltern-1.md abholen, Abstimmung bis 3 Runden, Ergebnis in marke/ und Brand.swift (einzige Stelle) + project.yml.
- Entwürfe: `entwuerfe/` – 5 Grundstile (`stile.json`, Empfehlung Zeitkarte), 8 Bildschirme × 5 (`html/`, Bilder `bilder/`), Notizen der Entwerfer, `bewertung-zweitpruefer.md`, `bewertung.md` (vorläufiger Platz 1 = v2 überall, mit übernommenen Ideen und Pflicht-Korrekturen).
  Astra: `frage-design-eltern-entwurf-1` (eigene Entwürfe + 3 Grundstile) → abholen, Bilder rendern (render.js) nach entwuerfe/astra/, gemeinsame Bewertung, Platz 1 einbauen (vorab freigegeben).
- App erste Fassung (noch nie kompiliert vor diesem Lauf): Model/, Export/, Views/, L10n (8 Sprachen, Sprachwahl), Tests. `scripts/aktive_apps.txt` enthält Pendelplan (nur auf diesem Zweig). CI-Lauf 49386925946.
- Offen: Schulferien.json leer (kmk.org gesperrt), Schriften der Entwürfe nicht eingebunden, Platz-1-Bildschirme noch nicht 1:1 umgesetzt (erste Fassung nach SPEC), HKDF→PBKDF2, Erinnerung Testwoche Tag 5.

## Nächste Schritte (wer zuerst kommt, Konto 2 bevorzugt)
1. Entwürfe: STILREGISTER lesen; 5 eigene Grundstile (kein Pastell-Familien-Klischee); Bildschirme: Heute (Pendel-Leiste), Plan-Assistent,
   Ausgaben + Saldo, Foto→Termin/Ausgabe, Kinder-Infos, Bericht/Export, Ich/Sprache, Bezahlseite; je Bildschirm OFW-Nachzeichnung + 4 eigene;
   Astra-Varianten + Abstimmung; Platz 1 bauen.
2. Proxy-Rezept `pendelplan.ts` (Dokument → Termine[] / Ausgabe{Betrag, Datum, Kategorie, Händler}) + Test.
3. Plan-Rechner (6 Modelle) + Ferien je Bundesland 2027 als Daten im App-Ordner, Tests.
4. Bau (XcodeGen, Recipe, L10n 8 Sprachen), Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 18.12.2026 | ja |
| Plan-Rechner + Proxy-Rezept geprüft | 19.12.2026 | ja |
| Erste Testversion (TestFlight) | 23.12.2026 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 20.01.2027 | ja |
| Veröffentlichung im App Store | 30.01.2027 | ja |
