# Wiederwert: Design-Prüfung vor dem Einreichen (Stand 30.11.2026)

Nur Bericht, keine Änderung an Ansichten. Angesehen: alle 20 Bildschirmfotos `docs/screenshots/Wiederwert-*.jpg`
(Stand Sammelzweig `ee3b6f7c`, verkleinert auf 414 × 900), dazu der Code der Ansichten in `Apps/Wiederwert/Sources/Views/`.
Maßstab: Qualitäts-Checkliste `qa/CHECKLISTE.md` und der Anspruch „sieht aus wie von Apple“.

Grenzen dieser Prüfung: Es gibt nur ein Foto im Dunkelmodus (Start) und nur eines mit großer Schrift (Bezahlseite), kein
englisches und keines auf einem kleinen iPhone. Was dort nicht fotografiert ist, ist nicht geprüft, nicht bestanden.

Gesamteindruck: Start, Einnahmen, Angebot prüfen, Zustimmung und Bezahlseite wirken ruhig und fertig. Der Ergebnis-Bildschirm
ist deutlich besser als in Urteil 3 (Preis steht oben, ein fester Knopf), bleibt aber der dichteste Bildschirm. Die meisten
offenen Punkte sind abgeschnittene Texte und Stellen, an denen Inhalt unter einer festen Leiste verschwindet.

## Nach Wichtigkeit

### Hoch (vor dem Einreichen beheben)

**1. Abgeschnittener Text „noch nicht von dir bestätigt“ im Ergebnis.**
Bild: `Wiederwert-4-ergebnis-orientierung.jpg`, auch `Wiederwert-3-stapel-teil-orientierung.jpg`. Die orange Zeile „Preis offen:
grobe Orientierung etwa 22–40 €, noch nicht von dir bestätigt“ läuft dreizeilig neben dem Knopf „30 € bestätigen“ und wird
unten von der festen Knopf-Leiste halb verdeckt. Es ist der wichtigste Hinweis des Bildschirms (Nr. 37, offener Zustand).
Code: `ListingCheckCard.swift` (Zeile mit `check.price.orientation` und `onConfirmPrice`), Text in `Localizable.strings`.
Vorschlag: Text auf eine Aussage kürzen („Preis offen: etwa 22–40 €“), den Knopf in eine eigene Zeile darunter über die
volle Breite setzen. So bricht nichts um, auch nicht auf Englisch oder mit großer Schrift.

**2. Inhalt verschwindet hinter festen Leisten.**
Bilder: `Wiederwert-4-ergebnis.jpg` und `-ohne-preis.jpg` (Zeile „Art / Strickpullover“ und „Größe fehlt“ scheinen durch die
untere Leiste), `Wiederwert-4-ergebnis-inserat.jpg` (zweite Zeile unter „Dir bleiben 30 €“ halb sichtbar),
`Wiederwert-3-start.jpg` und `-8-start-dunkel.jpg` („Wollpullover mit Zopfmuster“ wird von der Menüleiste durchgeschnitten),
`Wiederwert-3-stapel-teil-orientierung.jpg` („Was dir nach Gebühren bleibt, siehst du nach dem …“).
Code: `ItemResultView.swift` (`.safeAreaInset(edge: .bottom)` ab Zeile 205), `StackView.swift` (Liste und `StackItemView`),
Menüleiste aus dem Kern (`TabShell`).
Vorschlag: Die feste Leiste im Ergebnis bekommt einen deckenden Hintergrund mit feiner Trennlinie statt des milchigen
Verlaufs, und der Inhalt endet mit so viel Abstand, dass die letzte Karte ganz über der Leiste stehen kann. Für die
Bildschirmfotos die Scroll-Position so wählen, dass keine Zeile angeschnitten ist. Die Menüleiste ist Sache des Kerns
(Wunsch an den Kern: unterer Abstand der Liste gleich der Höhe der Leiste).

**3. Bezahlseite mit großer Schrift: Kleingedrucktes nicht erreichbar belegt.**
Bild: `Wiederwert-7-bezahlseite-grosse-schrift.jpg`. Tarife und Kaufknopf sind gut lesbar. Die Zeile „7 Tage gratis. Erste
Abbuchung …“ wird vom festen Knopf abgeschnitten, und das Foto belegt nicht, dass Abbuchungstag, „Käufe wiederherstellen“,
Nutzungsbedingungen und Datenschutz durch Wischen erreichbar sind. Außerdem sitzt das X oben links ohne den runden Hintergrund
der normalen Fassung und wirkt verrutscht.
Code: Kern `Paywall/PaywallView.swift`; in der App nur `screenshots.txt`.
Vorschlag: ein zweites Belegfoto mit großer Schrift, ganz nach unten gewischt. Bleibt etwas unerreichbar, ist das ein
Sperrpunkt (A3) und geht als Wunsch an den Kern.

**4. Preis-Wörter sind nicht einheitlich.**
Bilder: `Wiederwert-6-profil.jpg` („Preis-Schätzung zeigen“, „Alle Preise sind Schätzungen“, „Gratis-Analysen übrig“),
`Wiederwert-5-einnahmen.jpg` („geschätzt 22–40 € → erzielt 28 €“), `Wiederwert-4-angebot.jpg` („Vorschlag“). Überall sonst
heißt es „grobe Orientierung“ und „Teile erfassen“. Für Apple und für den Nutzer wirkt das wie zwei verschiedene Funktionen.
Code: `Resources/*/Localizable.strings` (`profile.showPrice`, `profile.independent`), `OtherViews.swift` (`ProfileScreen`,
`EarningsView`); „Gratis-Analysen übrig“ kommt aus dem Kern (`settings.freeLeft`).
Vorschlag: „Preis-Orientierung zeigen“, „Alle Preise sind grobe Orientierung, keine Vorhersage.“; in den Einnahmen „Orientierung
22–40 € → erzielt 28 €“. Wunsch an den Kern: Die Zeile im Profil soll das Wort der App nehmen können („Gratis-Teile übrig“).
Ebenso nennt der Fahrplan-Text „Mindestens so viel wie geschätzt“ (`done.aboveEstimate`) eine Schätzung.

**5. Begrüßung: Datenschutz-Absatz ist fünf Zeilen Kleingedrucktes und endet ohne Punkt.**
Bild: `Wiederwert-1-begruessung.jpg`. Der Absatz ist mittig gesetzt, grau und klein, und drückt den Knopf „Weiter“ nach unten.
Die Qualitätsprüfung vom 28.11. meldete an dieser Stelle „Text abgeschnitten“ und schwachen Kontrast (`docs/qualitaet/Wiederwert.md`).
Code: `Recipe.swift` (Begrüßung, `.showcase`), Text `q.welcome.b3` (A17-Satz, Wortlaut ist Pflicht).
Vorschlag: Wortlaut lassen, aber linksbündig setzen, mit Schloss-Zeichen davor und etwas dunklerem Grau; oder den ersten Satz
sichtbar lassen und den Rest hinter „Genauer“ legen, falls der Prüfer das als A17-gerecht gelten lässt. Schluss-Punkt ergänzen.

### Mittel

**6. Ergebnis-Kopf: zu viele gleich laute Dinge, kleines Grau.**
Bild: `Wiederwert-4-ergebnis.jpg`. In der Preis-Karte stehen fünf Ebenen übereinander (Überschrift, Zahl, zwei graue Zeilen,
fette graue Zeile „Grobe Einschätzung: eher einzeln einstellen“, zwei Knöpfe, Eingabefeld mit „Übernehmen“). Die grauen
Zeilen sind sehr klein. „Grobe Orientierung“ und „Grobe Einschätzung“ direkt untereinander lesen sich wie ein Versehen.
Code: `ItemResultView.swift`, Preis-Abschnitt um Zeile 420 bis 530.
Vorschlag: „Grobe Einschätzung: …“ streichen oder als Wort ohne „grob“ in die Zeile darüber ziehen. Die zwei Knöpfe nebeneinander
setzen, wenn der Platz reicht, oder „Orientierung nehmen“ als Textknopf. Graue Zeilen eine Schriftstufe größer (Fußnote statt
Beschriftung). Ziel: Kopf und Preis-Karte füllen höchstens die halbe Seite.

**7. Zwei verschiedene Farben für „noch offen“.**
Bilder: `Wiederwert-3-start.jpg`, `Wiederwert-4-angebot-vergleich.jpg`, `Wiederwert-3-stapel-teil-orientierung.jpg`. Orange steht
für „Angaben prüfen“, für „Preis offen“ und für „7 € über dem Vergleichspreis“ (dort eher eine Warnung). Das Orange ist auf
Weiß als kleine Schrift schwach (Kontrast unter dem, was Apple für Text empfiehlt). Grüner Daumen und rotes Kreuz in „Zuletzt
geprüft“ (`Wiederwert-4-angebot.jpg`) sind dagegen sehr laut und passen nicht zur violetten Ruhe der übrigen App.
Code: `StackView.swift` (`StackGroup`-Farben), `BargainView.swift` (`BargainCard`, Zeile 55 ff.), `ListingCheckCard.swift`.
Vorschlag: ein dunkleres Orange für Text (Symbol darf hell bleiben), in „Zuletzt geprüft“ einfarbige, kleinere Zeichen in
Violett oder Grau, Urteil als Wort.

**8. Abgeschnittene Zeilen mit „…“ in Listen.**
Bilder: `Wiederwert-4-angebot.jpg` („Deutlich unter dem Vergleich · 35 € · …“, „Deutlich über dem Vergleich · 60 € · V…“),
`Wiederwert-5-einnahmen.jpg` („Lederstiefel mit Kroko-Präg…“). Verstößt gegen Punkt 1 der Checkliste.
Code: `BargainView.swift` Zeile 55 bis 57 (`lineLimit(1)`), `OtherViews.swift` Zeile 129 bis 133.
Vorschlag: Unterzeile kürzen („Unter dem Vergleich · 35 €“, Datum weglassen oder rechts unter den Betrag), Titel zweizeilig
erlauben. Das Wort „Vorschlag“ unter dem Betrag durch „Gegenangebot“ ersetzen, sonst ist nicht klar, was 30 € sind.

**9. Symbol ohne Erklärung oben rechts im Stapel.**
Bild: `Wiederwert-3-start.jpg`, `-8-start-dunkel.jpg`. Oben rechts sitzt ein leeres Schildchen mit Preisschild-Zeichen. Gemeint ist
„Noch 3 gratis“ (`home.free`), der Text fehlt aber im Bild. Daneben oben links ein Teilen-Zeichen, das die Liste als Tabelle
ausgibt, auch nicht erkennbar.
Code: `StackView.swift` Zeile 85 bis 92 (Werkzeugleiste).
Vorschlag: Die Gratis-Anzeige als Textzeile in die Übersichts-Karte („Noch 3 Teile gratis“), den Export in ein Menü „…“ oder
ins Profil.

**10. Angebot prüfen: Zwischenstand widerspricht sich.**
Bild: `Wiederwert-4-angebot-ergebnis.jpg`. Die Karte sagt „Kein Urteil ohne Vergleichspreis“ und zeigt direkt darunter
„Vorschlag fürs Gegenangebot 40 €“. Für den Leser ist das doch ein Urteil. Der Titel „Angebot prüfen“ steht eng neben
„Schließen“ und nicht mittig.
Code: `BargainView.swift` (`BargainResultView`, ab Zeile 102).
Vorschlag: Ohne Vergleichspreis das Gegenangebot als „Faustregel: etwa 15 % darunter = 40 €“ in Grau zeigen, erst mit
Vergleichspreis als Zahl in Schwarz. Titel mittig oder weglassen.

**11. Bezahlseite: drei graue Zeilen plus Kleingedrucktes sagen fast dasselbe.**
Bild: `Wiederwert-7-bezahlseite.jpg`. „7 Tage gratis. Erste Abbuchung am 6. Dezember“ steht einmal mit Zeichen und noch einmal im
Kleingedruckten; „Ohne Abo bleiben …“ steht in der Unterzeile oben und noch einmal unten. Die Seite ist ehrlich, aber dadurch
textlastig. Außerdem zeigt das Foto nicht, was Premium bringt (die vier Vorteile aus `Recipe.swift` sind nicht zu sehen).
Code: `Recipe.swift` (`paywall`, `freeNote`), Aufbau im Kern.
Vorschlag: `freeNote` oder die Unterzeile streichen (eines von beiden), dafür eine Zeile „Premium: beliebig viele Teile erfassen“.
Der Beispielpreis im Foto ist seit heute 30,99 € (vorher 29,99 €).

**12. Dunkelmodus und große Schrift sind zu wenig belegt.**
Bild: nur `Wiederwert-8-start-dunkel.jpg` (sauber, kein weißer Kasten, Orange und Violett gut lesbar). Ergebnis, Inserat-Karte,
Angebot prüfen, Einnahmen, Zustimmung und Bezahlseite sind im Dunkeln nicht fotografiert. Gerade die hellvioletten Knöpfe
(„Orientierung nehmen: 30 €“, „Nicht jetzt“) und das Eingabefeld „Eigener Preis“ sind Kandidaten für schwachen Kontrast.
Code: `screenshots.txt`.
Vorschlag: nach `dark` vier Zeilen ergänzen (`4-ergebnis`, `4-ergebnis-inserat`, `4-angebot-vergleich`, `7-bezahlseite`) und je
ein Foto mit großer Schrift für Ergebnis und Stapel. Erst danach lässt sich Punkt 3 der Checkliste abhaken.

### Niedrig

**13. Fragebogen: Zeichen passen nicht zur Plattform.** `Wiederwert-1-fragebogen-auswahl.jpg`: Hammer für eBay, Stecknadel für
Kleinanzeigen. Der Hammer liest sich als „Werkzeug“. Vorschlag: neutrale Zeichen (Preisschild, Sprechblase, Paket) oder keine.
Der Knopf „Weiter“ ist blass, solange nichts gewählt ist; das ist richtig, aber „Überspringen“ darunter ist dann der einzige
lesbare Knopf. Code: `Recipe.swift` (`questions`).

**14. Leere Flächen.** `Wiederwert-1-fragebogen-auswahl.jpg` und `Wiederwert-4-angebot.jpg` haben im unteren Drittel viel freie
Fläche. In „Angebot prüfen“ könnte dort eine Zeile stehen, wie es geht (Foto, Preis, Vergleich). Code: `BargainView.swift`.

**15. „Fotostudio“ unter dem Foto.** `Wiederwert-4-ergebnis.jpg`: violetter Text mit Zauberstab direkt unter dem Bild, ohne
Rahmen. Nicht als Knopf erkennbar, und das Wort sagt nicht, was passiert. Vorschlag: „Foto aufhellen“ oder ein kleines Zeichen
auf dem Foto. Code: `ItemResultView.swift` Zeile 367.

**16. Karte „Größe fehlt“ sieht anders aus als die Zeilen darüber.** `Wiederwert-4-ergebnis-inserat.jpg`: violettes Schild statt
Kreis, drei graue Zeilen, Pfeil rechts. Vorschlag: als normale Zeile „Größe – antippen zum Eintragen“ im selben Raster.
Der Strich vor „Material“ ist als Zeichen für „nicht belegt“ kaum zu sehen; ein grauer Kreis mit Strich wäre klarer.
Code: `ListingCheckCard.swift`.

**17. Dialog „Preis offen“ über dem Ergebnis.** `Wiederwert-4-ergebnis-frage-preis.jpg`: Der Dialog liegt oben über dem Kopf,
dahinter scheint Text durch, die beiden Knöpfe sind grau statt violett. Wirkt wie ein System-Hinweis, nicht wie Teil der App.
Vorschlag: als Blatt von unten (halbe Höhe) mit violettem Hauptknopf. Code: `ItemResultView.swift` (Bestätigungs-Dialog).

**18. Einnahmen: Ring und Zahl sagen dasselbe.** `Wiederwert-5-einnahmen.jpg`: „83 %“ im Ring und „83 €“ daneben sehen bei einem
Ziel von 100 € wie ein Doppel aus. Im Store-Bild verwirrt das. Vorschlag: Beispieldaten so wählen, dass die Zahlen verschieden
sind (Ziel 150 €), und das Säulenbild „Einnahmen je Monat“ mit nur einer Säule erst ab zwei Monaten zeigen.
Code: `RootView.swift` (`ScreenshotSupport`), `OtherViews.swift` (`EarningsView`).

**19. Tastatur-Foto.** `Wiederwert-4-ergebnis-nach-ebay.jpg`: Die Suchzeile „Suche bei eBay, nur verkaufte: …“ wird von der
Tastatur verdeckt. Als Beleg in Ordnung, für den Store ungeeignet.

**20. Zustimmung.** `Wiederwert-3-zustimmung.jpg`: klar und gut. Kleinigkeit: „Mehr dazu“ hat einen schwarzen Pfeil rechts, die
Links darunter sind violett mit Zeichen links; drei verschiedene Arten von Verweisen untereinander. Kern-Baustein.

## Was gut ist und so bleiben soll

- Ein Hauptknopf je Bildschirm, immer violett, immer unten.
- Zustimmung zur KI-Auswertung in drei Aussagen, mit Namen des Dienstes.
- „Angebot prüfen“ mit Vergleichspreis: eine Aussage, eine Rechnung.
- Bezahlseite: Preis, Zeitraum, Gratiszeit, Abbuchungstag, Schließen, Wiederherstellen, alles sichtbar; kein Zeitdruck.
- Stapel-Übersicht mit „Teile mit offenem Preis zählen nicht mit: 2“ (ehrliche Summe, Nr. 37).

## Für die Store-Bilder heißt das

Punkte 1, 2 und 8 betreffen genau die Bildschirme, die als Store-Bild 1 bis 5 geplant sind (`Apps/Wiederwert/STORE.md`).
Vor dem Aufnehmen der Store-Bilder mindestens 1, 2, 8 und 18 beheben und die Fotos neu machen lassen; „Demo:“ im Titel ist seit
heute entfernt und verschwindet mit dem nächsten Lauf.
