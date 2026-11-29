# Farbsaison

**Zweck:** Ein Selfie bei Tageslicht, und die App sagt, welcher von 12 Farbtypen man ist, mit fester Palette.
Der Typ wird festgeschrieben und durch weitere Selfies bestätigt, statt bei jedem Foto zu springen. In der
Tücher-Probe legt man Farben direkt unter das eigene Gesicht, ganz ohne Netz.

**Zielgruppe:** Menschen ab 16, die wissen wollen, welche Farben ihnen stehen, und einen Typ brauchen, der stimmt,
begründet ist und morgen noch derselbe ist. Soll-Konzept und Bewertung: `SOLL.md`.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Farbsaison` / „Farbsaison“ |
| Bundle-ID | `com.nielspiter.farbsaison` |
| Proxy-ID | `colortype` (`proxy/src/recipes/colortype.ts`) |
| Abos | `farbsaison.premium.yearly` (10,99 €, etwa 10 % unter Dressika 12,49 $/Jahr; 7 Tage gratis), `farbsaison.premium.monthly` (2,99 €); kein Wochenabo, kein Einmalkauf (Vorgabe des Inhabers) |
| Gratis | 3 Selfie-Auswertungen; Typ, Palette, Tücher-Probe, Verlauf und Farbpass bleiben immer frei; abgelehnte Fotos zählen nicht |
| Aufbau | Menü „Dock“ mit Mittelknopf, Fragebogen mit Balken, Kacheln, Titel links, Fragen → Plan → App (Bezahlseite erst nach den Gratis-Auswertungen), Bezahlseite „Spotlight“, Analyse als Liste zum Abhaken, runder Rahmen, Fahrplan als Punkte-Leiste, Karten mit Rand, Knöpfe Kapsel mit Verlauf, Hintergrund schlicht, Schrift normal/fett |
| Menü | Typ · Palette · Tücher-Probe · Verlauf · Profil |
| Farben | Pflaume `#7A2E6E`, Pfirsich `#F29E7A` |
| Mindestalter | 16 (Geburtsjahr im Fragebogen) |

## Eigener Nutzen
- **Licht-Check vor jedem Selfie:** vier Punkte zum Abhaken, dazu der Datenschutz-Satz. Bei schwierigem Licht oder
  Farbstich rät die App nicht, sondern lehnt mit Tipp ab; das Foto zählt nicht als Auswertung.
- **Typ mit Sicherheitsstufe und Nachbartyp:** einer von 12 Typen, Sicherheit „gering / mittel / hoch“ (hoch erst
  ab zwei bestätigenden Selfies), Nachbartyp mit eigener Stufe und dem Merkmal, das den Unterschied macht.
  Begründung je Merkmal (Unterton, Kontrast, Tiefe, Leuchtkraft, Haut, Augen, Haar, Schmuck). Gekennzeichnet als
  „KI-Einschätzung“.
- **Verlässlich:** Dasselbe Foto ergibt dasselbe Ergebnis (Fingerabdruck), zählt nicht doppelt. Ein neues Selfie
  ändert den Typ nicht von selbst: gleicher Typ = „Bestätigt: n Selfies“, anderer Typ = Hinweis und Knopf zum Wechseln.
- **Tücher-Probe (eigener Reiter):** behaltenes Selfie oder ein Foto aus der Mediathek, das nur auf dem iPhone bleibt.
  Eigene Palette, Nachbartyp und Meide-Farben zum Durchtippen; Abstand zur eigenen Palette „nah / etwas weg / weit“
  wird auf dem iPhone gerechnet (Lab-Farbraum, feste Tabellen) und so gekennzeichnet.
- **Farbe prüfen:** Foto von Kleidung, Stoff oder Lippenstift wählen, auf die Stelle tippen; das iPhone rechnet den
  Abstand zur eigenen Palette und warnt, wenn die Farbe näher an einer Meide-Farbe liegt. Ohne KI, Foto bleibt lokal.
- **Feste Paletten:** zwölf Farben und vier Meide-Farben je Typ; Farbe bildschirmfüllend zeigen; Farbpass als Bild.
  Schmuck, Make-up und Haarfarbe als kurze, feste Hinweise je Jahreszeit (keine Anprobe-Funktion).
- **Beide Paletten nebeneinander:** Haupttyp und Nachbartyp unter „Palette“, mit dem Satz zum Unterschied.
- **Verlauf:** jedes Selfie mit Licht-Angabe und ob es den Typ bestätigt; Erinnerung an das Bestätigungs-Selfie
  (morgen 11 Uhr), Abzeichen, Verlauf als Tabelle teilen (ohne Abo). Farbpass und Export tragen denselben Stand wie die App
  („Noch nicht bestätigt“ oder „Bestätigt durch n Selfies“), damit ein unbestätigter Typ nirgends sicher wirkt.
- **Nächster Schritt:** bestätigen → Tücher-Probe → Farben nutzen.
- **Kurzer Fragebogen:** natürliche Haarfarbe, gefärbt ja/nein, Sonnenreaktion, Adern. Daraus die erste Richtung auf
  der Plan-Seite; die KI bekommt die Angaben als Hinweise. Im Profil berichtigbar, dazu die Augenfarbe; im Ergebnis „Haar oder Augen stimmen nicht?“ berichtigt die Angaben und wertet neu aus (auch dasselbe Foto); Typ selbst wählen oder zurück zum
  erkannten Typ.
- Ehrlicher Hinweis: Farbtypen sind eine Stil-Methode, keine Wissenschaft.

## Besonderheiten
- **Gesicht nur für die Analyse:** Das Selfie wird nicht gespeichert, nur das Ergebnis; Ausnahme nur auf
  ausdrücklichen Wunsch für die Tücher-Probe, dann nur lokal. Die KI-Anweisung verbietet Identifizierung und jede
  Aussage zu Alter, Herkunft, Aussehen oder Körper, und sie nennt keine Prozentwerte.
- Keine Laden-Prüfung von Kleidung in dieser Fassung (Bauvorgabe: kein Vorsprung, Ladenlicht verfälscht Farben).

## Datenblatt (alles, was das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden nur das Foto und die hier genannten Angaben übertragen,
erst nach der Zustimmung (Kern) und nur beim Tippen auf „Auswerten“. Weg: App → Vermittler (Cloudflare Worker, speichert
nichts) → KI-Dienst (derzeit OpenAI).

| Feld | Inhalt | Wann | Färbt das Urteil? |
| --- | --- | --- | --- |
| `images` | Selfie, optional Foto der Handgelenk-Innenseite; verkleinert, ohne Ort und Kameradaten (Kern `ImagePrep`) | je Auswertung | nein, ist die Grundlage |
| `app` | `colortype` | je Auswertung | nein |
| `locale`, `region` | Sprache und Land des iPhones | je Auswertung | nein, nur Sprache der Antwort |
| `context.shots` | fester Text „selfie, then optional inner wrist“ | je Auswertung | nein |
| `context.hints` | natürliche Haarfarbe, gefärbt ja/nein, Reaktion auf Sonne, Farbe der Adern, berichtigte Augenfarbe (nur wenn angegeben) | je Auswertung | ja, gewollt als Hinweis zur Naturfarbe; die KI-Anweisung sagt, dass das Foto entscheidet |
| Kopfzeile `X-Device-Id` | zufällige Kennung ohne Personenbezug, nur gegen Missbrauch | je Auswertung | nein |

Nicht übertragen: Geburtsjahr, Verlauf, gewählter Typ, Fotos der Tücher-Probe (die bleiben immer auf dem Gerät).
Prüfung am gebauten Stand (kein Aufruf vor Zustimmung oder nach Ablehnung, keine Fotos in Fehlerprotokollen) steht aus.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/farbsaison/privacy.html`, Support-Adresse in `support.html` (Niels).

## Wünsche an den Kern
- ~~Zustimmung vor dem ersten Foto (A21)~~: kommt seit Kern-Runde 1 aus dem Kern.
- ~~Frontkamera~~: vorhanden, Farbsaison startet mit `startsWithFrontCamera: true`.
- **Zuschnitt prüfen und verschieben** vor der Auswertung (Soll P6), im Kern als Wunsch notiert.
- Optional: Weißabgleich-Hinweis im Kamerabild (zu gelbes Licht erkennen), bevor ausgelöst wird.
