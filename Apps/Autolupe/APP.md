# Rondaro (intern Autolupe, Projekt „fahrzeugcheck“) – Steckbrief

Arbeitsname: **Autolupe** · Untertitel (Vorschlag): „Gebrauchtwagen prüfen mit Fotos“ · Projekt-id `fahrzeugcheck`
Start: 14.12.2026 (Inhaber: „die letzten 23 Apps … genauso abarbeiten“), Konto 2, Zweig `claude/fahrzeugcheck-leitbild` (von `claude/project-thread-hebc7k`).

- **Wofür:** Wer einen Gebrauchtwagen besichtigt, geht mit der App einmal ums Auto, fotografiert die wichtigen Stellen und bekommt
  einen ehrlichen Prüfbericht: Auffälligkeiten mit Sicherheitsstufe und Begründung, Fragen an den Verkäufer, eine Verhandlungsliste
  und die offline entschlüsselte Fahrgestellnummer (Hersteller, Baujahr, Werk, Prüfziffer) im Abgleich mit dem Inserat.
- **Leitbild (Branchenführer):** carVertical (Historien-Bericht nach Fahrgestellnummer), siehe `LEITBILD.md`.
- **Eigene Nische (Apple 4.3):** carVertical verkauft eingekaufte Historien-Daten. Autolupe prüft das Auto, das vor einem steht –
  mit Fotos, Checkliste und KI – ohne Datenkauf, ohne Konto. Beides ergänzt sich, ist aber eine andere Aufgabe.
- **Daten:** Fotos gehen nur zur Auswertung an den Vermittler (`proxy/`, speichert nichts) – Kernfunktion, steht im Datenblatt.
  Alles andere (Autos, Berichte, Notizen) bleibt auf dem iPhone.
- **Preis (Vorschlag, Geld entscheidet der Inhaber):** Monat 6,99 €, Jahr 24,99 €, 3 Tage gratis; gratis immer: eine vollständige
  Besichtigung, Fahrgestellnummer entschlüsseln, Checklisten.
- **Sprachen:** DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil.

## Standardabfrage des Inhabers (koordination/INNOVATIONS_CHECKLISTE.md, beantwortet 18.12.2026)

1. **Worum geht es?** Wer einen Gebrauchtwagen anschaut, geht mit Rondaro einmal ums Auto, macht an 12 Stellen Fotos und bekommt einen verständlichen Prüfbericht: was auffällt, wie sicher das ist, was man fragen sollte, wie viel man nachverhandeln kann.
2. **Problem:** Privatkäufer erkennen Unfallschäden, Rost, abgefahrene Reifen oder einen zurückgedrehten Tacho oft nicht. Eine Prüfung beim Sachverständigen kostet 100–200 € und braucht einen Termin; Historien-Berichte (carVertical, CARFAX) kosten 25–40 € je Auto und sagen nichts über den Zustand heute.
3. **Schwierigkeiten:** Aufregung beim Termin, Verkäufer drängt, man weiß nicht, wo man hinschauen soll, und vergisst Fragen.
4. **Wen betrifft es?** Privatleute, die gebraucht kaufen (in Deutschland rund 6–7 Mio. Halterwechsel im Jahr, KBA), meist 3–6 Autos in wenigen Wochen.
5. **Besondere Fragen:** Wie sicher ist ein Befund aus einem Handyfoto? Wie zeigt man Unsicherheit ehrlich? Wie rechnet man eine Verhandlungsspanne, ohne etwas zu versprechen?
6. **Fehler und Unsicherheiten:** Die KI kann Schäden übersehen oder Spiegelungen für Kratzer halten; schlechtes Licht; Fahrgestellnummern mit Lesefehlern (O/0, I/1). Abgefangen durch Sicherheitsstufe und Begründung je Befund, „nachsehen“ statt „Schaden“ bei Unsicherheit, Prüfziffer bei der Nummer, klaren Hinweis „kein Gutachten“.
7. **Lösung:** geführter Rundgang mit Schablone je Station, Auswertung pro Station, Bericht mit Urteil zuerst, Verhandlungsliste, Vergleich von bis zu 3 Autos, Checklisten für Probefahrt und Vertrag, Nummer offline entschlüsselt.
8. **Wer profitiert?** Käufer (weniger Fehlkäufe, Argumente beim Preis), auch faire Verkäufer (nachvollziehbarer Zustand).
9. **Aufwand:** Kern (Kamera, Bezahlseite, Profil, Sprachen) ist vorhanden; app-eigener Teil ca. 60–80 Stunden Claude-Arbeit (Leitbild, Entwürfe, Bau, 8 Sprachen, Tests).
10. **Kosten:** KI-Auswertung ca. 0,5–2 Cent je Foto-Station über den Vermittler; Apple-Gebühr; keine Datenkäufe.
11. **Dauer:** Testversion seit 15.12. baubar; bis zur Einreichung noch Markenprüfung, Bildschirmfotos und Store-Texte (Plan: Januar 2027).

**Ergänzung (kurz):** Neu ist die Zustandsprüfung vor Ort mit dem Handy statt eingekaufter Vergangenheit; Marktführer verkaufen Historien-Daten, Klagen in Bewertungen: „teuer, leere Berichte“. Bezahlt wird vom Nutzer (Abo, 1 Besichtigung gratis). Größtes Risiko: falsche Sicherheit – deshalb überall Spanne, Sicherheitsstufe und „ersetzt keine Prüfung durch eine Werkstatt“. Wachstum: weitere Länder (8 Sprachen vorhanden), später Partner für Historien-Daten (Hürde Geld/Vertrag).

## Stand 25.12.2026: Umbau nach dem Meisterentwurf

- **Zeichen der App:** das Auto von oben in der Lackfarbe des geprüften Wagens, daneben runde Fotos der Funde mit Linie zum Bauteil und Namen.
  Die Farbe kommt vom ersten Außenfoto oder aus dem Formular; ohne Angabe bleibt das Auto neutral silbern.
  Seit 25.12. abends eine Vektorzeichnung (`Sources/Style/CarShape.swift`) statt des gerechneten 3D-Bildes, in drei Formen:
  Kompaktwagen, Kombi, SUV. Die Form kommt aus dem Namen im Inserat (`CarForm.detect`), sonst Kompaktwagen.
- **Zustimmung:** eigene Seite ohne Symbolkreise (`ConsentView`), Wortlaut aus dem Kern; dieser fragt weiter selbst, falls etwas offen bleibt.
- **Garage:** Am Foto steht der Name des Funds („Riss“), ein Betrag nur einmal: groß darunter als Spielraum beim Preis.
- **Punkt am Bauteil (26.12.):** `Sources/Model/CarPart.swift` setzt den Punkt auf das Bauteil aus der Auswertung (`part`, `side`, Rezept
  Fassung 5). Fehlen die Felder (ältere Berichte), gelten Art und Station, sonst die Station. Die Seite wird nie geraten.
  Vom Kotflügel aus fotografiert sitzt ein Stoßfänger-Fund an der vorderen Ecke vor dem Scheinwerfer, nie auf Scheinwerfer oder Kotflügel; die Scheinwerfer liegen deshalb
  hinter dem Stoßfänger. Die Lupe lässt diese Ecke und die Außenspiegel frei.
- **Zeichnungen (26.12.):** Seitenansichten, Kotflügel und Heckecke in echten Maßverhältnissen (Radstand, Räder, Höhe) mit ausgeschnittenen
  Radhäusern; von oben schauen die Reifen hervor. Keine Marke, kein Modell, kein Logo.
- **Angefangener Rundgang:** groß „6 von 12 fertig“, der Betrag klein als „bisher“.
- **Betrag am Foto:** steht neben dem Ring, nie darauf (`SpotCrop.tagOrigin`); bei sehr großer Schrift nur unter dem Foto.
- **Bericht:** kein Vorspann über den Funden. „Beispiel. Spielraum beim Preis, von der KI geschätzt. Kein Gutachten.“ steht als ein Satz unter der Summe;
  gibt es nur einen Betrag, nennt der Fund darüber nur den Schaden,
  „11 Stellen ohne Fund“ in der Zeile zum Rundgang.
- **Rundgang:** großes gezeichnetes Beispielbild je Station in der Lackfarbe (`StationPicture`, Pfade in `Sources/Style/StationShape.swift`).
- **Vergleich:** am Auto nur rote Punkte; groß der Preis nach Abzug, klein das Angebot, Fotos und Rest im Bericht nach dem Antippen.
  **Bezahlseite:** rote Punkte, die Fotos als Reihe darunter.
- **Zeichen:** Schließen ist überall das Kreuz links, „Beispiel“ steht rechts; an der Lupe steht unten mittig der Name des Funds.
- **Aussehen:** Systemschrift (San Francisco), weißer Grund, Grün für Knöpfe, Rot nur für Funde. Alle Werte in `Sources/Style/Stil.swift`.
- **Beträge:** eine Rechnung (`Sources/Model/Sums.swift`) für Garage, Bericht, Vergleich, Bezahlseite und PDF, mit Tests.
- **Nicht geprüft (28.12.):** „Ohne Fund“ gibt es nur für Beurteiltes (`Inspection.gaps`): Profil vorn und hinten gesehen, Anzeigen bei laufendem Motor
  gesehen, kein Foto-Tipp ohne Fund. Sonst „nicht geprüft“ in App, Bericht, PDF und Vergleich; dort nie ein Vorteil.
- **Nicht weiterfahren (28.12.):** Rote Leuchten und ernste Mängel an der Bremse nach fester Liste in der App (`WarningLamp`, `DriveStop`), nicht nach der KI.
  Gefüllte Fläche mit Achteck und Überschrift; gelb ist eine Zeile mit Dreieck.
- **Handbremse, Service, Ölstand (28.12.):** kein „Nicht weiterfahren“. Zur Handbremse und zur allgemeinen Bremsleuchte fragt die App vor dem Urteil, ob sie
  auch bei gelöster Handbremse leuchtet; erst „Ja“ macht die Handbremse zum Stopp. „Bremse“ ohne Zusatz bleibt bis zur Antwort Stopp, Öldruck immer.
  Gefragt wird nie bei Belag, Bremslicht, Service oder reiner Bremsflüssigkeit. Die KI liefert ab Fassung 6 Farbe und eine feste Kennung (`LampKind`) mit. Sagt nur
  die Kennung Gefahr und ist der Name als harmlos bekannt, fragt die App nach dem Handbuch, statt sofort zu stoppen.
- **Leuchten, Regel (28.12., KI-Anweisung Fassung 9):** „Kein Mangel“ sagt nur der **Name** (feste Listen in `WarningLamp`, der ganze Name muss passen), nie in Rot (außer Gurt,
  Tür, Haube, Klappe: immer rot) und nie mit Störungswort. Die Kennung der KI kann nur verschärfen (`LampSign.level`). Unbekannter Name: Rot = Handbuch-Frage, sonst klären.
  Lenkung (auch Lenkungssperre), Getriebe, Hochvolt, Fahrwerk, Zahnriemen: Rot = Stopp, Gelb = klären, ohne sichere Farbe Frage. Weiß ist eine eigene Farbe. Gleicher Name
  zweimal: Die ernstere Leuchte gilt. Offene Fragen stehen auch auf der Checkliste zur Probefahrt. Sollwerte: Tabelle des Prüfers in `testEveryCommonLamp`.
- **Tür, Gurt, Tank (Lauf 7):** `LampWords` vergleicht ganze Wörter. Ein Wort nennt das Teil, jedes andere muss auf der Füllwortliste stehen; ein fremdes Wort („Seitenairbag Tür“) hebt die Entwarnung auf.
- **Motorleuchte (Lauf 7):** Sagt der Name „blinkt“ oder „Zündaussetzer“, ist es ein Stopp. Sonst fragt die App „Blinkt sie?“ (ein Tipp). Ja = Stopp, übersteht weitere Fotos; Nein entwarnt nicht.
- **Sätze je Gruppe (Lauf 7):** `LampAdvice` wählt nach dem Namen einen festen Satz und den passenden Knopf. Er ändert nie die Stufe. Leeres Elektroauto in Gelb = laden; eine Verneinung („nicht laden“) schließt das aus. Leuchtweite, Kurvenlicht und Lichtassistenten sind keine Birne, Vorglühen hat einen eigenen Satz.
- **Weiteres Foto (28.12.):** löscht keine gesehene Gefahr. Reifen je Achse zusammengeführt, je Achse gilt der niedrigste Wert (`GarageStore.merged`);
  heraus geht es nur durch „nachgemessen“, „Stimmt nicht“ oder „ging aus“. Ein klarer Fund ergibt ab 9 fertigen Stationen auch bei Lücken ein Urteil, im Vergleich aber keinen Vorteil.
- **Derselbe Schaden (28.12.):** `Damage` legt gleiche Funde zweier Stationen zusammen (höherer Betrag); im Zweifel, auch bei zwei Bauteilen einer Ecke, fragt die App und zählt bis zur Antwort einmal.
- **Kennzeichen (28.12.):** Vorschau zum Schwärzen vor dem Senden an Außenstationen und Kofferraum (im Profil abschaltbar). Keine automatische Erkennung.
- **Reifen:** Ein Foto ist keine Messung. Die App nennt nie Millimeter vom Foto, sondern „bitte nachmessen“ und wie das geht.
- **Vergleich:** nur zwei messbare Hinweise („Leichteste Funde“, „Niedrigster Preis nach Abzug“), keine Kaufempfehlung.
- **Bezahlseite und Einstieg** sind eigene Seiten (`LupePaywall`, `WelcomeView`); der Kern bekommt dafür nur den Umgebungswert `paywallPage`.
- **Bilder:** siehe `BILDNACHWEISE.md`.

## Neue Gestaltung zum Testen
Die Garage zeigt vor und während des Rundgangs eine Tafel aller zwölf Stationen (`Sources/Views/WalkBoard.swift`, Regel je Kachel `Sources/Model/StationTile.swift`): acht Kacheln rund um das Auto, innen vier.
Eigene Fotos füllen die Kacheln, sonst die Zeichnung. Grüner Haken nur ohne Fund; „nicht geprüft“ hat ein Fragezeichen und das Wort, ein Fund roten Rand und Namen, die nächste Station Grün mit Kamera.
Antippen: Fund öffnet den Bericht, alles andere den Rundgang an dieser Station.
Schrift in den Kacheln (`Sources/Views/TileWords.swift`): nie abgeschnitten, nie unter 10 Punkt; lange Wörter gehen auf einen Streifen mit mehreren Zeilen und trennen nur an den Stellen aus `tile.breaks`.
Nach dem fertigen Rundgang (`Sources/Views/DamageHero.swift`): Foto des wichtigsten Schadens randlos bis unter die Uhr, darauf die Kapseln „Auto“ und „Auto prüfen“, roter Ring um die Stelle (`SpotFrame`), rotes Schild mit Ort und Art. Darunter groß „Biete 500–900 € weniger“, klein „Verlangt: 12.900 €. Von der KI geschätzt. Kein Gutachten.“, dann „Frag vorher den Verkäufer“ mit der Frage. Lautet das Urteil anders als „nachfragen, dann verhandeln“ (Werkstatt, klären) oder gibt es keinen Betrag, steht das Urteil groß und der Betrag darunter.
Bei mehreren Schäden steht direkt unter dem Foto die nummerierte Auswahl (`DamageList`, die ersten drei); ein Tipp wechselt Foto, Ring, Schild und Frage. Der Betrag sagt „Für 3 Schäden zusammen“. Weitere Schäden stehen als Zeilen darunter. Hat ein Schaden kein Foto, steht an dessen Platz klein das Auto mit den Stellen. Dasselbe Auto mit Nummern und Namen zeigt der Prüfbericht unter dem Betrag (`DamageMap`).
Der Hauptknopf steht fest über der Menüleiste. Der erste Blick füllt genau die Höhe darüber (`DamageFit`, `GarageFit`); alle weiteren Zeilen beginnen erst darunter, darum ist nie eine angeschnitten. Ohne Fund: Urteil, Auto mit dem Stand jeder Station, Angebot.
Die Uhr ist auf dem Foto weiß (`Sources/Style/ClockTone.swift`), dahinter liegt ein dunkler Verlauf; rollt das Foto weg oder liegt etwas davor, gilt wieder die normale Farbe.
Warnleuchten, Profil, Tacho und „nicht geprüft“ stehen ohne Stopp immer ganz da: beim Schadensfoto direkt darunter, sonst über dem Bild. Lassen sie Tafel oder Karte keinen Platz, rücken diese unter Rat und Betrag (`GarageFit`); das Schadensfoto wird niedriger.
Bei „Nicht weiterfahren“: rote Fläche, direkt darunter die Taste „Was jetzt zu tun ist“ (`StopSteps`; keine hinterlegte Nummer, darum kein Anruf), dann jede weitere fahrverbietende Warnung offen mit ganzem Wortlaut (`NoticeRow`), danach eine einzige Liste gleicher Zeilen: der Rest (Airbag, Profil, Tacho, „nicht geprüft“), „Prüfbericht ansehen“, die Schäden in einer Zeile, neuer Rundgang; zuletzt „Kein Gutachten“. Es gibt nur diesen einen Knopf und kein Schadenfoto; Frage, Beträge und Stellen ohne Fund nur im Prüfbericht. Unterwegs steht die Tafel unter den Warnungen (`StopFit`).
Ohne Schadensfoto stehen Angebot und „Kein Gutachten“ zusammen auf einer hellen Fläche.
Zeilen, die die Menüleiste anschneiden würde, erscheinen erst, wenn sie ganz darüber stehen (`lupeFold`, `lupeWholeLine`).
Stufen: Bei „Nicht weiterfahren“ ist nur diese Fläche (`StopLead`) rot; die Tafel ist dann dunkel (`quietFindings`), die übrigen Hinweise ruhige Zeilen mit dunklem Zeichen. Sonst sind Hinweise Zeilen mit Zeichen, fettem ersten Satz und dunklem Rat (`NoticeRow`, Wortlaut vollständig). Ohne rote Fläche ist der erste Satz rot.
Autowahl, Angaben und Fahrgestellnummer liegen hinter dem Namen im Kopf; ohne Stopp stehen beim Rollen weitere Schäden, Stellen ohne Fund, neuer Rundgang, Fahrgestellnummer, voller Name mit Erstzulassung, Kilometern und Ort.
Vor dem ersten Foto (leere Garage, Auto ohne Rundgang) zeigt dieselbe Tafel die zwölf Stellen in kräftigen Zeichnungen, Station 1 in Grün; „gratis“ steht nur da, solange es stimmt.
Reicht ein Foto nicht, liegt neben dem eigenen Foto die Zeichnung „So soll das Foto aussehen“, darunter der Tipp und dass die Station noch nicht als geprüft gilt.
Bei sehr großer Schrift stehen nach dem Rundgang Hinweise, Rat, Betrag und Taste vor den Funden als Liste; vor dem ersten Foto gilt der bisherige Aufbau. Beim unklaren Foto steht die Zeichnung unter den Knöpfen. Umschalten: Profil, letzte Zeile über „Alle Daten löschen“, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Fotos vor dem Store

Alle Schadensbilder sind selbst gerechnet und als „Beispiel“ beschriftet. Für die Store-Seite werden eigene Aufnahmen gebraucht
(ohne Kennzeichen und Personen, Querformat 4:3, schräges Licht):

1. Kotflügel vorn rechts mit Delle über dem Radlauf und Kratzer, Rad ganz im Bild.
2. Eingeschlagener Vorderreifen mit wenig Profil, frontal auf die Lauffläche.
3. Kratzer an einem roten Auto.
4. Delle und Schrammen am Stoßfänger eines silbernen Autos.
