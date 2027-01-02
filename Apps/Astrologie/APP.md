# Aspekta – Astro-Tagebuch (Projekt „astrologie“)

Ordner `Apps/Astrologie`, Projekt/Schema `Astrologie` (so findet die CI die App), Ziel/Modul `Aspekta`, Bundle `com.nielspiter.aspekta`,
App-ID `astrologie`, Abos `astrologie.premium.yearly` / `astrologie.premium.monthly` (Beispielpreise 34,99 € / 4,99 €, 7 Tage gratis).
Proxy-Rezept `proxy/src/recipes/astrologie.ts` (nur Tagebuch-Foto → Stichworte, Szene, Stimmungs-Vermutung, ein Satz).

## Menü
Heute · Horoskop · Tagebuch · Himmel · Profil (normale Leiste ohne Mittelknopf, Design-Prüfung D2)

## Aufbau-Variante (docs/VARIANTEN.md, Welle 3)
| Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| classic (ohne Kamera-Knopf) | keiner (keine Frage) | rows | links | eigene Begrüßung `WelcomeView` (Preis steht dabei), dann planThenMain (Plan-Seite = Geburtsdaten); Startseite „Heute“, im Profil änderbar | eigene Seite `AspektaPaywall` | rings | none | timeline | outlined | capsule, solid | weiß | Systemschrift, semibold |
Abstand (gezählt 15.12.2026): Briefklar 7, Mitklage 8, Bibel 7, Grünteller ≥ 8 Punkte.

## Gestaltung: „Der Winkel“ (25.12.2026)
Leitidee: Zwischen dem Himmel von heute und der eigenen Geburt liegt ein Winkel, und den sieht man. Dunkelblau ist überall Himmel über dem Horizont, die blasse
Hälfte liegt darunter, Orange gehört allein der Geburt (`Style.swift`). Fünf Zeichnungen, alle aus der eigenen Rechnung:
- `AngleDome`: Kuppel auf „Heute“ und in „So gerechnet“, gestellt wie am Himmel des Orts; steht etwas unter dem Horizont, wird sie zur ganzen Scheibe.
  Sie misst im Tierkreis, nicht als Höhe am Himmel; das steht in „So gerechnet“.
- `MonthDisc`: ein Mondumlauf. Jeder Tag steht dort, wo der Mond stand, außen helle, innen schwere Tage. Im Muster ist jeder gezählte Tag einzeln zu sehen, die übrigen treten zurück; darüber groß beide Mittelwerte, die Scheibe ist der Beleg.
- `SkyPanorama`: der Himmel über dem Horizont in Grad, Farben nach dem echten Sonnenstand (`SkyTone`), helle Sterne an ihrer Stelle (`BrightStars`). Planeten mit
  Lichthof sind mit bloßem Auge zu sehen (`Sight`, vorsichtig nach Höhe, Tageslicht, Helligkeit), im Ring nicht.
- `BirthWheel`: der Himmel im Augenblick der Geburt. Alle Planeten beim Namen, außen um die Scheibe mit kurzen Linien (`WheelNames`, Winkel bleiben echt), darunter die Deutung; Zeichen erst mit „Alle zehn Planeten“.
- `LinkDisc`: im Vergleich die drei engsten Verbindungen, nummeriert wie die Sätze darunter, jeder Punkt mit Namen, kräftig nur die gewählte; ganzer Kreis und Rest einen Tipp tiefer.
Fachwörter stehen nie allein: zuerst das Alltagswort („steht günstig zu“, „im rechten Winkel“), danach leise der Begriff („Trigon, 120°“). Antippen nennt Zeichen beim Namen.
Höhen, Winkel und Abstände prüft `Tests/ZeichnungsTests.swift` gegen die Zahlen. Die Mondscheibe ist selbst gezeichnet (`tools/mondzeichnung.py`).

## Fotos vor dem Store
Die Beispielfotos (CC0, eines mit KI erzeugt, `BILDNACHWEISE.md`) genügen für Prüfungen. Für die Store-Bilder fehlen eigene, passende Aufnahmen: Kanal oder Straße im Dezember,
Regen am Fenster, Kaffee am Morgen, Abendessen zu zweit. Vorher wird kein Store-Bild gemacht.

## Datenblatt
| Daten | Verlässt das iPhone? | Wann, an wen | Zweck |
|---|---|---|---|
| Geburtsdatum, -zeit, -ort, Name | nein | – | Berechnung auf dem Gerät (Sources/Astro) |
| Ortssuche (Suchwort; gewählter Ort nur, wenn Apple keine Zeitzone mitliefert) | ja | bei der Eingabe, an Apple (MKLocalSearch, CLGeocoder) | Koordinaten + Zeitzone |
| Tagebuch-Foto (verkleinert) | ja, mit Zustimmung (3 gratis, danach Plus) | beim Tagebuch-Foto, Proxy → KI, nichts gespeichert | Stichworte/Stimmung |
| Tagebuch-Satz, Stimmung, Transite | nein | – | Muster-Bericht auf dem Gerät |
| Kamera-Bild Himmel, Lage-Sensoren | nein | – | Himmel-Ansicht (nicht gespeichert) |
| Standort | nein | – | Himmel und Winkelbild; auf 0,1° gerundet mit Zeitzone und Zeitpunkt gemerkt, nach 12 Stunden oder Zonenwechsel „letzter Standort“; entzogene Erlaubnis und „Alle Daten löschen“ entfernen ihn |
| Sprache, Land des iPhones, Zufalls-Kennung | ja | nur mit dem Tagebuch-Foto, an den Proxy (Sprache auch an die KI) | Antwort-Sprache, Begrenzung je Minute. Kennung und Gratis-Zähler liegen im Schlüsselbund und überleben das Löschen der App; „Alle Daten löschen“ entfernt die Kennung |
| Vergleichs-Personen | nein | – | Synastrie auf dem Gerät; änderbar |
| Alles, was auf dem Gerät liegt | nur in der eigenen iPhone-Sicherung (iCloud oder Computer) | wenn der Nutzer sichert, an Apple oder den eigenen Computer | Umzug auf ein neues iPhone; steht im Profil und in privacy.html |

## Schutz
Altersgrenze 16+ (geprüft am eingegebenen Geburtsdatum), Hinweis „Unterhaltung und Selbstbeobachtung, keine Wissenschaft“ (Heute + Profil), Hilfe-Hinweis bei belastenden
Worten im Tagebuch-Satz oder Foto (`SupportCheck`, 8 Sprachen) und immer erreichbar über eine leise Zeile beim Eintragen und im Profil (`HelpOffer`; im Eintragen fest über dem Knopf, `EntryBar`; auch im gesicherten Eintrag; Krisentelefon des Landes `CrisisLine`, sonst findahelpline.com), keine Aussagen zu Gesundheit, Geld, Tod, Trennung (Texte + Rezept).

## Texte
`texte/de_en.py` (DE + EN) und `texte/<sprache>.json` (fr es it pt nl pl) → `python3 Apps/Astrologie/texte/build.py`.

## Rechnung und Genauigkeit
`Sources/Astro`: Planeten aus gekürzten VSOP87-Reihen, Mond nach Brown (Reihen aus Astronomy Engine, MIT, `Resources/Lizenzen.txt`), scheinbare Orte mit
Lichtlaufzeit, Aberration, Nutation. Gegen Swiss Ephemeris (nur Prüfwerkzeug, AGPL, nicht in der App), 3000 Zufallszeitpunkte 1920–2050:
alle Planeten ≤ 0,006°, Pluto ≤ 0,017°, Mond ≤ 0,003°, Aszendent und Häuser ≤ 0,001°. Auf-/Untergang Sonne und Mond: ≤ 12 s bis 60° Breite,
≤ 90 s bis 80°; in Polarnähe fehlten 2 von 550 Sonnen-Ereignissen, bei denen die Sonne den Horizont nur streift. Nachrechnen: `tools/pruefung/`, feste Werte in `Tests/ReferenzWerte.swift`.

## Tagessatz
`Model/DailyText.swift`: Jeder Winkel des Mondes zum eigenen Horoskop zählt an dem Kalendertag, an dem er genau wird. Einer der drei gewichtigsten trägt den
Tag; zu Geburtsplanet × Winkel gehört genau ein Satz (80 Sätze, dazu 3 ruhige). Die Zeile unter der Kuppel verbindet Winkel und Rat („Mond günstig zu Saturn: gut für Ausdauer“, `TransitText.bridge`: fest nach Winkel und Geburtsstelle, kein Versprechen). Antippen öffnet „So gerechnet“ mit Fachbegriff, Uhrzeit und allen Tipps. Ohne Mond-Winkel (4 % der Tage)
trägt Sonne, Merkur, Venus oder Mars den Satz („in diesen Tagen“). Gemessen an 200 Horoskopen über 90 Tage: 4,0 % Wiederholungen in 30 Tagen, im Mittel
59 verschiedene Sätze in 90 Tagen, 0 Widersprüche zwischen Grund, Satz und Tipps. Sätze sind Anregungen, keine Vorhersagen. `clashes` hängt am Wortlaut:
Wer einen Satz ändert, prüft dort mit.
Derselbe Satz kommt frühestens nach 14 Tagen wieder (`DailyReading.pause`): Tage ohne Mond-Winkel weichen Sätzen der Nachbartage aus
(Test über 60 Tage). Die oben gemessenen Zahlen stammen von vor dieser Regel.

## Eigener Nutzen (Apple 4.3 b) und „Rechnung ansehen“
Horoskope sind bei Apple eine volle Kategorie. Aspekta unterscheidet sich durch drei Dinge: echter Himmel per Kamera (aus Sensoren und eigener Rechnung),
jede genannte Stellung ist nachrechenbar, und das Tagebuch prüft ehrlich, ob Himmel und Stimmung zusammenhängen. `Views/ProofView.swift` zeigt zu jedem Winkel
auf „Heute“ beide Stellen, den Winkel, die Regel und den Stand am Himmel jetzt, und sagt, wo die Rechnung aufhört und die Deutung beginnt.
Der Einstieg zeigt die echte Mondphase von heute (`WelcomeDome`).

## Tagebuch-Tag
Jeder Eintrag hat einen wählbaren Tag; vor 4 Uhr morgens ist der Vortag eingestellt. Die Zeitzone des Eintrags wird mitgespeichert (`zoneID`, nur auf dem Gerät), damit er nach
einer Reise an seinem Tag bleibt. Die Stimmung ist nie vorausgewählt; das Foto gibt nur einen Hinweis. Abzeichen zählen Tage, nicht Einträge.

## Krisentelefone (`CrisisLine.swift`)
Stand 28.12.2026, nur aus Suchauszügen belegt (Seiten der Träger waren in der Arbeitsumgebung gesperrt). **Vor jeder Veröffentlichung auf der Seite des Trägers nachsehen.**
- DE 116 123: gesund.bund.de, hamburg.de · AT 142: telefonseelsorge.at · CH 143: bag.admin.ch · GB, IE 116 123: samaritans.org
- US 988: samhsa.gov, usa.gov · CA 988: canada.ca, 988.ca · FR 3114: sante.gouv.fr · ES 024: sanidad.gob.es
- IT 02 2327 2327 (9 bis 24 Uhr): telefonoamico.it · PT 1411: portugal.gov.pt · NL 0800 0113: rijksoverheid.nl, 113.nl
- BE 1813: findahelpline.com, opgroeien.be; 0800 32 123: findahelpline.com (schwächer belegt, Seite des Trägers noch nicht gesehen) · PL 800 70 2222: gov.pl
- BR 188: cvv.org.br, senado.leg.br · AU 13 11 14: lifeline.org.au, healthdirect.gov.au · NZ 1737: 1737.org.nz, mentalhealth.org.nz

## Foto-Auswertung ohne Adresse
Fehlt im Bau `ProxyBaseURL`, sagt die App „Es wurde nichts verschickt“; kein Eintrag, kein Zähler. Das Beispiel `DemoDiary.json` gibt es nur mit `-shotScan YES` (`AppRecipe.demoResult`).

## Muster-Bericht
Alle Transite jedes Tages, immer mit den heutigen Geburtsdaten neu gerechnet; gespeicherte Schlüssel gelten nur noch, wenn Geburtsdaten fehlen. Geprüft wird nach
14, 28, 56, 112 … Tagebuch-Tagen (zusammen höchstens 5 % zugelassener Zufall) gegen den stärksten Zufallsfund über alle Transite.
Gemessen über alle Berichte bis Tag 112, je 300 Läufe: Zufallsstimmung 1,7 %, träge Stimmung 2 %, Wochentags-Stimmung 3 % Fehlalarm. Ein deutliches echtes Muster
wird nach 14 Tagen in 6–8 %, nach 28 in 88 %, nach 56 in 98 % der Fälle erkannt (100 Läufe).
Der Bericht gehört zu Plus. Zeile, Überschrift, Scheibe und Zahlen kommen aus demselben `PatternReport`; ohne Plus nennt die Zeile nur, wie viele Tage geprüft sind.
Auf der Tagebuch-Seite zeigt die Scheibe die letzten 27 Tage (ein Mondumlauf), im Bericht alle ausgewerteten Tage mit Anfangs- und Enddatum.

## Neue Gestaltung zum Vergleich (`LookVariant.bold`, nur Testversionen)
Startargument `-lookVariant bold` oder Profil, „Gestaltung zum Testen“; im App Store gilt immer die bisherige. Zwei Zustände (31.12.2026): das leere Tagebuch
(`DiaryStart`: Stimmung gleich antippen, darunter der Weg bis zur ersten Prüfung) und „Kein Zusammenhang“ (`PatternNone`: Tage nach Stimmung, nächste Prüfung, was
das Ergebnis nach so vielen Tagen wert ist). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Dazu die Startseite „Heute“ (neu am 2.1.2027 nach einem Entwurf, der im Blindvergleich 3:0 gewann; `TodaySky` in `AngleStage.swift`): Der Nachthimmel reicht von ganz oben
(hinter der Uhr, die hell ist) bis etwa zur halben Seite. Darin Datum und Tagessatz in Weiß, darunter der Mond in echter Phase, groß, rechts und unten angeschnitten, mit „Mond heute“.
Das Bild beginnt erst unter dem Tagessatz, er liegt also nie auf dem Mond; die Schrift richtet sich nach der Länge (`TodayRoom.titleSize`).
Links daneben steht der Geburtsplanet mit Namen („Dein Mars“, `stage.your.*`) und „bei deiner Geburt“, dazwischen eine Linie (günstig durchgezogen, angespannt gestrichelt, nur bei „gegenüber“
mit Wort). Bei „gleiche Stelle“ steht er dicht am Mond mit kurzer Linie (auf dem Mond liegend sah er aus wie aufgeklebt). Die Kugeln zeichnet `StageBall` mit weicher Nachtseite und eigener Oberfläche, Saturn weiter `PlanetBall`. Der Reiter „Tagebuch“ trägt in der neuen
Gestaltung ein Buch. Die Abstände sind nicht maßstäblich, das steht im Bild; nur die Reihenfolge
stimmt (`SkyMap`, Tests `StageTests`). Ohne Winkel oder ohne Ort steht nur der Mond da. Die kleinen Sterne sind Schmuck. Die gerechneten Winkel zeigt „So gerechnet“.
Darunter für jeden Tag dasselbe: ein Satz, warum, mit der Aussage („Gut für Ausdauer“), „Eher tun“ und „Eher lassen“ (Wort leise, Tipp halbfett), die Zeile „Warum, und alle Tipps für heute“ (ohne Winkel
„Mehr Tipps“), der Knopf „Wie war dein Tag?“ (Wahl Foto oder nur Text) und der Schutzhinweis. Der Himmel bekommt die Höhe, die übrig bleibt (`SkyFirst`): Über dem Knopf ist nichts leer, auf dem SE ist er
niedriger. Tagebuch, Ausblick, „Tiefer schauen“ und Teilen beginnen erst unter der Menüleiste, auch am ruhigen Tag. Bei Bedienungshilfen-Schriftgrößen ist der Himmel niedrig, und die Tipps stehen unter dem
Knopf. Im dunklen Aussehen läuft der Himmel unten weich in die Seite aus.

## Bezahlseite
Das Abo heißt überall „Aspekta Plus“; die Kern-Texte mit „Premium“ ersetzt `AppRecipe.coreTexts`.
`Views/AspektaPaywall.swift` ersetzt überall die Kern-Seite (Kern-Haken `paywallPage` in `AspektaApp.swift`): beschriftetes Beispiel als Mondscheibe, zwei Preise,
Folgepreis im Knopf, Datum der Abbuchung und Erinnerung vor Ablauf. Das Beispiel ist erfunden und so benannt, Preise kommen nur von Apple.
`AppRecipe.paywall` (Tabelle Gratis/Plus) ist nur Rückfall.
Gratis bleiben 3 Foto-Auswertungen und 2 Vergleiche; die Zahlen in der Tabelle (`AppRecipe.paywall`) müssen zu `freeScans` und `freeCompanions` passen.
