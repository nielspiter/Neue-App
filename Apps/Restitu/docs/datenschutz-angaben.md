# Restitu: Angaben „App-Datenschutz“ in App Store Connect (Vorschlag)

Stand 22.12.2026 · Entwurf, nicht eingereicht · Grundlage: Code (`Sources/`), `Resources/PrivacyInfo.xcprivacy`.
Einziger Netzwerkaufruf der App: `CatalogStore.refresh()` in `Sources/Claims.swift` lädt die öffentliche Klagen-Liste
`https://raw.githubusercontent.com/nielspiter/Neue-App/claude/project-thread-hebc7k/Apps/Restitu/Resources/verfahren.json`
(einfacher Abruf ohne Zusatzangaben, ohne Cookies, ohne Kennung; beim Öffnen von „Verfahren“, einmal je App-Start). Sonst nur Links, die Safari öffnet.

## Was das iPhone verlässt
Keine Nutzerdaten. Kein Proxy, keine KI, kein Konto, kein Analyse-Werkzeug. Beim Herunterladen der Klagen-Liste sieht GitHub wie bei jedem
Seitenabruf die IP-Adresse; Restitu sendet dabei nichts über den Nutzer und erhebt nichts. Bordkarte: Strichcode-Erkennung auf dem Gerät (VisionKit), kein Foto gespeichert.
Anschreiben verschickt der Nutzer selbst (Teilen-Menü/Mail). Links (BfJ-Register, Schlichtungsstelle, Quellen) öffnen nur Safari.

## Vorgeschlagene Antworten
1. „Erfassen Sie oder Ihre Drittanbieter Daten?“ → **Nein, wir erfassen keine Daten** („Data Not Collected“).
2. Tracking → **Nein** (`NSPrivacyTracking = false`).
3. Käufe laufen über Apple (StoreKit) und gelten nicht als vom Entwickler erfasst.
