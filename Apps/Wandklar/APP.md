# Wandklar

**Zweck:** Fleck an Wand, Decke, Fenster oder Fuge fotografieren und sofort wissen: Schimmel, Feuchte oder
Bauschaden? Wie dringend, wie groß, warum, und was jetzt hilft. Danach begleitet die App die Stelle über Wochen,
bis sie weg ist.

**Zielgruppe:** Mieter und Eigentümer in Deutschland, Österreich und der Schweiz, die einen Fleck entdeckt haben
und nicht wissen, ob sie lüften, putzen, den Vermieter informieren oder eine Fachfirma holen sollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wandklar` |
| Proxy-ID | `mold` (`proxy/src/recipes/mold.ts`) |
| Abos | `wandklar.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `wandklar.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
| Gratis | 3 Befunde; Nachkontrollen ausgewerteter Stellen und ein nachgefordertes Foto je Befund sind frei (`Recipe.scanConfig`, `isFreeOfCharge`); alles andere ohne Abo |
| Aufbau | Eigene Leiste mit fünf gleich ruhigen Einträgen (`WandTabBar`), eigene Begrüßung (`WelcomePage`), dann zwei Fragen ohne Kästen (`QuestionsPage`, Antwort eingekringelt), eigene Bezahlseite (`MurentoPaywall` über den Kern-Baustein `paywallPage`), Analyse ohne Scan-Strahl (`.calm`) |
| Farben | Grund weiß / dunkel `#0B0B0F`, Tinte `#0F1217`, blassblaue Fläche `#EFF4F9` für Eingaben und Zweitknöpfe, Himmelblau `#0EA5E9` nur für den Kringel. Orange nur „wirkt größer / bald handeln“, rote Fläche nur Warnung und Fachleute. Keine Karten, keine Schatten, kein Verlauf |
| Markenzeichen | Der **Kringel**: Der Nutzer umfährt den Fleck mit dem Finger. Er ist Funktion, nicht Zierde: Er entscheidet den Größenvergleich. Das Foto steht randlos mit klarer Unterkante; zwischen dem alten (gestrichelt) und dem neuen Kringel ist der Zuwachs zart blau. In Listen steht nur der ausgeschnittene Fleck. Sonst heißt er „das ist gemeint“: angetippter Raum, gewählte Antwort (Haushalt, Wohnen, Ursachen), nächste Lüftzeit, offene Stellen im Profil |
| Neue Gestaltung (Test) | „Prüfen“ (`WandStart`, `RingPicture`), eine Aussage je Ebene: Foto bis unter die Uhr, Fleck in der Mitte, darauf der Kringel von heute und gestrichelt der, auf dem das Urteil beruht (bei „gleich groß“ nur der neueste). Liegen zwei darauf, steht neben dem Fleck an jedem sein Tag. Groß das Urteil („Im Wohnzimmer bald handeln“, im Ernstfall „in den nächsten Tagen“, `WandStartText.headline`), darunter eine Zeile, was die Fotos zeigen, mit Tag und dahinter „(geschätzt)“ (`evidence`), bei nur einem Foto, was das nächste zeigt. Dann der Schutzhinweis (`NextStepBox`, auf dem iPhone SE ohne Rollen, das Foto macht Platz; was der Knopf sagt, steht darin nicht noch einmal; zuerst die Warnung, dann ohne Nummern, was zu tun ist: bei Wasserschaden zur Miete anrufen, im Eigentum „Fachfirma anrufen“, dazu der Raum, `WandStartText.steps`; Nummern gaben eine Reihenfolge vor, die es nicht gibt) und eine Zeile mit Tag des Fotos und nächstem Kontrollfoto, auch wenn es fällig ist: Im roten Kasten steht nur die Warnung, keine Kamera; fällig rutscht die Zeile nie unter die Kante; der Name der Stelle steht dort nur bei zwei offenen im selben Raum, sonst auf ihrer Seite. Danach weitere Stellen, Mediathek, Datenschutz. Zur Miete, solange Fachleute nötig und nicht gemeldet sind (`SpotPlanner.Facts.letterIsNext`), ist „Vermietung anschreiben“ der Knopf (öffnet die Mängelanzeige) und das Kontrollfoto die Zeile darüber, sonst umgekehrt. Größte Schriften: Satz und Schutzhinweis vor dem Foto. Erster Start und alles erledigt: bisheriger Aufbau. Zustände für Fotos: `-seedCase`. Umschalten: Profil, Zeile unter „Sprache“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false` |
| Anrede | „du“ (DE; Brief an den Vermieter höflich), „vous“ (FR), förmlich (PT); ES, IT, NL, PL wie im Land üblich |
| Bereiche | Prüfen · Verlauf · Neue Stelle · Lüften · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Auswahl im Profil |

## Eigener Nutzen
- **Befund im Gutachten-Stil:** Art (Schimmel, Feuchtefleck, Kondenswasser, Salzausblühung, Wasserschaden, Riss ...),
  Dringlichkeit in drei Stufen, geschätzte Fläche mit Alltagsvergleich und Leiste bis zur 0,5-m²-Grenze,
  wahrscheinliche Ursachen in Prozent, was heute zu tun ist, Gesundheitshinweis.
- **Ursachen-Check:** neun Ja/Nein-Fragen (Außenwand, beschlagene Fenster, Wäsche, Möbel, nach Regen, Bad darüber,
  Sockel mit Salzrand, Neubau/neue Fenster, auch im Sommer). Die Antworten verschieben die Einschätzung aus dem Foto
  auf dem Gerät; dazu passender Rat je Ursache.
- **Fotoverlauf je Stelle:** jede Stelle (Raum + eigene Bezeichnung) sammelt ihre Fotos. Der Vergleich sagt immer dazu, worauf er beruht:
  1. **selbst gemessen** (Breite × Höhe, beide Male): Prozent, ab 20 % Unterschied;
  2. **Umrisse**, mit dem Finger auf beiden Fotos gezogen (gleiches Bildformat): ab Faktor 1,5, setzt etwa gleichen Abstand voraus
     (Vorlage über der Kamera), deshalb nur „größer/kleiner“ und nie eine Zahl;
  3. **Schätzung aus dem Foto:** nur ab Faktor 2, sonst „kein klarer Unterschied“.
  Die alte Fläche geht nicht mehr an die KI, damit sie die neue Schätzung nicht beeinflusst.
- **Kontroll-Erinnerung:** am fälligen Tag um 18 Uhr und noch einmal drei Tage später. Als „an“ gezeigt wird sie nur, wenn iOS sie erlaubt;
  sonst steht dort der Weg in die Einstellungen. Antippen öffnet die Stelle.
- **Lüftungsplan mit Erinnerungen:** wie oft und wie lange stoßlüften, je nach Personen, Wäsche in der Wohnung und
  Jahreszeit; Termine zum Abhaken, Serie.
- **Wohnklima:** Hygrometer-Werte eintragen; Bewertung, Taupunkt und geschätzte Feuchte an einer kalten Ecke
  (ab 80 % Schimmelgefahr), Verlauf mit Wohlfühlbereich 40–60 %.
- **Mängelanzeige an den Vermieter:** fertiger Text mit Ort, Beschreibung, erstem Datum, Anzahl Fotos, Entwicklung
  und Frist (7/14/21 Tage, bei Wasserschaden 3/7/14) in wählbarer Sprache, mit Absender und Empfänger, zum Anpassen und Teilen als Text oder PDF; „als gemeldet“ markieren. Wachstum steht nur darin,
  wenn Messungen oder Umrisse es zeigen; über Lüften und Heizen behauptet der Brief nichts.
- **Fahrplan je Stelle:** Foto → Ursache prüfen → Lüftungsplan → entfernen *oder* Fachleute → Vermieter (nur Mieter)
  → Nachkontrolle → abschließen.

**Abgrenzung zu Handfest:** keine Reparaturkosten, keine Angebote. Wandklar geht um Wohnklima, Ursache und den
Verlauf einer Stelle über die Zeit.

## Sicherheit (in der App selbst geprüft und getestet)
- Anleitung zum Selbst-Entfernen nur bei wahrscheinlichem Schimmel unter 0,5 m², nur oberflächlich, ohne empfindliche
  Personen im Haushalt (Kinder, Asthma/Allergie, Schwangerschaft, schwaches Immunsystem) und ohne Hinweis auf Leck
  oder aufsteigende Feuchte (Schimmelleitfaden des Umweltbundesamts). Sonst „Fachleute nötig“, auch wenn die KI
  etwas anderes meint. Ebenso, wenn die Tiefe unklar, das Foto unsicher oder die Frage „Wer wohnt hier?“ unbeantwortet ist.
- **Eine Entscheidungsstelle:** `RemovalDecision` führt Foto, frühere Fotos, Antworten im Ursachen-Check, Wiederkehr, Haushalt und offene
  Auswertungen zusammen. Befund, Stelle, Fahrplan, Anleitung, Start, Rückfrage und Brief lesen nur sie; die strengste Angabe gewinnt.
  Getestet mit allen 19.683 Antwort-Kombinationen und mit zufälligen Verläufen aus Befund, Antworten, Folgefoto, Kontrollfoto, Haken und
  Wieder öffnen (`Tests/VerlaufTests.swift`).
- **Haken „Fachleute waren da“** gilt nur für die Gründe, die beim Setzen bekannt waren. Ein neuer Grund, ein erneuter Wasserschaden, erneut
  „Jetzt handeln“ oder Wachstum seit diesem Foto bringt die volle Warnung zurück.
- **Hinweis auf Wasser** (Leck, Feuchte von unten): einmal erkannt, bleibt er über Rückfrage, Folgefoto, Kontrollfoto und geänderte Antworten.
  Nur eine ausdrückliche Angabe hebt ihn auf: „Ursache ist behoben“ (lässt sich zurücknehmen) oder, beim Ändern einer Antwort, „Meine Antwort war
  falsch“. Das Berichtigen beendet nur den Hinweis aus dieser Antwort, nie einen aus einem Foto. Neue Anzeichen bringen ihn zurück.
  Im Ursachen-Check ist jede Antwort gekennzeichnet, die für Wasser zählt; „Meine Antwort war falsch“ an der Stelle führt direkt dorthin.
  Nach „Angabe zurücknehmen“ steht ein altes „Ja“ zu Wasser wieder im Check.
- Wieder aufgetauchte Stellen („Wieder da“) brauchen immer Fachleute. Voraussetzung: Die Stelle war vorher zu sehen, oder der Nutzer bejaht beim
  Wieder öffnen „Ist die Stelle wieder da?“. Verglichen wird mit dem vorigen und dem ersten Foto, das strengere Urteil gilt;
  wächst eine Stelle, bietet die App das Abschließen nicht an.
- Aufnahmedatum: aus dem Foto gelesen oder erfragt, änderbar. Ein nicht bestätigtes Datum steht nie als Aufnahmedatum im Brief oder PDF.
- Ohne Dienst-Adresse gibt es kein Beispiel-Ergebnis zum eigenen Foto, sondern die Meldung „zurzeit nicht möglich“.
- Bei jeder Anleitung stehen fest dabei: FFP2-Maske, Handschuhe, Schutzbrille, Brandgefahr bei Alkohol, empfindliche Menschen aus dem Raum, Reiniger nie mischen.
- Reihenfolge auf jedem Befund und jeder Stelle: Dringlichkeit, dann der nächste Schritt (`Rules.nextStep`), dann „Heute tun“. Sind Fachleute nötig,
  steht der Weg zu ihnen (Miete: Vermietung schriftlich; Eigentum: anrufen) immer in „Heute tun“; bei Wasserschaden steht davor Wasser, Strom und Notdienst,
  und zur Miete heißt es: sofort anrufen, dann schriftlich.
- Risse: immer der Satz, dass ein Foto die Tiefe nicht zeigt und wann eine Fachperson für Bauschäden kommen muss, auch bei „Beobachten“.
- „Prüfen“ zeigt groß die wichtigste Stelle: zuerst was nicht warten kann, dann was wächst, dann was fällig ist (`HomeHero`).
- Kein Rat, den Fleck anzufassen, zu wischen oder zu riechen; keine Entwarnung.
- Die App setzt die Dringlichkeit nie herunter, nur hinauf (große Fläche, empfindliche Personen, Wasserschaden).
- Keine medizinische Beratung (Hinweis bei jedem Befund und im Profil). Hinweise zum Mietrecht sind allgemein,
  die Mängelanzeige ist ein Muster, keine Rechtsberatung.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Fotos vor dem Store
Die Beispielbilder sind freie Fotos, zum Teil am Rechner verändert (`BILDNACHWEISE.md`), in der App immer als Beispiel beschriftet. Vor Store-Bildern durch eigene ersetzen:
- Bad: dieselbe Fuge an drei echten Tagen vom gleichen Platz. Schlafzimmer: dieselbe Zimmerecke an drei Tagen, scharf, bei Tageslicht.
- Flur: ein echter alter Wasserfleck an der Decke (das jetzige Bild ist ganz gerechnet).

## Offene Punkte (Niels)
- Anzeigename Murento: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite: Name, Anschrift und Support-Adresse eintragen (`docs/wandklar/`).
- App-ID, App in App Store Connect und die drei Abos anlegen (wie in `docs/EINRICHTUNG.md`).

## Datenblatt (Messlatte 3.0, Regel 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung verlässt das Gerät nur, was hier steht. **Wann:** erst nach der
Zustimmung zur KI-Auswertung und nur, wenn der Nutzer „Auswerten“ tippt; bei Ablehnung nichts. **An wen:** unseren
Vermittler (Cloudflare Worker, speichert nichts) und von dort an den KI-Dienst (derzeit OpenAI). Ein gespeichertes
Ergebnis wird auf dem Gerät wiederverwendet, ohne neuen Versand.

| Feld | Inhalt | Warum |
|---|---|---|
| Fotos | bis zu 4, auf dem iPhone verkleinert (längste Seite 1280 px) und neu als JPEG gespeichert, dadurch ohne Ortsangaben | die Auswertung |
| `app`, `locale`, `region` | App-Kennung, Sprache und Land der App | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung dieser Installation, kein Name | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `services` | Kennung des KI-Dienstes, dem der Nutzer zugestimmt hat | der Vermittler nutzt nur diesen Dienst |
| `user_correction` | nur zusammen mit „Frag nach“ und nur, wenn die App vom Selbst-Entfernen abrät: ein fester englischer Satz mit dieser Entscheidung, ohne Gründe und ohne Angaben zum Haushalt | die Antwort soll der App nicht widersprechen |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `housing` | Miete, Eigentumswohnung oder Haus aus dem Fragebogen | wer zuständig ist |
| `sensitive` | nur, wenn angegeben: Kleinkinder, Lungenleiden, Schwangerschaft, schwache Abwehr | strengere Empfehlung (nie Entwarnung) |
| `room` | Raum der gespeicherten Stelle (z. B. Bad) | typische Ursachen |

Belegt am gebauten Stand: `Tests/DataSheetTests.swift` fängt jede Anfrage ab und vergleicht sie Feld für Feld mit dieser Liste.

Nicht gesendet: die Angabe „Ursache ist behoben“, der Haken „Fachleute“, Umrisse, frühere Flächen, Name, Adresse, Absender- und Empfänger-Angaben für Briefe und PDFs, Aufnahmedatum, frühere Ergebnisse, Antworten im
Ursachen-Check, schon ausgewertete Fotos aus dem Verlauf, Kaufdaten. Ein ohne Netz gespeichertes Foto geht erst zur Auswertung,
wenn der Nutzer an der Stelle „Jetzt auswerten“ tippt. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- `proxy/src/recipes/types.ts` `languageName`: Niederländisch und Polnisch fehlen dort (für Murento im eigenen Rezept gelöst).
- `RoadmapView`: eigenes Symbol je Schritt (hier z. B. Kamera, Wind, Brief).
- Kamera: optional ein halbtransparentes Vorher-Foto als Überlagerung, damit Nachkontrollen aus demselben Blickwinkel
  gelingen (gelöst ist es hier nur über den Hinweis im Titel).
- `ScanFlowConfig`: Kontext auch als Zahl übergeben können (jetzt Text ohne Tausenderpunkt).

## Familien-Baustein (Champion der Familie „Zuhause/Pflege“ mit Handfest, Pfotencheck, Rasenrat, Leichtraum)
Herauslösbar angelegt:
- **Stellen mit Nachkontrolle** (Befund, Verlauf je Stelle, Erinnerung zur Nachkontrolle): später gemeinsamer „Fall-Verlauf“.
- **Selbst nachmessen** (`MeasureSheet`, `setMeasured`): KI-Schätzung durch eigene Messung ersetzen; passt auch für Handfest.
- **Fehlendes Foto gezielt anfordern** (`missing_photo` im Rezept, Karte mit „Nochmal fotografieren“): für alle Apps der Familie.
- `Climate` (Taupunkt, absolute Feuchte, Lüften-Check) bleibt Wandklar-eigen.
