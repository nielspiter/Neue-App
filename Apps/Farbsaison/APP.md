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
| Markenzeichen | Zwölf hängende Stoffstreifen mit Zickzackrand, je drei übereinander (auf „Typ“ drei gleiche Reihen), Name waagrecht auf dem Ende (`Views/StripRail.swift`); der passende wird länger und liegt auf dem Foto. Tuch mit Falten (`Views/ClothView.swift`), vier Streifen im App-Symbol (`icon_motif.py`). Regeln: `LEITBILD.md` |
| Schrift | Bricolage Grotesque (OFL, `Resources/Fonts`), auch auf den Seiten des Kerns |
| Farben | Bedienung farblos (Weiß, `#F4F5F7`, Schrift `#16161A`, Linie `#E3E5E9`); Farbe nur aus den Paletten |
| Sprachen | de, en, fr, es, it, pt, nl, pl; in der App wählbar |
| Mindestalter | 16 (Geburtsjahr im Fragebogen) |

## Eigener Nutzen
- **Licht-Check vor dem ersten Selfie** und wieder nach einem abgelehnten Foto; sonst direkt die Kamera mit Kurzhinweisen und dem Knopf „Für jemand anderen“. Nach einem Selfie startet die Auswertung sofort, das Handgelenk kommt über „Weitere Fotos“ dazu. Bei schwierigem Licht rät die App nicht, sondern lehnt ab; das Foto zählt nicht.
- **Typ mit Sicherheitsstufe und Nachbartyp:** „hoch“ gibt es erst ab zwei Tagen mit demselben Typ und nur,
  wenn höchstens ein Viertel der Tage dagegen spricht (`SelfieTally`). Zeigt sich ein anderer Typ klar häufiger, bietet die App den Wechsel an. Merkmale und Begründung sind als „Einschätzung der KI, keine Messung“ gekennzeichnet.
- **Verlässlich:** Dasselbe Foto ergibt dasselbe Ergebnis und zählt nie doppelt, auch nicht nach berichtigten Angaben.
  Ein abweichendes Selfie ändert den Typ nicht von selbst: Die App sagt „Dein Typ bleibt …“ und zeigt Begründung, Farben und
  Merkmale des Typs, den dieses Foto zeigt.
- **Selfie von jemand anderem:** vor dem Selfie „Für jemand anderen“ (eigene Angaben gehen nicht mit, nichts wird gespeichert)
  oder danach „Das bin nicht ich“ (Typ, Zähler und Foto wie vorher, `SelfieLog`).
- **Ohne eingerichteten Dienst** sagt die App das; kein Beispiel wird als eigenes Ergebnis gezeigt, gespeichert oder gezählt.
- **Berichtigen:** „Haar oder Augen stimmen nicht?“ wertet dasselbe Selfie neu aus, ohne ein Gratis-Selfie zu verbrauchen.
- **Anprobe:** Das eigene Foto groß, das Tuch sitzt unter dem Kinn (Vision, nur auf dem iPhone). Eigene Farben,
  Nachbartyp und Meide-Farben; zwei Farben nebeneinander (Knopf oder Wisch über das Tuch, die Naht folgt dem Finger); gemerkte Farben stehen vorn. Das Foto wird nie übertragen.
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
- Beispielmenschen: Ohne eigenes Foto zeigen Anprobe und Tücher-Test ein mit KI erzeugtes Gesicht mit dem Schild „Beispielbild“ (`Views/SampleFace.swift`); der Strickpullover wird über Umriss- und Faltenbild eingefärbt, das Gesicht bleibt unverändert. Die Begrüßung zeigt vier Menschen mit verschiedener Haut. Beispiel-Nutzerin ist Person 1: Sanfter Herbst. Im Ergebnis steht das eigene Selfie einmal groß, der Stoff links in einer Farbe des Typs, rechts in einer Meide-Farbe derselben Familie (`facePair`). Ein Schieber (`FaceSlider`) bewegt nur die Naht im Stoff; Antippen oder VoiceOver zeigt eine Farbe allein; ein gerechneter Satz nennt den Unterschied, alle zwölf Farben folgen darunter. Bildquellen: `QUELLEN.md`.
- Bewusst nicht gebaut: Live-Tücher im Kamerabild, Anprobe von Make-up und Haar, Kaufraster.

## Neue Gestaltung zum Testen
Die Seite „Typ“ gibt es zusätzlich als Stofflagen (`Sources/Views/StapelView.swift`, Höhen und Trefferflächen `Sources/StapelLayout.swift`): alle zwölf Farben waagerecht mit Namen,
jede mindestens 29 Punkte hoch und mit kleinem Pfeil, weil man sie antippen kann. Passt das auf kleinen iPhones nicht mit allem Text in den ersten Blick, endet er genau an einer Lage, der Hinweis
„Stil-Methode, keine Messung“ steht dann über den Lagen und der Satz zu den Teilen folgt beim Rollen. Die Schrift ist je Lage Weiß oder Schwarz,
je nachdem, was mehr Kontrast hat; unter dem Namen liegt der Stoff glatt und auf mittleren Tönen einen Hauch dunkler oder heller (`ColorMath.nameGround`, mindestens 5,5), rechts davon bleibt die echte Farbe.
Gemerkte Teile liegen in ihrer Farbe: vor glattem, hellem Grund freigestellt (`Sources/PieceCut.swift`, nur in der Anzeige, das gemerkte Foto bleibt unverändert), sonst als ganzes Foto mit runden Ecken.
Zeigen die Selfies öfter einen anderen Typ, nennt ein Satz den Unterschied, aus den beiden Paletten gerechnet (`Sources/TypeContrast.swift`), je Typ stehen nur die vier Farben groß da, die der andere am wenigsten hat;
dazu der Rat zum Tücher-Test und unten fest eine Haupt- und eine Nebenaktion mit Kontur. Alles Weitere folgt beim Rollen. Gewechselt wird nur mit dem Knopf.
Gemerkte Teile speichert die neue Gestaltung mit größerem Ausschnitt (`ImageTools.wideShare`), damit man sie in der Lage erkennt.
Kein Farbtyp und Bedienungshilfen-Schriftgrößen: bisheriger Aufbau. Umschalten: Ich, unter „Sprache“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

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
| `context.hints` | natürliche Haarfarbe, gefärbt ja/nein, Reaktion auf Sonne, Farbe der Adern, berichtigte Augenfarbe (nur wenn angegeben, nie bei „Für jemand anderen“) | je Auswertung | ja, gewollt als Hinweis zur Naturfarbe; die KI-Anweisung sagt, dass das Foto entscheidet |
| Kopfzeile `X-Device-Id` | zufällige Kennung ohne Personenbezug, nur gegen Missbrauch; bleibt nach „Alle Daten löschen“ im Schlüsselbund | je Auswertung | nein |

Nicht übertragen: Geburtsjahr, Verlauf, gewählter Typ, Antworten und Ergebnis des Tücher-Tests, Fotos für die Tücher, Fotos von Kleidung, gemerkte Teile und Farben.
Prüfung am gebauten Stand (kein Aufruf vor Zustimmung oder nach Ablehnung, keine Fotos in Fehlerprotokollen) steht aus.

## Abstand zu den Schwester-Apps
- **Stilfaden** beantwortet „Was ziehe ich heute an?“ (Schrank, Outfits, Anlass). Farbsaison kennt keinen Schrank und keine Outfits.
- **Haarbild** verfolgt Dichte und Ansatz der Haare über Wochen. Farbsaison nutzt die Haarfarbe nur als Hinweis zum Typ.
- Farbsaison beantwortet eine Frage: welche Farben zum Gesicht passen, mit eigenem Test, Tüchern und Farbmessung auf dem iPhone.

## Fotos vor dem Store (Inhaber)
- Porträts sind da (KI-Beispielbilder, `QUELLEN.md`).
- **Zwei eigene Kleiderfotos** in Sand und Moos: Der Mantel ist jetzt ein KI-Bild, der Pullover steht zweimal.

## Offene Punkte
- KI-Rezept `colortype.ts` ist geändert (dunkle Haut, Brille, gefärbtes Haar, Schminke, mehrere Gesichter) und muss vor dem Hochladen veröffentlicht werden.
- Güte der KI über alle Hauttöne ist nicht gemessen; „Für jeden Hautton“ steht deshalb nirgends mehr.
- Das Abo bringt nur unbegrenzte Selfies; alles andere ist frei. Ob das zum Bezahlen reicht, entscheidet der Inhaber.
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/farbsaison/privacy.html`, Support-Adresse in `support.html` (Niels).

## Wünsche an den Kern
- „Zu dunkel“ misst die Mitte des Fotos statt das Gesicht: Sehr dunkle Haut vor dunkler Wand wird gemeldet. Hier nur der Text angepasst.
- ~~Zustimmung vor dem ersten Foto (A21)~~: kommt seit Kern-Runde 1 aus dem Kern.
- ~~Frontkamera~~: vorhanden, Farbsaison startet mit `startsWithFrontCamera: true`.
- `languageName` in `proxy/src/recipes/types.ts` kennt nl und pl nicht (hier im eigenen Rezept gelöst).
- ~~Texte des Kerns zur Laufzeit umschaltbar~~: erledigt über `CoreText.apply` (`SeasonLanguage.applyToCore`).
- **Zuschnitt prüfen und verschieben** vor der Auswertung (Soll P6), im Kern als Wunsch notiert.
- Optional: Weißabgleich-Hinweis im Kamerabild (zu gelbes Licht erkennen), bevor ausgelöst wird.
