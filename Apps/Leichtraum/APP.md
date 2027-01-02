# Leichtraum

**Zweck:** Zimmer, Schrank oder Ecke fotografieren und einen ruhigen Ausmist-Plan bekommen: Zonen, für jedes Ding
eine Hilfsfrage und vier Stapel (behalten, verkaufen, spenden, weg), entscheiden tut der Mensch, und kleine
Aufgaben mit Uhr, Zone für Zone. Am Ende zeigt ein Nachher-Foto, was sich verändert hat.

**Zielgruppe:** Menschen, die sich zu Hause zu voll fühlen, vor einem Umzug stehen oder einfach mehr Ruhe wollen,
aber keine Zeit für ein ganzes Ausmist-Wochenende haben.

| Was | Wert |
|---|---|
| Anzeigename | Leichtraum |
| Bundle-ID | `com.nielspiter.leichtraum` |
| Proxy-ID | `declutter` (`proxy/src/recipes/declutter.ts`) |
| Abos | `leichtraum.premium.yearly` (26,99 €, 10 % unter Clean AI mit 29,99 € im Jahr, der stärksten Foto-Ausmist-App; 7 Tage gratis), `leichtraum.premium.monthly` (5,99 €, unter „Zimmer aufräumen“ mit 6,99 €). Kein Wochenabo, kein Einmalkauf (Entscheidung Niels, 2026-11-28). Quelle: `docs/branche/funktionen/Leichtraum.md`, Stand 2026-11-28, prüfen bis 2027-05-28. |
| Gratis | 3 Raum-Analysen; Nachher-Fotos zählen nicht mit und gehen auch, wenn die drei verbraucht sind |
| Aufbau | Feste Leiste mit eigenen Zeichen; eigene erste Seite, zwei Fragen als große Textzeilen (`QuestionsPage`), Ablauf, App; eigene Bezahlseite (`LeichtPaywall`); Analyse und Zustimmung ruhig mit Haarlinien; kein Kamerarahmen. Gestaltung: `LEITBILD.md` |
| Farben | Weiß und Tinte `#14151A`, Zitronengelb `#F6EE2B` nur für den Hauptknopf |

## Eigener Nutzen
- Raum in 2 bis 5 Zonen mit Namen aus dem Foto; geschaffte Zonen verschwinden aus dem Foto, bis nichts mehr übrig ist.
  Die Lage der Zonen (`left`, `top`, `width`, `height` in Prozent) liefert der Vermittler ab Fassung 2; ohne sie bleibt das ganze Foto stehen.
- Kleine Aufgaben mit Zeitspanne und Grund („weil diese Fläche am schnellsten frei wird“), die erste ist die leichteste.
  Aufgaben lassen sich streichen und selbst hinzufügen, Zonen umbenennen.
- Je sichtbarem Ding eine Hilfsfrage und ein Vorschlag; der Mensch entscheidet, ein Ding je Seite, vier Stapel, zurücknehmbar.
  „Das bleibt“ merkt sich die App für die nächsten Fotos. Kein Geldbetrag, höchstens „könnte etwas wert sein“.
- Ehrlich: „nicht sicher erkannt“ je Ding, Hinweis, wenn geschlossene Schränke nicht zu sehen sind; schlechte Fotos werden mit Tipp abgelehnt und zählen nicht.
- Blöcke mit Uhr, Schritten zum Abhaken und Erinnerung; ist die Zeit um, fragt die App, ob die Aufgabe geschafft ist; Serie mit erlaubtem Pausentag, nie beschämend.
- Dinge erscheinen freigestellt. Das rechnet das iPhone selbst (Vision), dafür wird nichts übertragen; ohne saubere Kontur bleibt der Fotoausschnitt.
- Vorher/Nachher mit Schieberegler. Die KI bekommt beide Fotos; Veränderungen nennt die App nur, wenn die KI denselben Raum sicher erkennt, sonst fragt sie.
  „Geschafft“ ist ein Raum nur, wenn alle Aufgaben abgehakt sind oder der Mensch es sagt.
- Vorsicht: Batterien, Medikamente, Gas und Brennbares, Farben und Chemie, Geräte, Datenträger, Papiere, Erinnerungen und Fremdes schlägt die App nie zum Entsorgen vor, sondern sagt, wohin damit.
  Weiß die KI nicht, was es ist, heißt es „Frag im Zweifel beim Wertstoffhof nach“, nie „Entsorgen“ oder „Spenden“.
- Liste der Stapel je Raum und Liste aller losgelassenen Dinge zum Teilen, immer frei.

## Abgrenzung
- Zu Wiederwert und Verkaufsklar: dort steht der Verkauf im Mittelpunkt (Preis, Marktplätze, Inserat). Hier geht es
  um Ordnung und Gewohnheit; Verkaufen ist nur einer von vier Stapeln, ohne Preis und ohne Marktplatz.

## Besonderheiten
- Kein Mindestalter. Die KI beschreibt und bewertet keine Personen und gibt dem Raum keine Note.
- Fragebogen: Begrüßung, Warum, Zeit pro Block (5, 15 oder 60 Minuten). Mehr nicht.
- Vor dem ersten Foto die Zustimmungs-Seite des Kerns, mit eigenem Satz „bitte keine Personen oder Unterlagen“.
- „Heute“ mit einer letzten offenen Zone (`Sources/LastZone.swift`): Sie ist ganz zu sehen, das Foto füllt den Platz über dem Knopf; „Boden, wieder Platz“ steht mit Umriss (Beispiel) auf dem Boden, bei eigenen Fotos als Fach darunter.
- „Heute“ in der neuen Gestaltung (`TodayPage`, `TodayPhoto.swift`): Das Raumfoto steht in voller Farbe und randlos bis unter die Uhr. Die Ecke, die dran ist, hat einen gelben, rundum geschlossenen Rahmen und direkt daran ein Schild mit ihrem Namen (`PhotoStage` rechnet Ausschnitt, Rahmen und Schild). Darunter liegt eine Karte mit runden oberen Ecken: Aufgabe, „Schon geschafft: …“, „15 Minuten starten“ mit Kamera-Knopf, „Dauer ändern“ und „8 weitere Aufgaben“ (ohne die gezeigte). Verworfen: den Rest milchig aufhellen oder abdunkeln, das sah wie ein Ladefehler aus. Auch bei eigenen Fotos liegt hier keine graue Fläche über Geschafftem; das zeigen „Räume“ und der Raum. Die letzte offene Ecke steht freigestellt und groß auf der Seite, wenn ihre Kontur sicher ist, mit denselben Knöpfen an derselben Stelle. Der Schatten des Stuhls liegt an seinen Füßen (`GroundShadow`). Leer, alles abgehakt (Vorher-Foto) und alles fertig (Nachher-Foto) haben dieselbe Karte (`TodayMoment`).
- Ansichten: Heute (Foto mit leeren Fächern, nächste Aufgabe, eine Zeit auf dem Knopf), Räume (Fotos, „Noch offen“), Losgelassen (Dinge mit
  Bild je Ziel, Verlauf, Schritte und Abzeichen), Ich (Warum, Zeit pro Block, Erinnerung, Premium; Zustimmung und Löschen unter
  „Datenschutz und Hilfe“).

## Fotos vor dem Store
Die Beispielbilder (Zimmerecke und Küchenschublade, je vorher und nachher) sind seit dem 25.12.2026 mit KI erzeugt und als „Beispiel“
beschriftet (`BILDNACHWEISE.md`). Wer sie tauscht, misst die Lagen in `DemoPlan` und `DemoDrawer` (je Sprache, acht Dateien) samt Umriss (`outline`, `label`) und Streifen (`band`) und die Schnitte in
`Welcome.swift` neu.

## Offene Punkte
- Vermittler `declutter` Fassung 5 veröffentlichen, **bevor** ein neuer Bau hochgeladen wird (Vergleich mit zwei Fotos, feste Gefahrgruppe je Ding, acht Sprachen). Danach Lage der Zonen, die Gefahrgruppen (auch Gas, Feuerzeug, Medikament) und den Vergleich an 20 echten Fotos prüfen.
- Store-Texte, App-Texte und Hilfeseiten in FR, ES, IT, PT, NL und PL von Muttersprachlern gegenlesen lassen (`docs/store-texte-sprachen.md`).
- Quellen der Vorsicht-Sätze im Original nachlesen (bisher nur Suchauszüge, siehe unten).
- Name, Anschrift und Support-E-Mail in `docs/leichtraum/privacy.html` und `support.html` (Niels).
- Markenprüfung des Namens (Niels).

## Wünsche an den Kern
- Kamerarahmen „wie beim letzten Foto“ (halbdurchsichtiges Vorher-Foto als Hilfe für dieselbe Perspektive).

## Datenblatt (was das iPhone verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden, erst nach der Zustimmung und nur beim Tippen auf
„Auswerten“, über den Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (OpenAI) geschickt:

| Feld | Wann | Inhalt |
| --- | --- | --- |
| Foto | jede Auswertung | verkleinertes JPEG, ohne Ortsangaben |
| Vorher-Foto | nur beim Nachher-Foto | zweites Bild derselben Anfrage, verkleinertes JPEG; das Nachher-Foto ist das erste |
| `description` | nur wenn eingetippt | freier Text zum Raum, höchstens 300 Zeichen kommen bei der KI an |
| `session_minutes` | jede Auswertung | gewählte Blocklänge (5, 15 oder 60) |
| `goal` | wenn im Fragebogen gewählt | Ziel (space, calm, moving, time, guests) |
| `always_keep` | wenn vorhanden | Namen von Dingen, die der Mensch gegen den Vorschlag behalten hat, die neuesten zuerst, zusammen höchstens 300 Zeichen; einsehbar und löschbar unter „Ich“, „Was immer bleibt“ |
| Sprache und Land | jede Auswertung | Sprache der App, Land laut iPhone |
| Zustimmung | jede Auswertung | Name des Dienstes, dem zugestimmt wurde (`services`) |
| Geräte-Kennung (`X-Device-Id`) | jede Auswertung | zufällig, ohne Bezug zur Person, nur zur Begrenzung der Anfragen |
| `phase`, `space_name`, `before_summary` | nur beim Nachher-Foto | „after“, Raumname, kurze Beschreibung vom Vorher-Foto |

Geprüft mit abgefangener Anfrage: `Tests/VersandTests.swift`; vom Eintreffen beim Vermittler bis zur Nachricht an die KI: `proxy/test/declutter.test.ts`.
Ohne Adresse des Vermittlers öffnet sich die Kamera nicht; die App sagt das, nichts wird gespeichert oder gezählt.

Nicht gesendet: Stapel-Entscheidungen, Serie, Zeiten, Erinnerungen, Fotos anderer Räume. Urteilsfärbende Angaben gibt
es nicht; `always_keep` lenkt nur die Vorschläge Richtung „behalten“. Noch am gebauten Stand zu prüfen (A17 bis dahin
„teilweise“): kein Aufruf vor der Zustimmung, keiner nach Ablehnung, keine Fotos in Fehlerprotokollen des Vermittlers.

## Vorsicht-Regel: Quellen (Stand 28.12.2026)

Zwei Seiten prüfen, die vorsichtigere gilt, keine hebt die Warnung der anderen auf:

1. Die KI meldet je Ding und Aufgabe eine feste Gefahrgruppe (`hazard`): Gas/Druckbehälter, Batterie, Farbe/Lösemittel, Chemie, Medikament, Elektro,
   Leuchtmittel, Brennbares, Munition, keine, unsicher. Ein unbekannter Wert zählt als „unsicher“. „Keine“ entwarnt nicht (siehe 3).
2. Das iPhone prüft den Namen selbst (`Sources/Care.swift`, Wortlisten je Sprache in `Resources/Care.json`): ganze Wörter und ihr Zusammenhang
   („Pile di riviste“ ist ein Stapel, „Pile scariche“ sind Batterien). Der Vermittler fängt nur die klarsten Fälle.
3. „Entsorgen“ und „Spenden“ bleiben nur stehen, wenn das Ding außerdem in der festen Harmlos-Liste steht (`harmless` in `Care.json`: Kleidung, Bücher, Papier,
   Geschirr, Spielzeug, Möbel, Textilien, Deko, Handwerkzeug). Es zählt das Hauptwort („Boot wax“ ist Wachs), Behälter zählen nur, wenn sie klar leer oder für
   Essen und Trinken sind. Sonst steht der Satz zum Nachfragen da. Steht das Ding in der Liste, behält es den Vorschlag auch bei „unsicher“.
   „Verkaufen“ gilt wie „Spenden“, nur „Behalten“ bekommt bei unbekannten Dingen keinen Satz. Warnwörter (`block`: Thermometer, Hülsen, Säure, Blei, Asbest …) sperren
   jede Entwarnung. Lampen und Dinge mit fester Batterie oder Heizung (Blinkschuhe, sprechende Puppe, Heizdecke) bekommen den Satz für Geräte.

Messung am 28.12., Wortlisten allein, die KI meldet „keine“, acht Sprachen. Jede Probe wurde vor ihrer ersten Messung geschrieben, danach wurden die Listen ergänzt;
nur die erste Messung sagt etwas über neue Wörter aus. „Ohne Hinweis“ = gefährlich oder unklar, aber kein Satz; „unnötig“ = harmlos, aber ein Satz.

| Probe | ohne Hinweis, zuerst | unnötig, zuerst | nach dem Ergänzen |
| --- | --- | --- | --- |
| Dritte (104 / 152; Stand davor: 99 von 104 ohne Hinweis) | 0 von 104 | 2 von 152 (Wortliste in Kenntnis der Probe geschrieben) | 0 und 1 |
| Vierte (104 / 152) | 0 von 104 | 58 von 152 | 0 und 1 |
| Fünfte (96 / 152) | 7 von 96 | 16 von 152 | 0 und 3 |
| Sechste (96, nur Gefährliches mit harmlosem Wort im Namen) | 14 von 96 | – | 0 |
| **Ungesehene (96 / 152), nach den Warnwörtern** | **4 von 96** | **23 von 152** | 0; harmlose Wörter bewusst nicht ergänzt |

Ein anderer Prüfer maß vor den Warnwörtern mit eigener Liste 1 von 100 ohne Hinweis und 9 von 96 unnötig.

Das Ziel (0 ohne Hinweis, höchstens 5 von 100 unnötig) ist bei neuen Wörtern also nicht belegt, nur bei den eingetragenen. Die Meldung der KI kommt als zweite Seite
dazu und ist noch nicht an echten Fotos geprüft.

Genannt wird je Land nur, was belegt ist; sonst „Frag bei der örtlichen Sammelstelle“. **Alle Quellen: nur Suchauszug**, die Seiten selbst
ließen sich in der Arbeitsumgebung nicht öffnen.

| Satz | Länder | Quellen (nur Suchauszug) |
| --- | --- | --- |
| Medikamente: Apotheke, viele nehmen sie zurück | FR, ES, PT, IT, NL, GB | ordre.pharmacien.fr, ecologie.gouv.fr; sigre.es, miteco.gob.es; deco.proteste.pt (Valormed); altroconsumo.it, quifinanza.it (nur zweite Hand); rijksoverheid.nl; lincolnshire.icb.nhs.uk, cpe.org.uk |
| Medikamente: Apotheke oder örtliche Sammelstelle | AT, PL | oesterreich.gv.at, wien.gv.at; gov.pl/web/zdrowie, wroclaw.pl |
| Medikamente: in der Apotheke oder örtlich fragen | DE und alle übrigen | DE: umweltbundesamt.de, arzneimittelentsorgung.de (je Gemeinde verschieden); US: fda.gov (verschieden) |
| Batterien: Geschäfte, die welche verkaufen | DE, CH, FR, ES, IT, NL, PL | verbraucherzentrale.de; bafu.admin.ch, inobat.ch; service-public.gouv.fr (F35212); miteco.gob.es; erp-recycling.org (2019); rijksoverheid.nl; pro.rp.pl (Geschäfte über 25 m²) |
| Batterien: örtliche Sammelstelle fragen | AT, GB, PT, US und alle übrigen | nicht eindeutig genug belegt |
| Geräte: Wertstoffhof, große Elektro-Geschäfte | DE | verbraucherzentrale.de |
| Geräte, Farben: örtliche Sammelstelle fragen | alle übrigen, Farben überall | je Ort verschieden |
| Gas, Spraydosen, Feuerzeuge, Brennbares, Unklares: beim Wertstoffhof fragen | überall gleich | je Ort verschieden, deshalb nur „frag nach“ |
| Munition (eigener Satz): liegen lassen, Polizei anrufen; FR auch Gendarmerie, ES auch Guardia Civil | überall gleich | DE: anwalt.de, anwalt-suchservice.de, helpster.de (nur zweite Hand); CH: Armee; GB: Polizei Northamptonshire, Dorset; FR: Präfekturen; ES: Guardia Civil (062); AT, IT, PT, NL, PL, US nicht belegt |
| Datenträger, Papiere, Fremdes, Erinnerungen | überall gleich | keine Rechtsaussage |
