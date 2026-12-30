# Maßstab: Preisgekrönte Apps

Fassung 1, 30.12.2026. Gilt für alle bestehenden und künftigen iPhone-Apps. Ergänzt `DESIGN_STANDARD.md`, `PREMIUM_LEITFADEN.md` und `SOLL_KRITERIEN.md`, ersetzt sie nicht. Bei Widerspruch gelten die Wünsche des Inhabers zuerst, dann der Design-Standard.

## 1. So wird damit gearbeitet

1. Je App jede Regel aus Abschnitt 3 prüfen: erfüllt, verletzt oder trifft nicht zu. Jede Antwort braucht einen Beleg (Bildschirmfoto, Video, Test oder Stelle im Programmtext). Ohne Beleg gilt die Regel als nicht geprüft.
2. Verletzte Regeln kommen in den Sollplan der App, in dieser Reihenfolge: falsche oder fehlende Ergebnisse, Datenverlust, Sackgassen, Lesbarkeit, Führung, Feinheiten, Signaturmoment.
3. Bestehendes Design bleibt. Klare Mängel werden sofort behoben. Neue Gestaltung entsteht nur als Variante und muss im blinden Seitenvergleich gewinnen.
4. **Ausschluss:** Verletzt eine App eine mit A markierte Regel, bekommt sie keine 9, egal wie schön sie ist.

**Urteile:** *gleich* heißt gleich umsetzen. *testen* heißt erst als Variante oder Schalter bauen und vergleichen. *verwerfen* heißt nicht bauen.

**Quellen:** V = Video aus der Sammlung mit Datum. HIG = Apples Gestaltungsrichtlinien. WWDC = Vortrag von Apple. ADA = Begründung des Apple Design Award. E = eigenes Urteil von Claude, nicht belegt. Links stehen am Ende.

## 2. Was die Preisträger gemeinsam haben

Zusammenfassung aus Apples Begründungen 2025 und 2026, Deutung durch Claude:

| Muster | Beispiel | Folge für unsere Apps |
|---|---|---|
| Ein einziger klarer Gedanke trägt die App | CapWords macht aus Fotos von Alltagsdingen bewegliche Sticker zum Vokabellernen | In einem Satz sagen, was nur diese App so macht. Gelingt das nicht, fehlt die Eigenart. |
| Der Inhalt selbst ist das Bild | Tide Guide zeigt die Gezeiten Stunde für Stunde als bewegte Kurve auf dem ganzen Bildschirm | Das Ergebnis der App groß und schön zeigen, nicht eine Karte darüber. |
| Verlässliche, ruhige Information | Watch Duty wurde für klare Angaben in ernster Lage gelobt | Bei Geld, Gesundheit und Verträgen kommt Klarheit vor Wirkung. |
| Bedienhilfen sind Teil des Entwurfs | Guitar Wiz und Speechify wurden auch dafür gelobt | Große Schrift, VoiceOver und Kontrast gehören zum Entwurf, nicht zur Nacharbeit. |
| Ohne Anleitung verständlich | Sago Mini Jinja's Garden kommt ohne Lesen aus, Moonlitt führt leicht ein | Der erste Handgriff erklärt die App. |
| Tief mit dem iPhone verbunden | Moonlitt nutzt viele Apple-Plattformen | Widget, Kurzbefehl und Live-Anzeige dort, wo sie wirklich nützen. |

## 3. Die Regeln

### 3.1 Benutzerführung

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| F1 A | Jede Seite beantwortet: Wo bin ich, was kann ich tun, wohin geht es weiter? | Fremder Prüfer sieht das Bild 5 Sekunden und nennt alle drei | WWDC 359 | gleich: wirkt auf jeder Seite |
| F2 | Der Titel nennt den Inhalt der Seite, nicht den Namen der App | Bildschirmfotos aller Seiten | WWDC 359 | gleich: kleiner Aufwand |
| F3 | Reiter sind Orte und keine Aktionen, nur so viele wie nötig | Jeder Reiter öffnet eine Seite mit Inhalt | WWDC 359 | gleich. Eine Kamerataste in der Mitte bleibt, wird aber klar als Aktion abgesetzt |
| F4 A | Keine Sackgasse: Jede Seite hat einen sichtbaren Ausweg, auch bei Fehler, ohne Netz und während der Auswertung | Alle Zustände durchklicken | WWDC 250 | gleich: häufigster Grund für Ärger |
| F5 | Der häufige Weg liegt vorn, Seltenes eine Ebene tiefer | Tipps bis zum Ergebnis zählen, nicht mehr als beim Vorbild | WWDC 250, 359 | gleich |
| F6 | Gleiches Aussehen bedeutet gleiches Verhalten, gleiche Wörter für gleiche Dinge | Liste aller Tasten und Begriffe je App | WWDC 250, HIG Writing | gleich |
| F7 | Listen für strukturierte Angaben, Raster nur für Bilder | Sichtprüfung | WWDC 359 | gleich, wo ein Raster das Lesen stört; sonst nicht umbauen |
| F8 | Lange Inhalte sind nach Zeit, Fortschritt oder Zusammenhang gruppiert | Liste mit 100 Einträgen ansehen | WWDC 359 | gleich |
| F9 | Nach Rückkehr steht alles wie zuvor: Reiter, Blätterstand, begonnene Eingabe | App verlassen, beenden, zurückkehren | E | gleich |

### 3.2 Erster Start

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| S1 | Lernen durch Tun: Der erste Handgriff ist die Einführung | Ersten Nutzen ohne Texttafeln erreichen | HIG Onboarding | gleich |
| S2 A | Berechtigung erst, wenn sie gebraucht wird, mit Grund. Bei Ablehnung geht die App weiter | Kamera, Fotos und Mitteilungen ablehnen | HIG Onboarding, WWDC 250 | gleich |
| S3 | Kein Konto vor dem ersten Nutzen | Frisch installieren | V 28.12. 8:39, HIG | gleich |
| S4 | Jede Frage verändert sichtbar das Ergebnis, sonst entfällt sie | Je Frage die Stelle nennen, an der die Antwort wirkt | E | gleich: trennt persönlich von lästig |
| S5 | Sinnvolle Voreinstellungen, Einrichtung später möglich | Alles überspringen | HIG Onboarding | gleich |
| S6 | Längere persönliche Einführung mit Ziel und Begründung | Schalter lang gegen kurz | V 28.12. 8:39 | testen: Zahlen stammen vom Ersteller, Apple rät zu kurz |
| S7 | Bezahlseite nach der Einführung statt nach dem ersten Ergebnis | Schalter für den Zeitpunkt | V gegen HIG Onboarding | testen: Die Quellen widersprechen sich, bisher gilt nach dem ersten Nutzen |
| S8 | Über 100 Seiten Einführung, Frage nach dem Geschlecht ohne Bedarf | entfällt | V 28.12. 8:39 | verwerfen: der Ersteller nennt die Länge selbst übertrieben |

### 3.3 Funktion, KI und Vertrauen

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| K1 A | Ein KI-Ergebnis ist zuerst eine Vorschau. Jeder Wert lässt sich mit einem Tipp ändern, erst danach wird gespeichert | Falsches Ergebnis berichtigen | WWDC 250 | gleich |
| K2 A | Unsicherheit steht beim Wert, in Worten. Unerkennbares führt zu einem ehrlichen "nicht erkannt" | Unscharfes, dunkles und unpassendes Foto | WWDC 250 | gleich |
| K3 A | Folgen mitdenken: Allergie, Medikament, Geld, Frist. Hinweis dort, wo entschieden wird | Je App den schlimmsten Irrtum benennen und durchspielen | WWDC 250 | gleich |
| K4 | Während der Auswertung bleibt das eigene Foto stehen, Platzhalter haben die Form des Ergebnisses, nichts springt | Langsames Netz | HIG Loading | gleich, steht im Leitfaden |
| K5 | Dauer ehrlich zeigen, andere Teile bleiben bedienbar | Antwort um 20 Sekunden verzögern | HIG Loading | gleich |
| K6 A | Eingaben und Fotos gehen bei Abbruch, Anruf oder Netzfehler nicht verloren | Flugmodus und App beenden mitten im Vorgang | E, Belastungsprüfung | gleich |
| K7 A | Jede Taste tut, was sie sagt | Alle Tasten auf allen Seiten einmal drücken | V 28.12. 7:09 | gleich |
| K8 | Jede App hat drei bis fünf echte Vorteile gegenüber dem Marktführer | `VORTEILE.md` | bestehender Standard | gleich |

### 3.4 Rückmeldung, Fehler, Sicherheit

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| R1 A | Rückgängig statt Nachfrage. Nachfrage nur bei unwiderruflichem, unerwartetem Verlust | Löschen, ändern, verschieben | WWDC 250, HIG Feedback | gleich |
| R2 | Rückgängig bringt den Eintrag an genau seinen alten Platz | Eintrag in der Mitte löschen und zurückholen | V 27.12. 18:13 | gleich |
| R3 A | Die Fehlermeldung steht am Ort des Problems und sagt, was zu tun ist. Kein Vorwurf, kein "Ungültig", kein "Hoppla" | Alle Fehlertexte lesen | HIG Writing | gleich |
| R4 | Der Status steht beim betroffenen Eintrag, Meldefenster nur für Kritisches | Meldefenster zählen | HIG Feedback | gleich |
| R5 | Geht etwas nicht, steht der Grund dabei | Gesperrte Tasten prüfen | HIG Feedback | gleich |
| R6 | Leere Seiten zeigen den nächsten Schritt mit Taste | App ohne Daten öffnen | HIG Writing | gleich, steht im Leitfaden |
| R7 | Hinweise mit wichtigem Inhalt verschwinden nicht von selbst | Hinweise mit VoiceOver abwarten | HIG Accessibility | gleich. Kurze Bestätigung ohne neuen Inhalt darf verschwinden |
| R8 | Dauert eine Taste, zeigt sie das selbst, zum Beispiel "Wird gesichert" | Langsames Netz | HIG Buttons | gleich |

### 3.5 Tasten und Gesten

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| T1 | Eine auffällige Taste je Seite, höchstens zwei. Rang entsteht durch den Stil, nicht durch die Größe | Bildschirmfotos | HIG Buttons | gleich |
| T2 A | Löschende Tasten sind nie die auffällige Taste | Sichtprüfung | HIG Buttons | gleich |
| T3 A | Tippfläche mindestens 44 x 44 pt, etwa 12 pt Abstand bei Tasten mit Fläche, 24 pt ohne | Automatischer Test, Accessibility Inspector | HIG Accessibility, Buttons | gleich |
| T4 | Reaktion beim Berühren, Ausführung beim Loslassen, Abbruch durch Wegziehen | Zeitlupe | WWDC 803 | gleich |
| T5 A | Jede Wischgeste hat eine sichtbare Taste als zweiten Weg | Ohne Wischen bedienen | HIG Accessibility | gleich |
| T6 | Gezogenes folgt dem Finger, gibt am Rand weich nach und nimmt den Schwung mit | Eigene Regler, Karten und Diagramme prüfen | WWDC 803 | gleich bei eigenen Gesten, sonst Systembauteile |
| T7 | Tastentext beginnt mit einem Verb und sagt die Folge | Alle Tastentexte lesen | HIG Buttons, Writing | gleich |
| T8 | Doppeltipp als einziger Weg | entfällt | WWDC 803 | verwerfen: verzögert den einfachen Tipp und wird nicht gefunden |

### 3.6 Bewegung und Haptik

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| B1 | Jede Bewegung erklärt etwas: Woher kommt es, was hat sich geändert? Sonst entfällt sie | Je Bewegung den Zweck nennen | HIG Motion | gleich, steht im Leitfaden |
| B2 | Häufige Handgriffe fast ohne Bewegung | Hauptvorgang zehnmal nacheinander | HIG Motion | gleich |
| B3 A | Jede Bewegung ist unterbrechbar, nichts sperrt die Bedienung | Während der Bewegung tippen und zurück | WWDC 803, V 27.12. 18:13 | gleich |
| B4 | Feder ohne Nachschwingen (Dämpfung 1,0). Nachschwingen um 0,8 nur nach einem Wurf mit dem Finger | Programmtext | WWDC 803 | gleich |
| B5 | Rein und raus auf demselben Weg, Karten öffnen sich an ihrem Ort | Zeitlupe | WWDC 803, V 27.12. 18:13 | gleich |
| B6 A | "Bewegung reduzieren" ersetzt Wege durch Überblendung | Einstellung einschalten | HIG Accessibility | gleich |
| B7 | Haptik nur mit Apples Bedeutung: Erfolg, Warnung, Fehler, Auswahl. Selten, im selben Moment wie das Bild | Alle Auslöser auflisten | HIG Haptics | gleich |
| B8 | Zahl rollt beim Ergebnis hoch | Nur im Ergebnismoment, höchstens 0,3 Sekunden, Seitenvergleich | V 27.12. 18:13 | testen: unser Leitfaden verlangt sofort lesbare Zahlen |
| B9 | Symbole verwandeln sich ineinander | Nur bei echtem Zustandswechsel | V 27.12. 18:13, HIG Motion | testen: schnell verspielt |
| B10 | Magnetische Tasten, Lichtfleck am Mauszeiger, Text beim Überfahren | entfällt | V 27.12. 18:13 | verwerfen: für Webseiten mit Maus gemacht |

### 3.7 Gestaltung bis ins Detail

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| D1 | Rangfolge durch Größe, Gewicht und Kontrast. Beim Zusammenkneifen der Augen bleibt das Wichtigste sichtbar | Bild unscharf stellen | WWDC 359, HIG Typography | gleich |
| D2 A | Systemtextstile, Fließtext 17 pt, nichts unter 11 pt, keine dünnen Schnitte | Programmtext | HIG Typography, Accessibility | gleich |
| D3 A | Schrift bis 200 %: nichts abgeschnitten, Zeilen brechen um, Symbole wachsen mit | Größte Bedienhilfen-Schrift auf allen Kernseiten | HIG Typography, Accessibility | gleich |
| D4 A | Kontrast 4,5:1, ab 18 pt oder fett 3:1, hell und dunkel | Messung | HIG Accessibility | gleich |
| D5 A | Farbe ist nie das einzige Zeichen, dazu Form oder Wort | Bild in Graustufen | HIG Accessibility | gleich |
| D6 | Eine Akzentfarbe, sparsam. Systemfarben, die sich an Dunkel und Kontrast anpassen | Farbliste je App | WWDC 359, HIG | gleich, steht im Standard |
| D7 | Schmuck ohne Zweck raus: Linien, Kästen, Symbole | Element weglassen: Fehlt etwas? | WWDC 359, 250 | gleich |
| D8 | Text auf Fotos immer mit Verlauf oder Unschärfe darunter | Helles und dunkles Foto | WWDC 359 | gleich |
| D9 | Bilder in einer Liste haben gleiche Machart, Größe und Licht | Sichtprüfung | WWDC 359 | gleich: unsere Prüfer nennen uneinheitliche Fotos am häufigsten |
| D10 | Innere Rundung ist äußere Rundung minus Abstand | Messung | V 27.12. 23:54 | gleich, steht im Standard |
| D11 | Eine gemeinsame linke Kante, Abstände im 8er-Raster | Raster über das Bildschirmfoto legen | bestehender Standard | gleich |
| D12 | Glaseffekt (Liquid Glass) nur an Navigation und Bedienung, nie im Inhalt, nie gestapelt | Sichtprüfung auf iOS 26 | HIG Materials | gleich als Grenze. Systembauteile liefern ihn von selbst |
| D13 | Eigene Glasflächen darüber hinaus | Seitenvergleich, Lesbarkeit mit "Transparenz reduzieren" | ADA 2026, HIG Materials | testen: Preisträger nutzen es stark, Apple mahnt zur Sparsamkeit |
| D14 | Farbreihen nach OKLCH aufbauen | Alte gegen neue Diagrammfarben | V 27.12. 23:54 | testen: Nutzen nur bei Farbreihen |
| D15 A | Kein KI-Look: lila Verläufe, leuchtende Kugeln, Funkelsterne, Roboter, "Willkommen zurück", gleichförmige Zahlenkarten | Liste abhaken | V 28.12. 7:09, bestehender Standard | verwerfen, wo es vorkommt entfernen |
| D16 | Alle Seiten wirken wie aus einer Hand, auch Einstellungen, Bezahlseite, Fehler und Widget | Alle Seiten nebeneinander legen | V 28.12. 7:09, WWDC 250 | gleich |
| D18 A | VoiceOver liest jede Taste, jedes Bild und jedes Diagramm sinnvoll vor | Kernablauf mit VoiceOver und geschlossenen Augen | HIG Accessibility, ADA 2025 | gleich |
| D17 | Komplett neues Design ohne konkreten Mangel | entfällt | eigene Vergleiche vom 26.12. | verwerfen: verlor oft gegen die alte Fassung |

### 3.8 Freude und Eigenart

| Nr. | Regel | So wird geprüft | Quelle | Urteil und Grund |
|---|---|---|---|---|
| E1 | Je App ein Gefühl festlegen, zum Beispiel ruhig, sicher oder neugierig. Text, Farbe, Bewegung und Haptik stützen es | Drei fremde Prüfer nennen das Gefühl | WWDC 250 | gleich |
| E2 A | Genau ein Signaturmoment aus dem Inhalt der App, im Kernablauf | In einem Satz beschreibbar, bei keiner anderen unserer Apps vorhanden | ADA 2025, 2026 | gleich als Entwurf, eingebaut nach gewonnenem Vergleich |
| E3 | Diagramme sind groß, antippbar und zeigen den Wert unter dem Finger | Finger über das Diagramm ziehen | ADA 2026 (Tide Guide) | gleich bei Apps mit Verlauf |
| E4 | Konfetti als Ersatz für Freude | entfällt | WWDC 250 | verwerfen: Freude entsteht aus dem Ergebnis |
| E5 | Mehrere Farbwelten zur Wahl | Schalter | V 28.12. 8:39 | testen: Mehraufwand auf jeder Seite |
| E6 | Glücksrad, falscher Zeitdruck | entfällt | Videos zu Bezahlseiten | verwerfen: schadet dem Vertrauen, rechtlich heikel |

## 4. Wann eine App eine 9 ist

Eine 9 heißt: auf Augenhöhe mit den besten Apps ihrer Art. Alle fünf Bedingungen müssen stimmen.

1. Keine Regel mit A ist verletzt.
2. Mindestens 90 % der übrigen Regeln mit "gleich" sind belegt erfüllt.
3. Der Kernablauf klappt mit zehn echten, auch schwierigen Eingaben ohne Hilfe.
4. Blinder Vergleich der Kernseiten mit echten Bildern eines Preisträgers oder Marktführers: Die App gewinnt oder hält in mindestens der Hälfte der Paare mit.
5. Fünf fremde Menschen erreichen das erste Ergebnis ohne Erklärung. Bis das geprüft ist, lautet die Note "9 im Prüfstand", nicht "9".

Die Schwellen in 2 bis 5 sind Festlegungen von Claude.

**Was die Note hebt, nach den eigenen Vergleichen vom 26.12.:** echte Fehler beheben, bessere und einheitliche Fotos, Lesbarkeit. **Was sie kaum hebt:** weiteres Polieren und Umbau nach dem Geschmack einzelner Prüfer. Die Prüfer schwanken um 0,2 bis 0,3 Punkte. Zur Eichung: Apples Karten-App bekam von denselben Prüfern 7,4 (nur ein Bild).

## 5. Grenzen dieses Maßstabs

- Zwei Gestaltungsvideos (27.12. 23:54 und 20.12. 21:04) waren zu groß, um das Bild zu sehen. Ausgewertet ist nur der gesprochene Text.
- Die Begründungen der Preise sind kurz. Keine der Preisträger-Apps wurde dafür selbst auf dem Gerät bedient.
- Die Richtlinien ändern sich. Vor einer neuen App die verlinkten Seiten kurz prüfen.

## 6. Quellen

- WWDC 250: [Principles of great design, 2026](https://developer.apple.com/videos/play/wwdc2026/250)
- WWDC 359: [Design foundations from idea to interface, 2025](https://developer.apple.com/videos/play/wwdc2025/359/)
- WWDC 803: [Designing Fluid Interfaces, 2018](https://developer.apple.com/videos/play/wwdc2018/803/)
- HIG: [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), [Typography](https://developer.apple.com/design/human-interface-guidelines/typography), [Motion](https://developer.apple.com/design/human-interface-guidelines/motion), [Haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics), [Materials](https://developer.apple.com/design/human-interface-guidelines/materials), [Writing](https://developer.apple.com/design/human-interface-guidelines/writing), [Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding), [Loading](https://developer.apple.com/design/human-interface-guidelines/loading), [Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback)
- ADA: [Preisträger 2026](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/), [Preisträger 2025](https://www.apple.com/ca/newsroom/2025/06/apple-unveils-winners-and-finalists-of-the-2025-apple-design-awards/)
- V: Videosammlung des Inhabers, Datum und Uhrzeit nach Dateiname
