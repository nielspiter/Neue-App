# VORSCHLAG Z2-HG-4 Habgut: Abo-Abschnitt im Profil nicht verdeckt

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Profil verdeckt der schwebende Kamera-Knopf keinen Abschnitt mehr, auch nicht „Abo verwalten oder kündigen“. |
| Abnahmekriterien | Änderung nur in `Apps/Habgut/Sources/Views/ProfileScreen.swift` (z. B. `.hidesShellScanButton()` wie in `RoomDetailView` und `CheckView`, oder unterer Rand); Bildschirmfoto `7-profil` aus der CI zeigt den letzten Abschnitt ganz; kein Schalter nötig (Fehlerbehebung); Kern unverändert; CI grün. |
| Eingaben | `Apps/Habgut/Sources/Views/ProfileScreen.swift` (hebc7k); Mangel 2 der zweiten Prüfung in `Apps/Habgut/SOLL.md`; Kern `CoreSettingsView` nur lesen |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine; nicht gleichzeitig mit HG-5, falls HG-5 `ProfileScreen.swift` ändert |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:15 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/44 im Sammelzweig (9458ebad). `.hidesShellScanButton()` im Profil wie in CheckView (ProfileScreen liegt in TabShell, von Zugang 2 nachgesehen). Kein Schalter, keine Texte. Sichtprüfung im Bild `7-profil`, sobald Habgut wieder gebaut wird. **Nicht kompiliert**. |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-4; Tabelle Zeile H18). Ob „Kündigen“ nur bei aktivem Abo erscheint, regelt der Kern (SOLL A6). Habgut-Bau startet etwa am 24.12.2026; als Fehlerbehebung ohne Schalter auf Wunsch von Zugang 1 auch früher. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
