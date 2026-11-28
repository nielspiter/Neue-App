# Möbelwert

> **Stand 28.11.2026:** Möbelwert wird nicht eigenständig eingereicht, sondern Bereich „Möbel“ in Fundwert. Übergabe: `UEBERGABE_FUNDWERT.md`.

**Zweck:** Möbelstück fotografieren und entscheiden: behalten, auffrischen, herrichten oder verkaufen. Die App sagt,
was es ist (ehrlich: Original, Nachbau oder nur im Stil von), was es jetzt wert ist, was Herrichten kostet und bringt,
und schreibt die Anzeige.

**Zielgruppe:** Menschen in Deutschland, Österreich und der Schweiz mit geerbten, gefundenen oder gebrauchten Möbeln,
dazu Flohmarkt-Käufer und Leute, die selbst herrichten.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Moebelwert` / „Möbelwert“ |
| Bundle-ID | `com.nielspiter.moebelwert` |
| Proxy-ID | `furniture` (`proxy/src/recipes/furniture.ts`) |
| Abos | `moebelwert.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `moebelwert.premium.monthly` (5,99 €). **Kein Wochenabo.** |
| Gratis | 3 volle Gutachten (unbrauchbare Fotos zählen nicht) |
| Aufbau | Menü mit großem Mittelknopf, Fragebogen mit Zähler, linksbündig, Zeilen; Plan-Seite, dann App; Bezahlseite Zeitleiste; Analyse mit Scan-Strahl; abgerundeter Kamerarahmen; Fahrplan als Karten; Rahmen-Karten; Serifenschrift |
| Farben | Teak `#9A5B2E`, Flaschengrün `#2F6B57` |

## Eigener Nutzen (anders als Fundwert, Wiederwert, Kartenwert)
- **Geführte Fotos:** ganzes Stück, Etikett/Unterseite, Verbindungen/Beschläge, Schaden. Mit nur einem Foto ist die
  Bestimmung höchstens „wahrscheinlich“ (auf dem Gerät erzwungen).
- **Gutachten-Blatt:** Stempel „Original / Lizenz-Neuauflage / Späterer Nachbau / Im Stil von / Nicht zu klären“,
  Herkunft und Epoche je mit Sicherheit und „woran erkannt“, Spurensuche mit Ort und Stärke jedes Merkmals,
  „Für mehr Sicherheit“ mit konkreten Prüfschritten.
- **Die Entscheidung mit Rechnung (auf dem Gerät):** Wert jetzt, aufgefrischt, hergerichtet; Kosten selbst gemacht
  oder Werkstatt (je nach Geschick und Schwierigkeit), Gewinn nach Kosten, Empfehlung. Bei wertvoller
  Originaloberfläche nie „herrichten“ und Warnung vorneweg. Eigener Kostenvoranschlag überschreibt die Schätzung.
- **Für Flohmarkt-Käufer:** fairer Kaufpreis statt Verkaufsrat.
- **Händlerpreis getrennt** vom Privatpreis.
- **Verkaufswege:** Kleinanzeigen, eBay, Auktionshaus (Provision abgezogen), Ankauf beim Händler. Anzeige mit Maßen,
  Abholung/Versand, Privatverkauf-Satz; Herstellername nur mit Beleg oder eigener Angabe.
- **Merkmal-Fibel** auf dem Gerät (Zinken, Schrauben, Spanplatte, Furnier, Stempel, Oberfläche, Neuauflagen,
  Holzwurm, Teak), ohne KI und ohne Abo.
- Liste aller Stücke als Tabelle teilbar, auch ohne Abo.

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung wird nur das hier Genannte übertragen, erst nach der Zustimmung
(Kern), über den Vermittler (Cloudflare Worker) an den KI-Dienst (derzeit OpenAI). Der Vermittler speichert nichts.

| Feld | Wann | Inhalt | Warum |
| --- | --- | --- | --- |
| Fotos (1 bis 4) | jedes Gutachten | verkleinerte JPEGs ohne Ort und Kameradaten (Kern `ImagePrep`) | Bestimmung |
| `photos` | jedes Gutachten | fester Text, welche Foto-Reihenfolge gemeint ist | Zuordnung der Fotos |
| `goal` | jedes Gutachten, wenn beantwortet | Ziel aus dem Fragebogen (entscheiden, verkaufen, kaufen, herrichten) als fester englischer Satz | Empfehlung, Kaufpreis |
| `skill` | jedes Gutachten | Geschick (keins, etwas, erfahren) als fester Satz | Art der Kosten |
| `preferred_channels` | wenn gewählt | Kennungen der Verkaufswege | Empfehlung Verkaufsweg |
| `description` | nur wenn der Nutzer etwas eintippt | freier Text „Was weißt du schon?“ oder „Ich weiß mehr dazu“ | eigenes Wissen (P5). **Färbt das Urteil:** die Anweisung behandelt es nur als Hinweis, nicht als Beleg; Freigabetest prüft, ob ein falscher Hinweis den Sperrfehler (1) auslöst |
| `region`, Sprache | jedes Gutachten (Kern) | Land und Sprache des iPhones | Währung, Texte |

Nicht übertragen: Maße, eigene Angaben beim Stück, Verkaufspreise, Kaufpreis, Notizen, Entscheidungen.
Am gebauten Stand noch nicht geprüft (kein Aufruf vor Zustimmung, keiner nach Ablehnung): bis dahin gilt A17 als „teilweise“.

## Besonderheiten
- Gebühren der Verkaufswege in `Sources/Appraisal.swift` (`SaleChannel`, Stand 11/2026, ohne Gewähr). Vor dem Start prüfen.
- Gutachter-Hinweis ab 1.000 € möglicher Wert oder wenn die KI ihn rät.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Offene Punkte
- Werte und Kosten beruhen auf dem Wissen der KI, nicht auf belegten Verkäufen. Später: geprüfte Kostentabelle (Nachrecherche).
- Datenschutzseite: Name und Anschrift von Niels fehlen (`docs/moebelwert/privacy.html`).
- App-ID, App in App Store Connect und die zwei Abos anlegen (`docs/EINRICHTUNG.md`).

## Wünsche an den Kern
- Erledigt: Zustimmung vor dem ersten Foto (A21) kommt aus dem Kern; die App gibt einen eigenen Zusatzsatz mit (`consentNote`).
- Täglich ein Gratis-Gutachten nach den drei ersten (Bauvorgabe P6 „besser täglich eine“).
- `MarketComparison` mit eigenen Verkaufswegen je App (hier Auktionshaus und Händler); bis dahin eigene `ChannelList`.
- Preis vor der Bezahlseite als fertiger Baustein (hier selbst auf der Plan-Seite gelöst).
