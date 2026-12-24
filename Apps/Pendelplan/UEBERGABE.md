# Übergabe Pendelplan (Getrennte Eltern, Projekt-id eltern)

Stand 14.12.2026 ca. 17:40 Wien · Konto 1 (sparsam, Hauptarbeit bis 16.12. 9:00 bei Konto 2) · Zweig `claude/eltern-leitbild` (von hebc7k)

## Erledigt
- Leitbild OurFamilyWizard + Abgleich TalkingParents, 2houses, deutsche Apps – `LEITBILD.md` (Aufgaben 1–4, 7, 8; Store-Seiten nur über Suchauszüge, apps.apple.com gesperrt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9), Steckbrief + Aufbau-Vorschlag – `APP.md` (Aufgabe 10 vorläufig). Name „Pendelplan“ = Arbeitsname (A2).
- Video-Auftrag in docs/leitbild/videos/auftraege.md (cznay1), Hürden H1–H6 in koordination/HUERDEN.md.

## Stand Konto 2 (14.12.2026 ca. 23:15 Wien) – ÜBERGABE an „1 App-Programmierung › Getrennte Eltern (Teil 2)“
- **App baut grün:** CI 49399312804 (Bau + 32 Tests). Platz-1-Bildschirme (alle v2 + übernommene Ideen, `entwuerfe/bewertung.md`) mit Stil „Zeitkarte“ und
  eingebundenen Schriften (Alata, Mukta, Anonymous Pro; `Resources/Fonts`, OFL) umgesetzt. `scripts/aktive_apps.txt` enthält Pendelplan (nur dieser Zweig).
- Recherche: `recherche/` (76 Bewertungen, ~100 Quellen, Funktionsliste 45). Videos 10/75, Auftrag Variante C gestellt (docs/leitbild/videos/auftraege.md, cznay1) –
  bei 30/45/75 Videos Nachbesserung gegen BILDSCHIRME.md (SOLL 23:40).
- Name: Claude vorläufig „Tando“ (`marke/NAMENSPRUEFUNG.md`; Name nur in `Sources/Brand.swift` + project.yml). **Astra ausstehend:** `frage-name-eltern-1`
  → docs/qualitaet/gegenlesen/frage-name-eltern-1.md abholen, blinde gemeinsame Bewertung, bis 3 Runden, Ergebnis übernehmen; danach Symbol (SVG) einbauen
  (AppIcon ist Platzhalter, `icon_motif.py`).
- Design: **Astra ausstehend:** `frage-design-eltern-entwurf-1` → Astras 3 Grundstile + 2 Varianten je Bildschirm rendern (`entwuerfe/render.js`, nach
  `entwuerfe/astra/`), alle Entwürfe gemeinsam blind bewerten (A–F, Abstand, KI-Look), Platz 1 neu bestimmen, Abweichungen einbauen; `entwuerfe/abstimmung.md`.
  Läufe nie parallel starten; nur dispatchen, wenn kein „Konzept-Gegenlesen“ läuft.
- Erledigt am 24.12.2026: Schulferien bis Sommer 2028, nur noch die Kern-Bezahlseite, PBKDF2 für die Datensicherung. Offen: Hürden in
  koordination/HUERDEN.md (eltern). Danach TestFlight (testflight.yml, nach Bauhandbuch) und App-Store-Texte 8 Sprachen.


### Nachtrag 15.12.2026 ca. 02:45 Wien (Konto 2, noch derselbe Chat – Teil 2 wartet auf Start)
- Name: Runde 1+2 fertig (`marke/astra-runde1.md`, `astra-runde2.md`, `runde2-claude-blind.md`). Kalenduo beidseits Platz 1, aber Astra-Einwand „hoch“ (klingt nach geteiltem
  Kalender) angenommen → raus; Bicasa raus (zu nah an „2houses“). Runde 3 an Astra: Pontio (Ø 22,5) oder Alternio (Ø 22) → `frage-name-eltern-3`. Ohne Einigung: Pontio (höherer Ø).
- Design: Astra-Entwürfe verarbeitet (`entwuerfe/astra/`), Runde 1 Claude-Seite `entwuerfe/abstimmung.md` (Platz 1: unser v2 außer ausgaben + bezahl = Astra X; Stil Zeitkarte,
  Koralle als Text abdunkeln ≥ 4,5:1). Runde 2 an Astra: `frage-design-eltern-runde2a/b` (je 12 Bilder). Danach Ergebnis einbauen (vorab freigegeben).


### Nachtrag 15.12.2026 ca. 03:45 Wien
- **Name Alternio** (Einigung Claude + Astra, `marke/NAME.md`), Design-Ergebnis `entwuerfe/abstimmung-ergebnis.md` eingebaut, **CI 49444953314 grün (34 Tests)**.
- Nächste Schritte: (1) App-Symbol: Claude ≥ 3 SVG + Astra ≥ 3 (Auftrag frage-symbol-eltern-1 mit Name Alternio, Markenidee, Stil Zeitkarte), Abstimmung, AppIcon erzeugen
  (`icon_motif.py`); (2) Schulferien.json (KMK) füllen; (3) TestFlight über testflight.yml (Bauhandbuch); (4) App-Store-Texte 8 Sprachen; (5) Nachbesserung bei 30/45/75 Videos.


### Nachtrag 15.12.2026 ca. 04:30 Wien
- App-Symbol: Claude 4 Entwürfe (`marke/symbole-claude/`, Empfehlung „lochrand“, 24/25) – **vorläufig als AppIcon eingebaut** (icon.png aus lochrand-1024.png).
  Astra-Auftrag `frage-symbol-eltern-1` liegt in anfrage.txt, scheitert aber: **OpenAI-Guthaben leer (HTTP 429 insufficient_quota)**, GUTHABEN gemeldet. Nach Aufladen:
  Astra-Symbole abholen, blind gemeinsam bewerten, Platz 1 einbauen (auch dunkle Variante).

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


### Nachtrag 18.12.2026 (Konto 1, besitzer)
- Design v2 nach `koordination/DESIGN_STANDARD.md`: Stil „Leicht Duo“ (L1) in `Sources/Style.swift` (API unverändert, Zeitkarte-Bausteine sind jetzt leichte Karten/Kapseln, keine Stempel/Lochung/Versalien, Systemschrift; Zusatzschriften entfernt). Entwürfe + Alternativen L2/L3, Heute B, Ausgaben B: `entwuerfe/v2/` (`node render.js`).
- Symbol „Pendel“ (`marke/symbole-v2/`, `node erzeugen.js`) als AppIcon. Sommerferien 2027 in `Resources/Schulferien.json`. Datenschutz-/Hilfeseite `docs/pendelplan/`.
- `BEGRUENDUNG.md` (je Bildschirm, Alternativen) und `VORSTELLUNG.md` angelegt. App-ID `com.nielspiter.alternio` bei Apple angelegt (Lauf 50255365628); TestFlight wartet nur auf den App-Eintrag (FUER_NIELS_AM_ENDE.md).
- Nächster Chat: nach Niels' App-Eintrag `testflight.yml` mit app=Pendelplan auf diesem Zweig starten; Bildschirmfotos prüfen (docs/screenshots/Pendelplan-*).


### Nachtrag 24.12.2026 (volle Funktionsprüfung, noch nicht auf dem Mac gebaut)
- Neu: Tagesblatt mit Terminen und Tausch, Jahresübersicht, Zeitband zum Schieben, Aufteilung je Kategorie, Beleg nachreichen, Erinnerung am Vorabend,
  Planwechsel ab einem Tag ohne Änderung der Vergangenheit. Die Datei `PlusPage.swift` ist weg, es gibt nur noch die Kern-Bezahlseite.
- Rechnung in Python nachgeprüft, Regeln stehen in `APP.md`. Nächster Schritt: CI bauen und `screenshots.txt` durchsehen.
