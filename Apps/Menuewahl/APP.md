# Menüwahl

**Zweck:** Speisekarte im Restaurant fotografieren und sofort die drei Gerichte sehen, die am besten zum eigenen
Ziel passen, mit Bestell-Tipps und einem fertigen Satz für das Personal.

**Zielgruppe:** Menschen, die oft essen gehen und dabei auf ihr Ziel achten (leichter essen, mehr Eiweiß,
ausgewogen) oder etwas meiden müssen (vegetarisch, vegan, Allergien), auch im Urlaub mit fremdsprachiger Karte.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Menuewahl` / „Menüwahl“ |
| Bundle-ID | `com.nielspiter.menuewahl` |
| Proxy-ID | `menu` (`proxy/src/recipes/menu.ts`) |
| Abos | `menuewahl.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `menuewahl.premium.monthly` (5,99 €) (Wochenabo seit Runde 1 entfernt: Menüwahl braucht man selten, ein günstiges Jahr passt besser) |
| Gratis | 3 Speisekarten |
| Aufbau | Menü klassisch, Fragebogen mit Zähler, Kacheln, Titel links, direkt zur Kamera, Bezahlseite „Zeitleiste“, Analyse mit Scan-Strahl, runder Rahmen, Fahrplan als Karten, Karten gefüllt, Knöpfe Kapsel einfarbig, Hintergrund schlicht, Schrift rund/halbfett |
| Farben | Weinrot `#9B1D4C`, Safran `#E8A33D` |

## Eigener Nutzen
- Persönliche Top 3 vom Tisch: Platz 1 groß mit Passung (0 bis 100), Begründung, Kalorien als Spanne (Schätzung),
  Eiweiß-Einordnung; Platz 2 und 3 aufklappbar.
- Bestell-Tipps je Gericht („Dressing extra“, „Gemüse statt Pommes“) und „Lieber nicht“ mit Grund.
- Bestell-Karte: der Satz für das Personal groß in der Sprache der Speisekarte, mit Übersetzung und Vorlesen
  (Sprachausgabe des iPhones, nichts wird verschickt). Praktisch im Urlaub.
- Hunger-Regler vor dem Foto (wenig, normal, großer Hunger) verändert die Auswahl.
- Bis zu drei Seiten pro Karte (Zusatzfotos).
- Verlauf der Restaurants: Besuche je Restaurant, Lieblingsgericht („Wieder hier?“), Name änderbar, nachträglich wählen.
- Bilanz: durchschnittliche Passung der gewählten Gerichte, Verlauf als Säulen, Meilensteine, Abzeichen.
- Ziel und Einschränkungen jederzeit im Profil änderbar.

## Besonderheiten
- Ziel „Leichter essen“: im Profil Hilfe-Adressen bei Essstörungen und Hinweis „keine Ernährungsberatung“.
- Allergien: nie „sicher“ versprochen, immer „beim Personal nachfragen“; mögliche Allergene je Gericht als Hinweis.
- Werte (Passung, Kalorien) als grobe Schätzung gekennzeichnet. Kein Mindestalter.
- Abgrenzung zu den anderen Essens-Apps: kein Mahlzeiten-Tagebuch, keine Tagesbilanz; es geht um die Entscheidung
  im Restaurant.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/menuewahl/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- Keine.

## Datenblatt (Messlatte 3.0, Stand 2026-11-28, Code-Stand Zweig claude/project-thread-op1qxc)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und diese Angaben übertragen:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Je Auswertung | 1 bis 3 Fotos der Speisekarte | Proxy → KI-Dienst (OpenAI) | Gerichte lesen |
| Je Auswertung | Ziel (`goal`), Einschränkungen (`restrictions`), davon Allergien (`allergies`) | Proxy → KI-Dienst | Vorschläge sortieren, Allergie-Nachfrage formulieren |
| Je Auswertung, wenn eingetragen | „Mag ich nicht“ (`dislikes`, freier Text, höchstens 10 Einträge) | Proxy → KI-Dienst | Gerichte mit dieser Hauptzutat nach hinten |
| Je Auswertung, wenn nicht „normal“ | Hunger (`hunger`) | Proxy → KI-Dienst | Portionsgröße |
| Je Auswertung, wenn eingetragen | Freie Beschreibung vor dem Foto (`description`) | Proxy → KI-Dienst | Zusatzinfo |
| Je Auswertung, wenn bewertet | Namen der zuletzt gewählten Gerichte, die geschmeckt oder nicht geschmeckt haben (`liked_before`, `not_liked_before`, je höchstens 6) | Proxy → KI-Dienst | Ähnliches vorschlagen oder meiden |
| Immer (Kern) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Wann: nur nach der Zustimmung (Kern-Runde 1, A21), je Auswertung einmal. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern verkleinert das Bild vor dem Senden (`ImagePrep`); ob dabei alle
Metadaten wegfallen, ist **am gebauten Stand noch nicht geprüft** (bis dahin A17 höchstens „teilweise“).
