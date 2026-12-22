# Übergabe GainPlate (Kalorama)

**Stand 22.12.2026** · GP-0370 (Prüfung Nr. 22): eine gültige Fassung auch im App Store, Teller auf „Heute“, Geplantes, neues
„Eintragen“, Wege zu Wochenplan und Auswertungen, Widgets in 8 Sprachen, keine Uhr-Versprechen. Einzelheiten: APP.md, Abschnitt GP-0370.
- Offen beim Inhaber: Abnehmen freigeben (braucht Fachprüfung); Uhr-App ausliefern; Preis 29,99/8,99 oder 30,99/5,99 €.
- Am Gerät ungeprüft: Kamera, Strichcode, Apple Health, Widgets, Mitteilungen. KI-Auswertung ungeprüft (Guthaben leer).

**Stand 17.12.2026 12:15 Wien** · Besitzer Konto 1 · Zweig `claude/gp-0356-auswahl` · neueste Testversion **207** (TestFlight).
- Seit 143: Design-Prüfung nach DESIGN_STANDARD (Claude-Blindtest), GP-0360 Foto-Knopf Kobalt / Fortschritt-Diagramm beschriftet / Datum einzeilig,
  GP-0361 Auswahl-Felder hell-kobalt, GP-0362 App-Symbol „Panorama-K“ (marke/), Datenschutzseite: Health-Absatz, Name Kalorama, kein Pauschalsatz.
- Blockiert: Astra (OpenAI-Guthaben leer, 2× geprüft) → Design- und Symbol-Prüfung durch Astra nachholen (tools/astra-anfrage.txt, gp-astra.yml).
- Offen beim Inhaber: Rückmeldung zu Testversion 207; Name/Anschrift auf der Datenschutzseite; Einreichen (Frage erst nach Freigaberegel).
- Nächste eigene Schritte: TMview-Markenprüfung „Kalorama“ (Klassen 9/42/44), Store-Bildschirmfotos je Sprache, Muttersprachler-Lesung STORE_SPRACHEN.md.
- Mac-Warteschlange: wartende Jobs werden nach ca. 30–40 Min. abgebrochen → `rerun` nutzen.

Stand: 14.12.2026 ca. 14:10 Wien · Chat „1 App-Programmierung › GainPlate (Kalorama)“ (Konto 1) · Arbeitszweig `claude/gp-0356-auswahl`
Leitbild: Cal AI. Regeln: koordination/SOLL.md (Nachtrag 14:00 „Alles auf Auto“), koordination/entscheidungen/gainplate.md (cznay1).

## Für den nächsten Chat (auch Konto 2, Lastverteilung bis 16.12. 9:00)
1. Entwurfsseite `entwuerfe/auswahl.html` nach SOLL.md 15:40–18:15 überarbeiten (kein KI-Look, Agentur-Merkmale), dann Astra-Abstimmung (auftraege.md 17:45/18:15); Platz 1 gilt als freigegeben und wird gebaut.
2. Store-Texte STORE_SPRACHEN.md gegenlesen; Datenschutz-Angaben (STORE.md) vorbereiten.
3. Rückmeldung des Inhabers zu Testversion 143 umsetzen.

## Ergebnis 14.12.
- Testversion 143 auf TestFlight, CI 49293086989 grün (2.742 Tests). Entwurfsseite: entwuerfe/auswahl.html.
- Hinweis: Mac-Rechner bei GitHub stark ausgelastet; wartende Test-Jobs wurden zweimal nach ca. 30–40 Min. abgebrochen, „rerun-failed-jobs“ hilft.

## Was läuft (Stand Mittag)
- Prüflauf + Testversion: Wegwerf-Zweig `claude/gp-0356-auswahl-lauf2` (Auswahl 13.12. + Sprachauswahl + 8 Sprachen + Sollbereich ab Werk an; CI 49293086989, TestFlight 49293086532). Nicht einmischen.
  Lauf Nr. 1 (`claude/gp-0356-auswahl-lauf`) hatte nur einen Testfehler (APP.md-Zeile `gp.archive.profileTen`, behoben); sein TestFlight stand noch in der Warteschlange und wurde zugunsten von Nr. 2 abgebrochen.
- Übersetzung FR, ES, IT, PT, NL, PL FERTIG (je 5.549/5.549, ca. 10 $; Stichprobe gegengelesen: docs/uebersetzung/gegenlesen.md). Store-Texte: STORE_SPRACHEN.md. Werkzeug: `.github/workflows/gp-uebersetzen.yml` (startet bei Änderung von `Apps/GainPlate/tools/uebersetzen-anfrage.txt`
  in einem Commit OHNE [skip ci]; legt `Resources/<sprache>.lproj` und `docs/uebersetzung/<sprache>.md` per [skip ci]-Commit ab). Werkzeug `tools/uebersetzen.py`
  (gpt-6.2-sol, setzt fort, prüft Platzhalter, Rest bleibt englisch und steht im Bericht).
- CI auf `claude/gp-0356-auswahl` (49291227438): erste Kompilierung der Sprachauswahl.

## Neu in dieser Runde
- GP-0357 Sprache in der App: `Sources/AppLanguage.swift`, `T()` liest die gewählte Sprache, Profil-Zeile „Sprache“ ist ein Menü
  (Wie das iPhone + mitgelieferte Sprachen im eigenen Namen), `.appLanguageRoot()` zeichnet bei Wechsel neu. Kern-Bildschirme folgen seit GP-0370 beim nächsten Öffnen der App.
- GP-0358 Sollbereich ab Werk an: `Z2TargetRange.seedFactoryOn()` beim Start (nur wenn nie gewählt; nicht im Test-Wirt).

## Meilensteine bis zum Endziel (Schätzungen „ca.“)
| Meilenstein | Datum | Stand |
|---|---|---|
| Auswahl 13.12. gebaut | 14.12. | erledigt |
| Testversion mit Auswahl auf TestFlight | 14.12. | läuft |
| Sprachauswahl + 8 Sprachen | ca. 15.12. | läuft |
| Rückmeldung des Inhabers zur Testversion | ca. 18.12. | offen |
| Store-Texte + Bildschirmfotos 8 Sprachen | ca. 20.12. | offen |
| Freigabe nach Messlatte, Einreichen-Frage (Datei) | ca. 23.12. | offen |
| Veröffentlichung im App Store (Endziel) | ca. 8.1.2027 | offen |

## Nächste Schritte
1. Ergebnis Prüflauf/TestFlight prüfen; bei Fehler beheben, neuer Wegwerf-Lauf.
2. Übersetzungen ankommen lassen, Stichproben gegenlesen (zweites Modell = Claude), CI-Lauf mit allen Sprachen.
3. Store-Texte je Sprache (STORE.md), Bildschirmfotos je Sprache.
