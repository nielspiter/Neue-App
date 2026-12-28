# Kern-Paket 2 (28.12.2026)

Zweig `claude/pruef-kern-paket2`, Stand **e628bc3ed0dad2a0d96becc75608721b0d97d823**, auf Paket 1 (e192a9dbcde3c51c50b347997dbdcf55f5aea83c, unverändert). Übernahme: `koordination/KERN-PAKET.md`, Abschnitt „Paket 2, noch nicht übernehmen“.

**Offen:** Kern-Tests im Lauf **52284302332** (wartet) und die unabhängige Prüfung. Oberfläche und Zusammenbau sind noch nie übersetzt worden, unter Linux ist nur die Schreibweise geprüft.

| Commit | Inhalt |
|---|---|
| 0759f9bab9147705bcc7ecb0345a377b4d8f06d7 | Preise, Zahlen, Datum |
| 8a05799c85d5cb8a91488c520b678bd56ca28bbb | Zwischenspeicher |
| 510dc6e2537954adb158fc8f61d2d501600c4d9d | Wartezeit der Auswertung |
| f007f6ccbf257b416d98a32bb54adf3f91162e78 | Paket 1 plus gemeinsame Kern-Fassung a6d6bd54c241ecdac6f1baa249fdcff5a4cf0305 |
| e628bc3ed0dad2a0d96becc75608721b0d97d823 | beides zusammengeführt |

**Warum die gemeinsame Fassung dabei ist:** 40 von 54 Apps haben sie schon, der Sammelzweig nicht. Sie enthält die Sprachwahl im Kern (`CoreText.apply`). Ohne sie hätte Paket 2 bei allen 40 Konflikte in vier Dateien, und Preise folgten der gewählten Sprache nicht. Die Anleitung hat deshalb zwei Wege.

## 1. Preise, Zahlen, Datum
- Neu: `TextLanguage` (`numbers`, `dates`, `chosen`), `Money.store`, `Product.textPrice`, `Date.inTextLanguage()`. Benutzt in Fragebogen, Bezahlseite, `Money`, Profil, Quellen-Zeile, Zählern und PDF.
- Regel wie in Astrologie 3d1d872bc: Das Land zählt nur, wo man die Sprache spricht. Datum wie in Zyklus 7b366b8df: Sprache der Texte, Region des iPhones.
- Passt Apples Text schon, bleibt er unverändert.
- Spanisch mit Region USA schreibt weiter „€1,234.50“, weil man dort Spanisch spricht.

## 2. Zwischenspeicher
- Der Schlüssel enthält jetzt die App-Fassung mit Build und die zuletzt gemeldete Rezeptfassung. Der Dienst nennt sie mit jeder Antwort; vorher kennt die App sie nicht.
- **Grenze:** Ändert sich das Rezept ohne App-Update, gilt die alte Antwort weiter, bis irgendeine neue Antwort die neue Fassung nennt.
- Deshalb bei Gesundheit und Sicherheit gar kein Speicher (`AppConfig.reusesAnswers`). Ohne Angabe gilt das für Apps mit Gesundheits- oder Essstörungs-Hinweis; andere, etwa Zutatenklar und Pfotencheck, müssen es selbst einschalten.
- **Folge:** Dasselbe Foto zählt dort erneut als Auswertung, kostet erneut und kann anders ausfallen.
- Nicht geändert: K4 des Prüfers (Einträge mit Datum in der Zukunft).

## 3. Dunkler Ladebildschirm: echt
- Auf dem Foto von Fangbuch ist die Seite in der hellen App fast schwarz, das eigene Foto fehlt, Abbrechen auch. Ursachen im Kern: schwarzer Grund mit verwischtem Foto, das scharfe Foto wurde erst eingeblendet, Abbrechen kam frühestens nach fünf Sekunden.
- Jetzt gilt der Grund der App, hell oder dunkel. Beim ruhigen Aufbau (Fangbuch) steht das Foto ab dem ersten Bild scharf da. Abbrechen ist sofort da.
- **Ändert das Aussehen in allen Apps mit dieser Seite.** Noch kein Foto davon gesehen.

## Gerechnet
- Linux: Tests zu Preisen, Datum und Preisspannen 0 rot; fünf Tests zum Zwischenspeicher mit nachgebautem Dienst 0 rot. Sprache und Region sind in den Tests vorgegeben, nur einer prüft den Rückfall auf die Sprache des Systems.
- Nur auf dem Mac: `DiscoveryViewTests`, der Test zur Einstellung `reusesAnswers` und alle Oberflächen.
- Probeübernahme lokal, Paket 1 und 2 nacheinander, nicht gebaut, wieder entfernt: Stilfaden (Weg A) und SchlafTagebuch (Weg B) ohne Konflikt, Zyklus (Weg A) mit einem in der Bezahlseite.
- 54 Zweige vorausgerechnet: 40 ohne neuen Konflikt, 14 mit einer Stelle in `PaywallView.swift`, Blattkunde zusätzlich in `ScanFlow.swift`.

## Prüfläufe
- 52284302332 steht auf dem Endstand. Der erste Start 52283853462 auf 510dc6e25 ist mein eigener und überholt. Abbruch angefordert, von GitHub nach fünf Minuten noch nicht ausgeführt. **Solange er wartet, beginnt der neue nicht** (gleicher Zweig, Zustand „pending“). Bitte nachsehen; notfalls 52283853462 erneut abbrechen.
- In 52283853462 ist „Übersetzungen und Proxy“ **rot**, im neuen Lauf ist dasselbe zu erwarten: `Apps/Restitu` hat keine Übersetzungen, die Korrektur dafür (41a6a9c07) gehört nicht zum Kern und fehlt auf dem Zweig. Mit ihr gerechnet: Übersetzungen OK. Maßgeblich ist der Teil „Kern-Tests“.
- 52277748630 (Paket 1) nicht angefasst. 52271569919 (Kern-Foto) steht seit 11:12 Uhr UTC auf abgebrochen, nicht von mir.
