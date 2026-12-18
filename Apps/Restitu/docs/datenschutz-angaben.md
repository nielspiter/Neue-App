# Restitu: Angaben „App-Datenschutz“ in App Store Connect (Vorschlag)

Stand 18.12.2026 · Entwurf, nicht eingereicht · Grundlage: Code (`Sources/`, keine Netzwerkaufrufe außer Links, die Safari öffnet), `Resources/PrivacyInfo.xcprivacy`.

## Was das iPhone verlässt
Nichts. Kein Proxy, keine KI, kein Konto, kein Analyse-Werkzeug. Bordkarte: Strichcode-Erkennung auf dem Gerät (VisionKit), kein Foto gespeichert.
Anschreiben verschickt der Nutzer selbst (Teilen-Menü/Mail). Links (BfJ-Register, Schlichtungsstelle, Quellen) öffnen nur Safari.

## Vorgeschlagene Antworten
1. „Erfassen Sie oder Ihre Drittanbieter Daten?“ → **Nein, wir erfassen keine Daten** („Data Not Collected“).
2. Tracking → **Nein** (`NSPrivacyTracking = false`).
3. Käufe laufen über Apple (StoreKit) und gelten nicht als vom Entwickler erfasst.
