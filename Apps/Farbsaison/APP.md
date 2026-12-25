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
| Aufbau | Eigene Hülle: vier Reiter mit Zeichen und Wort, Kamera nur als Knopf im Inhalt; Begrüßung → Fragebogen (Kern, Haarfrage eigene Seite mit Strähnen, `Views/SeasonQuestions.swift`) → erste Richtung → App; eigene Bezahlseite, eigene Seite „Ich“ |
| Menü | Typ · Farben · Anprobe · Ich (Verlauf, gemerkte Teile, Sprache und Abo unter „Ich“) |
| Markenzeichen | Zwölf hängende Stoffstreifen mit Zickzackrand, je drei übereinander, Name waagrecht auf dem Ende (`Views/StripRail.swift`); der passende wird länger und liegt auf dem Foto. Tuch mit Falten (`Views/ClothView.swift`), vier Streifen im App-Symbol (`icon_motif.py`). Regeln: `LEITBILD.md` |
| Schrift | Bricolage Grotesque (OFL, `Resources/Fonts`), auch auf den Seiten des Kerns |
| Farben | Bedienung farblos (Weiß, `#F4F5F7`, Schrift `#16161A`, Linie `#E3E5E9`); Farbe nur aus den Paletten |
| Sprachen | de, en, fr, es, it, pt, nl, pl; in der App wählbar |
| Mindestalter | 16 (Geburtsjahr im Fragebogen) |

## Eigener Nutzen
- **Licht-Check vor jedem Selfie.** Bei schwierigem Licht rät die App nicht, sondern lehnt ab; das Foto zählt nicht.
- **Typ mit Sicherheitsstufe und Nachbartyp:** „hoch“ gibt es erst, wenn Selfies von zwei verschiedenen Tagen
  übereinstimmen. Merkmale und Begründung sind als „Einschätzung der KI, keine Messung“ gekennzeichnet.
- **Verlässlich:** Dasselbe Foto ergibt dasselbe Ergebnis und zählt nie doppelt, auch nicht nach berichtigten Angaben.
  Ein abweichendes Selfie ändert den Typ nicht von selbst.
- **Berichtigen:** „Haar oder Augen stimmen nicht?“ wertet dasselbe Selfie neu aus, ohne ein Gratis-Selfie zu verbrauchen.
- **Anprobe:** Das eigene Foto groß, das Tuch sitzt unter dem Kinn (Vision, nur auf dem iPhone). Eigene Farben,
  Nachbartyp und Meide-Farben; zwei Farben nebeneinander; gemerkte Farben stehen vorn. Das Foto wird nie übertragen.
- **Tücher-Test:** neun Paare Tücher unter dem eigenen Gesicht, je Paar unterscheidet sich nur Wärme, Helligkeit oder
  Leuchtkraft. Der Mensch entscheidet, die App zählt (`DrapeTest.swift`). Ergibt einen oder zwei Farbtypen oder ehrlich
  „kein klares Ergebnis“. Ohne KI, ohne Netz: So kommt man auch zu einem Farbtyp, ohne ein Selfie zu senden.
- **Kleidung prüfen:** Foto oder Bild aus dem Online-Shop, das iPhone misst die Farbe an der Stelle und rechnet den
  Abstand zur Palette (CIEDE2000): „passt“, „knapp daneben“, „weit weg“, dazu worin sie sich unterscheidet. Muster
  werden gemeldet, Ladenlicht lässt sich an einer weißen Stelle ausgleichen, Teile lassen sich merken und
  hängen danach auf „Typ“ und „Farben“ an ihrem Streifen. Ohne KI.
- **Feste Paletten:** zwölf benannte Farben und vier Meide-Farben je Typ; Farbe bildschirmfüllend und hell zeigen;
  Palette als Bild teilen. Schmuck, Make-up und Haar als kurze feste Hinweise.
- **Verlauf** mit Licht-Angabe, als Tabelle teilbar; Erinnerung an das zweite Selfie (nur „geplant“, wenn iOS sie vorgemerkt hat).
- Farbtypen sind eine Stil-Methode, keine Messung; das steht auf Start, Ergebnis und unter „Ich“.

## Besonderheiten
- **Gesicht nur für die Analyse:** Das Selfie wird nicht gespeichert, nur das Ergebnis; Ausnahme nur auf
  ausdrücklichen Wunsch für die Tücher-Probe, dann nur lokal. Die KI-Anweisung verbietet Identifizierung und jede
  Aussage zu Alter, Herkunft, Aussehen oder Körper, und sie nennt keine Prozentwerte.
- Kein Porträt in der App: Ohne eigenes Foto zeigt die Anprobe eine Zeichnung ohne Gesichtszüge mit dem Tuch darüber (`Views/FigureStage.swift`), Haar in der angegebenen Farbe. Im Ergebnis liegt ein Tuch aus vier Farben des Typs (`leadColors`) unter dem eigenen Selfie, alle zwölf folgen darunter. Bildquellen: `QUELLEN.md`.
- Bewusst nicht gebaut: Live-Tücher im Kamerabild, Anprobe von Make-up und Haar, Kaufraster.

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
| `context.answer_language` | in der App gewählte Sprache (Kürzel) | je Auswertung | nein, nur Sprache der Antwort |
| `context.hints` | natürliche Haarfarbe, gefärbt ja/nein, Reaktion auf Sonne, Farbe der Adern, berichtigte Augenfarbe (nur wenn angegeben) | je Auswertung | ja, gewollt als Hinweis zur Naturfarbe; die KI-Anweisung sagt, dass das Foto entscheidet |
| Kopfzeile `X-Device-Id` | zufällige Kennung ohne Personenbezug, nur gegen Missbrauch | je Auswertung | nein |

Nicht übertragen: Geburtsjahr, Verlauf, gewählter Typ, Antworten und Ergebnis des Tücher-Tests, Fotos für die Tücher, Fotos von Kleidung, gemerkte Teile und Farben.
Prüfung am gebauten Stand (kein Aufruf vor Zustimmung oder nach Ablehnung, keine Fotos in Fehlerprotokollen) steht aus.

## Abstand zu den Schwester-Apps
- **Stilfaden** beantwortet „Was ziehe ich heute an?“ (Schrank, Outfits, Anlass). Farbsaison kennt keinen Schrank und keine Outfits.
- **Haarbild** verfolgt Dichte und Ansatz der Haare über Wochen. Farbsaison nutzt die Haarfarbe nur als Hinweis zum Typ.
- Farbsaison beantwortet eine Frage: welche Farben zum Gesicht passen, mit eigenem Test, Tüchern und Farbmessung auf dem iPhone.

## Fotos vor dem Store (Inhaber)
- **Porträt mit Veröffentlichungsrecht** für Anprobe, Ergebnis und Tücher-Test: frontal, Tageslicht vom Fenster, ohne Filter,
  kaum Make-up, weißes oder graues Oberteil, Hals und Schultern frei, ruhige hellgraue Wand, Gesicht etwa 45 % der Höhe,
  mindestens 2000 × 2600 px, passend zu Sanfter Sommer. Als `Resources/beispiel-portraet.jpg` ablegen
  (und in `QUELLEN.md` eintragen), dann erscheint es von selbst in den Bildschirmfotos von Ergebnis, Anprobe und Tücher-Test.
  Bis dahin zeigen sie die Zeichnung, im Ergebnis mit dem Wort „Beispiel“.
- **Zwei eigene Kleiderfotos** in Salbei und Altrosa: Jeans und Bluse stammen jetzt aus demselben Bild.

## Offene Punkte
- KI-Rezept `colortype.ts` ist geändert und muss veröffentlicht werden.
- Das Abo bringt nur unbegrenzte Selfies; alles andere ist frei. Ob das zum Bezahlen reicht, entscheidet der Inhaber.
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/farbsaison/privacy.html`, Support-Adresse in `support.html` (Niels).

## Wünsche an den Kern
- ~~Zustimmung vor dem ersten Foto (A21)~~: kommt seit Kern-Runde 1 aus dem Kern.
- ~~Frontkamera~~: vorhanden, Farbsaison startet mit `startsWithFrontCamera: true`.
- `languageName` in `proxy/src/recipes/types.ts` kennt nl und pl nicht (hier im eigenen Rezept gelöst).
- ~~Texte des Kerns zur Laufzeit umschaltbar~~: erledigt über `CoreText.apply` (`SeasonLanguage.applyToCore`).
- **Zuschnitt prüfen und verschieben** vor der Auswertung (Soll P6), im Kern als Wunsch notiert.
- Optional: Weißabgleich-Hinweis im Kamerabild (zu gelbes Licht erkennen), bevor ausgelöst wird.
