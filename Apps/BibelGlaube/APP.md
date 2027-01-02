# Lucevia (früher Bibel & Glaube)

**Name:** Lucevia in allen Sprachen (Anzeigename, Bezahlseite „Lucevia Plus“, Store), Untertitel je Sprache und Logo in `marke/README.md`.
Ordner `Apps/BibelGlaube`, Bundle-ID, Abo-IDs und Web-Adressen behalten den alten Namen.
**App-Symbol:** stammt aus `marke/logo-gewaehlt-lucevia-hell.png` (Öllampe), nicht mehr aus `icon_motif.py`.

**Zweck:** Täglich in der Bibel lesen, Leseplänen folgen, Verse markieren, Notizen und Gebete festhalten. Still, privat, ohne Konto.

- Zielgruppe: Christen und Suchende im deutschsprachigen Raum (später Englisch mit der Berean Standard Bible).
- Bundle-ID: `com.nielspiter.bibelglaube` · Proxy-ID: keine (die App braucht keine KI und kein Netz).
- Abos: `bibelglaube.premium.yearly` 24,99 €/Jahr · `bibelglaube.premium.monthly` 3,99 €/Monat · 7 Tage Gratis-Test · kein Wochenabo.
  Preis nach der Preis-Regel (Leitbild gratis → bezahltes Umfeld Scroll The Bible / Bible Chat, `LEITBILD.md` Abschnitt 5);
  „Schon erledigt“, Einspruch möglich.
- Gratis für immer: ganze Bibel lesen, Vorlesen, Vergleichen, Suche, Tagesvers, ein Leseplan gleichzeitig, Markieren, Lesezeichen, bis zu 5 Notizen, ein Gebetsanliegen.
  Mit Abo: mehrere Lesepläne gleichzeitig, Notizen und Gebetsanliegen ohne Grenze, Notizen als Text teilen.
- Texte: acht vollständige, gemeinfreie Übersetzungen, je Sprache eine (`LIZENZ.md`).
- Markenzeichen: das aufgeschlagene Buch als gerechnetes Bild (`BookPicture`, `BookScene`, Dateien `Resources/Buch/*.webp`, selbst mit Blender gerechnet, keine fremden Bilder). Oben stehen die Kapitel des Tages (`BookLeaf`): golden = gelesen, blau = jetzt dran, weiß = offen. Tipp auf ein Blatt liest oder hakt ab, Tipp auf das Buch öffnet „Ich“. Aufbau: ein Grundbild je Anzahl (1 bis 7) und ein durchsichtiges Bild je Blatt und Zustand; die Lage der Zahlen steht in `BookTips` (aus derselben Rechnung).
- Auf den Buchseiten steht je App-Sprache der gemeinfreie Bibeltext dieser Sprache, immer als durchsichtige Ebene über dem leeren Buch (`buch-einstieg-text-<Sprache>`, `buch-geschafft-text-<Sprache>`, für „Heute“ `buch-text-<Sprache>`, für „Pläne“ `mappe-text-<Sprache>`). Stehende offene Blätter sind weiß und leer.
- Eine Bedeutung je Farbe: Gold und Gelb heißen nur „gelesen“, Blau „jetzt dran“ oder antippbar. Markierungen haben deshalb Türkis statt Gelb, Einträge ohne Farbe sind grau.
- Dieselbe Sprache im Kleinen: `LeafCell` (Tage, Kapitel), `LeafStrip`, `LeafMark`.
- „Ich“: die ganze Bibel als geschlossenes Buch von der Seite (`GiltBook`, `GiltEdge`, `buch-schnitt-weiss/-gold`): Der Schnitt ist golden, wo Kapitel gelesen sind. In der neuen Gestaltung ist die Bibel aufgefächert (`FanBook`, `faecher-*`, selbst mit Blender gerechnet): 66 Blätter, eins je Buch, ganz golden = ganz gelesen, vom Rand her golden = begonnen (mindestens ein Viertel, damit ein Kapitel zu sehen ist). „Gespeichert nur auf diesem iPhone“ steht dort gleich unter der Zahl, die Bibelstelle über dem markierten Vers. Darüber groß die Zahl der gelesenen Kapitel mit dem Stand in Kapiteln und Büchern (führt zu „Alle 66 Bücher“: zwei Spalten nach Testament und Gruppe, je Buch Name, Stand „9/50“ und Schnitt, Stift = eigene Markierung oder Notiz), darunter die bis zu drei zuletzt gelesenen, noch nicht fertigen Bücher mit vollem Namen und ihrem eigenen Schnitt, die jüngste Markierung in ihrer Farbe, Gebete und die Lesetage der letzten sieben Tage als Blätter. Die Herkunft der Texte steht in den Einstellungen. „Markierungen und Notizen“ zeigt je Buch die Verse selbst in ihrer Farbe (`MarkedVerse`). Datum, Serie, Lesetage, die letzten fünf Wochen als Blätter und die Abzeichen als Lesebändchen (blau = erreicht, Umriss = offen mit Stand, keine Schlösser) stehen unter „Lesetage und Abzeichen“. `TabbedBook` wird nicht gezeigt.
- Haarlinie an Kopf und Fuß nur, solange Inhalt darunter durchrollt (`scrollEdges`, `bottomAction`, `bottomBar`, `subPage`).
- Die Bezahlseite des Kerns ist nirgends erreichbar: Er öffnet sie nur aus Foto-Ablauf und Kern-Einstellungen, beides nutzt die App nicht; `-showPaywall` zeigt die eigene.
- Lesen: große Stelle als Titel, Versnummern in der Randspalte, Markierung als eine runde Fläche, gewählter Vers als ruhige graue Fläche derselben Form (`MarkerGround`), im Plan-Tag unten dessen Kapitel, am Ende des Kapitels „Gelesen, weiter mit …“.
- Pläne: ein Buch, dessen stehende Blätter die Tage sind (`PlanBook`, `mappe-*`; bis sieben Tage `BookPicture`, ab 41 Tagen stehen 30 Blätter für mehrere Tage). Laufen weitere Pläne oder ist einer fertig, ist das Buch kleiner (264 pt), damit sie im ersten Bild stehen. Darunter groß die Stelle von heute („Psalm 23 bis 25“), leise „Tag 5 von 30“ und „noch 25 Tage“, dann nur die laufende Woche als antippbare Blätter unter dem Wochentag (`PlanWeek`), „Morgen“, „Alle Tage“ und genau eine Hauptaktion („Psalm 23 lesen“, wie auf „Heute“). Rückstand in Worten: „Tag 5 und 6 offen“, genauso viele blaue Blätter im Buch und die Zeile „Plan ab heute fortsetzen“ (Rückfrage nennt die Folgen); „Heute“ zeigt Tag und Zahl der offenen Tage in einer Zeile. „Neuer Plan“ ist das Plus oben und eine eigene Seite, sie beginnt mit einer Empfehlung für den Anfang (`PlanCatalog.starter`). Ohne Plan liegt hier das Buch des empfohlenen Plans mit „Plan beginnen“. Gratis-Grenzen (ein Plan, fünf Notizen, ein Gebet) stehen als „Plus“ da, bevor jemand tippt.
- Entdecken: ein großer Vers zum Thema des Tages im dunkelblauen Teil eines Buchbildes, darunter frei das Buch. Je Thema ein eigenes Bild, Buchseiten als Landschaft (`buch-thema-<thema>.webp`, `VerseTopic.bookPhoto`), kein Abdunkeln nötig. Darunter die weiteren Themen, jedes mit einem eigenen Fotomotiv ohne Buch (Fenster, Hütte im Wald, Horizont, Steg am See, Gerste, zwei Tassen, Gartentor, Brücke; `bild-<thema>-klein`, aufgehellter Ausschnitt) und einem ganzen kurzen Vers. Die Seite eines Themas zeigt dasselbe Foto groß (`bild-<thema>`, `VerseTopic.photo`). Suche oben rechts.
- Segond 1910: Verszeilen der Dichtungsbücher stehen als Zeilen (`Bible.lines`), weil jede groß beginnt. Nur Anzeige, Text und Dateien unverändert.
- Neuer Plan: je Plan ein kleines geschlossenes Buch, so dick wie der Plan lang ist (`plan-<Tage>.webp`, `PlanThumb`); den Hinweis auf Plus gibt es einmal oben als Satz.
- Dunkel: schwacher Lichtfleck unter dem Buch (`GroundGlow`), darauf ist sein Schatten zu sehen.
- Bibelverse stehen überall in der Leseschrift (Literata), alles andere in der Systemschrift.
- Gebete liegen unter „Ich“.
- Unterseiten: eigener Kopf (`subPage`), Wischen vom Rand bleibt über `SwipeBack` erhalten, im Leser über eine eigene Geste.
- Vorlesen: Stimme des iPhones, ohne Internet; geht auf Pause, wenn die App in den Hintergrund geht (kein Hintergrund-Ton angemeldet).
- Lesetag und gelesenes Kapitel: letztes Kapitelende gesehen und mindestens 15 Sekunden geöffnet (nicht, solange vorgelesen wird; auf Pause schon), ganz gehört (ab Vers 1, ohne Sprung), im Plan abgehakt oder Vers markiert.
- Haken zurücknehmen löscht nur, was dieser Haken eingetragen hat (`ReadChapter.onlyTicked`, `ReadingLog.untick`): Frei Gelesenes, in einem anderen Plan Abgehaktes und Kapitel eines beendeten Plans bleiben. Nochmals gelesen erneuert das Datum.
- Stelle eintippen: Kurzformen je Sprache in `BookAbbreviations` (die eigene Sprache zuerst, dann Deutsch/Englisch, dann die übrigen). Ist eine Form wirklich mehrdeutig (italienisch „Gn“: Jona oder Genesis), rät die App nicht, sondern bietet alle Stellen an, die es gibt; ebenso fragt sie nach, wenn das Kürzel nur in einer anderen Sprache üblich ist (ganze deutsche und englische Namen öffnen direkt).
  Bereiche („Joh 3,16-18“, „3,16f“, „3,16.18“) führen zum ersten Vers, bei Büchern mit einem Kapitel ist die Zahl der Vers („Jud 5“). „Diese Stelle gibt es nicht“ steht nur, wenn das Buch erkannt ist, sonst „Das habe ich nicht verstanden“.
- Sichern läuft immer über `ModelContext.keep` (`Saving.swift`): Geht es nicht, steht alles wieder wie davor und die App sagt „Nicht gesichert“. Blätter bleiben mit dem Getippten offen.
- Signaturmoment (`GiltRise`): Das Gold steigt vom Buch her am Blatt hinauf (0,6 s), auf „Heute“ beim Abhaken und auf „Tag geschafft“ am zuletzt gelesenen Kapitel. Bewegung reduzieren und Bildschirmfotos: sofort golden. Der Tag mit fünf Psalmen hat sein eigenes fertiges Bild.
- Löschen geht in Listen und bei Gebeten auch sichtbar über „…“ (`RowMenu`), immer mit „Rückgängig“.
- Notiz: nur bei genau einem gewählten Vers. Geänderten Text verwirft das Kreuz nur nach Rückfrage; jede Änderung wird als Entwurf gemerkt (`NoteDraft`). Beendet iOS die App, fragt sie beim nächsten Start „Angefangene Notiz zu … fortsetzen?“. Das gilt auch für den Gedanken auf „Tag geschafft“ (kommt zur Notiz dazu). Ein angefangenes Gebet steht wieder im Feld.
- Aufbau-Variante: eigene Menüleiste mit fünf Reitern ohne Kamera-Knopf (Leitbild-Menü); Einstieg `planThenMain`; Bezahlseite, Einstellungen und Begrüßung als eigene Seiten (Gründe unten).
  Noch keine Zeile in `docs/VARIANTEN.md` (bitte beim Kern-Strang eintragen lassen).
- Daten: nur auf dem iPhone (SwiftData). Kein Teilen über iCloud (Inhaber 13.12.). Teilen eines Verses nur über das Teilen-Menü von iOS.
- Restrisiko ohne Prüfung: Keine Aussage „von einer Bibelgesellschaft geprüft“ oder „theologisch geprüft“; Druckfehler der
  gemeinfreien Vorlage bleiben möglich. Pläne und Einleitungen sind eigene, schlichte Texte ohne Lehraussagen.

- Bibeltexte: `tools/bibel/erzeugen.py` schreibt sie aus den Quelldateien, `tools/bibel/pruefen.py` belegt jedes Zeichen (`LIZENZ.md`). Nie von Hand ändern.
- Markierungen aus der alten Zählung (FR, ES, NL, PL, je ein Vers DE und IT) rechnet `Upgrade` beim ersten Start einmal um (`umrechnung.txt`); fallen zwei auf
  einen Vers, werden Notizen aneinandergehängt (ältere zuerst, bei gleichem Zeitpunkt die frühere Stelle). Der Zeitpunkt der letzten Änderung heißt `VerseMark.changedAt`; unter dem alten Namen `updated` lieferte der Speicher auf dem GitHub-Mac immer den 1.1.2001 (`testNoStoredFieldHidesBehindCoreData`). Vorsorge: Alle bisherigen Uploads zu TestFlight sind gescheitert, die alte Fassung lief auf keinem Gerät.
- Der Start eines Leseplans zählt ebenso als Kalendertag (`PlanEnrollment.startKey`).
- Schriftgröße: „Heute“ und „Tag geschafft“ begrenzen Vers und Stand auf etwa 33 pt, damit in der größten Stufe Vers, Plan, Knopf und Buch auf einen Blick passen; auf der Bezahlseite sind Titel (46 pt), ein Satz Nutzen und die Preise begrenzt, damit sie mit dem Knopf im ersten Bild stehen, der Rest wächst bis zur größten Stufe (`WordFit` hält lange Wörter in einer Zeile), alle anderen Seiten bis „Bedienungshilfen 3“ (`listTypeSize`). Der Bibeltext wächst im Leser über „Aa“ weiter.
- Dunkel: Die großen Buchbilder mit Seiten und Einband sind eigens gerechnet (`-dunkel`: heller Einband, gedämpftes Licht), Umfärben ergab einen hellen Saum. Die einfarbigen Blätter, das Planbuch (`mappe-*`) und die kleinen Planbücher rechnet die App beim Laden um (`BookPixels.toNight`). Lesebändchen kommen ohne dunklen Schlitz zwischen den Seiten heraus.
- Lesetage zählen als Kalendertag („2026-12-22“), nicht als Zeitpunkt: Reisen über Zeitzonen unterbrechen die Serie nicht.
- Texte: nur `werkzeuge/texte.py` und `werkzeuge/sprachen/*.json` ändern, dann `python3 werkzeuge/texte.py`. Französisch und Portugiesisch duzen.

- Erster Start ohne Pflichtfragen (28.12.2026): Begrüßung, ein Tipp, Tagesvers. Die drei Fragen stehen freiwillig unter „Pläne“ → „Passenden Plan finden“ (`PlanFinder`), später ohne die Frage nach der Erinnerung unter „Neuer Plan“; die Erinnerung gilt erst, wenn der Plan beginnt.
- Vers als Bild (`VerseImage`): „Teilen“ auf „Heute“ und im Leser fragt „Als Bild“ oder „Als Text“. Buchbild des Themas, Schrift 76 bis 40 px auf 1080 px Breite; mehrere Verse nur, wenn sie lesbar passen.
- Widget „Vers des Tages“ (Ziel `BibelGlaubeWidget`, App-Gruppe `group.com.nielspiter.bibelglaube`): Die App legt alle 60 Tagesverse der gewählten Übersetzung ab (`WidgetSync`), das Widget rechnet den Tag selbst (`DailyOrder`). Vor dem nächsten TestFlight-Upload bei Apple freischalten: App-ID `com.nielspiter.bibelglaube.widget` und App Groups für beide IDs (`scripts/asc_faehigkeiten.json`).

## Eigene Seiten statt der des Kerns
- Zweite Gestaltung zum Testen (`LookVariant`, nur Debug und TestFlight, Einstellungen unten „Gestaltung zum Testen“): „Heute“ mit großem Vers vor hellem Himmel und dem ganzen Buch (`BoldToday.swift`, dieselben Buchbilder größer) mit den Kapitelzahlen an den Blättern; der Himmel läuft hinter dem Buch in den Grund aus, davor liegt kein Verlauf. Noch ohne Plan sind die Blätter drei Pläne mit ihrer Länge (`BoldBook.plans`), blau ist die Empfehlung, darüber steht „Empfohlen“; alle drei Beschriftungen beginnen gleich weit von der Ecke ihres Blatts (`BookTips.planLabel`). Über der blauen Kapitelzahl steht „Psalm“ oder „Kapitel“ (`BoldBook.word`). Links und rechts vom Buch bleiben 20 Punkte. „Pläne“ (`BoldPlans.swift`, in jeder Schriftgröße): die Stelle von heute groß, gleich darunter das Buch ohne Beschriftung (`PlanBookRoom` zieht den leeren Bildrand ab), dann eine schmale Leiste mit bis zu sieben antippbaren Tagen (`PlanStrip`; bei längeren Plänen „1 2 3 4 5 6 … 30“, der letzte Tag steht immer da) und die Erklärung der Farben „Gelesen“, „Heute“, „Offen“ (`PlanKey`, nur vorkommende Farben), der Knopf, „Morgen“ und „Alle Tage“ mit dem Enddatum; die Woche mit Wochentagen steht unter „Alle Tage“, fertige Pläne auf der Seite „Abgeschlossen“. Fotos: `-shotFirstDay YES`, `-shotPlanDone YES`. Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
- Neue Gestaltung, schwierige Zustände (`BoldStates.swift`, 31.12.2026): „Pläne“ mit offenen Tagen stellt beide Wege nebeneinander (`BacklogChoice`: „Ab heute fortsetzen“ oder „Nachholen“, je mit den Tagen von heute und dem Ende des Plans; ab zwei Tagen ist das Fortsetzen vorgewählt). Suche ohne Treffer (`NoHitsView`) streicht den Teil des Worts durch, den die Übersetzung nicht kennt, und sucht mit einem Tipp nach dem Rest (`BibleText.near`); dazu drei Themen. Fotos: `-shotSearch <Wort>` (nur Entwicklungsbau, `+` steht für ein Leerzeichen).
- `WelcomeView` (Begrüßung): großes Buchbild; die Erklärseite des Kerns kann nur ein Symbol zeigen.
- `PlusView` (Bezahlseite): Datum und Anrede in der Sprache der App, eine geschlossene Bibel mit drei Lesebändchen für drei Pläne statt Funkelsymbol (drei Blautöne, weil Gold nur „gelesen“ heißt), alles bis zum Knopf auf einem Blick. Gekauft wird
  über `Purchases` des Kerns; dieselben Regeln (abgebuchter Betrag groß, Jahr vorausgewählt, Schließen immer möglich, kein zweites Angebot).
- `SettingsView`: Zeilen mit Haarlinien ohne Kästen, Abo nach „Lesen“ mit drei gleichen Zeilen statt farbigem Band, „Alle Daten löschen“ ganz unten; alle Pflichtteile des Kerns sind enthalten.
- Folge: Ändert der Kern diese drei Seiten, muss diese App von Hand nachziehen.

## Startargumente nur für Bildschirmfotos (mit `-seedDemo YES`)
`-showPlus YES` (eigene Bezahlseite, Beispielpreise nur im Entwicklungsbau), `-shotScrollTo subscription`, `-shotReminderBlocked YES`,
`-shotMorePlans YES` (zwei weitere laufende Pläne), `-shotBacklog YES` (zwei Tage Rückstand), `-showDayDone`, `-showMyBook`, `-showShelf`, `-showMarks`, `-showDays`, `-showTools`, `-showCompare`, `-showEnd`, `-showPicker`, `-showPrayers`, `-showSettings` (je `YES`), `-showPlan <Kennung>` (`new` = Neuer Plan),
`-shotDeleted YES` (alles gelöscht); mit `-shotDeleted YES -startTab plans`: `-showPlanFinder YES` (Fragen), `-showFirstPlan YES` (Vorschlag); `-showShareImage YES` (Vers als Bild), `-shotSaveFailed YES` (Hinweis „Nicht gesichert“).
Beispieldaten ersetzen vorhandene; die Uhr der App steht damit auf dem 27. Dezember 2026 (`DemoData.freezeClock`).

## Wünsche an den Kern
- Fragebogen: Balken und Abschnitte sollen an der Textkante beginnen, auch wenn „Zurück“ fehlt. Bis dahin zeigt „Passenden Plan finden“ den Zähler „1 von 3“ in der Mitte (`onboardingProgress: .counter`).
- `TabShell` ohne Kamera-Knopf und mit fünf Reitern (die App nutzt bis dahin eine eigene Leiste `BibleTabBar`).
- Erledigt im Kern und hier benutzt: `usesAI: false`, Sprache der Kern-Texte (`CoreText.apply`, Aufruf in `AppRecipe.makeCore`), Seitenfarbe
  (`theme.page`), Wiederherstellen mit eigenem Ausgang „App Store nicht erreichbar“, Erinnerung zwei Tage vor Ende des Gratis-Tests.
- Bezahlseite: eigene Ansicht statt
  Kopfsymbol, „Käufe wiederherstellen · Nutzungsbedingungen · Datenschutz“ in einer Zeile, Dunkel-Grund #0B0B0F, Anzeige auch über einer Vollbildseite.
- Französische Texte siezen, Lucevia duzt: Anrede je App wählbar.
- Erklärseite im Fragebogen mit eigener Ansicht statt nur Symbol; Abo-Block der Einstellungen ohne farbiges Band und ohne festes Funkelsymbol.
  Gibt es das alles, kann Lucevia die drei eigenen Seiten wieder abgeben.
- Name des Abos („Lucevia Plus“ statt „Premium“) als Einstellung statt Ersetzung in den Texten.

## Offen
- Echte Reiternamen des Leitbilds am iPhone abgleichen; Wahl des Inhabers auf der Entwurfsseite.

Geprüft am 30.12.2026: Kern-Pakete 1 und 2, Preise und Kaufprüfung, GitHub-Lauf 52753900429 grün.
