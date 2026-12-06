# VORSCHLAG Z2-HG-5 Habgut: Sperr-Hinweis ohne fremden Satz

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Hinweis „Für die Sperre muss ein Code eingerichtet sein“ spricht nur von der Sperre; der Satz zur jährlichen Erinnerung steht trotzdem genau einmal im Profil. |
| Abnahmekriterien | `profile.lock.unavailable` in `de.lproj` und `en.lproj/Localizable.strings` ohne den Satz zur jährlichen Erinnerung; der Satz zur Erinnerung erscheint im Profil in beiden Fällen (Code eingerichtet oder nicht) genau einmal (heute steht er in `profile.safety.footer` und in `profile.lock.unavailable`, die Fußzeile gilt für beide Schalter in `ProfileScreen.swift`); `scripts/check_strings.py` grün; CI grün. |
| Eingaben | Sprachdateien unter `Apps/Habgut/Resources/` (Z. 253–255), `Apps/Habgut/Sources/Views/ProfileScreen.swift` (hebc7k); Fund aus PR 22 `Apps/Habgut/docs/en-pruefung-2026-12-05.md` (Zweig `claude/zugang2-hg-0001`) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:15 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/42 im Sammelzweig claude/zugang2-habgut-nah (d610b90b). `profile.lock.unavailable` und `profile.safety.footer` ohne Erinnerungs-Satz; neuer Schlüssel `profile.yearly.footer`; `ProfileFooter` setzt Sperr-Satz + Erinnerungs-Satz in beiden Fällen genau einmal zusammen. Tests `ProfileFooterTests`. **Nicht kompiliert** (Habgut in der CI pausiert). |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-5). Kleines Paket, etwa 30 Min. Habgut-Bau startet etwa am 24.12.2026; als Fehlerbehebung ohne Schalter auf Wunsch von Zugang 1 auch früher. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
