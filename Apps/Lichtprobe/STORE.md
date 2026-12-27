# Gradino (Ordner Lichtprobe): Angaben für den App Store

Texte in 8 Sprachen, Stichwörter, Abo-Produkte und Prüfhinweis: `docs/store-texte.md`. Datenschutz- und Hilfeseite: `/docs/lichtprobe/`.
Noch vom Inhaber einzutragen: Name, Anschrift und E-Mail auf beiden Seiten (markierte Platzhalter).

## App-Datenschutz (App Store Connect, gleich wie `Resources/PrivacyInfo.xcprivacy`)

Keine Daten erfasst, kein Tracking. Fotos werden nur auf dem iPhone gemessen und gerichtet; Käufe laufen über Apple.

Technische Gründe:

| Zugriff | Grund | Wo |
|---|---|---|
| `UserDefaults` | CA92.1 | Sprache, Wochen-Zähler der Gratis-Fotos (`Sources/L10n.swift`, `Sources/Werkstatt.swift`) |
| Datei-Zeitstempel | C617.1 | Der gemeinsame Kern ordnet seine eigenen Ergebnis-Dateien nach Alter (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift`). Gradino wertet nichts online aus, der Code ist aber eingebaut. |

Test: `testDatenschutzDateiNenntDateiZeiten` (`Tests/NachUmbauTests.swift`).
