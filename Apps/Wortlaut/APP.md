# Wortlaut (Gesprächs-Mitschrift auf dem Gerät)

**In einem Satz:** Gespräch mit einem Tipp aufnehmen, sofort mitlesen, später durchsuchen und als Dokument teilen –
Ton und Text werden von der App nie übertragen.

- Zielgruppe: Menschen mit Gesprächen, die sie nicht mitschreiben wollen oder können (Arzttermin, Elterngespräch,
  Behörde, Kundentermin, Vorlesung). Leitbild Otter (`LEITBILD.md`), Soll `SOLL.md`, Entwürfe `entwuerfe/`.
- Art **N** (kein Foto, keine KI über das Netz). Rang 4 der „Rangliste ohne Kapital“.
- Bundle-ID `com.nielspiter.wortlaut` · App-ID im Rezept `wortlaut` · **kein Proxy-Rezept** (nichts wird gesendet).
- Abos: `wortlaut.premium.yearly`, `wortlaut.premium.monthly`, 7 Tage gratis testen. Kein Wochenabo.
  Preise: offen, nach Handbuch Teil E (Preis-Regel); in der App nur Platzhalter aus dem Kern.
- Gratis: 3 neue Gespräche je Woche, beliebig lang, Lesen, Suche, Teilen als Text und Ton. Abo: unbegrenzt, eigene
  Ordner (über die 2 Start-Ordner hinaus), Teilen als PDF und Untertitel, Zusammenfassung (nur wo das iPhone sie kann).
  Bezahlseite erscheint von selbst genau einmal: nach der ersten fertigen Abschrift.
- Aufbau (Meisterbau 25.12.2026, Welt „Hellzeile“): eigene Menüleiste `AppShell` (vier Bereiche mit Wort, nur bei den
  Gesprächen darüber „Aufnehmen“) · Einstieg auf einer Seite (`WelcomeView`: Beispiel und Preis; danach das Einverständnis, die Fragen des iPhones stellt die Aufnahme) · eigene Bezahlseite
  `PlusView` · alle Seiten auf einem Seitenstapel (`RootView`) · Grund weiß, eine Schrift: San Francisco (`typo`).
- Farbregel: Kopiertinte gehört nur dem, was andere gesagt haben (Streifen, Faden). Rot steht nur für die laufende Aufnahme
  (Punkt am Wort und Schreibpunkt), deren Spur und Faden sind grau. Alles zum Tippen ist Tinte.
- Der Faden (`SoundThread`): Das Stück, um das es geht, ist im Streifen höher und trägt den Punkt (`ConversationBand.Marker`; es verdeckt kein anderes). Von ihm läuft eine Linie zu genau dem Satz, der dort gesagt wurde. Auf der Startseite zur
  markierten Stelle, in der Abschrift zum laufenden Absatz
  (er steht größer, die anderen bleiben dunkel), in der Zusammenfassung bis ins Kästchen der nächsten Aufgabe. Ohne eindeutige
  Stelle kein Punkt und kein Faden. Im Profil führt er vom gewählten Balken zum Namen des Gesprächs.
- Bezahlseite in zwei Fassungen: Kann das iPhone zusammenfassen, zeigt sie eine Aufgabe einer Zusammenfassung, darunter die Voraussetzung (Apple
  Intelligence, ab iOS 26) und drei Häkchen zu je einer Zeile; sonst nennt sie nur die drei Vorteile, die dort gehen, mit Zahlen, und sagt es vor dem Kauf. Dasselbe gilt, wenn das Modell die Sprache der
  Gespräche nicht kann (`OnDeviceSummary.speaks`).
- Der Zeitstrahl (`ChargeLine`) über den Preisen nennt als Einziger den Tag der Abbuchung; er steht fest über dem Knopf und ist immer im Bild. Unter dem Kaufknopf steht deutlich
  „Danach 29,99 € pro Jahr“ (`PlusPlan.dueBelowLine`), darunter Verlängerung und Kündigung. VoiceOver liest dort Betrag und Tag; bei großer Schrift steht beides am Knopf.
- Abschrift, Markiert und Zusammenfassung haben denselben Kopf und denselben Abspieler: Titel zwischen den oberen Knöpfen, Reiter,
  Streifen. Eine Legende hat nur die Zusammenfassung, wenn sie in eine Zeile passt; in der Abschrift steht der Name an jedem Absatz. Lücken ohne Ton tragen im Streifen Grund und Uhrzeit (`CutLabels`).
- „Markiert“ zeigt jede Stelle groß, dazu leise den Satz davor und danach (`MarkedPassage`); im Streifen bleiben nur die Stellen gefärbt.
- Ohne Legende gibt es nur zwei Farben: alle anderen und „Ich“ (`Band.meAndOthers`). Profil: `TalkBars`, je Gespräch ein Balken
  mit Tag (die letzten sechs), antippbar; mehrere an einem Tag tragen dazu die Uhrzeit.
- Größte Schrift: Startseite, Abschrift, Zusammenfassung und Bezahlseite wachsen bis zur letzten Stufe mit; `FitText` macht einen
  Text nur so viel kleiner, dass sein längstes Wort in eine Zeile passt. Die übrigen Seiten sind weiter begrenzt.
- „Wer spricht?“: Textliste (Uhrzeit und Satz). Der gefragte Satz steht groß und dunkel, davor und danach blass; unten den Namen wählen, die Liste rückt
  weiter. „Mehrere wählen“ setzt Haken am Text, „Alle dazwischen wählen“ füllt auf, „Ab hier abwechselnd“ kommt bei zwei Personen nach der ersten Zuordnung als eigene Frage an Stelle der Namen („Einzeln weiter“ führt zurück; danach steht es unter „Mehrere wählen“): Streifen und Liste zeigen den Vorschlag vorher blass, danach tragen ungeprüfte Namen ein Fragezeichen, und nach einer Korrektur vertauscht „Auch danach tauschen“ den Rest. Stimmen erkennt die App nicht (geprüft und verworfen: zu viele Absätze enthalten mehrere Stimmen). Nichts muss
  gezogen werden. „Überspringen“ lässt einen Absatz offen; Vergebenes ist gesichert. Bei Bedienungshilfen-Größen ein Satz nach dem anderen statt der Liste.
- Streifen abgestuft, groß nur, wo man mit ihm arbeitet: bei „Wer spricht?“ und über der Abschrift (`HeadStrip`, `Band.lens`: rund sieben Absätze mit Zeiten und Fähnchen, auch in Ruhe); klein (`quietLane`) auf der Startseite
  beim neuesten Gespräch, bei „Markiert“, der Zusammenfassung und der Suche. Jede Listenzeile hat ihren eigenen Streifen (`smallLane`) unter dem markierten
  Satz (`SentenceLine`). Weit springt man mit dem Schieber am Abspieler (`SeekPlace`). Kurze Gespräche zeigen immer den ganzen Streifen.
- Ist ein Stück zu schmal für den Punkt, steht er in seiner Farbe darüber (`ConversationBand.tip`), außer dort steht ein Fähnchen.
- Leere Startseite: das Beispiel vom Einstieg klein in einer Karte (`ExampleThread`, beschriftet als Beispiel), darunter Zeilen zum Tippen, dann drei Tipps. Die App hat keine Fotos.
- Größte Schrift: Der Einstieg zeigt statt des ersten Satzes eine kurze ganze Frage (`DemoData.openingQuestion`), fest bleibt nur der Knopf. Die Bezahlseite zeigt beide Tarife gleich unter der Überschrift, erst darunter die Vorteile;
  Überschrift und Tarifkarten wachsen dort bis Stufe 1 und 2 der Bedienungshilfen. Aufgaben stehen immer neben ihrem Kästchen.
- Ordner und Absätze löschen fragt nicht nach, sondern bietet einige Sekunden „Rückgängig“ (`UndoBar`, `DeletedFolder`); Gespräche löschen fragt weiter nach, der Ton ist sonst verloren.
- Signaturmoment (`InkFlow`): Bekommt ein Stück bei „Wer spricht?“ einen Namen, gleitet es aus der grauen Mitte in seine Reihe und wird zu Tinte;
  bei vielen auf einmal läuft es von links nach rechts. Beim letzten Namen eine deutlichere Vibration. Sonst bewegt sich im Streifen nichts.
- „Text korrigieren“ schließt mit Änderungen nicht durch Wischen; „Abbrechen“ fragt, und bei vollem Speicher bleibt das Blatt offen.
- Daten laufen über `Date.text` (`L10n.swift`): immer gregorianisch, auch mit Region Saudi-Arabien.
- Sprung im Text: `JumpAim` misst nach, bis der Absatz ruhig unter dem Kopf steht, auch wenn das iPhone langsam ist.
- Technik: `AVAudioEngine` → m4a (mono, 44,1 kHz, 64 kbit/s, bleibt bei Kopfhörer-Wechsel gleich); Abschrift nur auf dem Gerät:
  ab iOS 26 `SpeechAnalyzer`, wenn das Sprachpaket geladen ist, sonst `SFSpeechRecognizer` mit
  `requiresOnDeviceRecognition = true`. Zusammenfassung über `FoundationModels` (iOS 26), Abschnitt für Abschnitt.
  Hintergrund-Ton (`UIBackgroundModes: audio`), Dateischutz `completeUnlessOpen`.
- Verlässlichkeit (22.12.): Anruf/Siri/Kopfhörer halten an und setzen von selbst fort (`Recorder`), sonst Mitteilung.
  Absturzschutz: Zwischenstand und 10-s-Teilstücke in `Application Support/Rescue`, Rettung beim nächsten Start (`Rescue`).
  „Abschrift neu erstellen“ aus der Tondatei (`FileTranscriber`).
- Tonaufnahmen übernehmen (`AudioImport`, `ImportSheet`): „Teilen“ aus anderen Apps oder Knopf oben auf der Startseite. Umrechnen (m4a mono) und
  abschreiben in der Zwischenablage, erst dann in einem Zug ablegen; Abbruch lässt nichts zurück. Zählt am Tag der Übernahme (`countedAt`).
- Kurzbefehl „Aufnahme starten“ und Widget (`RecordShortcut`, `RecordRequest`) gehen durch `RootView.startRecording` wie der Knopf. Live-Anzeige
  (`LiveRecording`, `Widget/`): Zustand, Zeit, Stopp, kein Text. Keine Pause dort: Aus dem Hintergrund darf iOS-Ton nicht neu starten.
- Markenzeichen: **Gesprächsstreifen** (`Band`, `BandLayout`, `ConversationBand`): eine Reihe je Stimme (`BandRows`), unten „Ich“, ohne
  Namen grau in der Mitte. Je Absatz ein Stück, so lang wie gesprochen; ab 80 Stücken zusammengefasst. Ab vier Personen teilen sich
  alle weiteren die mittlere Reihe. Fähnchen = markiert, gestrichelte Lücke = kein Ton. In der
  Abschrift zugleich Abspielleiste, in der Suche mit voll gefärbten Fundstellen. Bei der Aufnahme graue Spur unter einem festen
  Schreibpunkt (`RecordingTrack`, die letzten 5 Minuten).
- Schutz: Blatt „Sind alle einverstanden?“ mit Satz zum Vorlesen vor jeder Aufnahme (ab Werk an, unter Profil abschaltbar, vor der
  allerersten immer), dazu während der ganzen Aufnahme die Zeile „Alle sind einverstanden“ (ist die Frage abgeschaltet: als Frage).
- Datenblatt (in der App unter Profil): gespeichert Ton, Text, Ordner, Einstellungen; übertragen: nichts.
- Datenschutz/Hilfe: `docs/wortlaut/privacy.html`, `docs/wortlaut/support.html` (Name/Anschrift/E-Mail fehlen noch).
- Bildschirmfotos: `screenshots.txt`, 01 bis 14 heißen wie die Bilder des Entwurfs „neun“. Beispiele: `-seedDemo YES` (ersetzt immer alles
  Frühere), leer: `-seedEmpty YES`, fester Tag: `-shotDay 2026-12-17`; dazu `-startTab`, `-openFirst`, `-openNumber`, `-shotTime`,
  `-shotTab`, `-shotSheet`, `-shotRecord`, `-shotConsent`, `-shotEnd`,
  `-shotMiddle`, `-shotPlan monthly` (Bezahlseite), `-shotScrolled`, `-shotAI YES|NO` (Bezahlseite mit oder ohne Zusammenfassung; ohne Angabe entscheidet das Gerät, auch der Simulator), `-shotGrips`, `-shotTurns`, `-shotCheck` („Wer spricht?“), `-demoBreak` (Unterbrechung ohne Ton).

## Offen
- Am Gerät ungeprüft: Live-Anzeige (Zeit und Stopp gesperrt), Aktionstaste, Siri, Widget, „Teilen“ aus Sprachmemos und Mail, mp3.
- App-ID `com.nielspiter.wortlaut.widget` bei Apple (neues Erweiterungs-Ziel `WortlautWidget`).
- Am Gerät ungeprüft: echtes Mikrofon und echte Erkennung (60 Min.), Anruf, Kopfhörer, gesperrter Bildschirm, `SpeechAnalyzer`,
  Zusammenfassung mit Apple Intelligence. Im Simulator laufen dafür Nachbauten (`Tests/RecorderTests.swift`).
- Entscheidung: Aufnahmen aus der iPhone-Sicherung ausnehmen? (zurzeit nicht).
- CI baut Wortlaut erst, wenn die Steuerung es in `scripts/aktive_apps.txt` einträgt.
- Zweite Gestaltung zum Testen (`LookVariant`, nur Debug und TestFlight, Profil ganz unten „Gestaltung zum Testen“): Bezahlseite
  auf der bisherigen aufgebaut, aus dem gesprochenen Satz (violette Sprechblase, `SpeechBubble`) wird die Aufgabe, „verlängert sich“ steht nur in der Zeile unter dem Knopf; ohne Zusammenfassung vier Gesprächsstreifen untereinander (`DemoData.week`) und der
  Hinweis mit eigenem Platz über den Häkchen. Tarife und Zeitstrahl unverändert. Bei großer Schrift bleibt der Aufbau der bisherigen Seite, nur mit diesem Bild. Profil: Gesamtdauer 46, flacheres Bild, Einstellungen in drei Gruppen. Gespräche: nur das neueste mit Sprechblase statt Faden, ganzer Satz, Spitze an seiner Stelle im Streifen. Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

- Neue Gestaltung der Zusammenfassung (`SummaryPage.swift`, nur `LookVariant.bold`): oben groß die nächste offene Aufgabe, darunter ihr Satz aus der
  Abschrift als Sprechblase mit Abspielen, Name und Zeit (Spitze rechts bei „Ich“, sonst links; Streifen und Legende stehen hier nicht, das ganze Gespräch zeigt die Abschrift). Das Zitat ist immer der echte
  Wortlaut (`SummaryQuote`; aus Absätzen über 120 Zeichen der passende Satz ab Satzanfang, höchstens etwa vier Zeilen, auf schmalen iPhones zwei bis drei; „ganz lesen“ klappt den Rest auf); ohne eindeutige Stelle gibt es keine Blase. Dann als einziger gefüllter Knopf „Als erledigt
  abhaken“, darunter „Erledigt“ als eigener kleiner Abschnitt, danach in voller Tinte der Rat zum Vergleichen (`CheckNote`; bei vielen Aufgaben davor, bei Bedienungshilfen-Schrift schon über dem Satz), dann „Besprochen“, auf dem iPhone SE mit Überschrift und erster Zeile im ersten Bild. Der Abspieler steht dort nur, wenn beim Öffnen schon etwas lief, sonst in der Abschrift. Zeiten neben Aufgaben und Punkten sind Abspielknöpfe in der Akzentfarbe (`PassageKey`: Tipp spielt nur diese Stelle, langer Druck führt in die Abschrift). Ist alles erledigt, steht unter jeder Aufgabe ihr Satz mit Abspielen und Name (`DoneQuote`). Ein misslungener
  Versuch steht auf der Seite statt in einem Fenster. Beispiele: `-demoSummary open|none|done|missing|long|one|noPlace`.
- Neue Gestaltung der Abschrift (`TalkView.swift`, nur `LookVariant.bold`): ruhige Sprechblasen, „Ich“ rechts, andere links; die gehörte Stelle ist
  etwas größer und trägt eine farbige Kante. Name in jeder Blase, sobald mehr als eine andere Person spricht oder Namen fehlen (`TalkNames`); jede
  Person hat eine eigene Farbe (`TalkTone`). Unten eine Leiste mit Zeit, Dauer und Sprecherfarben in 20 Feldern ohne Splitter (`TalkTrack`,
  `TalkPiece`), darunter Tempo, 15 Sekunden zurück, Abspielen, 15 Sekunden vor, Fähnchen. „Markiert“ ist ein Reiter. `-demoShort YES`: kurze Aufnahme.

## Wünsche an den Kern
1. `CoreSettingsView` ohne Block „Fotos und KI-Dienst“ für Apps, die nichts übertragen (Wortlaut hat deshalb eine
   eigene Ich-Seite mit Abo, Wiederherstellen, Rechtlichem und Löschen).
2. `offerPaywallAfterFirstResult()` öffentlich machen, damit Apps ohne `ScanFlowView` die gleiche Regel nutzen
   (Wortlaut bildet sie in `RootView.offerOnce()` nach).
3. `textRole` mit Schriftart der App (Serif), damit Überschriften nicht von Hand gesetzt werden müssen.
