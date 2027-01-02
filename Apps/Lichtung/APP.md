# FotoSaldo (Ordner Lichtung, Projekt-id „speicher“)

**Zweck:** Die Foto-Mediathek ehrlich aufräumen, ohne Angst-Warnungen und ohne Wochenabo. Lichtung findet, was wirklich weg kann,
und sagt bei jedem Vorschlag **warum**: abgelaufene Screenshots (Bordkarte von gestern, Konzertticket vom Mai, Paketcode, Einmal-Code),
doppelte und fast gleiche Fotos mit dem besten Bild je Serie (scharf, Augen offen), große Videos. Gelöscht wird immer erst nach
Bestätigung, die Bilder landen 30 Tage in „Zuletzt gelöscht“.

**Zielgruppe:** iPhone-Nutzer (DACH zuerst, dann 8 Sprachen), deren Speicher voll ist oder die ihre Mediathek leid sind, und die
den aggressiven „Cleaner“-Apps mit Wochenabo misstrauen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.lichtung` (Vorschlag) |
| Proxy-ID | formal `lichtung` (vom Kern verlangt), wird nie aufgerufen – alles läuft auf dem iPhone (Bilderkennung von Apple) |
| Leitbild | Cleanup: Speicher-Reiniger (Codeway), Abgleich Swipewipe, Slidebox (`LEITBILD.md`) |
| Abos | `lichtung.premium.yearly` 19,99 €/Jahr (7 Tage gratis), `lichtung.premium.monthly` 2,99 €/Monat; kein Wochenabo (Einmalkauf 34,99 € aus SOLL.md vorerst nicht gebaut) |
| Gratis | Durchsicht und Megabyte-Anzeige unbegrenzt; Löschen bis 150 Bilder/Monat gratis (Annahme) |
| Bereiche | siehe `SOLL.md` |

| Aufbau | Leitidee „Fläche ist Speicherplatz“ (Azur, Knopf und Text #1167D6, IBM Plex Sans). Start: große Zahl, `SpaceBand` (Flächen, keine Striche: Breite = Speicherplatz, jeder Ton steht als `SpaceKey` vor seiner Zeile, der kleinste Bereich mindestens 12 Punkt), flach und nach Bereich antippbar (`GroupBand`, Wahl durch die Höhe des Abschnitts, der Name steht einmal in der Zeile; fester Ton je Bereich): Bildfläche (`NextPicture`) und Hauptknopf wechseln mit, je gezähltem Bereich eine Zeile nach Größe, darunter die Videos als letzte Zeile („nicht mitgezählt“). Leerer Start: Raster der neuesten Fotos, die bleiben. Duplikate: bleibendes Bild groß mit Haken, Kopien klein, die Anzahl einmal je Gruppe. Markenzeichen Strichband (`StrokeBar`): ein Strich = ein Bild, rot kann weg, schwarz bleibt, kurz grau offen; auf Begrüßung, Serien, Serie, Abgelaufen, Duplikate und Durchgang. Nie für Kontingente (Ich, Bezahlseite: `ShareBar`, schwarz). Jedes Bild trägt sein Zeichen über `verdict`: roter Papierkorb geht, schwarzer Haken bleibt, immer in voller Farbe; in der Zeilenansicht der größten Schrift steht es neben dem Bild. Farben: Blau = weiter (Hauptknopf, Verweise, eigene Wahl), Rot = geht weg, Schwarz = bleibt. „Gelöscht“ zeigt dasselbe `SpaceBand` (gelöschter Anteil grau) und behält das Feld (`SpaceField`), Ich zeigt Monate als Balken im selben Maßstab. Seitengerüst `LPage`, eigene Menüleiste (`MenuRow`), eigene Bezahlseite (`SaldoPaywall`). Serien werden vorgemerkt und erst gesammelt vom Stapel gelöscht (`MarkedView`, immer mit iOS-Rückfrage). App-Symbol noch das alte. Vom Kern: Kauf, Texte, Erinnerung Bezahlseite in größter Schrift: Abbuchungstag, Betrag und Verlängerung stehen fest über dem Knopf (`PaywallOffer.renewal`). |
| Datenblatt | Nichts wird übertragen. Fotozugriff (voll oder begrenzt). Auf dem iPhone: Bilanz je Monat, Gratis-Zähler, Sprache, Erinnerung, Entscheidungen (behalten, gewählt, vorgemerkt), gelesene Screenshots (Art, Datum, erste Zeile), letzte Durchsicht mit Messwerten und Prüfsummen (Zwischenspeicher, nicht im Backup). „Groß ansehen“ lädt ein Original, das nur in iCloud liegt, auf dieses iPhone |

Stand: 27.12.2026 (Lauf 3): fester Ton je Bereich, gewählter Abschnitt höher, leere Bereiche mit einem Hauptknopf zum nächsten, eigene Seitenwahl statt `TabView`; für iOS noch nicht kompiliert. Davor: 26.12.2026: „Alle löschen“ am Ende der Serienliste, die Striche dort erklärt, „+3“ in eigenem Feld; der Balken nach Speicherplatz bleibt. Davor: Speicherplatz als Flächen statt Striche, Videos als eigener Block, Duplikate mit großem Original; noch nicht kompiliert. Davor: Band flach und wählbar, Tickets ganz in der Vorschau, kürzere Bezahlseite; noch nicht kompiliert. Davor: Band nach Speicherplatz, Start entzerrt, Farben eindeutig, neue Beispielfotos und Tickets; noch nicht kompiliert. Davor: 25.12.2026, Oberfläche neu gebaut; Befunde der zweiten Geräteprüfung eingearbeitet (Strichband, Papierkorb, „Gelöscht“; 158 von 158 Tests). Danach Runde „auf 8“: bei größter Schrift steht der Hauptknopf auf Start, Serien, Serie, „Gelöscht“ und Begrüßung fest, weniger Nebentext auf Start und Bezahlseite; dieser letzte Stand noch nicht kompiliert. Davor: 18.12.2026, erster echter Bau grün (34 Tests), Archiv für TestFlight gebaut; Upload wartet auf den App-Eintrag in App Store Connect. Soll-Konzept: `SOLL.md`.

## Neue Gestaltung zum Testen
Neu sind drei Zustände, noch nicht kompiliert die beiden aus `Sources/Views/BoldAccess.swift` (31.12.2026): **Zugriff ausgeschaltet** mit drei Schritten durch die Einstellungen, und **begrenzter Zugriff ohne Fund** (bisher „0 MB, hier ist schon aufgeräumt“, obwohl nur die freigegebenen Bilder angesehen sind). Die Namen „Fotos“ und „Voller Zugriff“ in den Einstellungen am Gerät je Sprache prüfen.
Der dritte ist die erste Durchsicht (`Sources/Views/BoldStart.swift`): unter Prozentzahl, Balken und Summe stehen „ohne Hochladen“ und „Gelöscht wird erst nach der Durchsicht“, darunter Serien und Duplikate als zwei Bildfelder, nur echte Gruppen, der schwarze Haken nur auf dem Bild, das bleibt. Der Start danach behält den bisherigen Aufbau mit Farbbalken, denn er war im blinden Vergleich klarer (31.12.2026). In der neuen Gestaltung hat seit 2.1.2027 jeder Bereich eine eigene, feste Farbe, gleich im Balken, vor der Zeile und auf „Gelöscht“ (`LStyle.clearTone(_:)`: Serien rot, Duplikate bernstein, alte Screenshots violett, Abgelaufen dunkelgrau; gewählt = höher im Balken). Verworfen: vier Rottöne („Bisher“) und rot plus dreimal dasselbe Grau, beides war nicht zuzuordnen. Name und Betrag des Bereichs stehen über seinem Bild, darauf die Worte „bleibt“ und „kann weg“ auf kleinen dunklen Schildern (sind die kleinen Fotos niedriger als 44 Punkt, tragen sie statt „kann weg“ nur das kleine Zeichen `GoesDot`, das einmal vor „können weg“ unter der großen Zahl steht), die Fotos bleiben hell, statt Haken und rotem Papierkorb (`Proposal`), die Bildfläche nimmt den Platz fehlender Bereiche, Videos und Unscharfes stehen als eigene Gruppe „Auch zum Durchsehen, nicht mitgezählt“ (`NotCounted`) im selben Zeilenstil unter den Zeilen; gibt es nur große Videos, entfällt „nicht mitgezählt“ und das Bild füllt die Seite, alte Screenshots füllen ihren Rahmen, und Notiz, Karte und Chat der Beispieldaten sehen aus wie echte Screenshots (`DemoPen.drawReal`). Umschalten: Ich, letzte Zeile, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Wünsche an den Kern
1. `CoreSettingsView`: Datenschutz-Block zeigt immer Zeilen zur KI-Zustimmung. Für Apps ohne KI im Internet abschaltbar machen
   (Lichtung überschreibt die Texte und nennt „Apple“ als Bilderkennung auf dem Gerät).
2. Eigener Gratis-Zähler: Lichtung zählt Löschungen je Monat (150), nicht Auswertungen. Profil und Bezahlseite sollten einen
   App-eigenen Zähler anzeigen können (jetzt `freeScans: 0` und eigene Zeile im Profil).
3. (erledigt 22.12.2026: Kern-Texte in 8 Sprachen, Kern-Stand 4e7bac5b8 übernommen)
4. (erledigt 24.12.2026: eigene Schrift IBM Plex Sans über `theme.typeface`; `textRole` und die Menüleiste des Kerns folgen ihr)
4a. `Config/L10n.swift`: Der Kern nimmt Texte, Zahlen und Datum immer in der iPhone-Sprache. FotoSaldo hat eine eigene Sprachwahl und legt darum
   alle Kern-Texte der gewählten Sprache über `texts:` darüber (`CoreStrings`). Nicht lösbar in der App: `Date.formatted` und `Locale.current` im Kern
   (Tag der ersten Abbuchung). Wunsch: `CoreText.language`/`CoreText.locale` setzbar machen und überall verwenden.
4b. `PremiumMetrics.buttonHeight` ist 50, die App nutzt 54: Der Knopf im Fragebogen ist 4 Punkt niedriger. Wunsch: Höhe im Theme wählbar.
4c. `CoreSettingsView`: Zeilen „Sprache ändern“, „Premium freischalten“ und die Zeile zur KI-Zustimmung abschaltbar machen, wenn die App sie selbst hat.
5. Bezahlseite: Der Erinnerungstext unter den Tarifen wird vom unteren Bereich verdeckt; bei größter Schrift ist das Abzeichen „Günstiger …“
   abgeschnitten (Blindprüfung 18.12.2026, heute `docs/screenshots/Lichtung-13-bezahlseite.jpg`, `Lichtung-19-bezahlseite-groesste-schrift.jpg`).
6. `TabShell`: Der Abstand für die Leiste (`safeAreaInset`) kommt in `NavigationStack`-Seiten nicht an; feste Fußleisten lagen hinter der Leiste.
   FotoSaldo misst ihn selbst (`Sources/Views/DockInset.swift`); besser wäre eine Lösung im Kern für alle Apps.
