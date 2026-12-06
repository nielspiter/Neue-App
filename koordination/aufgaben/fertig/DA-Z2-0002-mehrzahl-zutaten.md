# DA-Z2-0002 Zutatenklar: Einzahl/Mehrzahl bei Zutatenzahl („1 ingredients“)

| Feld | Inhalt |
| --- | --- |
| Ziel | `result.count` und `home.free` zeigen bei 1 die Einzahl (DE und EN), z. B. „1 ingredient“ / „1 Zutat“. Nebenfund aus DA-0007. |
| Abnahmekriterien | `check_strings.py` grün; neue Schlüssel in DE und EN, auch in `tools/make_strings.py`; Swift wählt nach Anzahl; nur unter `Apps/Zutatenklar/`. |
| Eingaben | Zweig vom Sammelzweig `claude/zugang2-zutatenklar-nah`, PR dorthin. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | DA-0007 (gleiche Sprachdateien, schon im Sammelzweig) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 03:31 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/55, schon in `claude/zugang2-zutatenklar-nah` zusammengeführt (bebe52da). Neue Schlüssel `result.count.one` („1 Zutat“/„1 ingredient“) und `home.free.one` („Noch 1 Prüfung gratis“/„1 free check left“), im Generator `tools/make_strings.py` ergänzt. Swift wählt bei Anzahl 1 die Einzahl (HomeView, ResultViews), Muster wie `home.questions.one`. check_strings Exit 0. Nicht kompiliert (Zutatenklar pausiert). |

Angelegt von Zugang 2 am 6.12.2026 03:40 UTC nach der Regel „kein Paket frei → DA-Z2-Paket der Klasse S“.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
