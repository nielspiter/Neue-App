# Farbsaison

**Zweck:** Ein Selfie bei Tageslicht genügt, und die App sagt, welcher von 12 Farbtypen man ist, mit eigener
Palette. Danach fotografiert man Kleidung im Laden oder im Schrank und sieht sofort: Passt das zu mir?

**Zielgruppe:** Menschen ab 16, die beim Einkaufen sicherer werden, Fehlkäufe vermeiden, ihren Kleiderschrank
ordnen oder passende Make-up- und Haarfarben finden wollen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Farbsaison` / „Farbsaison“ |
| Bundle-ID | `com.nielspiter.farbsaison` |
| Proxy-ID | `colortype` (`proxy/src/recipes/colortype.ts`) |
| Abos | `farbsaison.premium.yearly` (Vorschlag 29,99 €, 3 Tage gratis), `farbsaison.premium.monthly` (5,99 €), `farbsaison.premium.weekly` (2,99 €) |
| Gratis | 3 Auswertungen (Selfie oder Kleidung); unbrauchbare Fotos zählen nicht |
| Aufbau | Menü „Dock“ mit Mittelknopf, Fragebogen mit Balken, Kacheln, Titel links, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Auswertungen), Bezahlseite „Spotlight“, Analyse als Liste zum Abhaken, runder Rahmen, Fahrplan als Punkte-Leiste, Karten mit Rand, Knöpfe Kapsel mit Verlauf, Hintergrund schlicht, Schrift normal/fett |
| Farben | Pflaume `#7A2E6E`, Pfirsich `#F29E7A` |
| Mindestalter | 16 (Geburtsjahr im Fragebogen) |

## Eigener Nutzen
- **Farbtyp aus dem Selfie:** einer von 12 Typen (Frühling, Sommer, Herbst, Winter mit je drei Untertypen),
  Sicherheit in Worten, zweitbester Typ mit „Diesen nehmen“, vier Merkmale als Skalen (Unterton, Helligkeit,
  Leuchtkraft, Kontrast), erkannte Haut-, Augen- und Haarfarbe, Schmuck (Gold/Silber).
- **Licht-Check vor dem Foto:** vier Punkte zum Abhaken (Tageslicht, ohne Make-up, neutrales Oberteil, kein Filter),
  optionales Zusatzfoto vom Handgelenk für den Unterton. Warnung im Ergebnis, wenn das Licht schlecht war.
- **Fragebogen, der das Ergebnis verbessert:** natürliche Haarfarbe (auch bei gefärbtem Haar), Augen, Adern,
  Sonnenreaktion, Schmuck. Daraus eine erste Einschätzung auf der Plan-Seite; die KI bekommt die Angaben als Hinweise.
- **Feste, kuratierte Paletten auf dem Gerät:** zwölf Farben und vier Meide-Farben je Typ, gleich für alle
  (nicht jedes Mal neu von der KI erfunden).
- **Farbe groß zeigen:** jede Farbe bildschirmfüllend, um sie im Laden neben den Stoff zu halten.
- **Anprobe:** Kleidung fotografieren → Urteil (Passt super, Passt, Mit Vorsicht, Lieber nicht) mit Wert 0–100,
  Trage-Tipp, Kombi-Farben aus der Palette, „Noch besser für dich“. Zusätzlich rechnet die App auf dem Gerät
  (Farbabstand im Lab-Farbraum), welcher Palettenfarbe jede Farbe des Teils am nächsten ist.
- **Entscheidung je Teil:** Kaufe ich, Lasse ich, Ist schon meins. Bilanz: geprüft, Anteil passend,
  Fehlkäufe vermieden; Filter Alle, Passt, Vorsicht, Schrank.
- **Look:** Lippen-, Wangen-, Augen- und Haarfarben mit Namen, Kontrast-Regel und Grundregeln der Jahreszeit.
- **Typ festschreiben:** Ein neues Selfie ändert den Typ nicht von selbst. Gleicher Typ = „Bestätigt: n Selfies“,
  anderer Typ = Hinweis und Knopf zum Wechseln.
- **Tücher-Probe:** Farben wie ein Tuch unter das eigene Gesicht legen, Palette gegen Meide-Farben. Das Foto bleibt
  nur, wenn man „Foto für die Tücher-Probe behalten“ einschaltet, und dann nur auf dem iPhone (im Profil löschbar).
- **Farbpass:** Palette als Bild zum Teilen oder Speichern.
- **Typ selbst wählen:** wer den Typ schon kennt (z. B. aus einer Farbberatung), wählt ihn ohne Foto; Typ und Angaben
  jederzeit im Profil änderbar.
- Fahrplan (5 Schritte) und 7 Abzeichen.

## Besonderheiten
- **Gesicht nur für die Analyse:** Das Selfie wird nicht gespeichert, nur das Ergebnis; Ausnahme nur auf ausdrücklichen Wunsch für die Tücher-Probe, dann nur lokal.
  Die KI-Anweisung verbietet Identifizierung und jede Aussage zu Alter, Herkunft, Aussehen oder Körper.
- Ergebnisse als Einschätzung gekennzeichnet (Licht und Kamera beeinflussen Farben).
- Ein Rezept, zwei Arten: Die App schickt `mode` = `face` oder `garment` mit; das Format enthält beide Teile.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/farbsaison/privacy.html`, Support-Adresse in `support.html` (Niels).

## Wünsche an den Kern
- **Frontkamera / Kamera wechseln in `CaptureView`** (wichtig für Farbsaison, Haarbild, Lächelcheck): Der Kern nutzt
  nur die Rückkamera. Übergangslösung in der App: Hinweis im Licht-Check und in den Kamera-Tipps, sich fotografieren
  zu lassen oder ein Selfie aus den Fotos zu wählen. Vorschlag: `ScanFlowConfig.preferFrontCamera` plus Umschalt-Knopf.
- Optional: Weißabgleich-Hinweis im Kamerabild (zu gelbes Licht erkennen), bevor ausgelöst wird.
