# Jagd-Karte

**Zweck:** Das eigene Revier mit Grenze, Hochsitzen, Strecke und Sichtungen auf einer Apple-Karte im iPhone; vor dem Ansitz
zeigt die App, welcher Sitz zum Wind passt, dazu Büchsenlicht und Mond. Kein Konto, alle Einträge nur auf dem Gerät.

**Zielgruppe:** Jägerinnen und Jäger in Deutschland, Österreich und der Schweiz: Pächter, Begehungsscheininhaber, Jungjäger.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/JagdKarte` / „Jagd-Karte“ (Arbeitsname, Marke prüfen) |
| Bundle-ID | `com.nielspiter.jagdkarte` |
| Proxy-ID | keine (`jagdkarte` nur als Kennung im Kern; keine KI, kein Proxy-Rezept) |
| Abos | `jagdkarte.premium.yearly` (Vorschlag 22,99 €, 7 Tage gratis), `jagdkarte.premium.monthly` (2,99 €); **kein Wochenabo** |
| Preis-Grund | Preis-Regel: Leitbild Jagdgefährte PLUS 24,99 €/Jahr (hunterco.de/pricing, 14.12.2026), bis 10 % darunter; Umfeld Waidly einmalig 12,99 €, onX 34,99 $/Jahr |
| Gratis | 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt, „Welcher Sitz passt heute?“, Streckenliste als Text |
| Premium | unbegrenzt Reviere und Einrichtungen, Strecke je Sitz, Streckenliste als Tabelle (CSV); Wind aus Apple Wetter ist gratis |
| Aufbau (Vorschlag für `docs/VARIANTEN.md`) | eigene feste Leiste mit schwarzem Plus (statt der Kern-Leiste), Blätter mit runden Ecken über der Karte, eigene Begrüßung und Bezahlseite; Kern-Werte: dock · segments · tiles · mittig · planThenMain · comparison · calm · none · cards · outlined · capsule, solid · grouped · default, bold (Abstand zu den vergebenen Zeilen neu prüfen); strenge Gestaltung `system = .premium` |
| Schrift | San Francisco (Systemschrift), wächst mit der iPhone-Schriftgröße bis zu festen Obergrenzen (`Sources/Fonts.swift`) |
| Farben | Weiß, fast schwarze Tinte `#111214` für Knöpfe, Gelb nur für Büchsenlicht; Wind als Schrift `#086A44` · `#8F3A00` · `#A81330`, als Fahne `#0F8655` · `#BE5800` · `#CF2440`, immer mit Zeichen (Haken, Halbkreis, Kreuz); Werte für Dunkel in `Sources/Recipe.swift` |
| Leitbild | Jagdgefährte (DACH), Abgleich onX Hunt, Gegner Waidly (`LEITBILD.md`); Entwürfe `entwuerfe/`, Seite https://claude.ai/artifact/EC5T4SgGJZWNZYGr4n7igT |

## Eigener Nutzen (Apple 4.3)
- **„Beste Wahl heute“:** Karte mit der Geruchsfahne an jedem Sitz in der Farbe seines Urteils, darunter genau eine Empfehlung und das maßstäbliche Band des
  Büchsenlichts. Der empfohlene Sitz trägt den schwarzen Ring und in der Übersicht eine deutlich größere Fahne (`PlumeRoom.leading`, nah herangezoomt die echte Länge), die übrigen eine kürzere, blassere;
  knappe und unpassende Sitze sind daneben kleiner, nur umrandet und in blasserer Schrift. Jeder Sitz ist immer beschriftet (`FacilityPin.isNamed`). Unter jedem anderen Sitz steht eine Zeile in derselben Richtung wie das Zeichen: beim Haken
  „Passt bis 16 Uhr“, sonst „Passt ab 16 Uhr“ oder „Braucht N/NO“ (`SeatText.mapLine`, getestet). Anfangs stehen nur die Sitze da. Kirrung, Suhle und Co. (als Zeichen, mit Namen nah herangezoomt und sonst nur, wo nichts überlappt) und eigene Sichtungen erscheinen beim
  Hineinzoomen oder über „Ebenen“ (`LayersSheet`); wer eine solche Einrichtung setzt, sieht sie ab dann. Sichtungen als blankes Trittsiegel (`TraceLayout`: neben Namen und Zeichen, höchstens 16 Punkte versetzt, dichte erst beim Hineinzoomen).
  Einstand und Wechsel kennt die App nicht als Eintrag (offene Idee).
  Stehen in der Übersicht fünf oder mehr andere Zeichen (Kirrung, Sichtungen, Abschüsse), tragen die übrigen Sitze nur ihren Namen (`MapScreen.isCrowded`); Haken, Halbkreis und Kreuz bleiben, die Zeile kommt beim Hineinzoomen.
  Dicht stehende Sitze: Zeichen rücken höchstens 16 Punkte zur Seite, eine Fahne endet vor dem nächsten Zeichen (`PlumeRoom`; in der neuen Gestaltung ohne Mindestlänge, `PlumeRoom.clear`), Namen gehen vor Zeilen.
  Unter dem Lichtband steht der Wind nur dort, wo er dreht; darüber steht „Büchsenlicht bis 16:59“. In der neuen Gestaltung hat das Band statt Punkten kurze Striche genau an den Stunden, die darunter stehen, und die Uhrzeit des Lichtendes beginnt an der Kante zum Dunkel. Der Name eines Sitzes im Revier steht dort nie außerhalb der Grenze (`SeatNames`), eher fehlt er. Nachts ist der Kartengrund farbärmer und durchsichtiger (`MapTone.boldNight`). Unter der Antwort erklärt eine leise Zeile Haken, halben Kreis und Kreuz (`MapSigns`); sie steht in der Luft über der Grenze, auf dem kleinen iPhone rückt das Revier dafür bis zu 6 Punkte nach unten, ohne kleiner zu werden.
  „Am längsten“ nur, wenn es genau einen solchen Sitz gibt. Kartengrund: Apple Standard mit Gelände; `MapTone` nimmt am Tag Farbe heraus und verstärkt die Helligkeitsstufen zwischen Wald, Feld, Wegen und Wasser (Höhenlinien liefert Apple nicht), damit Fahnen und Sitze die kräftigsten Farben sind; nachts gedämpftes Waldgrün und gedämpft blaues Wasser (gedrehter Farbton). So auf Übersichten; hinter Wind und Geruch (Sitz, Abschuss, Ansitz, Bezahlseite, „Ich“) die blasse Fassung (`isCalm`);
  außerhalb des Reviers ein Schleier, auf Luftbildern ein dunkler, dort ist die ganze Kartenseite dunkel (`DarkPage`), weiße Schrift mit dunklem Schein. Karte, Luftbild und Luftbild mit Namen wählt man unter „Ebenen“ an Bildern vom eigenen Revier (auch beim Wählen einer Stelle, mit einem Tipp), beides Apple-Karten.
  Regel (`SeatOutlook.swift`, getestet): Der Sitz muss jetzt passen („knapp“ zählt nicht), dann gewinnt der, der am längsten passt, dann der nähere
  (nur bis 20 km), dann der Name. Aussagen über später nur mit lückenloser Apple-Vorhersage bis zum Lichtende; bei Handwind, ohne Netz oder mit
  Lücke heißt es „Beste Wahl jetzt“ ohne „bis“. Passt keiner, nennt die App den nächsten passenden Sitz mit Uhrzeit oder sagt, dass keiner passt.
- **Ansitz als Zeitplan:** Die Karte sagt, wo es jetzt passt, der Reiter Ansitz, wann: oben eine Zeile zum Büchsenlicht, je Sitz ein Balken über derselben Tagesachse von jetzt bis zum
  letzten Licht, der beste Sitz zuerst und groß mit „Ansitz beginnen“ und seinem Namen im Knopf (nur er mit vollem Balken, die übrigen mit dünner Linie; je Sitz ein Satz wie auf der Karte, keine Wörter im Balken; Strich = Wind dreht; darunter eine Zeile, was die Farben heißen). Morgens, mittags, abends hinter einer eigenen Zeile als ruhige Tabelle ohne Kästen, die Stunden einmal oben. Ohne lückenlose Vorhersage nur das Urteil für jetzt.
- **Büchsenlicht, Nachtzeit (§ 19 BJagdG), Mondphase, Mondauf- und -untergang auf dem Gerät gerechnet**, ohne Netz.
- **Sitz-Karte:** Windrose mit „Wind jetzt“, „Wind 16 Uhr“ an den Zeigern und „Dein Geruch“ an der Fahne (passt der Sitz, ist beides grau, denn Grün heißt an der Rose „guter Wind“), Entfernungsringe 100/200/300 m (Menü, Vorgabe aus), jüngster Eintrag von hier; Hauptknopf „Ansitz beginnen“.
  Läuft hier ein Ansitz: keine Rose, sondern die Fahne jetzt und gepunktet die nach dem Drehen; darunter „Du sitzt seit“ und die Dauer groß mit Lichtstreifen,
  Abschuss und Sichtung als Haupttasten, Beenden leise.
  Passt er erst später, steht „Passt ab 16 Uhr“ groß und „Jetzt knapp“ darunter.
  Aus dem Ansitz für einen anderen Tag geöffnet (`MapFocus.seatDay`), zeigt die Seite dessen Wind und nennt den Tag; statt „Ansitz beginnen“ steht dort „Heute zeigen“.
- **Ich:** unter dem Namen des Reviers Größe und Zahl der Einrichtungen (`Revier.summary`; nach dem Neuzeichnen meldet die Karte die neue Größe), dann ein Sitz mit Ergebnissatz und darunter sein Windkranz (ohne Karte), mit guten Winden, der Zahl der Erfolgstage je Wind (`Tally.wins`: Tage aus eigenen Einträgen
  mit Sitz und Wind, alle Jahre) und in der Mitte allen Erfolgstagen (`Tally.winDays`). Tippen oder die Pfeile zeigen den nächsten Sitz, der Satz öffnet die Strecke. Ohne Einträge
  steht dort, dass noch nichts da ist; Einträge ohne Wind werden gezählt genannt.
- **Eintragen (Plus):** Kartenstück mit der Stelle, an die der Eintrag kommt (Sitz, Revier), darunter Abschuss und Sichtung groß, Einrichtung und Revier
  als ruhige Zeilen. Orte heißen wie Sitz oder Revier, Koordinaten stehen nur außerhalb.
- **Größte Schrift:** Auch Kirrung, Suhle und Co. tragen auf der Karte ihr Zeichen und nah herangezoomt, wo Platz ist, ihren Namen.
- **Ansitz** (`SittingLog.swift`, getestet): merkt sich nur auf dem iPhone Sitz und Beginn, zeigt „Ansitz seit 15:40“ auf Karte, Sitz und Ansitz. Das Plus
  übernimmt solange den Sitz, Beenden trägt den Ansitz unter Strecke › Ansitze ein (änderbar, löschbar, in der Sicherung; auch der laufende). Höchstens einer läuft; ein Wechsel
  beendet den ersten. Nach 16 Stunden fragt die App nach dem Ende, statt es zu erfinden. Keine Ortung, keine Mitteilung.
- **Strecke nach Jagdjahr** mit weidmännischen Namen (Rehbock, Ricke, Überläufer …), Trittsiegel am Ort im Revierbild (nur Reh, Schwarzwild,
  Fuchs, Dachs, Feldhase; Rotwild trägt ein Geweih statt eines Siegels; alle anderen ein neutraler Punkt, bis eine Jägerin oder ein Jäger die Form bestätigt), Streckenliste als Vorlage.
- **Löschen durch Wischen** in der Strecke geht sofort, sechs Sekunden lang steht „Rückgängig“ da (mit VoiceOver, bis man die Seite verlässt). Das Löschen im Formular fragt weiter nach.
- **Eingaben gehen nicht still verloren:** Das Kreuz im Formular fragt, sobald etwas anders dasteht als beim Öffnen (`HarvestInput` und Co. in `Sources/Saving.swift`), beim Zeichnen ab
  zwei Punkten. Scheitert das Sichern, bleibt das Formular offen; außerhalb von Formularen meldet es `RootView` (`MapFocus.reportNotSaved`). Nach dem Neuzeichnen lässt sich die alte Grenze zurückholen.
- **Standort:** iOS fragt erst, wenn man etwas ohne Ort einträgt, ein Revier zeichnet, „Sitz hier“ oder „Mein Standort“ antippt oder die Beispielkarte berührt. Ist er erlaubt, läuft er ab dem Start.
- **Strecke je Sitz** (Premium) aus eigenen Einträgen.

## Datenblatt
Nichts wird an eigene Server gesendet. Standort nur auf dem Gerät. Kartenbild von Apple-Karten (Apple lädt Ausschnitte).
Keine KI, keine Analyse-Dienste, kein Konto. `PrivacyInfo.xcprivacy`: keine gesammelten Daten; Gründe CA92.1 (Einstellungen) und C617.1 (Dateizeiten, liest der Kern).
Wind aus Apple Wetter (WeatherKit, Schalter „Wind aus Apple Wetter“, Vorgabe aus): nur dann geht der auf ~1 km gerundete Ort des Reviers an Apple;
Apple-Wetter-Hinweis (Logo + „Datenquellen“) steht auf Karte, Sitzseite, Ansitz und Windwahl beim Wert; Apples Kartenhinweis bleibt frei, unter Ausschnitten steht „Kartenbild: Apple Karten“, auf der Sitzseite nur, wenn das Bild da ist, sonst „Das Kartenbild fehlt gerade“. In App Store Connect als „Standort (ungefähr), nicht verknüpft, App-Funktion“ angeben.

## Besonderheiten
- Keine Flurstücke, Eigentümer oder Katasterdaten (Rahmen der Steuerung 14.12.2026).
- Ohne Netz: Zeile „Kein Netz, Wind von 9:41“ auf der Karte (`NetState.swift`), fehlende Kartenbilder kommen nach.
- „Jetzt“ heißt ein Wind nur, solange er von jetzt ist (`WindStore.current(at:)`, für Karte, Sitzseite, Ansitz, Windwahl und neue Abschüsse derselbe Wert):
  Ein Apple-Wert gilt 45 Minuten oder bis zum Ende seiner Stunde, danach die geladene Vorhersage dieser Stunde („Vorhersage, Stand 14:05“). Handwind hat bis
  Mitternacht Vorrang und nennt nach einer Stunde seine Uhrzeit. Vorhersagen, die älter als 12 Stunden sind, nennen überall ihren Stand.
  Ein neuer Abschuss übernimmt keinen Wind, der mehr als 3 Stunden neben seiner Uhrzeit liegt; bis 6 Stunden, davor oder danach, bietet das
  Formular ihn mit Uhrzeit an („Wind SW von 18:00 übernehmen?“), sonst „ohne Windangabe“. Es zählt der Abstand, nicht der Kalendertag, für Apple-Wert und
  Handwind gleich; ist der Wind von einem anderen Tag als der Abschuss, steht der Tag dabei. Dafür bleibt der letzte Wert 24 Stunden auf dem Gerät liegen. Unter „Ort, Zeit, Wind“ lässt er sich wählen, auch beim Bearbeiten (`EntryWind`).
  Karte, Sitzseite und „Ansitz“ haben eine gemeinsame Uhr (`AppClock`), gestellt bei jedem Reiterwechsel, Öffnen eines Sitzes und Zurückkehren in die App.
- Sicherung einlesen: Die Meldung (`Backup.Report.text`) nennt auch, was nicht übernommen wurde, etwa einen laufenden Ansitz, wenn hier schon einer läuft.
- Die Länge der Geruchsfahne ist ein Bild, keine Messung; das steht unter „So rechnet die App“ (`about.scent`).
- Keine Offline-Kartenpakete (MapKit bietet das nicht); ehrlich auf Bezahlseite und Hilfe.
- Jagdzeiten erst mit geprüfter Tabelle (Quelle, Fassung, Prüfdatum je Land), bis dahin nicht angezeigt.
- Streckenliste ist eine Vorlage, keine Meldung an Behörden.
- Zweite Gestaltung zum Testen (`LookVariant`, nur Debug und TestFlight, „Ich“ ganz unten „Gestaltung zum Testen“): Bezahlseite mit zwei gerenderten Geländestücken (`BoldGrounds.swift`, Bilder `Resources/Bilder/reviere-*.webp`), so vielen Kanzeln je Gelände, wie laut Text passen (`sitze-*.webp`, höchstens sechs im eigenen Revier), Windfahne in echter Windrichtung an jeder, Namen und „2 Sitze passen“ in deren Farbe linksbündig neben dem Gelände und beiden Preisen nebeneinander. In den Bedienungshilfen-Größen gilt die bisherige Seite ohne Kartenbild. „Ansitz“ beginnt dort mit dem besten Sitz (Name, darunter groß „Passt bis zum letzten Licht“, Büchsenlicht als leise Zeile, Zeitleiste, Knopf), darunter alle übrigen Sitze am Stück und erst danach die Farben; ohne Vorhersage, Lichtzeit oder passenden Sitz gilt der bisherige Aufbau. Auf „Ich“ steht der Sitz als gerendertes Modell (`SeatModel.swift`, Bilder `sitzmodell-*.webp`, `sitzkanzel-*.webp`): Name und Ergebnissatz als eine Überschrift, grüner Bogen für gute Winde, Tage mit Erfolg außerhalb des Bogens, alle acht Himmelsrichtungen. Ist der Wind bekannt, steht dort über der Karte auf deckendem Grund groß der Sitz und „passt bis 16:59“ (`BoldMap.swift`; ohne lückenlose Vorhersage nur „Wind passt jetzt“ mit Wind und Herkunft), an seiner Fahne „Dein Geruch“, wo Platz ist, unten das beschriftete Lichtband (breiter Griff mit Pfeilen zum Ziehen, Windzeichen vor jeder Windangabe direkt unter ihrer Uhrzeit, Zeile darüber notfalls mit kurzem Richtwert-Wort `sit.guide.short`, „dunkel“ und darunter „ab 16:59“ am Ende, Wind unter Jetzt, der gewählten Stunde und wo er dreht) und der Knopf zum Sitz; die Windwahl liegt oben als Windzeichen zwischen Ebenen und Standort. Wie viele Sitze passen, zeigen die Haken auf der Karte und der „Ansitz“. Über dem Blatt bleiben mindestens 34 Punkte (kleines iPhone 29) für Apples Angaben frei (`CreditRoom`), auch unter dem Ring, über dem Revier mindestens 16 zum Titel (kleines iPhone 5). Namen stehen dort nur ganz im freien Kartenfeld (`MapField`) und immer direkt am eigenen Zeichen (4 Punkte), näher als an jedem anderen, sonst entfallen sie (`SeatNames`). Zuerst der empfohlene Sitz, dann die passenden, die später passenden, die übrigen (`MapScreen.nameRank`); erst bekommt jeder seinen Namen, dann die Zeile mit dem Grund, wo Platz ist. Nie steht ein Name auf der Grenze oder einer Fahne (außer nah herangezoomt auf einer Fahne in echter Länge); lieber fehlt er, das Zeichen bleibt antippbar und wird vorgelesen. Ab fünf Sitzen im Bild (`SeatNames.isMany`) heißen in der Übersicht nur noch der empfohlene und höchstens drei weitere passende beim Namen (`SeatNames.leading`, die am längsten passenden), ohne Zeile, der empfohlene groß und halbfett, die übrigen Namen kleiner und grau; die übrigen passenden und die knappen sind klein ohne Namen, unpassende ein kleiner Kreis mit Kreuz (`Role.silent`). Antippen oder Hineinzoomen nennt den Namen, VoiceOver nennt alles; die Fahnen neben dem empfohlenen sind kurz. In der Übersicht endet jede Fahne vor der Grenze ihres Reviers und im freien Kartenfeld (`PlumeRoom.inside`), nur die des empfohlenen behält dicht an der Grenze einen kurzen Rest; nah herangezoomt zeigt sie ihre echte Länge. Bis vier Sitze behalten alle ihre Namen. Neben einer Empfehlung bleibt von unpassenden Sitzen nur ein kleines Kreuz in hellem Kreis, im selben Rot wie in der Legende und in jedem anderen Zustand, ohne Fahne, sein Name klein und nur, wo nach allen anderen noch Platz ist (`FacilityPin.role`; Tippfläche 52, vorgelesen werden Name und Grund; nah herangezoomt und beim geöffneten Sitz steht der Name wieder da), passende sind etwas größer, knappe kleiner und mit Namen in normaler Schrift, beide bekommen ihren Namen notfalls auf einer Fahne oder dichter an der Grenze (ginge einer leer aus, wird neu verteilt, der am stärksten eingeengte zuerst); passt keiner, stehen ab fünf Sitzen nur der nächstliegende und höchstens drei weitere, die später passen, mit Namen da, bei wenigen alle. Der empfohlene oder nächste Sitz ist immer beschriftet; auf dem kleinen iPhone sind Zeichen und Namen dann eine Stufe kleiner. Auf dem kleinen iPhone sind Kopf, Blatt und Ränder knapper, damit das Revier höher wird. Solange niemand die Karte bewegt, deckt der Schleier fremde Ortsnamen fast zu (`hidesPlaces`; abschalten lässt Apple sie nicht). Ohne Büchsenlicht heißt es „dunkel, nur der Wind passt“, nicht in Grün, und unter den Sitzen „Wind passt“. Passt keiner, steht das ebenso groß oben. Die Karte fragt dort ohne bekannten Wind mit einem Ring aus acht Feldern um das Revier (`WindAsk.swift`; bei sehr großer Schrift und auf dem kleinen iPhone ab großer Schrift mit einem Knopf); passt kein Sitz, nennt das Blatt den, der am nächsten dran ist (`SeatRanking.nearest`), und in Worten den Wind von jetzt und den, den er braucht („Wind aus Osten, Stärke 3 / Passt nicht. Braucht Wind aus N oder NO“), und auf der Karte trägt er den Ring. Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Offene Punkte
- Name im App Store und Marke prüfen (Niels). Name und Anschrift in `docs/jagdkarte/privacy.html`, Support-Adresse in `support.html` (Niels).
- App-ID und zwei Abos in App Store Connect (Niels, `docs/EINRICHTUNG.md`).

## Wünsche an den Kern
- `CoreSettingsView` ohne KI-Abschnitt für Apps ohne Foto-Auswertung (Jagd-Karte baut deshalb eine eigene Profilseite).
- `CoreServices` ohne `AnalysisClient`/`freeScans` für Apps ohne KI (heute `freeScans: 0`, `usesAI: false`, Client ungenutzt).
- Schließen-Kreuz der Bezahlseite wächst bei größter Schrift über seinen Kreis hinaus.
