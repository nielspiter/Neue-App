# Bauplan Pfotencheck (nach Wirkung sortiert)
Alle Dateien unter `Apps/Pfotencheck/Sources`. Kern bleibt unverändert, außer wo „Kern“ steht. Rand 24, Hauptknopf 54 Kapsel, Nebenknopf 50, Titel 32/37 Semibold, Fließtext 17/22, Nebentext 15/20.

## 1. Das eigene Tier statt der Zeichnung
- **`Models.swift` `Pet`:** neu, alle optional: `portrait: Data?` (JPEG, längste Seite 1600), `cutout: Data?` (PNG/HEIC mit Transparenz), `anchorsJSON: String?` (Punkte 0…1 im Foto, je Bereich und Seite). Bleibt nur auf dem iPhone. `HealthCheck`: neu `portraitPoint` (0…1); der alte Punkt im 320×230-Feld bleibt lesbar.
- **neu `Portrait.swift`:** `VNGenerateForegroundInstanceMaskRequest` (iOS 17) stellt frei; `VNDetectAnimalBodyPoseRequest` (iOS 17, nur Hund und Katze) liefert Augen, Ohren, Nase, Pfoten. Maul gibt es dort nicht: Punkt knapp unter der Nase, vom Nutzer verschiebbar. Weicher Boden: Maske mit Ellipse unter dem Tier vereinigen, Rand 12 % auslaufend.
- Erkennung unsicher oder andere Tierart: keine Punkte raten; Nutzer tippt selbst. Freistellen misslungen: Foto rechteckig, Radius 24, alles andere gleich. Freistellen läuft im Simulator eventuell nicht: für Bildschirmfotos fertige `demo-hund-frei.png` beilegen (`quelle/hund-frei.png`, `quelle/hund-boden.png`).
- **neu `Views/PetPhoto.swift`** ersetzt `BodyFigure`: Eingaben Tier, Ausschnitt (`.ganz`, `.kopf`), Marken, `onTap`. `BodyLine.swift`, `BodyFigure.swift`, `tools/koerperlinien.py` und Fellfarbe entfallen erst, wenn keine Seite sie mehr nutzt.
- **`Spots.swift`:** `anchor`, `hit`, `region`, `same` auf Fotopunkte umstellen (Abstand 0,08 der Tierhöhe statt 36). Gegend („Flanke“) nur nennen, wenn aus den Gelenkpunkten eindeutig, sonst nur „Haut“. Alte Checks ohne Fotopunkt: fester Punkt des Bereichs; bei Haut ohne Punkt nur Zeile, kein Ring. Neues Porträt: Ringe über den Bereich neu setzen, freie Punkte zur Prüfung zeigen, nie still verschieben.
- **Tests:** rechts/links (Gesicht zur Kamera), altes Datenmodell öffnen, kein Porträt, Vogel.

## 2. Ring (`Views/Components.swift`, neu `SpotRing`)
Farbring 4,5, innen und außen je 2,5 weiß. Durchmesser: Akte 26–32, Start 62, Kreis mit Foto 70 / 160 / 324 (Ring 7). Linie 2 pt in Ringfarbe, endet am Ring. Tippfläche mindestens 44. VoiceOver: „Maul und Zähne, in den nächsten Tagen zum Tierarzt“.

## 3. Start (`Views/HomeView.swift`)
- Feld 500 hoch, Kopf des Tiers: Höhe so, dass der Kopf 290 breit ist, unten hart am Feldrand. Name links oben; anderes Tier als Kapsel 44 rechts (ab 3 Tieren Menü).
- Schild an der Stelle: weiß, Radius 18, Punkt + `urgency.*`. Verdeckt nie den Ring; kein Platz: unter das Feld.
- Titel 29/34, ein Satz, Hauptknopf y 604, darunter zwei Nebenknöpfe: „Neue Stelle“ (`SetupRequest(petID)`), „Futter prüfen“ (`sheet = .food`).
- Vorsorge zieht in die Akte, Monatsblick ebenfalls. Ist einer fällig, steht er als Zeile unter den Nebenknöpfen. Zeile „noch n Foto-Checks gratis“ bleibt für Nutzer ohne Abo unter dem Hauptknopf.
- `.vet` (heute/sofort): Titel = Dringlichkeit, Hauptknopf Praxis anrufen (rot nur bei sofort), „War beim Tierarzt“ statt der Nebenknöpfe. Nichts offen: kein Ring, `home.status.ok`, Knopf `next.round.action`.

## 4. Ergebnis (`Views/CheckResultView.swift`)
Kreis 324, Mitte x 254 y 224, läuft 23 über den rechten Rand; Fotoausschnitt um den Punkt, Antippen zeigt das ganze Foto. Dann Name und Ort, Dringlichkeit 34/39, Befund + `confidence_reason`, rot „Sofort zum Tierarzt, wenn“ immer ohne Rollen sichtbar. `UrgencyScale` entfällt (wiederholt den Titel). Zeile „Ursachen und Fragen für die Praxis“ rollt zu den bestehenden Abschnitten; „Das tust du jetzt“, Vergleich, Kontrollfoto, `VetDisclaimer`, Fehler melden bleiben darunter vollständig.
Hauptknopf ab Stufe „nächste Tage“: `Contact.phoneURL` „Praxis anrufen“, ohne Nummer `vet.find`; bei „beobachten“ „In der Akte ansehen“. Sofort: `EmergencyActions` wie bisher zuerst. Undeutliches Foto: wie bisher.

## 5. Akte (`Views/HistoryView.swift`)
Tier rechts, 470 hoch. Links bis zu 3 Stellen (Fotokreis 70, Name, Stand, Datum), offene haben Vorrang, Anordnung nach Höhe am Tier, damit sich keine Linien kreuzen. Mehr als 3 oder große Schrift: Rest als `SpotRow` darunter mit rundem Foto. Kopfzeile zählt nur Stellen mit Punkt. Danach Figur (öffnet `BodyTrend`), Nächste Vorsorge, Monatsblick, Bericht für die Praxis.

## 6. Wo ist es? (`Views/CheckSetupView.swift`, `whatStep`)
Acht Wörter links, Zeile 44–50, Linien nur zu den vier festen Punkten. Wahl: blaue Kapsel, blauer Ring. Bei Haut, Fell, Etwas anderes erscheint „Tippe jetzt auf die Stelle.“ Links/rechts wie bisher als Frage, sobald `hasSide` gilt; Wahl der Seite setzt den Punkt um. Antippen am kleinen Kopf vergrößert zuerst auf den Kopf.

## 7. Einstieg (Kern-Begrüßung über `q.welcome`, `RootView.swift`)
Beispielhund, Linien vom kleinen Ring als Tangenten zum Kreis 172. Datenschutz-Satz `welcome.privacy` bleibt Pflicht: auf der Zustimmungsseite vor dem ersten Foto. Nach dem Namen: Seite 11 (überspringbar).

## 8. Bezahlseite (`Recipe.swift`, Kern `PaywallView`)
Zwei Kreise 160 statt Symbol und Liste; dafür braucht der Kern einen Platz für eine eigene Ansicht über den Preisen. Preise, Datum und Zeitraum aus StoreKit. Monatlich gewählt: Knopf „Monatlich abonnieren“, Abbuchungssatz mit 4,49 € und heute. Beispiele sind Beispiele: VoiceOver sagt „Beispiel“.

## 9. Profil, Notfall
- `ProfileScreen.swift`: Tiere als Kreise 164 (ein Tier: 164 links; ab 3 seitlich rollen), Antippen bearbeitet, dort neu „Foto ändern“. Danach Zeilen 58.
- `EmergencyView.swift`: Anrufknopf 64 oben. Drei Zeichen am Tier; „Alle 10 Warnzeichen“ öffnet die vollständige Liste aus `Triage.redFlags` im vollen Wortlaut (Zahl aus der Liste, je Tierart verschieden), dann `emergency.way.1…4` und Quelle. Ohne Porträt nur die Liste. Punkte am Tier nur bei Hund und Katze.

## 10. Beispieldaten und große Schrift
`ScreenshotSupport.swift` nach `daten.md`: Bello braun, 31 kg, Ohr rechts, Pfote rechts, Lefze; `DemoCheck.json` in acht Sprachen über `tools/beispiele.py` auf die Lefze umstellen. Große Schrift: Feld 308, Schild wird Text unter dem Satz, Knopf fest über der Leiste, Text läuft darunter aus.

## Neue Texte (über `tools/texte.py`, übrige sechs Sprachen ergänzen)
| Schlüssel | de | en |
|---|---|---|
| home.newSpot | Neue Stelle | New spot |
| home.food | Futter prüfen | Check food |
| q.welcome.sub | Zeig die Stelle an deinem Tier. Du erfährst, was zu sehen ist und wie schnell es zum Tierarzt sollte. | Point to the spot on your pet. You learn what is visible and how soon to see a vet. |
| welcome.note | Schätzt ein, stellt keine Diagnose. | An estimate, not a diagnosis. |
| setup.what.tap | Oder tippe direkt auf %@. | Or tap directly on %@. |
| setup.what.point | Tippe jetzt auf die Stelle. | Now tap the spot. |
| result.more | Ursachen und Fragen für die Praxis | Causes and questions for the vet |
| result.call | Praxis anrufen | Call the vet |
| history.count | %1$d Stelle offen, %2$d erledigt (Einzahl/Mehrzahl) | %1$d spot open, %2$d done |
| history.vetDone | War beim Tierarzt | Seen by the vet |
| history.checkup | Nächste Vorsorge | Next check-up |
| pet.photo.title | Ein Foto von %@ | A photo of %@ |
| pet.photo.body | Daran zeigst du später jede Stelle. | You will point to spots on it later. |
| pet.photo.tip | Am besten sitzend, das ganze Tier im Bild | Best sitting, whole pet in view |
| pet.photo.action | %@ fotografieren | Photograph %@ |
| emergency.allSigns | Alle %d Warnzeichen | All %d warning signs |
| paywall.sub | Foto-Checks ohne Begrenzung für alle deine Tiere, auch für Futter-Etiketten. | Unlimited photo checks for all your pets, food labels included. |

## Unterlagen mitziehen
APP.md (Motiv, Datenblatt: Porträt und Punkte bleiben auf dem iPhone, werden nie gesendet), Datenschutzseite, `PetStore.deleteEverything` löscht das Porträt mit, App-Symbol zeigt heute noch die alte Linie (`icon_motif.py`).
