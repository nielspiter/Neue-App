# Formwerk (Arbeitsname)

**Zweck:** Körper-Verlauf mit Fotos: alle paar Wochen ein Foto in gleicher Haltung, die eigene Körperlinie aller Check-ins
übereinander, auf Wunsch eine KI-Schätzung (Körperfett als Spanne, Muskelgruppen in Worten, Trainings-Schwerpunkte).

**Zielgruppe:** Erwachsene, die Krafttraining machen und sehen wollen, ob es wirkt. Sprachen: de, en, fr, es, it, pt, nl, pl.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.formwerk` |
| Proxy-ID | `physique` (`proxy/src/recipes/physique.ts`) |
| Abos | `formwerk.premium.yearly` (Vorschlag 39,99 €, 7 Tage gratis), `formwerk.premium.monthly` (9,99 €), kein Wochenabo |
| Gratis | 2 KI-Auswertungen; ohne Grenze: Fotos ohne KI speichern, ältere Fotos einlesen, Vergleich, Körperlinie, Export |
| Aufbau | eigene flache Menüleiste mit 4 Plätzen, Knopf für die Kamera im Inhalt, „Plan, dann App“ |
| Farben | Weiß und Schwarz `#0E1116`, Knöpfe schwarz (dunkel hell). Blau `#3D3DF5` (dunkel `#7C7CFF`) nur für „breiter als auf dem ersten Foto“, nie für Knöpfe; schmaler ist schraffiert |
| Bildmotiv | Eine große Körperlinie je Seite, der Spalt zeigt die Veränderung seit dem ersten Foto (blau: breiter, schraffiert: schmaler). Einzelheiten: `LEITBILD.md` |
| Symbol | `icon_motif.py` zeichnet das App-Symbol. Gezeichnete Figuren: `ExampleBody.swift`, Beispielfotos: `ExamplePerson.swift` |

## Eigener Nutzen
- **Körperlinie:** Außenlinie des Körpers, auf dem iPhone mit Apples Personen-Erkennung (Vision) berechnet (`Outline.swift`,
  `OutlineVision.swift`). Alle Check-ins liegen gleich groß übereinander.
  Ärmelkanten und Stofffalten glättet `SleeveLine.swift` nur in der gezeichneten Linie; gemessen wird vorher an der Maske.
  Direkt auf dem Foto läuft die Linie um die Ärmel herum (`onPhoto`).
- **Maße nur bei gleicher Aufnahme:** Schultern und Taille in Prozent zur Körperhöhe. Weichen Kleidung, Haltung, Neigung, Abstand
  oder Armhaltung ab, nennt die App den Grund und zeigt keine Zahl. Unter 4 % (Schultern) und 5 % (Taille) gilt als gleich, bei
  unbekannter Neigung unter 6 % und 7 %. Eine Veränderung steht erst da, wenn ein zweites Foto sie bestätigt, sonst „noch unsicher“
  (`Evidence.swift`: `PhotoSeries`). Dasselbe gilt für Körperfett. Über 7 % an den Schultern gilt als gedreht, außer der
  Unterschied ist nach und nach gewachsen und drei Fotos nacheinander zeigen ihn. War er mit einem Sprung da, stand das ältere Foto schräg und dient nicht als Startbild.
- **Startbild:** das älteste Foto, das für sich taugt und zum neuen passt. Ein untaugliches erstes Foto sperrt nichts mehr.
- **Kleidung:** kurze Frage nach der Aufnahme und beim Einlesen („Ja, wie am …“), auf der Detailseite samt Tag jederzeit änderbar. Ohne Antwort oder bei anderer Kleidung kein Vergleich.
- **Der Spalt:** überall dieselbe Rechnung (`LineGap`, `LineStory`): neueste Linie gegen ihr Startbild. Er steht nur an Schulter
  und Rumpfseite, nur in der gemessenen Richtung und nie bei „gleich“ oder ungleichen Aufnahmen. Bewegte Arme zählen nicht.
- **Verlauf mit echten Abständen:** die Linie über die volle Breite, die Startlinie blass dahinter (`HistoryFigure`); jedes Foto auf seinem Datum, antippen zeigt seine Linie, ausgelassene Termine als offener Kreis, der nächste ist eingetragen
  (`HistoryAxis`). Umschaltbar auf Taille, Körperfett, Muskeln, Gewicht und Maßband.
- **Zeitleiste im Vergleich:** Am Punkt ziehen, und die Linie wandert von Foto zu Foto. Zwischenstände sind als gerechnet
  beschriftet, nach dem Loslassen rastet der Punkt am nächsten Foto ein (`LineMorph`, `LineTimeline`).
- **Prüfung gleich nach der Aufnahme:** Passt das Foto zum Startbild? Sonst steht der Grund da, solange das iPhone noch
  aufgebaut ist (`ShotCheck`, nur auf dem iPhone).
- **Eigene Kamera:** Der Lagesensor führt zur Neigung des Startbilds. Die Körperlinie des Startbilds steht hell im abgedunkelten Bild als Schablone (ausblendbar), Selbstauslöser 3 oder 10 Sekunden mit
  Lampen-Blinken.
- **Ältere Fotos einlesen** mit dem Aufnahmedatum aus dem Bild, ohne KI und gratis.
- Vergleich als Linie, mit Schieber oder zwei Fotos; Fotos werden automatisch auf gleiche Größe gebracht.
- Gewicht und Taille (Maßband) von Hand, Training abhaken und zurücknehmen, 12-Wochen-Termine,
  danach auf Wunsch die nächsten 12 Wochen.

## Schutz
- Fotos liegen als Dateien im App-Ordner `CheckInFotos` (Dateischutz „vollständig“: gesperrt, solange das iPhone gesperrt
  ist), nicht in der Mediathek und nicht in der iPhone-Sicherung (Schalter unter „Ich“). Datenbank im gesperrten Ordner `Verlauf`.
- App-Umschalter zeigt nie ein Foto; freiwillige Sperre mit Face ID oder Code.
- Löschen entfernt Eintrag, Fotodateien, Zwischenspeicher der KI-Antworten und Zwischendateien.
- Alterstor: Der Kern fragt nur das Jahr. Die App verlangt 19 Kalenderjahre, damit niemand noch 17 ist. Die KI lehnt Fotos
  ab, auf denen jemand minderjährig wirken könnte.
- Körperfett nur als Spanne (mindestens 4 Punkte breit), ganz ausblendbar. Keine Note für den Körper, kein Vergleich mit
  anderen, keine Diäten, keine Gesundheitsversprechen.
- Entwicklung von Muskelgruppen und Körperfett nennt die App nur, wenn beide Fotos gleich aufgenommen sind.
- „Zahlen ausblenden“ blendet Körperfett, Gewicht, Maßband, Eiweiß-Menge und gemessene Unterschiede aus.
- Listen zeigen die gezeichnete Linie statt des Körperfotos.
- Keine Aussagen zur Körperhaltung (das macht Haltungscheck); das Feld `posture` der KI wird nicht angezeigt.
- Fett-Ziele werden bei niedrigem BMI oder „belastet mich sehr“ zu „Fit bleiben“ (`effectiveGoal`), auch gegenüber der KI.
- Schwangerschaft, Zeit nach der Geburt und niedriger BMI (< 18,5): keine Auswertung, keine Zahlen, kein Vergleich, Ziel „Fit bleiben“,
  Fotos höchstens alle 2 Wochen geplant, höchstens 4 Trainings. Derselbe Hinweis auf allen Seiten (`Care`). Die Angabe wird nie gesendet.
- Sehr niedrige Körperfett-Schätzung oder Hinweis der KI: Zahlen und Veränderungen bleiben überall weg, Hilfe-Karte statt Definitions-Tipps.
- Fotos aus der Zeit vor dem 18. Geburtstag nimmt die App nicht an: geprüft wird jedes Foto, auch Seite und Rücken; das Datum aus der Datei zählt immer.
- Kopf verdecken (`HeadRule.swift`): nur mit sicheren Körperpunkten, genau einer Person, ganz im Bild, nichts vor dem Gesicht. Sonst wird nichts
  gesendet und die App bittet um ein neues Foto; Seite oder Rücken lassen sich auch weglassen. Von hinten ohne sichtbare Ohren (lange Haare)
  wird alles über dem Hals verdeckt, wenn Hals und beide Schultern sicher sind. Vor dem Senden steht „Das wird geschickt“ mit den verdeckten Kopien (`SendPreview`).
- Fehlt der Plan nach einer Wiederherstellung, entsteht er aus den Antworten neu; fehlt eine Angabe für den Schutz, wird neu gefragt.
  Ohne Plan gilt der strengste Schutz (`Care`).
- Wer keine Auswertung bekommt, bekommt auch kein Abo angeboten: kein Preis auf der Plan-Seite, keine Zeile unter „Ich“, auf der Bezahlseite
  der Grund und „Käufe wiederherstellen“ (`Care.allowsAssessment`).
- Vergleich mit zwei Fotos teilen: Der Kopf wird vorher verdeckt, abschaltbar mit Hinweis auf das sichtbare Gesicht.
- Check-in nach weniger als 3 Tagen: freundliche Rückfrage.

## Braucht Inhaber
- Name und Anschrift in `docs/formwerk/privacy.html`.
- Altersfreigabe 18+ in App Store Connect; Datenschutz-Angaben: Fotos und Gesundheit (Größe, Gewicht), nicht mit der Person verknüpft.
- Rechtliche Prüfung der Einwilligung (Körperfotos, DSGVO Art. 9) und Markenrecherche zum Namen.

## Neue Gestaltung zum Testen
„Start“ gibt es zusätzlich mit der bestätigten Veränderung der Schultern als Überschrift und dem ganzen Oberkörper mittig im Bild (`BoldHomeStage.swift`); wo etwas breiter oder schmaler wurde, zeigt ein kurzer Strich auf die Stelle, der Text steht neben dem Kopf und nie auf dem Körper („+4 %“ und „Blau: breiter“, bei „schmaler“ „Schultern 5 %“ und „Gestreift: schmaler“, am Tag des Fotos das Ergebnis). Sonst zeigt eine Messlinie, wo die Schultern gemessen werden (gepunktet = noch unsicher). Die Figur endet an der Hüfte mit ihrer eigenen Linie (`FigureBase`). Links am Kopf das Datum der Linie oder des verglichenen Fotos (`BoldLineDate`). Unter der Überschrift stehen das Datum des nächsten Fotos und, was noch offen ist. Der Gesundheitshinweis steht unter dem Training über den Knöpfen, immer im ersten Bild; der Foto-Knopf neben dem Hauptknopf. Taille und Training stehen in je einer Zeile („2 von 4 Einheiten“ neben den Kreisen, die ganze Trainingszeile lässt sich antippen), nichts vom Training auf der Figur, Schwerpunkt und Übungen klappen in der Trainingszeile auf. Der Umriss ist blau, wo die Schultern breiter wurden (`LineGap.widerEdges`). Ohne bestätigte Veränderung bleibt der Termin die Überschrift. Umschalten: Ich, letzte Zeile, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Ebenso neu: unbrauchbares Foto (`UnusablePhotoPage.swift`: Grund, Aufbau-Skizze, drei Schritte; bei Schutzhinweisen bleibt die bisherige Seite)
und „Vergleich“ ohne zwei Fotos (`BoldCompareEmpty.swift`: zwei Plätze auf einer Zeitachse, der leere lässt sich antippen).

## Fotos vor dem Store
Der Einstieg zeigt zwei mit KI erzeugte Beispielpersonen (siehe `BILDNACHWEISE.md`), so beschriftet. Wo ein Beispielfoto zu sehen ist (Foto-Prüfung,
Schieber, zwei Fotos, Detailseite, kleines Bild am Ergebnis), ist es dieselbe erzeugte Person an zwei Tagen; Linien und Zahlen der Beispiel-Check-ins
kommen von der gezeichneten Figur, und das steht unter dem Foto. Auch die Kamera-Seite zeigt in der Aufnahme dieses Beispielfoto, so beschriftet. Für den Store fehlen:
- leerer, heller Raum mit freier Wand, vom angelehnten iPhone aus aufgenommen (Kamera-Seite)
- dieselbe erwachsene Person (30 oder älter) zweimal von vorn, 6 bis 12 Wochen Abstand, eng anliegende Sportkleidung, mit schriftlicher
  Freigabe (Ergebnis und Vergleich)

## Datenblatt: was das iPhone verlässt

Stand 2026-12-28. Nur nach der Zustimmungs-Seite und nur, wenn der Nutzer „Auswerten“ wählt.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 3) | Kopf vorher auf dem iPhone schwarz verdeckt (`FaceCover.swift`, `HeadRule.swift`; nicht sicher verdeckt = nichts gesendet), neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region | Sprache der Antwort | bei jeder Auswertung | wie oben |
| Geräte-Kennung (X-Device-Id) | zufällig, ohne Personenbezug, nur für die Begrenzung der Anfragen | bei jeder Auswertung | nur Vermittler |
| Geschlecht, Alter, Größe, Gewicht | Körperfett-Spanne | bei jeder Auswertung | wie oben |
| Ziel und Trainingserfahrung | Schwerpunkte und Übungen | bei jeder Auswertung | wie oben |
| „Zahlen ausblenden“ | Texte ohne Körperfett-Bezug | wenn eingestellt | wie oben |
| Ergänzung des Nutzers (Freitext) | neue Einschätzung | nur wenn eingetragen | wie oben |

Nie gesendet: Körperlinie und ihre Maße, Neigung, Höhe, Kleidung, Schwangerschaft oder Geburt, Taille, Verlauf, frühere Ergebnisse, eingelesene und ohne KI gespeicherte Fotos,
Antwort zum Körperbild (nur ihre Folge: geändertes Ziel, „Zahlen ausblenden“), Name.

## Was auf dem iPhone liegt
Fotos, Körperlinien, KI-Ergebnisse, Gewicht, Taille, Training, Plan mit Fragebogen-Antworten, Abzeichen, Einstellungen.
KI-Antworten werden nicht zwischengespeichert, jede Auswertung fragt neu (`reusesAnswers` ist wegen des Gesundheits-Hinweises aus).
Prüfung am gebauten Stand (Netzwerk mitschneiden, Dateischutz am echten iPhone) steht aus.
