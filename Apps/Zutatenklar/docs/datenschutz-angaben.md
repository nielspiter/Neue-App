# Listinta (Ordner Zutatenklar): Angaben „App-Datenschutz“ in App Store Connect (Vorschlag)

Stand 17.12.2026 · Entwurf, nicht eingereicht · Grundlage: Datenblatt in `APP.md`, `Resources/PrivacyInfo.xcprivacy`, Proxy speichert nichts (`proxy/`).

## Was das iPhone verlässt (aus dem Datenblatt)
| Daten | Wann | An wen | Gespeichert? |
|---|---|---|---|
| Foto der Zutatenliste (bis 3, JPEG ≤ 2048 px, ohne Ortsangaben) | nach „Prüfen“, nur nach Zustimmung | eigener Vermittler (Cloudflare Worker) → KI-Dienst (OpenAI) | Vermittler: nein; KI-Dienst: nach dessen Bedingungen (API, kein Training) |
| Rückfrage zu einer Zutat (eigener Text + Zusammenfassung der Zutat, ≤ 2.000 Zeichen, kein Foto) | nur wenn der Nutzer nachfragt | wie oben | wie oben |
| App-Sprache, Region | mit jeder Anfrage | wie oben | nein |
| Zufällige Geräte-Kennung (nur für diese App) | mit jeder Anfrage | nur der Vermittler (Missbrauchsschutz) | nein |
Nie verschickt: Profil (Ernährungsweise), Verlauf, Lexikon-Suchen, Einkaufsliste.

## Vorgeschlagene Antworten
1. „Erfassen Sie oder Ihre Drittanbieter Daten?“ → **Ja** (Fotos gehen an den KI-Dienst).
2. Datentypen:
   - **Fotos oder Videos** – Zweck: App-Funktionalität · mit Identität verknüpft: **Nein** · Tracking: **Nein**.
   - **Andere Nutzerinhalte** (Rückfrage-Text) – Zweck: App-Funktionalität · verknüpft: **Nein** · Tracking: **Nein**.
   - **Geräte-ID**: nicht angeben – zufällige Kennung, nur zur Begrenzung von Anfragen in Echtzeit, wird nicht gespeichert
     (Apple: Daten, die nur kurzfristig zur Bearbeitung der Anfrage genutzt und nicht gespeichert werden, gelten nicht als „erfasst“).
     **Annahme**, vor dem Einreichen vom Kern-Strang bestätigen lassen (gleiche Frage bei allen Apps der Familie).
3. Sprache/Region: nicht angeben (Teil der Anfrage, nicht gespeichert, nicht personenbezogen).
4. Tracking insgesamt: **Nein** (keine Werbung, kein Analyse-SDK, `NSPrivacyTracking = false`).

## Abgleich mit dem Code
- `PrivacyInfo.xcprivacy`: Fotos (bisher) + **Andere Nutzerinhalte (neu 17.12.2026)** für die Rückfrage, beide nicht verknüpft, kein Tracking.
- Datenschutzerklärung und Nutzungsbedingungen: Kern-Links (`AppRecipe.config.legal`); Inhalt der Erklärung vor dem Einreichen mit diesem Blatt abgleichen.
