# Übergabe Astrologie (Projekt-id „astrologie“)

## Stand 28.12.2026, Funktion FM1–FM3
- „Morgen und die nächsten Tage“ auf „Heute“ (`Outlook`), Deutung je Gestirn mit Haus (`TransitText.meaning`), keine Frage mehr im Einstieg (Preis auf der Begrüßung).
  Neues Startargument: `-shotOutlook YES`; `-shotWelcomed` entfällt.

## Stand 28.12.2026, zweite Runde (k1–k6)
- Krisentelefon je Land (`CrisisLine.swift`, Quellen in `APP.md`, vor Veröffentlichung nachsehen), Hilfe-Zeile fest über dem Knopf (`EntryBar`) und im gesicherten Eintrag,
  Hinweis zum Sommer 1945, Geräte-Kennung in der Datenschutz-Datei. Neues Startargument: `-shotKeyboard YES`.

## Stand 28.12.2026: Nachbesserung nach der Funktionsprüfung (M1, K1–K8)
- Beispiel-Auswertung nur noch für Bildschirmfotos; Hilfe immer erreichbar, Wortliste erweitert (`SupportCheck.swift`); Zeitversatz unter dem Geburtsort (`BirthClock`);
  Person änderbar; Sicherung und Export ehrlich erklärt; `C617.1`. Tests: `Tests/NachbesserungTests.swift`. Neue Startargumente: `-shotHelp YES`, `-shotEditPerson YES`.
- Offen beim Inhaber: Name, Anschrift und E-Mail auf `privacy.html` und `support.html`.

## Stand 22.12.2026, abends: Funde der Vorprüfung behoben (N1–N8 und kleinere)
- Neu: Tagessatz aus dem tragenden Mond-Winkel (83 Sätze × 8 Sprachen), Muster-Bericht mit vollständigen Transiten und festen Prüftagen, Standort mit Zeitzone und
  Zeitpunkt, Vergleich „viel gemeinsam“, Krisen-Hinweis in 8 Sprachen mit Link, Geburtsdaten unabhängig von Kalender und Sommerzeit des iPhones.
- Datenschutz- und Hilfeseite, Bezahltext und Prüfnotiz passen zum Verhalten. Offen beim Inhaber: Name, Anschrift und E-Mail auf beiden Seiten.
- Startargument für Fotos dazu: `-shotTransits YES` (öffnet „Tiefer schauen“).

## Stand 22.12.2026: Funktions- und Design-Aufgaben P1–P8, D1–D6
- Rechnung neu (genaue Reihen), Auf-/Untergang minutengenau, Mondphase, Ortszeit des Geburtsorts, Häuser-System wählbar, Mondzeichen ohne Uhrzeit „A oder B“.
- Muster-Bericht mit Zufallsprobe; Tagebuch als eigener Bereich (ansehen, ändern, löschen); Vergleich mit Zeit und Ort; Tagessatz gilt den ganzen Tag
  und kommt als Mitteilung (30 Tage voraus); Transite mit Anfang/Ende; Tageskarte als Bild; Ortssuche mit Fehlermeldungen; Startseite nach Antwort.
- Design: Himmelsbogen (Heute und Himmel dieselbe Figur), normale Leiste, Tun/Lassen zweispaltig, Geburtsrad mit gezeichneten Zeichen.
- Startargumente für Fotos: `-shotNow <Sekunden>`, `-shotBottom YES`, `-shotEntry YES`, `-shotCompare YES`, `-shotAllPositions YES`.
- Am Gerät ungeprüft: Kamera-Einblendung, Kompass, Standort, Eintreffen der Mitteilungen. KI-Foto-Auswertung ungeprüft.

## Stand 18.12.2026 (Konto 1, Besitzer „1 App-Programmierung › Astrologie“)
- Erledigt: CI-Fehler SkyScreen behoben; Entwürfe (5 Grundstile + Co–Star-Nachzeichnung, 5 Bildschirme × 5 Varianten, `entwuerfe/`), Blindprüfung
  (`entwuerfe/abstimmung.md`), Platz 1 eingebaut (Himmelsuhr, drei Pfeiler, Horizont-Streifen + Kamera-Blatt, Tabellen-Bezahlseite, Plus-Sperre
  für Muster-Bericht und >2 Vergleiche), Grundstile Dämmerung/Sternkarte umschaltbar (`stil.variante`), STORE.md (8 Sprachen + Prüfnotiz),
  `docs/astrologie/privacy.html` + `support.html`, `screenshots.txt`, BEGRUENDUNG.md, VORSTELLUNG.md, LEITBILD_RECHERCHE.md.
- TestFlight: 18.12.2026 hochgeladen (Lauf 50289211040). Ziel heißt jetzt `Astrologie` (App-Datei Astrologie.app, sonst findet der
  Foto-Ablauf sie nicht), Modul bleibt `Aspekta` (`PRODUCT_MODULE_NAME`), Anzeigename „Aspekta“.
- Nächster Schritt für einen Nachfolger: Rückmeldung von Niels zur Testversion einarbeiten; neuer Upload per
  `gh api -X POST repos/nielspiter/neue-app/actions/workflows/testflight.yml/dispatches -f ref=claude/astrologie-leitbild -f inputs[app]=Astrologie`.


Stand 15.12.2026 ca. 03:30 Wien, Konto 2 („1 App-Programmierung › Astrologie“). Zweig: `claude/astrologie-leitbild` (von `claude/project-thread-hebc7k`).

| Nr. | Schritt | Status | Ergebnis |
|---|---|---|---|
| 1 | Branchenführer bestimmen, LEITBILD.md | erledigt 14.12. (Konto 1) | Co–Star (Reichweite), Vergleich Nebula (Umsatz) |
| 2 | Videos beauftragen | erledigt 14.12. (7 Links) | Mindestumfang 15 Videos + ≥ 40 Bewertungen noch offen (Nachtrag 19:30) |
| 3 | SOLL.md (Kein KI-Look, Marke, 4.3-Nutzen, Datenblatt) | erledigt 14.12. | Kern: Himmel per Kamera, Foto-Tagebuch mit Transit-Abgleich, alles auf dem Gerät |
| 4 | Name: Claude-Vorschläge | erledigt 14.12. | marke/namen-claude.md, Platz 1 „Sextant“ |
| 5 | Name: Astra unabhängig | eingereiht 14.12. | `frage-name-astrologie-1` in docs/qualitaet/gegenlesen/anfrage.txt (cznay1); Ergebnis kommt als docs/qualitaet/gegenlesen/frage-name-astrologie-1*.md |
| 6 | Horoskop-Rechnung auf dem Gerät | erledigt 14.12. (Swift noch nicht in der CI übersetzt) | Sources/Astro/Ephemeris.swift + Chart.swift, Tests/EphemerisTests.swift; Python-Referenz tools/astro_ref.py, gegen PyEphem geprüft (max. 0,17°) |
| 6b | Himmel per Kamera (Höhe/Azimut, Mond-Parallaxe, Bildschirm-Projektion) + Tagestransite mit Gewichtung | erledigt 14.12. (Swift noch nicht übersetzt) | Sources/Astro/Sky.swift, Transits.swift; tools/sky_ref_test.py: Höhe max. 0,16°, Mond 0,12° gegen PyEphem |
| 6c | Logo/Symbole Claude Runde 1 | erledigt 14.12. | marke/logo-claude/ (Sextant-Bogen = Empfehlung, Sextant-S, Vela-Flamme) |
| 7 | Name **Aspekta** gewählt (2 Runden, marke/abstimmung.md); Markenidee + Akzent Mitternachtsblau #1B2550 (Stilregister) | erledigt 15.12. | |
| 7b | Symbol: Claude v2 in marke/logo-v2 (Empfehlung aspekt-a.svg), Astra frage-symbol-astrologie-1 eingereiht → blind gemeinsam wählen | in Arbeit | |
| 7c | Grundstile (≥ 5 nach Projektstandard + Astra) und Bildschirm-Entwürfe | offen | |
| 8 | App-Ordner (project.yml, Recipe, Views) als „Aspekta“ (Ordner/Projekt/Schema Astrologie, Ziel/Modul Aspekta, Bundle com.nielspiter.aspekta), Proxy-Rezept `proxy/src/recipes/astrologie.ts` | erledigt 15.12. (Teil 2), CI-Lauf 1 | Heute (Tagessatz, Tun/Lassen mit Warum, Transite), Horoskop-Kreis + Tabelle + Vergleiche, Himmel per Kamera, Tagebuch (Foto/Text, Muster-Bericht), Profil (Datenblatt, Export, Mitteilung); scripts/aktive_apps.txt + Astrologie; APP.md |
| 9 | Bau bis Testversion, 8 Sprachen | offen | |

Nächster Schritt: Astra-Ergebnis abholen (`git show origin/claude/project-thread-cznay1:docs/qualitaet/gegenlesen/` nach „name-astrologie“ suchen),
blinde Bewertung beider Listen (Unter-Agent ohne Vorwissen), Name festlegen; parallel project.yml/Recipe anlegen (Vorlage Apps/Restlos, `.premium`).

Hürden (koordination/HUERDEN.md): Apple 4.3 (Astrologie = volle Kategorie), Name/Marke ungeprüft.

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll fertig | 14.12.2026 ✔ |
| Name, Logo, Grundstile gewählt | 16.12.2026 |
| Entwürfe Platz 1 je Bildschirm | 18.12.2026 |
| Erste Testversion (TestFlight) | 28.12.2026 |
| 8 Sprachen, Prüfung nach Messlatte | 08.01.2027 |
| Veröffentlichung im App Store (Endziel, 4.3-Risiko) | 25.01.2027 |

## Übergabe an „1 App-Programmierung › Astrologie (Teil 2)“ (15.12.2026 ca. 04:15 Wien)
Grund: Gesprächslänge (~150.000 Tokens, Startauftrag). Alles Wichtige steht hier und in marke/abstimmung.md, SOLL.md, koordination/entscheidungen/astrologie.md.

**Nächste Schritte in dieser Reihenfolge:**
1. Astra-Symbol abholen: `git show origin/claude/project-thread-cznay1:docs/qualitaet/gegenlesen/frage-symbol-astrologie-1.md`; blind gemeinsam wählen
   (Claude-Unter-Agent ohne Vorwissen + Astras Bewertung), Ergebnis in marke/abstimmung.md, Zeile in anfrage.txt auf `# erledigt:` setzen.
   Meine Empfehlung bisher: marke/logo-v2/aspekt-a.svg.
2. **App-Ordner** (damit der Rechen-Kern zum ersten Mal in der CI übersetzt wird). Vorlage: `Apps/Blattkunde` auf Zweig `claude/pflanzen-leitbild`
   (gleiche Gruppe, CI grün, Projektstandard Design, Sprachauswahl in L10n.swift). Ziel/Modul **Aspekta**, Bundle `com.nielspiter.aspekta`,
   appID `astrologie`, Abo-IDs `astrologie.premium.yearly/monthly` (Beispielpreise 34,99/4,99), Tests-Import `@testable import Aspekta`
   (Tests/EphemerisTests.swift heißt noch `Astrologie` → umbenennen). Menü: Heute · Horoskop · [Tagebuch-Foto] · Himmel · Profil.
   Proxy-Rezept `proxy/src/recipes/astrologie.ts` (Tagebuch-Foto + Satz → Stichworte/Stimmung; KEINE Geburtsdaten im Kontext), `cd proxy && npm test`.
   Ortssuche Geburtsort: MKLocalSearch/CLGeocoder (Datenblatt: Suchwort an Apple), Zeitzone aus CLPlacemark.timeZone.
   8 Sprachen (de en fr es it pt nl pl .lproj), `python3 scripts/check_strings.py`. Erster Push ohne [skip ci], dann CI prüfen.
3. Grundstile nach Projektstandard (koordination/DESIGN_STANDARD.md) + Bildschirm-Entwürfe (Marktführer-Nachzeichnung Co–Star + eigene + Astra), Platz 1 bauen.
4. Recherche-Mindestumfang nachholen (≥ 15 Videos, ≥ 40 Bewertungen) – Aufgaben 30/31.
Kosten Astra bisher: 0,47 $ + 0,37 $ (Namen).

## Prüfrunde 24.12.2026 (nur lokal geändert, noch nie gebaut)
Neu: „Rechnung ansehen“, Tag je Eintrag wählbar, Stimmung ohne Vorauswahl, Kamera-Bildwinkel vom echten Objektiv, Kompass ohne Standort, Vergleich nach Art gruppiert,
Sprachwechsel sofort überall, Portugiesisch auf Brasilianisch vereinheitlicht. Auch der Stand 461ab4ef davor wurde nie gebaut (CI abgebrochen): zuerst Bau und Tests ansehen.
Am echten iPhone prüfen: Kamera, Kompass, Umstieg von einem alten Tagebuch (neues Feld `zoneID`).
