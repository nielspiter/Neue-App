# Übergabe Fundwert (Antiquitäten) · Stand 14.12.2026

Auftrag: `koordination/start/fundwert.md` und Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md`, beide auf `claude/project-thread-cznay1`).
Projekt-id: `fundwert` (https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-fundwert). Zweig `claude/fundwert-leitbild` (von `claude/project-thread-hebc7k`),
Commits `[skip ci]`. Entscheidungen: `koordination/entscheidungen/fundwert.md` (cznay1). Projektseite nur über `koordination/projektseite/projekte/fundwert.json`.

## Stand
- App ist schon weit (Sammelzweig): Bestimmen mit bis zu 4 Fotos, Flohmarkt-Urteil, Sammlung/Vitrine, Bereich Möbel, Fragen zum Stück, 908 Texte DE/EN.
- Leitbild **AntiqSnap** (Abgleich Curio), WorthPoint als vorläufiger Führer verworfen (Begründung `LEITBILD.md` Abschnitt 1).
- Soll-Nachtrag 14.12. in `SOLL.md` (oben): Menü Start · Fragen · [Kamera] · Sammlung · Profil, Sprachauswahl, 8 Sprachen.
- Video-Auftrag: `docs/leitbild/videos/auftraege.md` (cznay1), Ablage `docs/leitbild/videos/Fundwert/`.

## Meilensteine bis zur Veröffentlichung (Schätzungen)
| Meilenstein | Datum |
| --- | --- |
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwurfsseite Platz 1–4 | ca. 15.12.2026 |
| Bau mit Platz 1 (Menü, Sprachauswahl), offline geprüft | ca. 17.12.2026 |
| Texte in 8 Sprachen + Gegenlesen | ca. 18.12.2026 |
| Prüflauf + erste Testversion | ca. 19.12.2026 |
| Rückmelderunde Inhaber | ca. 30.12.2026 |
| App-Store-Texte und Bilder in 8 Sprachen | ca. 08.01.2027 |
| Einreichen (nur mit Ja) | ca. 15.01.2027 |
| Veröffentlichung im App Store | ca. 22.01.2027 |

## Entwurfsseite und Bau (14.12.2026)
- Entwurfsseite (privat): https://claude.ai/artifact/3Kbfb3F3aGzpVo7PtvzBw9 · Quelle `entwuerfe/` (`gen_a.py` → `setA.html`, `setB.html` vom zweiten Modell,
  `rank.json`, `build.py` → `seite.html`). Ändern: `rank.json` anpassen, `python3 build.py`, gleiche Datei mit dem Artifact-Werkzeug veröffentlichen.
- Gebaut mit Platz 1: `Recipe.swift` shell `.dock`; `RootView.swift` Reiter `discover` (Start) · `questions` · [Kamera] · `collection` · `profile`,
  Flohmarkt als Blatt (`showFlea`, `-startTab flea` öffnet es); `QuestionsView.swift` neu; `DiscoverView.swift` Werkzeugkasten (4 Kacheln, „Zustand prüfen“
  öffnet die Checkliste des nächsten Stücks); `FindResultView.swift` „Original oder Nachbau?“ direkt unter der Spanne.
- Sprachen: `L10n.swift` `FundLanguage` (Wahl in UserDefaults `fundwert.language`, setzt zusätzlich `AppleLanguages` → Kern-Seiten und KI-Sprache
  spätestens nach Neustart), `LanguagePicker` im Profil, Wurzel `.id(language)`. Texte in 8 Sprachen (922 Schlüssel), übersetzt von einem Modell,
  gegengelesen von einem zweiten (`UEBERSETZUNG_GEGENLESEN.md`). Offen (gemeldet): Proxy kennt nl/pl nicht → KI antwortet dort englisch.
- Tests: `Tests/LeitbildTests.swift`. Offline geprüft: check_strings OK, kernimport 0 auffällig, Quelltext-Wächter wie Basis.

## Nächster Schritt
Ein Prüflauf (Push ohne [skip ci]) → Fehler beheben → Testversion (TestFlight). Danach Wahl des Inhabers je Bildschirm einarbeiten.
