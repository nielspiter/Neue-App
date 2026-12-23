B3 „Form und Farbe“: allein gültige, vollständige Bauvorgabe für Schaltpult (Zapuno).
Bilder: B3.jpg (14 Bildschirme), B3-probe.jpg (dunkel, Ziffern, langer Name, größte Schrift, 375×667, Englisch, Symbol), B3-rest.jpg (20 Zustände). Zeichnung zum Nachrechnen: B3.py. Symbol: symbol-hell/dunkel/einfarbig.png (1024, ohne runde Ecken) und .svg.
Maße in pt bei 393×852. x/y = linke obere Ecke, bei Text die Grundlinie. SF Pro (im Bild Inter). Bei Widerspruch zum Bild gilt dieser Text.

1 IDEE UND GRUNDREGELN
Eine Aufgabe, eine Form, eine Farbe: Sender = Säule links, koralle. Ton = Säule rechts, gelb. Steuern = Kreis unten, blau. Gilt gleich auf Pult, Tafel, Ziffern, Tastatur, hell und dunkel.
„Außen rund, innen ruhig“: Die Säulen fassen die Mitte wie Klammern: außen voller Bogen, innen kleine Ecken.
Der gezeichnete Fernseher ist die einzige Stimme der App: Anzeige, nie Taste, höchstens einmal je Bildschirm (Bezahlseite, Geräte, „Geht“, Ich: keiner).
Farbe trägt nie allein eine Bedeutung: Jede Form hat Wort oder Zeichen und festen Platz. Gewählt = Fläche + Haken. Fehler = Kreuz + Satz. Texte nennen Tasten nie nach ihrer Farbe.
Je Zustand höchstens ein gefüllter blauer Knopf, und er ist der nächste richtige Schritt. Weißer Grund, keine Schatten, Verläufe oder Karten in Karten.
Rand: Formen 16, Text 24. Keine Menüleiste: Das Pult ist die App, alles andere öffnet als Vollbild darüber.

2 FARBEN hell / dunkel
Grund #FFFFFF / #0A0C16 · Text #151A33 / #F0F2FF · Nebentext #5C6280 / #A3A9C8 · Linie #E3E6F0 / #282D45 · Umriss (Stumm, Aus, leere Auswahl) #8A90AC / #6E7492 · Umriss App-Pille #C9CEE0 / #3A4060
Steuern Fläche #E3EAFF / #1D2850 · Blau #2F55F0 / #7E9BFF · Schrift auf Blau #FFFFFF / #0A0C16
Ton Fläche #FFEFB0 / #4A3C04 · Zeichen, Wort, Zahl #151A33 / #FFD23F
Sender Fläche #FFE0DA / #57251E · Zeichen, Wort #151A33 / #FF9B8A
Ohne Verbindung Fläche #EEF0F6 / #1A1D2E (farblos), Zeichen und Wort Nebentext · Neutral (Farbtasten, leere Codefelder, gesperrter Knopf) #F1F3FA / #1A1D2E · Fehler und Aus-Zeichen #C5301F / #FF8F80
Ruhezeichen und Marke im Fernseher: koralle #FFB3A6 / #FF9C8C, blau #2F55F0 / #7E9BFF, gelb #FFDB66 / #FFD23F
Farbtasten nur als Punkt: rot #D9362B / #FF6B5E, grün #2E9E4B / #43C766, gelb #F2BE1A / #FFD23F, blau #2F63C9 / #6C9BFF
Kontrast gemessen: Nebentext auf Weiß 6,0, auf Blaufläche 5,0, auf Koralle 4,8, ohne Verbindung 5,2; dunkel auf Grund 8,4, auf Koralle 5,4, ohne Verbindung 7,2. Blau auf Weiß 5,7; dunkel OK 7,4. Dunkel Gelb auf Ton 7,5, Koralle auf Sender 6,1. Umriss 3,2 / 4,2. Fehler 5,5.

3 SCHRIFT Größe/Zeile, Ziffern gleich breit
Titel 32/39 Semibold · „Geht“ 34 · Name groß 26 Semibold · Gerätename und Zwischentitel 20 Semibold · Lautstärke 34 Semibold · Echo 40, zweizeilig 24/28 oder 21/28 Semibold · OK 24 Semibold · Text, Knopf, Taste 17 (Knopf Semibold, Taste Medium) · App-Pille 18 Semibold · Stumm 16 Semibold · Eckwörter, Nebentext 15/21 · Kleinstes 13/18 (nur Bezahlseite, Zähler und Preissatz im Einstieg).

4 FORMEN ALS VERHÄLTNIS
Säule: Breite 1, Höhe 2,78 (108×300). Außenecken 0,5 der Breite, Innenecken 0,204 (22). UnevenRoundedRectangle.
Kreis Ø 272, OK Ø 0,397 davon (108), Pfeile 36, Strich 3,2, auf Radius 0,353 des Durchmessers (96).
Fernseher: Eckradius 0,19 der Höhe, Beine 0,10 der Höhe lang, bei 25 % und 75 % der Breite, 0,35 nach außen. Linie 2,5 (Pult 125×96, Tafel und Apps 112×72, Code 162×99), 3 bis 4 (groß 216×132).
Ruhezeichen = Marke: Höhe H; Säulen 0,40 H breit, Kreis Ø 0,80 H, Abstand 0,13 H, gesamt 1,86 H. Pult H 34, Tafel und Apps H 28, groß H 60. App-Symbol: H 450 von 1024, mittig.
Pillenknopf 345×60, Ecke 30. Wippe 361×132, Ecke 54, Trennlinie 2 in Grundfarbe.

5 PULT
Kopf: Name mit Pfeil (öffnet Geräte), Grundlinie 88. Rechts Wort und Zeichen für Ein/Aus, Tippfläche 80×48.
Säulen y112, x16 und x269. Obere und untere Hälfte ganz antippbar (je 108×150). Zeichen 34, Mitte 54 vom Rand. „Sender“ 17 Semibold mittig. Ton: Zahl 34 und „Ton“ 17. Meldet der Fernseher keine Zahl (Samsung, Google TV, Roku) oder ist er stumm: nur „Ton“ 17 Semibold mittig. Kein Pegel.
Fernseher 125×96, x134 y177. Unter ihm steht im Normalbetrieb kein Wort.
Stumm: Umriss-Pille 108×64, x142,5 y348, Unterkante bündig mit den Säulen, Linie 1, Zeichen 23, Wort 16. Meldet der Fernseher „stumm“: gefüllt mit Ton-Fläche, ohne Linie, Lautsprecher mit Wellen, „Ton an“. Ohne Meldung bleibt die Pille immer „Stumm“.
Ecktasten frei auf dem Grund: Mitten x48 und x345, y464 und y712: Quelle, Ziffern, Zurück, Start. Zeichen 26, Wort 15, Tippfläche 64×64.
Kreis Mitte 196,5/588. Jeder Pfeil: Viertel des Rings als Tippfläche.
Unten Mitte y796: Apps, Tafel, Tastatur, je 120×56. Apps fehlt bei Sony und Philips. Tastatur zeigt dort nur die Wischfläche mit dem Satz kb.notSupported.
Festhalten wiederholt Pfeile, Sender, Ton alle 0,18 s. Auf der Ton-Säule auch schieben: 16 pt = ein Schritt.

6 WAS DER FERNSEHER ZEIGT
Ruhe: das Ruhezeichen (die drei Formen von Zapuno), Rahmen Textfarbe. Nie ein Sender, nie eine App, nie „läuft“. So sieht man die Fernbedienung selbst und kein Programm.
Nach einer Taste, sobald sie gesendet ist: 2 s lang das Echo, Rahmen 0,4 s blau. Danach zurück zur Ruhe. Es wird nichts gemerkt.
Echo: Pfeil 36 in Drückrichtung, „OK“, Ziffern gesammelt (höchstens 4), Lieblingssender „ARD“, App-Name, sonst das Wort der Taste. Ton als Zahl „18“ 40; ohne Meldung „Lauter“ / „Leiser“; stumm als Zeichen.
Bis 5 Zeichen 40, sonst 24 auf zwei Zeilen; enthält eine Zeile mehr als 8 Zeichen: 21. Umbruch am Leerzeichen, Abstand 28. Ein Wort über 9 Zeichen: eine Zeile, minimumScaleFactor 0,6.
Befehl dauert über 0,7 s: „Verbinden …“ 20 bis zur Antwort. Schlägt er fehl, kein Echo, sondern Zustand aus 7.

7 ZUSTÄNDE DES PULTS (nichts verschiebt sich)
Ohne Verbindung: Säulen und Kreis farblos, Zahl weg, Rahmen Nebentext-Farbe, „Keine Verbindung“ 20/26, darunter „Antwortet nicht.“ 15 Medium, y309. OK heißt „Prüfen“ 17 und öffnet Verbindung prüfen. Alle übrigen Tasten bleiben bedienbar und versuchen es neu.
Nicht mehr gekoppelt (needsPairing): genauso mit „Bitte neu koppeln“, „Kopplung fehlt.“, Mitte „Koppeln“ (startet Neu koppeln).
Andere Fehler (err.key, err.denied, err.protocol, err.field): Farben bleiben, Satz 15 unter dem Fernseher, höchstens zwei Zeilen, 4 s; längere Sätze als Blatt.
Ein/Aus-Wort: „Aus“ bei LG und Philips, sonst „Ein / Aus“.
Nach „Aus“ bei LG und Philips: Echo „Aus“, dann Ruhe, Zahl weg. Wird Ein/Aus als nächste Taste noch einmal gedrückt, erscheint ein Blatt (Höhe 260, Ecke 38): „Einschalten“ 26, „Das geht nur am Fernseher selbst oder mit seiner Fernbedienung.“ 17/24, „Verstanden“. Gesendet wird dann nichts. Jede andere Taste oder ein Neustart der App hebt das auf.
Ohne Fernseher: statt Pult die Suche.

8 ZIFFERN
Kopf, Säulen, Fernseher, Stumm unverändert. Kreis und Ecktasten werden zu einer blauen Form 361×234, y432, Ecke 40, geteilt durch Linien 2 in Grundfarbe: 1–9, Info, 0, Menü. Ziffer 28 Semibold.
Farbtasten y678, je 86×44, Abstand 5,7, Ecke 22, neutral, Punkt Ø 12 und Wort 15. Entfallen bei Roku. Neutral, klein und mit Wort sind sie nicht mit der Ton-Säule zu verwechseln.
Unten: Zurück · Pfeile (blau, Semibold) · Start.

9 TAFEL
Titel 92, rechts Schloss „Gesperrt“ 17. Fernseher x24 y112 112×72 (Echo 30, Ruhe wie 6), rechts der Gerätename 20.
Wippe Ton y214: Leiser | Lauter. Wippe Sender y356: Sender zurück | Sender vor. Zeichen 40, Wort 20 Semibold, je Hälfte antippbar.
Lieblingssender: drei Kreise Ø 115, y504, Sender-Farbe, Name 28, Nummer 17. Leeres Feld entsperrt: nur Umriss, Plus, „Sender wählen“ 15; gesperrt unsichtbar. Sind alle leer, bleibt die Reihe entsperrt sichtbar; gesperrt bleibt der Platz frei.
Ein/Aus y630, 361×92, nur Umriss. Unten „Zurück zum Pult“ 17, Tippfläche 220×56.
Schloss: 2 s halten entsperrt das Ändern der Lieblingssender, Tippen sperrt; ein Tipp im gesperrten Zustand zeigt 2 s „2 s halten“. Es sperrt nicht den Weg zurück. Beim ersten Start ist die Tafel gesperrt, die drei Felder sind leer: dann statt des Gerätenamens der Satz „2 s halten, dann Sender wählen“ 15.
Ohne Verbindung: Flächen farblos, Fernseher „Keine Verbindung“ 16/20, statt des Gerätenamens blauer Knopf „Prüfen“ 213×56.

10 APPS
Titel, Schließen, Fernseher und Gerätename wie Tafel. Zuletzt geöffnete App: blaue Pille 361×84, y216, Name 26, rechts „zuletzt geöffnet“ 15. Fehlt, wenn noch nie eine geöffnet wurde; dann rücken die übrigen hoch.
Übrige Apps: Umriss-Pillen in zwei Spalten, 174,5×64, Abstand 12, ab y316, Linie 1, Name 18, höchstens 0,8 verkleinert, sonst zwei Zeilen. Keine App steht doppelt, keine Logos. Die Reihenfolge bleibt die eigene des Nutzers; nur die zuletzt geöffnete ist herausgenommen.
Darunter „Reihenfolge ändern“ (ab 3 Apps): Systemliste zum Ziehen. Google TV: Hinweis apps.android.note 15.
Laden: Fernseher zeigt „Verbinden …“. Leer oder Fehler: Satz 17 unter dem Kopf. Ohne Verbindung wie Tafel, Pillen in Nebentext.

11 SUCHE, GERÄTE, KOPPELN
Suche läuft: Fernseher 216×132, y176, Rahmen 4 blau. Die Säulen stehen H 72 an den Seiten, die blaue Scheibe Ø 46 wandert ruhig dazwischen hin und her, 1,6 s je Weg (die blassen Scheiben im Bild zeigen nur die Bewegung). „Ist Ihr Fernseher an?“ 32 mittig, „Wir suchen im WLAN …“ 17. Bekannte Marke: „Wir suchen im WLAN, zuerst nach LG …“. Ein blauer Knopf „Jetzt ist er an“: startet die Suche sofort neu, für alle, die ihn eben erst eingeschaltet haben.
Die Seite bleibt mindestens 8 s stehen, auch wenn die Suche ohne Treffer früher endet; ein Treffer erscheint, sobald die Suche fertig ist.
Gefunden: Fernseher y128, Ruhezeichen H 60, „Gefunden“, je Treffer Name 22, Adresse oder Modell 15, „Verbinden“ 140×54. Bei mehreren ist nur der erste Knopf gefüllt, die übrigen sind Text in Blau. Darunter „Nochmal suchen“.
Nichts gefunden: Fernseher farblos, „Nichts gefunden“, „Ist der Fernseher an und im selben WLAN?“ 17, blau „Nochmal suchen“. Darunter Zeilen 60: Typenschild fotografieren, Adresse eingeben, Ohne Fernseher ausprobieren (fehlt, wenn das Beispiel schon da ist).
Geräte: gewählter 361×104, y128, Ecke 40, blaue Fläche, Haken 24, Name 26, Marke · Modell · Jahr 15. Andere: gleiche Höhe, Abstand 8, ohne Fläche; die ganze Zeile wählt aus und kehrt zum Pult zurück. „···“ 44×44: Umbenennen, Neu koppeln, Entfernen. „Fernseher hinzufügen“ blau. Unten Linie und „Ich“.
Hinzufügen: Die Suche läuft auf derselben Vollbildseite mit Schließen oben links; Treffer erscheinen in Geräte unter „Gefunden“, darunter die Zeilen Nochmal suchen, Typenschild, Adresse.
Zulassen (LG „Akzeptieren“, Samsung „Zulassen“): Fernseher zeigt „Zapuno“ und den Knopf, Satz 28/36, Name · Marke 17, unten „Abbrechen“.
Code (Google TV): sechs Felder 48×60, Ecke 14; ein unsichtbares Textfeld nimmt die Eingabe, Einfügen erlaubt; „Verbinden“ wird mit sechs Zeichen blau. Falsch: Felder leeren, Kreuz und Satz darunter.
Sony: dieselbe Seite, Titel „Vorab-Schlüssel“, Satz devices.psk.body, ein Feld 345×60, Länge frei.
Adresse: Feld 345×60, „Prüfen“. Die deutsche Zahlentastatur zeigt ein Komma, geprüft wird auf Punkte: Komma beim Tippen in Punkt wandeln.
Neue Adresse (devices.ask): Systemdialog mit den bestehenden Texten.

12 TYPENSCHILD UND PRÜFEN
Ergebnis: Foto 345×196, Ecke 24, Modell mit Rand 3 in #2F55F0 (hell und dunkel gleich). Haken und „Geht“ 34, Marke, Modell · Jahr 20 Semibold, ein Satz 17: „Fernseher einschalten, dann verbinden.“ Zeile „Woran erkannt“ 56 hoch, rechts die Stufe Sicher / Wahrscheinlich / Unsicher; aufgeklappt die Gründe 17/28.
Samsung, Roku, Sony, Philips: zweite Zeile „Am Fernseher einstellen“, aufgeklappt die Schritte aus Guide 17/24. Ohne sie gelingt die Kopplung dort oft nicht. Rollt nur, wenn aufgeklappt.
Andere Urteile, immer Textfarbe: „Wahrscheinlich“ und „Noch nicht“ mit leerem Kreis, „Geht nicht“ mit Kreuz. Nur steuerbare Geräte haben den Knopf „Fernseher im WLAN suchen“; sonst ist die Bitte um ein neues Foto (label.retake.*) der blaue Knopf. Unbekanntes „nicht lesbar“. Beispiel ohne Auswertung: Satz label.demo 15 über dem Urteil.
Die Gründe liefert der KI-Dienst. In DemoLabel.json „Buchstabe C3 im Modell = Baujahr 2023“ ändern in „C3 im Modellnamen steht für 2023“, und den Prompt anweisen, kurze ganze Sätze zu schreiben.
Kamera und Wartebild kommen aus dem Kern, Akzent blau.
Prüfen: Fernseher 216×132 y136 (farblos bei Fehler, sonst Ruhezeichen). Vier Namen 20 Semibold, Reihen 56: Haken, Kreuz, leerer Kreis für „noch nicht geprüft“, Ausrufezeichen für „langsam“. Nur der gescheiterte Punkt trägt Text, höchstens zwei Zeilen 17/24. Antwortzeit rechts „12 ms“. Knopf „Nochmal prüfen“; alles gut: „Alles in Ordnung – das Pult ist bereit.“ und „Zum Pult“.

13 TASTATUR, BEGRÜSSUNG, ICH
Tastatur: Feld 273×60, Senden Ø 60 (leer: neutral). Wischfläche 241×452, Ecken 54/22: wischen = Pfeil, tippen = OK, Pfeile am Rand sind auch antippbar. Ton-Säule 108×452. Unten Zurück, Start, Stumm, Abspielen (gesendet wird nur „play“, darum kein Pausezeichen). Bei offener iPhone-Tastatur schrumpfen Fläche und Säule, mindestens 160. „Gesendet.“ 15 unter dem Feld, erst wenn angenommen. Google TV: Hinweis kb.atvHint.
Begrüßung: Pult in 62 % als Bild, nicht tippbar, Fernseher sagt „Hallo“. Titel, Satz, Marken, „Weiter“. Marke: Zeilen 64, letzte „Weiß ich nicht“ mit Kamera. Unten beide Preise. Eigene Ansichten in der App; der Kern wird nicht geändert.
Zustimmung vor dem Foto: Texte ai.*, Dienstname aus der Konfiguration.
Ich: eigene Ansicht statt der Kern-Liste, weil „Abo“ dort fest steht. Oben eine blaue Fläche 361×104:
 nichts gekauft: „Ein Fernseher gratis“ 26, „Noch 3 von 3 Schildern gratis“ 15, darunter blauer Knopf „Zapuno Voll ansehen“, alles Weitere rückt 76 nach unten.
 einmal gekauft (hasLifetime): Haken, „Zapuno Voll“, „Einmal gekauft, bleibt für immer“. Das Wort „Abo“ kommt nirgends vor.
 Jahresabo (isPremium ohne hasLifetime): Haken, „Zapuno Voll“, „Jahresabo aktiv“ und zusätzlich die Zeile „Abo verwalten oder kündigen“ (öffnet Apples Abo-Seite) mit dem Hilfesatz core.settings.cancel.help.
 Zeilen 52: Sprache, Verbindung prüfen, Was Zapuno speichert (Datenblatt), Käufe wiederherstellen. „Fotos vom Typenschild“: Auswertung durch OpenAI erlaubt / nicht erlaubt (Tippen nimmt zurück), Datenschutz von OpenAI. „Hilfe“: Hilfe und Kontakt, Begrüßung neu starten. Danach Alle Daten löschen (mit Rückfrage), Datenschutz und Bedingungen von Zapuno, Version; diese unter dem Bildrand, rollbar.

14 BEZAHLSEITE
Titel 150, Nutzen 190 und 222. Pillen 361×104, y288 und y404, Ecke 52. Preis 32 Semibold, Zeitraum 20 direkt darunter, rechts Zeichen und „Kein Abo“ / „Jederzeit kündbar“ 15. Gewählt: blaue Fläche, Rand 2,5, Haken; sonst Umriss 1,5 und leerer Kreis. Vorgewählt: einmalig. Preise immer aus StoreKit, Zeitraum immer daneben.
„Gratis bleibt ein Fernseher mit allen Tasten, Tafel, Tastatur und Apps.“ 15. Knopf y648 „Zapuno Voll kaufen“ / „Jahresabo starten“, darunter plus.fine.once bzw. plus.fine.year 13. Wiederherstellen, Bedingungen, Datenschutz 13, Tippfläche 44.
Preise nicht geladen: statt der Pillen plus.unavailable und Knopf „Noch einmal versuchen“.

15 GRÖSSTE SCHRIFT (Bedienungshilfen-Größen): Jede Taste behält ihr Wort
Pult: Kreis Ø 232, Mitte y582, OK Ø 100, Schrift 34, Pfeile auf Radius 83. Ecktasten Mitten x52 und x341, y456 und y688, Zeichen 26, Wort 19 Semibold. Untere Reihe: Zeichen 28 über Wort 19 Semibold, drei gleich breite Felder, 64 hoch, Mitte y780. Stumm: Zeichen 25 über Wort 19. „Aus“ 19 Semibold neben dem Zeichen, Gerätename 28, wird bis 20 kleiner, bevor er gekürzt wird. „Sender“ und „Ton“ 26, über 6 bzw. 4 Zeichen 22, Zahl 40.
Tastenwörter: höchstens 19 mal 1; passt ein Wort einer anderen Sprache nicht in 104 (Ecken) oder 112 (unten), minimumScaleFactor 0,8. Zusätzlich zeigt langes Drücken das Wort groß (Large Content Viewer).
Ziffern: Ziffer 34, „Info“ und „Menü“ als Wort 19, Farbtasten 19, untere Reihe wie oben.
Tafel: Wippen 148 hoch, y210 und y366, Wörter 28 bis 30 (Sender zurück zweizeilig), Kreise Ø 112 y526, Name 34, Nummer 28, Ein/Aus 84 y650, „Gesperrt“ 19, unten „Zum Pult“ 28.
Bezahlseite: Titel 44, Pillen 154 hoch, Preis 48, Zeitraum 40, vor dem Nutzen. Fest unten „19,99 € einmalig“ / „4,99 € pro Jahr“ 34 über „Kaufen“ 42. Rest rollt, auch „Kein Abo“ und Kleintext.
Apps: eine Spalte. Alle anderen Seiten: Schrift wächst voll mit, Seite rollt, Hauptknopf bleibt unten fest und wächst mit, Innenabstand 14.

16 KLEINES IPHONE (Höhe unter 750)
Pult 375×667: Kopf Grundlinie 50. Säulen 108×214, y68, Zeichen 42 vom Rand. Fernseher 107×76, y107, Echo 32, zweizeilig 17/22, ohne Satz darunter. Stumm 107×56, y226. Kreis Ø 236, Mitte y421, OK Ø 96. Ecktasten x44 und x331, y326 und y516. Untere Reihe Mitte y630.
Pult mit größter Schrift: Säulen 196 hoch, y64, Zahl 34. Ecktasten x56 und x316, y302 und y538. Kreis Ø 200, Mitte y440, OK Ø 88. Untere Reihe Mitte y622. Name 24.
Ziffern: Form 343×216, y298, Farbtasten y522; größte Schrift gleich.
Tafel: Titel 28 Grundlinie 52, Fernseher 84×54 zwischen Titel und Schloss, Gerätename entfällt. Wippen 100, y132 und y240, Zeichen 34. Kreise Ø 96, y350. Ein/Aus 68, y460. „Zurück zum Pult“ y632. Ohne Verbindung: „Prüfen“ 343×44 bei y84 über der Wippe. Größte Schrift: Maße aus 15, Seite rollt, „Zum Pult“ bleibt fest.
Andere Seiten: Fernseher 162×99 statt 216×132, Knopf 24 vom unteren Rand, bei Platzmangel rollen.
Höher als 852: Zuwachs zwischen Kopf und Säulen, die Tasten bleiben beim Daumen. iPad: 393 breit mittig.

17 BEWEGUNG UND HAPTIK
Drücken: Form auf 97 % in 0,10 s, zurück .snappy 0,20 s; bei Säulen und Wippen bewegt sich nur das Zeichen 3 pt in seine Richtung. Ecktaste: Kreis Ø 64 in Steuern-Fläche, 0,15 s.
Echo: Pfeil gleitet 0,35 s, Wörter blenden 0,15 s ein; Rahmen 0,4 s blau; nach 2 s blendet das Ruhezeichen in 0,3 s ein. Aus: Bild fällt in 0,30 s zu einer Linie, dann „Aus“.
Kreis ↔ Ziffern: 0,30 s Überblenden mit gleicher Fläche. Suche: Scheibe 1,6 s je Weg, easeInOut. Verbunden: Die Scheibe rückt in die Mitte, dann öffnet das Pult.
„Bewegung reduzieren“: kein Schrumpfen, Gleiten oder Linie; nur Überblenden 0,15 s. In der Suche steht die Scheibe in der Mitte und wird in 1,6 s zwischen 40 % und 100 % kräftig, dazu der Satz „Wir suchen …“.
Haptik: Tastgefühl bei jedem Druck. OK mittel, Pfeile und Ziffern leicht, Ton weich (soft), Sender fest (rigid), Ein/Aus schwer; Wiederholung beim Festhalten leicht 0,5; Fehler: Benachrichtigung „error“.

18 VOICEOVER
Reihenfolge Pult: Gerät („Wohnzimmer, verbunden / keine Verbindung, Gerät wechseln“), Ein/Aus, Fernseher, Sender, Ton, Stumm, Quelle, Ziffern, Pfeile, OK, Zurück, Start, untere Reihe.
Fernseher: Ruhe „Anzeige, bereit“; nach einer Taste Ansage „ARD gesendet“ (Announcement, beim Festhalten nur am Ende); Störung mit ganzem Satz.
Sender und Ton: je ein einstellbares Element, Ton mit Wert „18“. Stumm als Schalter, Wert nur, wenn gemeldet. Pfeile einzeln. Wischfläche: fünf Aktionen. Gewähltes trägt .isSelected. Marke, Begrüßungsbild und Suchbild ausgeblendet; Suche sagt „Suche läuft“, dann das Ergebnis an.
Unterscheiden ohne Farbe: Umriss 1,5 um Säulen und Kreis.

19 NEUE ODER GEÄNDERTE TEXTE (DE / EN; übrige sechs Sprachen nachziehen)
key.home Start / Home · pult.volume.short Ton / Volume · pult.channel Sender / Channel · pult.digits Ziffern / Numbers · pult.arrows Pfeile / Arrows · key.unmute Ton an / Unmute
tv.silent.sub Antwortet nicht. / Not responding. · tv.repair Bitte neu koppeln / Please pair again · tv.repair.sub Kopplung fehlt. / Not paired. · pult.pair Koppeln / Pair
power.on.title Einschalten / Turning on · power.on.body Das geht nur am Fernseher selbst oder mit seiner Fernbedienung. / This only works on the TV itself or with its own remote. · common.gotIt Verstanden / Got it
tafel.back Zurück zum Pult / Back to remote · tafel.back.short Zum Pult / Remote · tafel.firstHint 2 s halten, dann Sender wählen / Hold 2 s, then pick channels · apps.last zuletzt geöffnet / last opened
devices.on.title Ist Ihr Fernseher an? / Is your TV on? · devices.on.sub Wir suchen im WLAN … / Searching your Wi-Fi … · devices.on.brand Wir suchen im WLAN, zuerst nach %@ … / Searching your Wi-Fi, %@ first … · devices.on.now Jetzt ist er an / It’s on now
label.ready Fernseher einschalten, dann verbinden. / Turn on the TV, then connect. · label.setup Am Fernseher einstellen / Set up on the TV
check.reach.fail Er antwortet nicht. Bitte schalten Sie den Fernseher ein. / It isn’t responding. Please turn on the TV. · check.wifi.off Bitte WLAN am iPhone einschalten. / Please turn on Wi-Fi on the iPhone. · check.wifi.other Bitte ins selbe WLAN wie der Fernseher wechseln. / Please join the same Wi-Fi as the TV. · check.allow.pending Bitte neu koppeln. / Please pair again. · check.allow.fail Am Fernseher abgelehnt. Dort die Steuerung per App erlauben. / Declined on the TV. Allow control by app there. · check.speed.slow Langsam. Näher an den Router gehen. / Slow. Move closer to the router. · check.done Zum Pult / To the remote
kb.swipe Wischen / Swipe · kb.tapOK Tippen ist OK / Tap for OK · kb.play Abspielen / Play · welcome.hello Hallo / Hello · welcome.brands Für Samsung, LG, Roku, Sony, Philips und Google TV / For Samsung, LG, Roku, Sony, Philips and Google TV
q.brand.unknown Weiß ich nicht / I don’t know · q.price Zapuno Voll: %1$@ einmalig oder %2$@ pro Jahr. Vorher wird nichts abgebucht. / Zapuno Full: %1$@ once or %2$@ per year. Nothing is charged before that. (Produktname wie in der bestehenden englischen Datei)
me.free Ein Fernseher gratis / One TV free · me.free.left Noch %1$d von %2$d Schildern gratis / %1$d of %2$d labels left free · me.once Einmal gekauft, bleibt für immer / Bought once, yours to keep · me.year Jahresabo aktiv / Yearly plan active · me.stores Was Zapuno speichert / What Zapuno stores · me.photos Fotos vom Typenschild / Label photos · me.ai Auswertung durch %@ / Analysis by %@ · me.ai.on erlaubt / allowed · me.ai.off nicht erlaubt / not allowed
VoiceOver: a11y.tv.ready Anzeige, bereit / Display, ready · a11y.sent %@ gesendet / %@ sent · a11y.searching Suche läuft / Searching
Entfällt: key.chUp, key.chDown, check.next, check.skipped, q.welcome.b1–b3, kb.padHint, label.model, label.year, label.confidence.

20 AM QUELLTEXT GEPRÜFT
Zahl und „stumm“ melden LG, Sony, Philips, Beispiel; nicht Roku, Samsung, Google TV. Apps: Samsung, LG, Roku, Google TV, Beispiel. Text senden: nicht Sony, Philips. Einschalten: nicht LG, Philips. Zwei Fernseher nur mit Zapuno Voll. Echo dauert schon heute 2 s. hasLifetime und isPremium sind im Kern öffentlich.
Neu zu bauen: Ruhezeichen statt Gerätename im Fernseher; blauer Rahmen; „Ton an“; Blatt nach „Aus“; Koppeln in der Kreismitte; Farbtasten, Zurück und Start im Ziffernmodus; Suchseite mit drei Zuständen und Neustart; Code als Seite; eigene Ansichten für Einstieg und Ich; Komma-Umwandlung; Gründe im Demo und Prompt.
Geändertes Verhalten: Ein leeres Senderfeld ist gesperrt nicht mehr sichtbar (heute sofort einrichtbar).
