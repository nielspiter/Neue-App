# Restitu: Angaben „App-Datenschutz“ in App Store Connect (Vorschlag)

Stand 28.12.2026 · Entwurf, nicht eingereicht · Grundlage: Code (`Sources/`), `Resources/PrivacyInfo.xcprivacy`.
Einziger Netzwerkaufruf der App: `CatalogStore.refresh()` in `Sources/Claims.swift` lädt die öffentliche Klagen-Liste
`https://nielspiter.github.io/Neue-App/restitu/verfahren.json`
(einfacher Abruf ohne Zusatzangaben, ohne Cookies, ohne Kennung; beim Öffnen von „Sammelklagen“ oder beim Start, wenn eine Klagen-Akte offen ist; einmal je App-Start, nach einem Fehlschlag beim nächsten Öffnen noch einmal; mit vorgemerkter Klage beim Öffnen von „Sammelklagen“ höchstens täglich, auch ohne Neustart). Sonst nur Links, die Safari öffnet.

## Was das iPhone verlässt
Keine Nutzerdaten. Kein Proxy, keine KI, kein Konto, kein Analyse-Werkzeug. Beim Herunterladen der Klagen-Liste sieht GitHub wie bei jedem
Seitenabruf die IP-Adresse; Restitu sendet dabei nichts über den Nutzer und erhebt nichts. Bordkarte: Strichcode-Erkennung auf dem Gerät (VisionKit), kein Foto gespeichert.
Name, Anschrift, IBAN und die Anschrift des Unternehmens für den Brief liegen nur auf dem iPhone. Briefe verschickt der Nutzer selbst (Teilen-Menü/Mail).
Belege (Fotos aus der Mediathek oder „Dateien“, PDF) liegen nur auf dem iPhone, Fotos neu geschrieben ohne Aufnahmeort; sie gehen nur mit, wenn der Nutzer sie mit dem Brief teilt oder die Akten sichert. Neue und vorgemerkte Klagen merkt sich die App nur auf dem iPhone.
Die Sicherung (Datei mit allen Akten und Belegen) entsteht nur auf Wunsch; den Speicherort wählt der Nutzer im Dateien-Dialog. Links (BfJ-Register, Schlichtungsstelle, Quellen) öffnen nur Safari.

## Vorgeschlagene Antworten
1. „Erfassen Sie oder Ihre Drittanbieter Daten?“ → **Nein, wir erfassen keine Daten** („Data Not Collected“).
2. Tracking → **Nein** (`NSPrivacyTracking = false`).
3. Käufe laufen über Apple (StoreKit) und gelten nicht als vom Entwickler erfasst.
