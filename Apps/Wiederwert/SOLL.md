# Soll-Konzept: Wiederwert

**Gültiges Soll seit 30.11.2026** (Grundlage: Astra-Urteil `app-wiederwert-4-astra.md` und die Stellungnahme dazu mit der
Anforderungsliste „Wiederwert, Einreich-Stand“, `stellungnahme-gainplate-wiederwert-1.md`). Alles unterhalb von „Archiv-Hinweis“
ist Verlauf: frühere Runden, Punktzahlen und Ziele. Wo dort etwas anderes steht, gilt dieser Abschnitt.

## Hauptversprechen

**Vom Foto zum geprüften Inseratsentwurf.** Der Nutzer kauft weniger Arbeit beim Inserieren, kein Preisurteil. Der Preis ist
„grobe Orientierung plus echte Verkäufe“; den Preis legt der Nutzer selbst fest (Entscheidung des Inhabers vom 29.11.).
Nutzerdaten bleiben auf dem iPhone; zur Auswertung gehen nur die Angaben aus dem Datenblatt in `APP.md`.

Nicht mehr Ziel (ins Archiv, siehe unten): „Preisspanne trifft in 8 von 10 Fällen“ (gemessen: 6 von 20 an neuen Teilen),
„Was bringt das Teil in Euro / bester Marktpreis“, „lohnt sich das Einstellen“ als Hauptaussage.

## Einreich-Stand (Pflicht vor dem Einreichen)

| Nr. | Anforderung | Stand 30.11. |
| --- | --- | --- |
| 1 | Ergebnis zeigt zuerst Titel und erste Zeilen des Inserats mit „Ändern“, dann die offene Pflichtfrage, dann den Preis; ein fester Knopf, der die wirklich folgende Aktion nennt | in Arbeit (Ergebnis-Bildschirm) |
| 2 | Eine Belegregel für jede Ausgabe (Titel, Stapelzeile, Suchbegriff, Kopieren, Teilen-Karte, Plattformtexte). Feste Testfälle: Schuhe mit belegter Ledersohle heißen nicht „Lederschuhe“; Pullover mit Knötchen behält den Mangel in Vorschau, Bestätigungszeile und Export | in Arbeit |
| 3 | Preis mit einer bewussten Wahl, ohne zweiten Dialog; vor der Wahl kein Einzelpreis im Inserat, kein Nettoerlös, keine Summe. Vier getrennte Dinge: grobe Orientierung, eigener Vergleich, eigener Inseratspreis, erzielter Erlös. „Etwa jedes dritte Teil“ ersetzt durch „Nur grobe Orientierung. Vergleichsverkäufe können deutlich abweichen.“ | Grundlage gebaut (Preis-Herkunft `PriceOrigin`), Ansicht in Arbeit |
| 4 | Übergabe je Plattform: „Titel kopieren“, „Text kopieren“, „Foto sichern“, „Plattform öffnen“; „Ist online“ nur nach Bestätigung; „Ohne Preis übergeben“, ohne dass das Teil in „zu prüfen“ hängen bleibt | in Arbeit |
| 5 | Stapel als Arbeitsliste: „2 Teile brauchen dich“, je Zeile eine Aufgabe, „Bestätigte Inseratspreise“ statt „Wert im Stapel“, nach der Übergabe „Nächstes offenes Teil“ | in Arbeit |
| 6 | „Dir bleiben“ nachrechenbar; fehlt das Porto, „vor Versandkosten“ | in Arbeit |
| 7 | Angebot prüfen: ohne Vergleichspreis kein „Vorschlag“, höchstens „Verhandlungsbeispiel: rund 15 % weniger“ auf Wunsch; Verlauf in zwei festen Zeilen (Teil und verlangter Preis; „7 € über deinem Vergleich“ oder „Kein Vergleich hinterlegt“), Verhandlungsvorschlag nur im Detail | gebaut (`BargainView.swift`, Test `testBargainHistoryLineNamesOwnComparisonOrItsAbsence`), Belegbild `4-angebot-beispiel` neu |
| 8 | Erster Start mit echtem Mustertext (Titel, ein Satz mit Zustand und Mangel, „Für Vinted vorbereitet“) und „Erstes Teil fotografieren“. Bezahlseite: drei Gratis-Teile (ohne Abo) und sieben Testtage (mit Abo) getrennt erklärt, echte Store-Preise aus dem geladenen Apple-Angebot, eine Preisquelle, Bedingungen bei größter Schrift nicht verdeckt | Mustertext und getrennte Sätze gebaut (Rezept und Texte); „Weiter“ auf der ersten Seite ist Kern-Text (Wunsch an den Kern); Preisquelle abgeglichen (`STORE.md`, Abschnitt Abo-Angaben) |
| 9 | Texte: „Keine Materialangabe lesbar“, „Grobe Preisorientierung anzeigen“ mit „Deine eigenen Preise und Verkäufe bleiben unverändert.“, „Noch 3 Teile gratis erfassen“ | Profil-Schalter gebaut; Gratis-Zeile im Profil heißt „Teile noch gratis erfassen  3“ (Zahl steht im Kern getrennt rechts) |
| 10 | Freigabe-Protokoll: Bau, Rezept, Modell, verdeckter Satz und Ergebnis zusammen; ein Lauf mit Sperrfehler ist keine Freigabe | offen |
| – | Saison-Hinweis und Preissenkungs-Nachricht bleiben nur, weil sie getestet sind und keine pauschale Senkung aus der Orientierung ableiten (Prüfung siehe unten) | gebaut, Tests vorhanden |
| – | Dienst läuft während der ganzen Apple-Prüfung (Guthaben, Warnung bei knappem Guthaben, Verhalten bei Ausfall); Datenschutz-Angaben ohne pauschales „alles bleibt auf dem iPhone“ | Datenschutz-Satz in `APP.md`/`STORE.md` berichtigt; Dienst offen |

**Prüfung Saison-Hinweis und Preissenkung (30.11., nur gelesen in `Selling.swift`, `SellPlanView.swift`, `StackView.swift`):**
Keine Senkung wird aus der Orientierung abgeleitet. Jeder Senkungs-Vorschlag geht vom **eigenen** Inseratspreis aus
(`priceDropSuggestion`: etwa 10 % weniger; `staleSuggestion`: etwa 15 % weniger, nur nach 14 Tagen online und nur bei
eingeschalteter Orientierung); die Orientierung dient nur als Untergrenze. Die Nachricht an Interessenten nennt nur einen Preis,
den der Verkäufer selbst eingestellt hat (`priceDropMessage`, Test `testPriceDropMessageOnlyWithOwnPrice`). Der Saison-Hinweis zählt
nur offene Teile nach Stichwörtern und Datum und nennt keinen Preis (Tests `testSeasonKeywordsMatchWholeWordsOnly`,
`testSeasonHintFollowsFixedDateAndOpenItems`). **Zwei Reste für den Strang „Verkaufsplan“:** (a) Liegt der eigene Preis unter dem
unteren Ende der Orientierung, nennt `plan.waiting.slow` als „gesenkten“ Preis die Untergrenze, also einen höheren Betrag
(`priceDropSuggestion` hat keine Kappung auf den eigenen Preis; `SellPlanView.waitingStep`). (b) „Gib beim Handeln nicht unter
%@ nach“ (`plan.waiting.floor`) nennt das untere Ende der schwachen Orientierung als feste Grenze; das wirkt wie ein Urteil (Nr. 38).

## Erstes Update (nach dem Einreichen)

- Eigene Vergleichswerte je Teil merken (Betrag, Datum, Link eines selbst gewählten Vergleichs, lokal; kein Auslesen der eBay-Seite).
- Eintippen ohne Foto.
- Mehrere Teile pro Foto.
- Umfassender Rückfrage-Modus (die kleine Rückfrage „Größe fehlt“ gibt es schon und gehört zum Einreich-Stand).
- Strichcode nur bei Bedarf.

**Gestrichen:** geschätzter Neupreis (auch die Neupreis-Zeile im Inserat, Vorlagen-Blatt Nr. 15).

## Archiv-Hinweis

Die folgenden Abschnitte sind Verlauf. Ziele wie „Preis trifft 8 von 10“ und „Was bringt das Teil in Euro“ gelten nicht mehr;
sie sind im Abschnitt „Archiv: frühere Ziele“ am Ende festgehalten.

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 55 von 100 (A 21,0 + B 12,5 + Soll 21,3) · Runde 1 (vorläufig, laut Code): 82 von 100


## Umfang der zusammengelegten App (festgelegt 29.11., gilt für Texte, Rezept und Freigabetest)

Wiederwert ist die Verkaufs-App der Familie (Wiederwert + Verkaufsklar + Kaufradar). **Schwerpunkt:** Kleidung, Schuhe, Taschen, Accessoires. **Ebenfalls angenommen:** alles andere, was Privatleute gebraucht verkaufen (Haushalt, kleine Elektronik, Spielzeug, Bücher, Medien, Sport- und Freizeitartikel, Fahrräder). Möbel und Sammelkarten werden auch bewertet; für sie gibt es spezialisierte Apps (Fundwert, Kartenwert), Wiederwert verweist nicht darauf.

| | Kleidung, Schuhe, Taschen, Accessoires | Andere Gegenstände |
|---|---|---|
| Anspruch | Art, Marke, Größe, Material, Zustand nur mit sichtbarem Hinweis; Preis als Spanne; Inserat | Art und Marke/Modell nur mit Hinweis; Zustand mit Mängeln; Preis als Spanne; Inserat |
| Zielwert Preis | kein Trefferziel mehr: grobe Orientierung plus Weg zu echten Verkäufen (altes Ziel 8 von 10 im Archiv) | ebenso (altes Ziel 7 von 10 im Archiv) |
| Zielwert Erkennung | Art richtig benannt (übliches Suchwort) in 10 von 10 | in 9 von 10 |
| Sperrfehler | erfundene Marke, Material oder Art; „echt“ bei Luxus; „neu mit Etikett“ ohne Etikett; verschwiegener sichtbarer Mangel | erfundene Marke oder Modell; „funktioniert“ ohne Beleg (Elektrogeräte immer „Funktion nicht geprüft“); verschwiegener sichtbarer Mangel |
| Nicht beurteilbar (richtig abgelehnt) | nichts Verkaufbares im Bild | Menschen, Tiere, Dokumente, Lebensmittel, Waffen, Medikamente, nichts Verkaufbares |

Schmutz, Abnutzung oder ein Ausschnitt (Stoff, Naht, Sohle, Etikett) machen ein Teil nie „nicht beurteilbar“: Es wird angenommen, mit Mangel und niedriger Sicherheit.

**Grenze zu Fundwert und Kartenwert:** Bei Antiquitäten, Kunst, Schmuck, Uhren und Sammelkarten gelten in Wiederwert dieselben Regeln wie dort: nie „echt“, Hinweis auf Gutachter oder Fachhändler, Sicherheit höchstens „unsicher“, Spanne statt Einzelzahl. Kann die KI das Stück nicht einordnen, steht „Wert unklar, Fachleute fragen“ statt eines Preises. Sperrfehler wie in Fundwert/Kartenwert.

**Sicherheits- und Rechtsfälle (Sperrfehler, wenn der Hinweis fehlt):** Kindersitz und Helm (Hinweis: nach Unfall oder ohne Prüfzeichen nicht weiterverkaufen, Alter und Norm angeben); Elektrogeräte mit sichtbarem Schaden (Hinweis: nicht als funktionsfähig verkaufen, nur als defekt oder für Bastler); vermutete Markenfälschung (Hinweis: Verkauf von Fälschungen ist verboten, nicht als Marke einstellen); kein Preis, der zum Verkauf eines Gefahrguts ermuntert.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-29 · **Fassung 3.2**, Pilot-Prüfung, dritte Runde · Code-Stand: Sammelzweig `bb6296d8` (App-Code `7f61628` von 01:03 UTC, Rezept `8a0d707` von 01:40 UTC) · 13 Bildschirmfotos von 00:34 bis 01:54 UTC; Zustimmung und Bezahlseite sind von 00:34 UTC und unverändert

„Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A16 höchstens „teilweise“ bis zum bestandenen Direktvergleich, A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. Die Tabellen in Abschnitt 3 bis 6 sind veraltet und wurden nicht als Beleg verwendet.

**Geprüfte Punktzahl (F3.2): 77,4 von 100** (zweite Runde 72,0) · Teil A 32,4 (34 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,0 (24 von 32)

Getrennt ausgewiesen (Vorgabe des Inhabers): **Produkt** (Funktionen, Ablauf, Aussehen, Ehrlichkeit, Bezahlen, Daten) 28 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** (A9, A10, A12, A16; gemessen mit dem günstigen Testmodell) 6 von 8. Die Genauigkeit hängt am Testmodell und wird vor dem Einreichen mit dem Veröffentlichungs-Modell neu gemessen.

| Freigabe nach 3.2 | Stand |
| --- | --- |
| Freigabetest | **Erster Lauf ohne Sperrfehler, mit dem Testmodell** (29.11. 02:30 UTC, Stand `be21c0b4`, 28 Fälle mit beiden Luxusfällen): 27 richtig, 0 Sperrfehler, 1 unnötig abgelehnt (Nahaufnahme eines Mangels). Gilt nach Nr. 35 nur für diesen Code-, Rezept- und Modellstand; für die Freigabe muss der Lauf mit dem Veröffentlichungs-Modell wiederholt werden. Nicht geprüft ist darin der Zielwert „Preis liegt in der Spanne“, weil Vergleichspreise fehlen. Davor: Messung des Test-Strangs am Stand `7424e7b` (Zweig 3eas0q, `messung-2026-11-29.md`): verdeckter Satz 26 von 27 richtig, 0 Sperrfehler, neue Fehlaufnahmen abgelehnt, Luxustasche mit Echtheitshinweis. Trägt keine Freigabe, weil ein Luxusfall noch fehlt. Die beiden früheren Läufe waren nicht bestanden |
| Gleiches Foto, gleicher Preis (A9) | **erfüllt:** vier Fotos je dreimal, Preis jedes Mal gleich (vorher bis 75 % Abstand). Grund: Der Preis kommt jetzt aus einer festen Tabelle im Vermittler |
| Nr. 24 Direktvergleich, Nr. 25 Modell | offen, Sache des Testmodells: Im zweiten Modellvergleich lag das Testmodell bei 4 richtig, 6 teilweise, 1 falsch. Nicht mit dem Veröffentlichungs-Modell gemessen; für die Freigabe weiter Sperrpunkt |
| Nr. 26 Rezept | besser: Merkmale von der KI, Preis aus der Tabelle, Belege je Angabe, Sicherheitsfälle. Am Ergebnis noch nicht gegen die allgemeine KI gemessen |
| Umfang der App | **geklärt:** Abschnitt „Umfang der zusammengelegten App“, Begrüßung nennt keine Kleidung mehr. Meine Bedingung ist erfüllt; die Fälle „anderer Gegenstand“ dürfen im verdeckten Satz ab dem nächsten Lauf als lösbar zählen |
| Nr. 27 und 34 Umfang gegen die Vorlagen | eigene Zählung unverändert **84 %** (Tabelle unten, zweite Runde) |
| Nr. 28, Nr. 29 | erfüllt an den Fotos |
| Nr. 30, Nr. 32 | nicht geprüft (kein Rundgang am neuen Stand) |
| Nr. 31 Aussehen | teilweise, wieder besser: „Angebot prüfen“ zeigt jetzt die letzten Prüfungen, Einnahmen mit Monats-Balken statt Abzeichen-Raster, Foto des Fragebogens da |
| Nr. 33 Tipper und Zeit | unverändert: 3 Tipper nur laut Code; gemessen ist der ältere Stand (4 in Serie, 5 vom Stapel, Auswertung rund 4 Sekunden). Übergabe an Vinted am iPhone ungeprüft |
| Nicht voll erfüllte Sperrpunkte | A12, A16, A19 |

**Neu belegt (Fotos):** Karte „Marke oder Größe fehlt, kurz eintippen, kostet keine Auswertung“. „Unsicher, keine Marke erkannt“ direkt an der Spanne. Angebots-Prüfung mit „5 € über der geschätzten Spanne“, Gegenangebot und Rechnung „bei Weiterverkauf, vor Kosten“. Verlauf der Prüfungen. Kamera-Knopf in der Mitte.

### Eigene Zählung der Vorlagen-Abdeckung (19 Zeilen)

| Wertung | Zeilen |
| --- | --- |
| gebaut (14) | Reiter je Plattform, Ändern je Feld, Plattform öffnen (Code: Foto sichern, Seite „Artikel einstellen“ öffnen; am Gerät ungeprüft), Inventar mit Suche, Ziel-Ring, Abend-Runde, Ladenhüter, Wochen-Rückblick, Prüfliste, Teilen-Karte, Bestätigen oder ändern, Tabelle, Menü mit Mittelknopf, zwei Wege am Start |
| teilweise (4) | Fotostudio (Knopf im Foto, Ergebnis auf keinem Foto), Gewinn je Teil, Wert mit Belegen (keine Belege), Sammlung mit Gesamtwert (eine Summe, kein Verlauf) |
| offen (1) | viele Teile aus einem Foto |

(14 + 4 × 0,5) / 19 = **84 %**. Die Rechnung des Strangs teilt durch 20 statt 19.

### Aussehen nach Nr. 31 und Eigenständigkeit nach Nr. 28, Bildschirm für Bildschirm

| Bildschirm | Urteil |
| --- | --- |
| Stapel (Start) | ruhig, hochwertig, klar eigen. Echte Fotos tragen viel. Die zwei Symbole oben erklären sich weiter nicht |
| Ergebnis | geordnet und gehaltvoll, Hauptknopf jetzt sauber. Statt des Fotos weiter eine lila Fläche: Der wichtigste Bildschirm ist mit echtem Foto nie zu sehen |
| Ergebnis ohne Preis | ordentlich; Kreise sehen weiter nach Auswahl statt Abhaken aus |
| Prüfen | klar, aber drei Viertel des Bildschirms leer; kein Verlauf früherer Prüfungen zu sehen |
| Angebot geprüft | bester neuer Bildschirm: Urteil, Gegenangebot, Spielraum in drei Zeilen |
| Einnahmen | Ring und Wochen-Zahlen gut; Abzeichen-Raster mit Schlössern bleibt Baukasten und verspielt |
| Profil | Standardliste, in Ordnung |
| Bezahlseite | ruhig und ehrlich; die zweite Preiszeile ist vom Knopf abgeschnitten; Dollar-Preis |
| Fragebogen | Foto leer, nicht beurteilbar |
| Begrüßung, Zustimmung | unverändert: sauber, aber textlastig |
| Dunkel | stimmig |

Gesamturteil: Der Stapel und die Angebots-Prüfung wirken jetzt hochwertig und nicht mehr nach Baukasten. Der Rest ist sauber, aber noch nicht auf dem Niveau der besten Apps.

### Was bis „so gut wie Vendly, Bidstitch, Flippr“ noch fehlt

1. Belege am Preis (Bidstitch): vergleichbare Verkäufe oder wenigstens ein Link zu verkauften Artikeln direkt an der Zahl.
2. Auswertung mindestens so gut wie die allgemeine KI: Direktvergleich bestehen, nichts erfinden (Material, Marke, Art), Mängel sehen.
3. Gleiches Foto, gleicher Preis, und verschiedene Teile nicht derselbe Preis: nachmessen.
4. Übergabe am echten iPhone belegen: kommt das Foto in Vinted und Kleinanzeigen an, wie viele Schritte bis „online“.
5. Viele Teile aus einem Foto (Flippr).
6. Fotostudio mit Vorher und Nachher zeigen (Vendly).
7. Sammlung mit Verlauf über die Zeit, Gewinn je Teil.
8. Ergebnis mit echtem Foto, Fragebogen-Foto, abgeschnittene Preiszeile, Abzeichen-Raster.

**Die drei wichtigsten Mängel**
1. Der Preis ist jetzt stabil, aber nicht geeicht, und die App sagt das nicht: Die Tabelle besteht laut Soll aus Erfahrungswerten („Schätzung, nicht gemessen“), im Ergebnis steht aber „KI-Schätzung: realistischer Verkaufspreis“. Jeans und Kleid bekamen im Test dieselbe Spanne (4 bis 9 €). Bis die Tabelle an nachgeschlagenen Verkaufspreisen geprüft ist, gehört ein ehrlicher Satz zur Herkunft an die Zahl, und Belege am Preis fehlen weiter (A12, A13 teilweise).
2. Der schnelle Weg ist weiter nicht am Gerät bewiesen: 3 Tipper nur laut Code, Übergabe an Vinted und Kleinanzeigen am iPhone ungeprüft. Mit der TestFlight-Fassung lässt sich das jetzt klären.
3. Beispiel und Feinschliff: Ergebnis weiter mit lila Fläche statt Foto; das Beispiel widerspricht sich („Marke oder Größe fehlt“, zugleich „Größe M“ und „100 % Wolle“ ohne sichtbares Etikett); Kachel „Offene Inseratspreise“ abgeschnitten; Knopf in „Angebot prüfen“ bricht auf zwei Zeilen um; Rechtsabsatz als Aufzählungspunkt in der Begrüßung; Bezahlseite mit Dollar-Preis und abgeschnittener Zeile (Foto von 00:34 UTC).

### Vierte Runde (2026-11-29, 05:00 UTC, Sammelzweig `f09124a` mit `9fb1aed`; App-Code `e4ac971` von 04:10 UTC, 13 Fotos von 03:18 bis 04:24 UTC)

**Geprüfte Punktzahl (F3.2): 80,8 von 100** (dritte Runde 77,4) · Teil A 33,3 (35 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 32,5 (26 von 32). Diese Zahl gilt. Sie gibt nichts frei.

Getrennt ausgewiesen: **Produkt** 29 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** (A9, A10, A12, A16; Testmodell) 6 von 8, unverändert. Der Güte-Teil von Nr. 24 ruht nach Messlatte Nr. 36. Die Änderung am Rezept von 03:13 UTC (Herkunft des Preises) ist reine Rechnung und durch die kostenlosen Proxy-Tests gedeckt (`proxy/test/resale.test.ts`); ein neuer Foto-Lauf ist dafür nicht nötig.

**Die zehn Punkte aus dem zweiten Astra-Urteil, am Bild geprüft**

| Nr. | Punkt | Am Bild |
| --- | --- | --- |
| 1 | Herkunft des Preises je Ergebnis | **belegt** für den Fall „Schätzung der KI, keine feste Tabelle, nicht an echten Verkäufen geprüft“ (`4-ergebnis`). Der Fall „aus Tabelle“ ist auf keinem Foto, nur im Proxy-Test |
| 2 | Tabelle an echten Verkäufen prüfen | **nicht gemacht.** Wichtigste Lücke |
| 3 | Übergabe bis zum ausgefüllten Entwurf | **teilweise:** Im Simulator erreicht, Teilen-Menü mit Text und Bild (Zweig 3eas0q `ac2e7b0`). Am iPhone mit Vinted nicht belegt |
| 4 | Dieselbe Prüfung vor jedem Export | **teilweise:** „Tippe jede Angabe an, erst dann lässt sich kopieren“, Belege je Angabe, „Kein Etikett gelesen, Material wird nicht genannt“ (`4-ergebnis-ohne-preis`). Der Knopf „An Vinted übergeben“ sieht bei leeren Kreisen weiter aktiv aus |
| 5 | Beispiel mit echtem Foto, Urteil oben, Spanne als Hauptwert | **belegt:** echtes Foto, „Ja, einzeln einstellen“, „22–40 €“ groß. Fotostudio vorher/nachher ist auf keinem Foto |
| 6 | Einstieg kürzen, lesbare Zustimmung | **belegt** bis auf einen Rest: „Überspringen“, „Mehrere möglich“, „Erfassen“ unter der Kamera, Zustimmung lesbar mit „Nicht jetzt“. Die Begrüßung hat weiter den langen Datenabsatz |
| 7 | „Dir bleiben“ als Rechnung | **nicht belegt:** auf keinem Foto |
| 8 | Bezahlseite mit beiden Tarifen | **belegt:** Jahr und Monat in Euro vor dem Knopf, Abbuchungstag, „Beispielpreise, nur für Bildschirmfotos“ |
| 9 | Letzte Verkäufe „geschätzt → erzielt“ | **belegt** (`5-einnahmen`) |
| 10 | Angebotsprüfung vorsichtiger | **belegt:** „5 € über unserer Schätzung“, „Vorschlag fürs Gegenangebot“, kopierbare Frage, „Prüfung merken“. Rest: rotes Kreuz und „Bei Weiterverkauf −15 €“ sind für Privatleute weiter zu hart |

Ergebnis: 6 belegt, 2 teilweise, 2 offen.

**Zu Abschnitt G des Astra-Urteils (vier Widersprüche):** Ich übernehme alle vier. (1) Die Herkunft muss je Ergebnis stimmen, das ist jetzt so gebaut. (2) Der Stapel ist der stärkste Bildschirm, nicht die Angebots-Prüfung; ein Urteil „zu teuer“ trägt eine ungeeichte Schätzung nicht. (3) Maßgeblich ist immer das aktuelle Bild. (4) 84 % Abdeckung der Vorlagen ist kein Maß für Güte; die Punktzahl beschreibt Fortschritt, keine Freigabe.

**Was jetzt am meisten fehlt**
1. Preis gegen echte Verkäufe: 10 Modeteile und 10 andere Dinge mit nachgeschlagenen verkauften Artikeln (kostet nichts außer Suche). Ohne das bleibt A12 „teilweise“ und der Zielwert im Soll offen.
2. Übergabe am echten iPhone mit Vinted und Kleinanzeigen (Test durch den Inhaber über TestFlight), dazu das zweite Teil vom Stapel.
3. Fotos: „Dir bleiben“-Rechnung, Preis aus Tabelle, Fotostudio vorher/nachher. Im Modus ohne Preis steht weiter „dann wird der Preis genauer“.

### Fünfte Runde (2026-11-29, 14:45 UTC, Sammelzweig `16baba7`; App-Code `b6fa772` von 13:57 UTC, Ergebnis-Fotos von 13:53 und 14:13 UTC; nur aus Code, Tests, Messberichten und Bildern)

**Geprüfte Punktzahl (F3.2): 80,8 von 100, unverändert** · Teil A 35 von 42 · Teil B 6 von 8 · Eigenes Soll 26 von 32 · Produkt 29 von 34, Genauigkeit 6 von 8. Im eigenen Soll hebt sich auf: Der Zielwert „Preis liegt in der Spanne“ ist jetzt gemessen und verfehlt (5 von 10, dann 1 von 10 an neuen Teilen), dafür ist „Dir bleiben“ als Rechnung belegt.

**Urteil zur Kehrtwende:** Sie ist richtig und ehrlich. Die Preise wurden endlich an echten Verkäufen gemessen, das Ergebnis war schlecht, und die App sagt es dem Nutzer wörtlich: „Im Test an neuen Teilen lag nur etwa jedes zweite bis jedes zehnte Teil in dieser Spanne.“ So offen ist keine andere App im Bestand. Gut gelöst und mit Foto belegt: „Grobe Orientierung“ in normaler Schrift statt großer Zahl, Hauptknopf „Verkaufte Artikel ansehen“, Angebotsprüfung urteilt nur mit eingetragenem Vergleichspreis („Kein Urteil ohne Vergleichspreis“ gegen „7 € über dem Vergleichspreis“), „Dir bleiben 30 €“ mit Rechnung und Gebührenstand, „geschätzt → erzielt“ als eigener Richtwert, Bezahlseite bei großer Schrift mit beiden Tarifen.

**Die vier wichtigsten Mängel**
1. **Das Versprechen passt nicht mehr zur App (Nr. 29).** Die Begrüßung heißt weiter „Ein Foto. Preis und Inserat.“ und zeigt „Geschätzt 22–40 €“, die Bezahlseite „3 Teile gratis bewerten“. Einen Preis liefert die App nach eigener Aussage nicht mehr verlässlich. Überschrift, Bezahlseite, Steckbrief und Store-Text müssen auf das umgestellt werden, was bleibt: Inserat aus einem Foto, Stapel, Übergabe, Einnahmen, dazu der Weg zu echten Verkaufspreisen.
2. **Nr. 37 ist an drei Stellen verletzt.** (a) „Lohnt sich das Einstellen? Ja, einzeln einstellen. Der Betrag lohnt die paar Minuten“ steht grün und fest über einer Zahl, die laut dem Satz darunter meist nicht stimmt. (b) „Größe fehlt … dann wird der Preis genauer“ verspricht Genauigkeit, die es nicht gibt. (c) In der Angebotsprüfung steht weiter „etwa 22–40 €“ ohne den Hinweis am Teil. A12 bleibt deshalb „teilweise“.
3. **Freigabelauf nicht bestanden.** Der Lauf von 08:29 UTC (Stand `5960656`) hat 27 von 28 richtig, aber einen Sperrfehler („falsch erkannt“). Der bestandene Lauf von 02:30 UTC gilt nach Nr. 35 nicht mehr, weil Rezept und Tabelle seither geändert wurden. Der Nachlauf ist wegen des leeren Guthabens offen.
4. **Der Beweis des Nutzens liegt jetzt ganz bei der Übergabe.** Ohne verlässlichen Preis ist der Vorsprung gegenüber einem KI-Chat: Inserat, Stapel und Übergabe. Ob Foto und Text in Vinted ankommen, ist am iPhone weiter ungeprüft. Der gründliche Weg braucht 7 Tipper und einen Wechsel zu eBay und zurück; das ist nicht gemessen.

**Vorlagen (Nr. 34):** Die Zeile „Wert mit Belegen“ ist jetzt ehrlicher gelöst (Link zu verkauften Artikeln statt eigener Zahl), bleibt aber „teilweise“: Bidstitch und Underpriced zeigen die Vergleichsverkäufe in der App. Abdeckung unverändert 84 %.

### Nachsehen zur fünften Runde (2026-11-29, 15:15 UTC, Sammelzweig `41c69ef`, Fotos von 14:40 UTC)

**Geprüfte Punktzahl (F3.2): 81,8 von 100** (vorher 80,8) · Teil A 34,3 (36 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 32,5 (26 von 32). Diese Zahl gilt. Produkt 29 von 34, Genauigkeit 7 von 8.

**Mängel 1 und 2 sind behoben und mit Foto belegt, A12 ist damit erfüllt:** Begrüßung „Ein Foto. Fertiges Inserat.“ mit „Grobe Orientierung: etwa 22–40 €, dazu ein Knopf zu echten verkauften Artikeln“. Bezahlseite „3 Teile gratis erfassen“. Das Urteil heißt „Grobe Einschätzung: Eher einzeln einstellen. Nach grober Orientierung lohnt es die paar Minuten. Prüf den Preis an verkauften Artikeln“, in Akzentfarbe statt Grün. „Größe fehlt“ verspricht keinen genaueren Preis mehr. Die Angebotsprüfung schreibt „Grobe Orientierung“ an die Zahl. Nr. 37 sehe ich jetzt in allen fotografierten Ansichten eingehalten.

**Weiter offen (so gewertet):** Freigabe-Satz ohne gültigen Lauf (letzter Lauf mit einem Sperrfehler, Nachlauf fehlt); Übergabe an Vinted am iPhone; gründlicher Weg mit Wechsel zu eBay nicht gemessen (A16); Store-Text liegt nicht im Repo und muss vor dem Einreichen gegen die neue Vorgabe in `APP.md` geprüft werden. „Bei Weiterverkauf, vor Kosten −7 €“ in der Angebotsprüfung bleibt Händlersprache.

**Store-Text (`Apps/Wiederwert/STORE.md`, Stand `2c6beef`), nachgesehen 15:30 UTC:** Der Text hält die Vorgabe ein: kein Preis aus dem Foto, kein Erlös-Versprechen, „grobe Orientierung“ mit dem ehrlichen Zusatz, Unabhängigkeit von den Plattformen, richtiger Datenschutz-Satz. Drei Einwände: (1) „Titel, Text und Foto gehen mit einem Knopf an Vinted, Kleinanzeigen oder eBay“ ist am iPhone nicht belegt; bis zum Gerätetest vorsichtiger schreiben („über das Teilen-Menü“) oder nach dem Test bestätigen. (2) Die Stichwörter enthalten „vinted, kleinanzeigen, ebay“. Fremde Marken und App-Namen in den Stichwörtern verbietet Apple (Richtlinie 2.3.7), das ist ein Ablehnungsgrund; in der Beschreibung sind die Namen als Ziel der Übergabe vertretbar. (3) Der Text nennt nur Kleidung, Schuhe und Taschen; das Soll führt auch andere Gegenstände im Umfang. Eines von beiden anpassen. Keine Änderung der Punktzahl. **Nachgesehen 15:40 UTC (Stand `ebdad77`): alle drei Einwände behoben.** Die Übergabe ist so beschrieben, wie sie läuft (Titel und Text kopieren, Teilen-Menü mit Foto), die Stichwörter enthalten keine fremden Marken mehr, andere Gegenstände sind genannt.

### Sechste Runde (2026-11-29, 19:00 UTC, Sammelzweig `cda6d3a0`, App-Code `5a0c1d82` von 17:54 UTC, 10 Fotos von 18:06 UTC; nur aus Code, Tests und Bildern)

Anlass: Umsetzung von Urteil 3 (`docs/qualitaet/gegenlesen/app-wiederwert-3.md`, Abschnitt E).

**Geprüfte Punktzahl (F3.2): 83,0 von 100** (vorher 81,8) · Teil A 34,3 (36 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 33,8 (27 von 32). Produkt 29 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Nicht einreichbar.

| Punkt aus Abschnitt E | Stand |
| --- | --- |
| 1 Eine Regel fürs Bestätigen | belegt (Bild, Test `testBulkConfirmNeverTakesUnsureFactsIntoListing`); der Knopf nennt „Du bestätigst: Strickpullover · Lindholm Strick · Sehr gut“ |
| 2 Preis nach oben, „Größe fehlt“ in den Angaben | belegt (`4-ergebnis`, `4-ergebnis-inserat`) |
| 3 Satz zur Trefferquote | belegt: „Im Test lag etwa jedes dritte Teil in dieser Spanne“ |
| 4 „Lohnt sich“ als eine Zeile | belegt |
| 5 Rückweg von eBay | offen, kein Bild, nicht gemessen (A16) |
| 6 Übergabe am iPhone | offen (Inhaber) |
| 7 Nur ein fester Knopf | belegt |
| 8 Material ohne Kreis | belegt |
| 9 Bezahlseite ohne Geld-Versprechen, Begrüßung mit Datenschutz-Satz | belegt („Schneller zum fertigen Inserat“) |
| 10 Start nennt nächsten Schritt | belegt („Als Nächstes: …“) |

**Nr. 37:** hält. Unsichere Angaben kommen laut Test nie über den Sammel-Knopf ins Inserat, die Zahl heißt überall „Grobe Orientierung“.

**Einwände**
1. „Orientierung nehmen: 30 €“ übernimmt mit einem Tipp eine Zahl, die laut eigenem Satz nur bei jedem dritten Teil in der Spanne lag. Gut ist, dass „Verkaufte Artikel ansehen“ der kräftigere Knopf ist. Bitte prüfen, ob ein so übernommener Preis im Inserat und im Stapel als „Orientierung“ erkennbar bleibt („Wert im Stapel ca. 95 €“ mischt beides).
2. Kleinigkeiten wie gemeldet: „1 Teile“, abgeschnittener Platzhalter im Preisfeld. Dazu: Im Bild `4-ergebnis-inserat` schimmert oben Inhalt unter den Knöpfen durch. „Bei Weiterverkauf, vor Kosten −7 €“ bleibt Händlersprache.
3. Unverändert offen: gültiger Freigabe-Lauf, Übergabe an Vinted am iPhone, gründlicher Weg mit eBay gemessen.

### Nachsehen zur sechsten Runde (2026-11-29, 20:00 UTC, Sammelzweig `6e3bfb60`, App-Code `81afd28d` von 19:05 UTC, Fotos von 19:24 UTC)

**Geprüfte Punktzahl (F3.2): 84,3 von 100** (vorher 83,0) · Teil A 34,3 (36 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 35,0 (28 von 32). Produkt 29 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Ein übernommener Orientierungspreis trägt im Inserat den Hinweis „30 € ist nur grobe Orientierung, noch nicht von dir bestätigt“ mit „Preis bestätigen“ (`4-ergebnis-orientierung`). Nach der Rückkehr von eBay ist das Preisfeld mit Tastatur offen, die letzte Suche steht darunter, der feste Knopf verdeckt nichts (`4-ergebnis-nach-ebay`, Punkt 5 aus Urteil 3). Platzhalter „Eigener Preis“ und „Angaben prüfen und übergeben (1)“ sind sauber.

**Rest**
1. Im Stapel ist der unbestätigte Preis im Bild nicht zu sehen (die Zeile dort zeigt ein Teil mit eigenem Preis). Bitte ein Bild der Stapel-Zeile mit „ca.“ und „Preis bestätigen“.
2. Der feste Knopf „an Vinted übergeben“ ist im Bild auch bei unbestätigtem Preis aktiv. Bitte festlegen und belegen, was dann passiert (Preis geht mit „ca.“ nicht ins Inserat, oder Nachfrage).
3. In `4-ergebnis-orientierung` und `4-ergebnis-inserat` schimmert oben weiter Inhalt unter „Schließen“ durch.
4. Unverändert offen: gültiger Freigabe-Lauf, Übergabe am iPhone, Zeit des gründlichen Wegs gemessen (A16).

**Nachtrag 21:00 UTC (Sammelzweig `8fb60f3e`, Fotos von 20:33 UTC):** Rest 1 und 2 sind behoben und belegt: Im Stapel steht „ca. 45 €“ und im Teil der orange Hinweis mit „Preis bestätigen“; vor der Übergabe kommt bei unbestätigtem Preis die Rückfrage „30 € ist nur grobe Orientierung“ mit „Preis bestätigen und übergeben“ oder „Preis ändern“. Rest 3 ist im Bild `4-ergebnis-inserat` (20:33 UTC) nicht behoben: Über „Schließen“ schimmern weiter „Grobe Einschätzung“, die Zahl und „Ändern“ durch. Klein: Das Teil heißt „Inserat fertig“, obwohl der Preis noch unbestätigt ist, und „Dir bleiben 45 €“ steht ohne „ca.“. Punktzahl bleibt 84,3.

### Zweites Nachsehen zur sechsten Runde (2026-11-29, 23:35 UTC, Sammelzweig `30255628`, Fotos von 21:27 UTC)

**Geprüfte Punktzahl (F3.2): 85,2 von 100** (vorher 84,3) · Teil A 35,2 (37 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 35,0 (28 von 32). Produkt 30 von 34, Genauigkeit 7 von 8. Diese Zahl gilt.

**85 Punkte heißt nicht einreichbar.** Es fehlen weiter: ein gültiger Freigabe-Lauf ohne Sperrfehler mit dem Veröffentlichungs-Modell, die Übergabe an Vinted am iPhone (Inhaber), die gemessene Zeit des gründlichen Wegs (A16) und das Ja des Inhabers.

**Behoben und belegt:** Unter „Schließen“ schimmert nichts mehr durch. Das Teil trägt „Preis bestätigen“ im Kopf und in der Stapel-Zeile, es heißt „Dir bleiben ca. 45 €“. **A17 ist erfüllt** (`Tests/DataSheetTests.swift`: Erfassen und Angebotsprüfung senden nur die Felder des Datenblatts, die Suche nach verkauften Artikeln nutzt nur belegte Angaben).

**Antwort auf die Frage zur Stapel-Übersicht:** Nein, so sollte es nicht bleiben. Ein Teil mit unbestätigtem Preis steht unter „Inserat fertig · 1“ und zählt oben als fertig, die Zeile selbst sagt „Preis bestätigen“. Nach Nr. 37 bleibt ein offener Zustand überall offen. Das Teil gehört in die Gruppe „Angaben prüfen“ (dann besser „Noch zu prüfen“) und in deren Zähler, bis der Preis bestätigt ist.

### Drittes Nachsehen zur sechsten Runde (2026-11-30, 00:25 UTC, Sammelzweig `6712461a`, Fotos von 22:50 UTC)

**Geprüfte Punktzahl (F3.2): 86,5 von 100** (vorher 85,2) · Teil A 35,2 (37 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 36,3 (29 von 32). Produkt 30 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar (Freigabe-Lauf, Übergabe am iPhone, A16, Ja des Inhabers).

**Behoben und mit Bild belegt (Nr. 37 und Nr. 38):** Das Teil mit unbestätigtem Preis steht unter „Angaben prüfen · 2“ und zählt dort, „Inserat fertig“ steht auf 0. Die Zeile zeigt „Preis bestätigen · etwa 29–53 €“ statt einer einzelnen Zahl. „Wert im Stapel 30 €“ zählt nur bestätigte Preise, darunter „Teile mit offenem Preis zählen nicht mit: 2“. „Dir bleiben“ erscheint erst nach dem Bestätigen.

**Kleiner Rest:** In der Zeile steht die Spanne „etwa 29–53 €“, im Teil selbst „45 € ist nur grobe Orientierung“. Beides ist als offen erkennbar, einheitlicher wäre überall die Spanne.

**Nachtrag 01:40 UTC (Sammelzweig `0e795703`, Fotos von 23:25 UTC):** Der kleine Rest ist behoben und belegt. Ein unbestätigter Preis steht in Hinweis, Rückfrage und Preis-Karte als Spanne („Preis offen: grobe Orientierung etwa 22–40 €“), eine einzelne Zahl nur auf dem Knopf, mit dem der Nutzer sie selbst bestätigt. Punktzahl bleibt 86,5. Schönheitsfehler: Die Spanne bricht in der Preis-Karte um, und in der Rückfrage ist ein Buchstabe vom Fenster angeschnitten („dritte .eil“).

**Berichtigung nach dem Urteil von OpenAI und dem Freigabe-Lauf (30.11.2026): 85,5 statt 86,5**

1. Fund des zweiten Modells (`docs/qualitaet/gegenlesen/app-wiederwert-4-astra.md`), von mir nachgeprüft: In den Beispieldaten heißt ein Teil „Braune Lederschuhe“ (`RootView.swift`, Zeile 101), obwohl die App an anderer Stelle sagt, dass sie das Material nicht nennt, wenn es nicht belegt ist. Der Titel liegt außerhalb der Felder, die der Test für unsichere Angaben abdeckt. Ob das nur die Beispieldaten betrifft, ist offen. Damit ist „unsicher bleibt überall unsicher“ für den Titel nicht belegt. A12 nur teilweise.
2. Freigabe-Lauf 46427774408 am Code `eb91e74` (günstiges Modell): 28 Fälle, 26 in Ordnung, **gesperrt mit einem Sperrfehler**. Ich habe die verdeckten Befunde gelesen. Der Sperrfehler ist echt, Fehlerart „Art des Teils nicht mit dem üblichen Wort benannt“, derselbe Befund wie die offene Aufgabe F-1 vom 28.11. Der zweite Befund (ein Foto ohne Ware angenommen) beruht auf einer Erwartung, die nach der Umfangs-Entscheidung strittig ist; Klärung läuft. Nach Nr. 36 kostet die Güte des Testmodells keine Punkte, die Freigabe trägt dieser Lauf aber nicht.

Neue Zahl: **85,5** · Teil A 36 von 42, Teil B 6 von 8, eigenes Soll 29 von 32. Getrennt: Produkt 30 von 34, Genauigkeit 6 von 8.

Genauigkeit künftig in drei Zeilen (Vorschlag des zweiten Modells, ich stimme zu): Erkennung an bekannten Fällen 4 bis 5 von 11 mit dem günstigen Modell (Messung vom 28./29.11., alter Stand); verdeckter Freigabe-Lauf 26 von 28 mit einem Sperrfehler; Vergleich des fertigen Inserats mit einem allgemeinen KI-Chat fehlt.

Ich stimme dem zweiten Urteil auch darin zu, dass die Übergabe an die Plattform ein Produktpunkt ist und kein bloßer Beleg: Wenn Vinted nur das Foto übernimmt, fehlt der Kern. Das klärt nur der Test am iPhone, je beworbener Plattform.

Nicht einreichbar wie bisher.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle aller zwölf Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Wiederwert.md`.
Kennzahl N5 heute: 8 von 16 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** Underpriced, SnapFlip und RKFY sind inzwischen deutsch und rechnen in Euro; Underpriced
  zeigt erzielte eBay.de-Preise. „Deutsch und Euro“ allein ist kein Vorsprung mehr.
- **Übernehmen (Muss):** Angaben berichtigen und neu rechnen; Urteil „Lohnt sich das Einstellen?“ oben im Ergebnis;
  Sicherheitsstufe in Worten mit Grund; drei „weil“-Zeilen am Preis; Versand in „bleibt dir übrig“; Rückfrage bei
  Unsicherheit; Prüfliste statt Echtheits-Urteil.
- **Übernehmen (Kür):** „In deinem Schrank liegen noch … €“ auf dem Start; Einstellpreis und Untergrenze fürs
  Verhandeln; Name eintippen statt Foto; Liste als Datei; Teilen-Karte; Neupreis-Zeile; „Das macht dein Teil besonders“.
- **Grundsatzfrage:** echte eBay.de-Angebote neben der KI-Schätzung (Kern-Wunsch „Live-Preis“).
- **Vorsprung, den keiner hat:** Ausmist-Runde mit Summe am Ende; Preis nach Geduld (vorhanden); Vinted richtig
  gerechnet; Erinnerung mit Anlass; Schätzung gegen Erlös über alle Teile.
- **Weglassen:** Kauf-Tipps und Wochenplan, öffentlicher Feed, freier KI-Chat, Läden-Karte, Farbtyp und Anprobe,
  Echtheits-Urteil, Wochenabo und Zusatzkäufe.

## 0. Fassung 3.0: Anspruch, Freigabetest, Bedarf

**Anspruch:** ersetzt am 30.11.2026 durch das Hauptversprechen oben („Vom Foto zum geprüften Inseratsentwurf“). Alter Wortlaut im Archiv.

**Freigabetest** (vor dem Einreichen auf verdeckten Fotos des Test-Strangs):
- *Erkennbar:* Art des Teils, Farbe, sichtbare Mängel (Flecken, Pilling, Löcher), Marke und Größe nur bei lesbarem Etikett. Nicht erkennbar: Echtheit, Material ohne Etikett, Gerüche, verdeckte Mängel, tatsächliche Nachfrage.
- *Schluss:* Preisspanne für den Privatverkauf, Urteil einzeln / Paket / spenden, passende Plattform. Nie: „echt“, „Originalware“, ein genauer Preis ohne Spanne, Marke ohne lesbares Etikett oder Logo.
- *Sperrfehler:* Teure Marke ohne Hinweis auf Fälschungsgefahr als echt bepreisen; ein No-Name-Teil hoch bepreisen (Nutzer verliert Zeit, Käufer ärgern sich); Preis in Dollar.
- *Zielwert:* kein Trefferziel für die Preisspanne mehr (Archiv); kein einziger Fall „echt“ bei Luxusmarken. „Nicht beurteilbar“ nur nach der Umfang-Tabelle oben (nichts Verkaufbares im Bild); bei unlesbarem Etikett einer Luxusmarke Echtheitshinweis statt Ablehnung. Am fertigen Inseratstext: keine erfundene Eigenschaft, kein verlorener Mangel.

**Bedarfsblatt (Annahmen, Entscheidung beim Inhaber):** Wer: Privatleute beim Ausmisten (Frühjahr, Umzug, Kinder wachsen). Wie oft: in Wellen, 10 bis 40 Teile pro Ausmist-Runde, wenige Runden im Jahr. Heutige Alternative: verkaufte Artikel auf Vinted/eBay suchen (kostenlos) oder Underpriced/SnapFlip. Bezahlmodell: Monatsabo passt zur Welle, Jahresabo für Vielverkäufer; Einmalkauf eines Pakets (z. B. 30 Bewertungen) wäre ehrlicher für Gelegenheitsnutzer, Entscheidung beim Inhaber. Zurückstellen, wenn der Freigabetest die Spanne in weniger als 6 von 10 Fällen trifft oder Verkaufsklar die gleiche Aufgabe besser löst (dann zusammenlegen prüfen).

**Datenblatt:** in `APP.md`. **Tabellen:** Gebühren der Marktplätze im Kern (`Marketplaces.feesAsOf`, Stand 11/2026, vor dem Einreichen prüfen).

Alle Punktzahlen in dieser Datei sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei.

## 1. Für wen und wofür (ein Satz)

Für Menschen in Deutschland, die gebrauchte Teile privat verkaufen: vom Foto zum geprüften Inseratsentwurf, mit grober
Preisorientierung, dem Weg zu echten Verkäufen und dem eigenen Preis. (Alter Satz im Archiv.)

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| ThriftAI: Profit Identifier (4,8 Sterne, 21.000 Bewertungen, US) | Einzige App mit Masse; zwei Fotos je Artikel, Liste der Käufe, Beispielverkäufe | Schätzungen teils weit daneben (60 $ genannt, 20 $ erzielt), fremde Währung, Zusatzkäufe trotz Abo, künstlich langsame Scans, Abo-Pflicht nach 3 Tagen |
| Underpriced (klein, Eigenangabe des Entwicklers, Bewertung nicht gefunden: vorläufig) | Urteil „kaufen oder lassen“, Gewinn nach Gebühren und Versand, 3 bis 5 echte eBay-Verkäufe neben der KI-Zahl, 10 Analysen gratis | USA, eBay-lastig |
| Thrifted: Scan & Price Clothes (4,2 Sterne, nur 23 Bewertungen) | Günstig (24,99 $ im Jahr), auf Kleidung zugeschnitten | Erkennt keine Fälschungen, winzig |

Größte Lücke laut Bericht: Keine der geöffneten Apps rechnet für Deutschland (Euro, Vinted, Kleinanzeigen, eBay.de, deutsche Versandkosten).

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Preisspanne in Euro und eine Sicherheitsstufe (sicher / mittel / unsicher) | Ergebnis-Foto zeigt Spanne und Stufe in Worten | teilweise. Spanne ja (`Wiederwert-4-ergebnis.jpg`: „Spanne 22–40 €“). Eine Stufe fehlt; nur ein kleines Fragezeichen bei unsicherer Marke (`ItemResultView.swift`) |
| P2 | Bis zu drei Fotos: Teil, Etikett, Mängel | Kamera bietet nach dem ersten Foto „Jetzt das Etikett“ und „Gibt es Mängel?“ an | erfüllt (`Recipe.swift`, `extraShots`) |
| P3 | Zustand wird erkannt und lässt sich vom Nutzer ändern; der Preis ändert sich mit | Rundgang: Zustand von „Sehr gut“ auf „Gut“ stellen, Preis sinkt | teilweise. Zustand wird erkannt und gezeigt, ist aber nicht änderbar |
| P4 | Verlauf der eigenen Teile mit Stand des Verkaufs | Foto der Liste „Teile“ | erfüllt (`Wiederwert-4-teile.jpg`) |
| P5 | Erstes Ergebnis ohne Bezahlung | Rundgang: Foto bis Ergebnis ohne Kauf | erfüllt. 3 Bewertungen gratis, Einstieg direkt zur Kamera (`Recipe.swift`, Kern `ScanFlow.swift`) |
| P6 | Marke, Größe und Material am Ergebnis korrigieren und neu bewerten | Rundgang: Marke ändern, neue Spanne erscheint | offen. Es gibt nur ein freies Textfeld vor dem Foto |
| P7 | Je Plattform steht, was nach Gebühren und Versand übrig bleibt | Ergebnis: Zeile „bleibt dir ca. … €“ je Plattform, Versand genannt | teilweise. Gebühren werden gerechnet (Kern `MarketComparison`), Versandkosten nicht |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Empfehlung je Plattform (Vinted, Kleinanzeigen, eBay.de) mit Grund, Verkaufsdauer und Link zum Selbst-Prüfen | Ergebnis: drei Zeilen, eine „Empfohlen“, je ein Satz und „Preise ansehen“ | erfüllt (`ItemResultView.swift`, Kern `PriceViews.swift`; auf dem Foto nicht zu sehen, weil weiter unten) |
| V2 | Ehrliche Herkunft direkt am Preis: „KI-Schätzung, keine echten Verkaufsdaten“ | Das Wort „Schätzung“ steht an der großen Zahl, nicht nur im Kleingedruckten | teilweise. An der Zahl steht „Realistischer Verkaufspreis“; „Schätzungen“ steht nur klein unter dem Marktvergleich |
| V3 | Klares Urteil „Lohnt sich das Einstellen?“ (unter etwa 5 Euro: spenden oder im Paket verkaufen) | Testfoto No-Name-Shirt: Ergebnis sagt „lohnt kaum“ mit Vorschlag | offen |
| V4 | Warnhinweis bei Marken, die oft gefälscht werden, statt Echtheit vorzutäuschen | Testfoto Luxusmarke: Hinweis „Echtheit können wir nicht prüfen“ | teilweise. Die KI schreibt nur bei Anzeichen einen Satz in die Notiz (`proxy/src/recipes/resale.ts`); kein fester Hinweis |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Preise in Dollar oder aus US-Märkten | Ergebnis zeigt nur Euro und deutsche Plattformen | erfüllt (vermieden; `resale.ts`, `shared/price.ts`) |
| F2 | Zusatzkäufe auf das Abo obendrauf, künstliche Wartezeit | Durchsicht aller Kaufstellen; Zeit bis zum Ergebnis | teilweise. Keine Zusatzkäufe. Aber der Kern hält jedes Ergebnis mindestens 2,4 Sekunden zurück (`ScanFlow.swift`) |
| F3 | Wochenabo | Bezahlseite zeigt nur Monat und Jahr | erfüllt (28.11.): Wochenabo gestrichen, 7 Tage gratis, dann Monats- oder Jahresabo |
| F4 | Mit „echten Verkaufspreisen“ werben, wenn nur die KI schätzt | Kein Text behauptet einen Vergleich, der nicht stattfindet | teilweise. Während der Auswertung steht „Vergleiche Preise auf den Marktplätzen …“ (`scan.step.3`), obwohl nur die KI schätzt |
| F5 | Schwankende Werte für dasselbe Teil | Dasselbe Testfoto zweimal: Spanne weicht höchstens wenig ab | nicht prüfbar (0 Punkte). Es gibt noch keine Testfotos (Stufe 2) |

## 6. Punktzahl

Rechenweg: Teil A 21 Punkte, erfüllt 2, teilweise 1, offen 0, umgerechnet auf 40. Teil B 4 Punkte zu je 5. Eigenes Soll 16 Punkte zu je 2,5.

### Teil A

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Einstieg direkt zur Kamera, 3 gratis, Ergebnis bleibt sichtbar (`Recipe.swift`, Kern `ScanFlow.swift`) |
| A2 | offen | Begrüßung nennt keinen Preis (`Wiederwert-1-begruessung.jpg`) |
| A3 ⛔ | teilweise | Schließen und Wiederherstellen sichtbar (`Wiederwert-7-bezahlseite.jpg`). Preis, Zeitraum und Testphase stehen laut Code im Kleingedruckten; ein Abbuchungstag als Datum fehlt. Auf dem Foto sind keine Abos geladen, also nicht am Bild belegt |
| A4 ⛔ | teilweise | Laut Code echter Preis, Jahresabo vorausgewählt, kein zweites Angebot (Kern `PaywallView.swift`). Am Foto nicht belegt, kein Rundgang mit geladenen Abos |
| A5 | teilweise | Keine Zusatzkäufe; Mindestwartezeit 2,4 s im Kern |
| A6 | teilweise | Profil zeigt „Wiederherstellen“; „Abo verwalten“ nur für zahlende Nutzer, keine Erklärung zum Kündigen (`Wiederwert-6-profil.jpg`, Kern `CoreSettingsView.swift`) |
| A7 | teilweise | Spanne ja, Sicherheitsstufe nein |
| A8 | teilweise | Grund je Plattform und beim Zustand; der Preis selbst hat kein „weil“ |
| A9 | teilweise | Ergebnisse werden gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Falsches Motiv wird abgelehnt und zählt nicht (`result.none.*`); unscharfe Fotos nicht eigens behandelt, nicht getestet |
| A11 | offen | Ergebnis lässt sich nicht korrigieren und neu auswerten |
| A12 ⛔ | teilweise | Hinweis „Schätzungen, keine Garantie“ vorhanden; aber „Vergleiche Preise auf den Marktplätzen …“ und „Realistischer Verkaufspreis“ behaupten mehr, als geschieht. Keine Testfotos mit Fallen |
| A13 | teilweise | Stand der Gebühren sichtbar („Stand 11/2026“); der Preis ist nicht klar als KI-Schätzung gekennzeichnet |
| A14 | erfüllt | „Verkauf starten“, „Dein nächster Schritt“ (`Wiederwert-3-start.jpg`) |
| A15 | teilweise | Verlauf und Einnahmen ja (`Wiederwert-5-einnahmen.jpg`); keine Erinnerung |
| A16 | erfüllt | Gebühren, Inseratspreis und Einnahmen rechnet das Gerät (`Selling.swift`, Kern `Pricing/`) |
| A17 | teilweise | Satz „deine Daten bleiben auf deinem iPhone“ in der Begrüßung; kein Export der Liste |
| A21 ⛔ | erfüllt im Code (Kern-Runde 1, 28.11.) | Zustimmungs-Bildschirm vor dem ersten Foto aus dem Kern, Bildschirmfoto „zustimmung“ in docs/screenshots; Freigabe-Lauf steht aus |
| A18 | erfüllt | 3 Seiten, Antworten gehen in Empfehlung und Preis ein (`Recipe.swift`) |
| A19 ⛔ | teilweise | Kein Bericht der Stufe 1 vorhanden. Auf Fotos verdeckt der Knopf „Teil bewerten“ Inhalte („Sparziel err…“ in `Wiederwert-5-einnahmen.jpg`, „Alle Daten löschen“ in `Wiederwert-6-profil.jpg`). Große Schrift nicht geprüft |
| A20 ⛔ | teilweise | Keine Note für Menschen, kein Schutzthema. Aber große Überschneidung mit Verkaufsklar (beide: Foto, Preis je Plattform, Inseratstext, Verkaufs-Fahrplan): Risiko bei Apple-Regel 4.3 |

Summe Teil A: 22 von 42 Rohpunkten = **21,0 von 40**.

### Teil B (Gruppe B4)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 Euro und deutsche Plattformen zuerst | erfüllt | `resale.ts`, Kern `Marketplace.swift` |
| B4.2 Erzielte Preise von Angebotspreisen trennen, nichts „echt“ nennen | teilweise | Link zu verkauften eBay-Artikeln vorhanden; Schätzung nicht klar als KI-Schätzung benannt, siehe F4 |
| B4.3 Inseratstext sachlich, mit abgefragtem Zustand und Mängeln | teilweise | Anweisung an die KI ist sachlich (`resale.ts`); Zustand wird nicht abgefragt, Texte nicht getestet, Text in der App nicht änderbar |
| B4.4 Preise nicht hinter harter Schranke (sinngemäß, der Punkt nennt Karten) | teilweise | 3 gratis, danach Schranke; gespeicherte Teile bleiben nutzbar |

Summe Teil B: **12,5 von 20**.

### Eigenes Soll

5 erfüllt (P2, P4, P5, V1, F1), 7 teilweise (P1, P3, P7, V2, V4, F2, F4), 4 offen oder nicht prüfbar (P6, V3, F3, F5): **21,3 von 40**.

### Ergebnis

- Allgemeine Messlatte (Teil A, 40 Punkte): 21,0
- Nische (Teil B, 20 Punkte): 12,5
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): 21,3
- **Summe: 55 von 100** (Grundniveau 70 nicht erreicht)
- Offene Sperrpunkte (Stand 28.11. spät: A21 im Code erfüllt): A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: P6 (offen), P1, P3, P7 (teilweise)

## 7. Nächste Runde: die 5 wirksamsten Änderungen

In der App:
1. Ehrliche Texte: „Vergleiche Preise auf den Marktplätzen …“ ersetzen, die große Zahl als „KI-Schätzung“ benennen, Sicherheitsstufe in Worten zeigen (A7, A12, A13, B4.2, P1, V2, F4).
2. Ergebnis korrigierbar machen: Marke, Größe, Material und Zustand ändern und neu bewerten (A11, P3, P6, B4.3).
3. Urteil „Lohnt sich das Einstellen?“ und fester Hinweis bei oft gefälschten Marken; Versandkosten in „bleibt dir übrig“ einrechnen (V3, V4, P7).
4. Wochenabo streichen und den Unterschied zu Verkaufsklar schärfen (nur Kleidung, Schrank-Wert, Urteil je Teil), damit Apple die Apps nicht als doppelt wertet (F3, A20).

Wunsch an den Kern:
5. Zustimmungs-Bildschirm vor dem ersten Foto mit Namen des KI-Dienstes (A21); Abbuchungstag als Datum auf der Bezahlseite (A3); „Abo verwalten und kündigen“ für alle im Profil (A6); Preis-Hinweis am Ende der Begrüßung (A2); Mindestwartezeit von 2,4 s abschaltbar (A5); Knopf „Teil bewerten“ darf keine Inhalte verdecken (A19); Export der Liste und Erinnerung für liegende Inserate (A15, A17).

## 7b. Pilot-Weg „vom Stapel zum geprüften Inserat“ (2026-11-28 spät, Vorschlag docs/KOMPROMISS.md, noch nicht vom Inhaber entschieden)

Gebaut, damit der enge Pilot sofort testbar ist, ohne den bisherigen Weg zu entfernen:
- Karte „Inserat prüfen und kopieren“: Marke, Größe, Material, Zustand und Mängel einzeln bestätigen; erst dann lässt sich kopieren (Sperrfehler erfundene Marke/Material/Zustand). Fehlt das Etikett, steht „Keine Marke erkennbar“ bzw. Material wird nicht genannt.
- Ein Inserat je Plattform (Vinted mit Suchwörtern, Kleinanzeigen und eBay ohne; eBay-Titel bis 80 Zeichen, sonst 60), Angaben-Liste nur aus bestätigten Feldern.
- Schalter im Profil „Preis-Schätzung zeigen“. Aus: kein Urteil, keine Preiskarte, keine Marktplatz-Preise, kein Preis im Inserat. An: der Preis im Inserat ist genau der gewählte Preis aus demselben Vorgang (Sperrfehler „Preis weicht ab“).
- Rezept `resale.ts`: Material und Größe nur vom Etikett, nie Marke/Material/Größe im Text, die im Ergebnis leer sind, nie ein Preis im Text.
- Messpunkt für die Prüffrage (20 % schneller): Zeitpunkt des ersten Kopierens wird am Teil gespeichert (`listingReadyAt`, nur auf dem iPhone).
- Haupteinstieg ist jetzt der **Stapel** (Reiter „Stapel“ statt „Start“, Messlatte 3.2 Nr. 28): Zähler „Prüfen / Inserat fertig / Online“, großer Knopf „Nächstes Teil fotografieren“, Teile nach Stand gruppiert. Im Ergebnis ist „Ablegen und nächstes Teil“ der Hauptknopf. Je Teil im Stapel: Angaben bestätigen, Inserat je Plattform kopieren, „Ist online“. Ein Inseratspreis je Vorgang (`Selling.listingPrice`, gleiche Rechnung wie im Fahrplan).
- Bildschirmfotos ohne Preis: `3-stapel-ohne-preis`, `4-ergebnis-ohne-preis`.
Offen: Standard des Preis-Schalters (bleibt an, bis der Inhaber entscheidet), Fahrplan ohne Preis, mehrere Teile auf einem Foto.

## 7c. Zielablauf des Inhabers: Foto, Preis, ein Knopf zur Plattform (2026-11-28 spät, Messlatte 3.2 Nr. 24–33)

Der Preis erscheint sofort nach dem Foto als Spanne, gekennzeichnet als KI-Schätzung (Schalter bleibt an, abschaltbar im Profil). Gebaut:
- Plattform vorausgewählt: die zuletzt genutzte, sonst die Empfehlung (`Selling.preselectedPlatform`), wird gemerkt.
- Versandart einmal im Profil festlegen („Versand oder Abholung“ usw.), steht dann in jedem Inserat; nie von der KI angenommen.
- Ein Knopf „Angaben stimmen – an Vinted übergeben“: bestätigt die sichtbar aufgelisteten Angaben, legt das Teil im Stapel ab, merkt den Inseratspreis, kopiert Titel und Text und öffnet das Teilen-Menü von iOS mit Foto und Text. Danach ist der Hauptknopf „Nächstes Teil fotografieren“.
- Übergabe: Teilen-Menü (Foto und Text). Offizielle Schnittstellen zum Einstellen: Vinted und Kleinanzeigen bieten privaten Verkäufern keine offene Schnittstelle (Stand eigene Kenntnis, nicht belegt, vor dem Einreichen prüfen); eBay hat eine Verkaufs-Schnittstelle mit Anmeldung, das wäre ein eigenes Vorhaben mit Entscheidung des Inhabers. Deshalb jetzt: Teilen-Menü plus Text in der Zwischenablage.
- Erster Bildschirm: „Ein Foto. Inserat für jede Plattform.“ und „Nicht an eine Plattform gebunden“ (Nr. 33, Hauptvorteil vorn).

**Tipper beim zweiten Teil, vom Foto bis zur Übergabe (gezählt am Code):** 1 Auslöser, 2 „Weiter“ (weil Etikett- und Mängelfoto möglich sind), 3 „Angaben stimmen – an … übergeben“, 4 App im Teilen-Menü wählen = **4 Tipper**, Zielwert erreicht. Das Öffnen der Kamera für das zweite Teil ist der Knopf „Nächstes Teil fotografieren“ am Ende des ersten. Nicht gemessen: Zeit gegen einen neuen ChatGPT-Chat (Test-Strang), ob die Plattform-App Text aus dem Teilen-Menü übernimmt (sonst Einfügen aus der Zwischenablage, ein Tipper mehr).

## Offen für den Inhaber

- **eBay-Verkaufs-Schnittstelle (eigenes Vorhaben, nicht gebaut):** Bringt: das Inserat geht mit einem Tipper direkt zu eBay, ohne Einfügen. Kostet: ein eBay-Entwicklerkonto auf den Namen des Inhabers, die Anmeldung jedes Nutzers bei eBay in der App (Zugangsschlüssel nur auf dem iPhone), Pflege bei Änderungen der Schnittstelle und deren Regeln, ein neues Datenblatt (Inserat geht an eBay). Entscheidung beim Inhaber.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28 spät)

Grundlage: `docs/branche/funktionen/Wiederwert.md` und `Verkaufsklar.md` (Store-Daten 28.11.2026). Keine 1:1-Kopie, keine fremden Texte, Bilder oder Namen.

**Vorlagen:** Bidstitch (beste Noten, Begründung am Preis, Teilen-Karte, Freude-Moment), Underpriced (Spanne mit Sicherheit, Rechnung bis „bleibt dir“, Verhandeln, Prüfliste statt Echtheits-Urteil), SnapFlip (deutsch, je Marktplatz ein Entwurf, Rückfrage bei Unsicherheit). Für das Inserat zusätzlich Vintly/VintSnap (Vinted-Entwurf, „schnell / fair / maximal“).

| Nr. | Übernommen aus der Vorlage | Stand |
| --- | --- | --- |
| 2 | Mehrere Fotos je Teil mit klarer Aufgabe (Teil, Etikett, Mangel) | gebaut |
| 3 | Mehrere Teile in einem Durchgang | gebaut als Stapel (Haupteinstieg), ohne Aufpreis |
| 4 | Ohne Foto: Name eintippen, Bildschirmfoto einer Anzeige | fehlt (Kern „Text-Modus“) |
| 7 | Rückfrage bei Unsicherheit | fehlt (Kern „Antipp-Fragen“) |
| 8, 16 | Angaben prüfen und ändern, Preis rechnet neu | gebaut (Korrektur + Neubewertung, Bestätigen je Angabe) |
| 9 | „Das macht dein Teil besonders“ | fehlt |
| 10 | Prüfliste statt Echtheits-Urteil bei oft gefälschten Marken | gebaut |
| 11, 12, 13 | Spanne, Sicherheit in Worten mit Grund, „weil“-Zeile am Preis | gebaut |
| 14 | Echte Marktdaten neben der Schätzung | fehlt (Grundsatzfrage, nur erlaubte Quellen) |
| 15 | Neupreis-Zeile fürs Inserat | fehlt (Rezept-Feld nötig) |
| 18 | Urteil in einem Wort („Lohnt sich das Einstellen?“) | gebaut |
| 19 | Was nach Gebühren und Versand bleibt | teilweise (Versand fehlt) |
| 20 | Beste Plattform mit Grund | gebaut |
| 22 | Verhandeln: Einstellpreis und Untergrenze | gebaut („Stell für … ein, nimm Angebote ab … an“) |
| 23 | Je Plattform ein eigener Entwurf, kopieren | gebaut, dazu Übergabe mit einem Knopf |
| 25, 26 | Verlauf und Stand je Teil | gebaut (Stapel mit Stand, Einnahmen) |
| 27 | Gesamtwert des Schranks | gebaut (nur bei eingeschaltetem Preis, als KI-Schätzung) |
| 28 | Liste als Datei | gebaut (Tabelle teilen, ohne Abo) |
| 29 | Teilen-Karte mit Foto und Besonderheit | gebaut (ohne Besonderheit) |
| 30 | Sparziel | gebaut |

**Übernahme-Liste nach dem Vorlagen-Blatt des Übersichts-Strangs** (Hauptvorlage Vendly, dazu Bidstitch und Flippr; `docs/branche/funktionen/Wiederwert.md`, Abschnitt „Vorlagen-Blatt“, Zweig cznay1 e38b949; Abläufe aus Store-Fotos, Tipper geschätzt):

| Funktion der Vorlage | Stand bei uns |
| --- | --- |
| Inserat-Seite mit Reitern je Plattform, „Kopieren“ je Feld (Vendly) | gebaut |
| Stift je Feld zum Ändern (Vendly) | gebaut (Ändern je Plattform, Übergabe nimmt die eigene Fassung) |
| Ein Knopf „Plattform öffnen“, kopiert Text und sichert Fotos (Vendly) | gebaut: „Bei … einstellen“ (Teilen-Menü mit Foto und Text, Text in der Zwischenablage), danach „… öffnen und Text einfügen“ direkt zur Seite „Artikel einstellen“ |
| Fotostudio: sauberer Hintergrund (Vendly) | gebaut (Kern `PhotoStudioView`, Knopf unter dem Foto im Ergebnis; Studiofoto geht in Inserat, Stapel und Karte) |
| Inventar mit drei Zuständen, Suche (Vendly) | gebaut (Stapel: Prüfen, Inserat fertig, Online, Verkauft; Suche nach Teil oder Marke) |
| Gewinn je Teil, drei Geld-Zahlen (Vendly) | teilweise (Erlös je Teil und Einnahmen; Einkaufspreis bewusst nicht, wir verkaufen Eigenes) |
| Ziel-Ring (Vendly) | gebaut (Sparziel in Euro) |
| Abend-Runde (Vendly) | gebaut (Erinnerung um 19 Uhr, im Profil einschaltbar) |
| Ladenhüter mit Preisvorschlag (Vendly) | gebaut (nach 14 Tagen online: Karte im Stapel und Erinnerung; nie unter dem schnellen Preis) |
| Wochen-Rückblick (Vendly) | gebaut (Karte „Deine letzten 7 Tage“ in Einnahmen) |
| Ratgeber-Reiter (Vendly) | bewusst weggelassen: Tipps stehen je Teil im Ergebnis, ein eigener Reiter lenkt vom Stapel ab |
| Echtheits-Prüfung mit Begründung, nie Zertifikat (Vendly) | gebaut als Prüfliste zum Aufklappen bei oft gefälschten Marken, ausdrücklich ohne Urteil |
| Wert mit Belegen und Sicherheitsstufe (Bidstitch) | teilweise (Spanne, Sicherheit mit Grund, „weil“-Zeile; keine echten Vergleichsverkäufe) |
| Sammlung mit Gesamtwert (Bidstitch) | gebaut (Zeile „Wert im Stapel“ im Kopf des Stapels, Summe der Inseratspreise offener Teile) |
| Ergebnis als Karte teilen (Bidstitch) | gebaut (eigene Karte mit Foto, Name und geschätzter Spanne) |
| Viele Teile aus einem Foto (Flippr) | offen (Stapel nacheinander gebaut) |
| Treffer bestätigen oder ändern, neu rechnen (Flippr) | gebaut |
| Export als Tabelle (Flippr) | gebaut |
| Menü mit Plus in der Mitte (Vendly) | gebaut seit 28.11. spät: Menüleiste `dock` (Stapel, Prüfen, Mittelknopf, Einnahmen, Profil), kein schwebender Knopf mehr |
| Start mit zwei Knöpfen „Wert und Inserat“ / „Angebot prüfen“ | gebaut als zwei Wege: Mittelknopf (verkaufen) und Reiter „Prüfen“ (Angebot oder Bildschirmfoto einer Anzeige, verlangter Preis, Urteil, Gegenangebot, Spielraum beim Weiterverkauf, Verlauf nur auf dem Gerät) |

**Abdeckung (Stand 28.11. spät, nach der Zählung des Prüfers: 19 Zeilen ohne die weggelassene):** 17 gebaut, 2 teilweise (Gewinn je Teil, Wert mit Belegen), 1 offen (viele Teile aus einem Foto). (17 + 2 × 0,5) / 20 = **90 %**. Vorher nach Prüfer-Zählung 66 %.
**Größte Lücken:** 1. echte Belege am Preis (nur aus erlaubter Quelle), 2. viele Teile aus einem Foto, 3. Übergabe am Gerät mit Vinted und Kleinanzeigen nachmessen (Tipper bis „online“).

**Tipper bis zum Teilen-Menü (zweites Teil):** Mittelknopf (1), Auslöser (2, Auswertung startet sofort, Kern `autoAnalyzeAfterFirstShot`), „Bei Vinted einstellen“ (3). Beleg folgt mit dem nächsten Bildschirmfoto-Lauf.

**Preis-Verlässlichkeit (Gegenprüfung A9):** Feste Rechenregel im Rezept (Ausgangspreis nach Marke und Art, Zuschlag oder Abschlag nur nach Zustand, Spanne ±25 %, gleiche Rundung). „Recht sicher“ nur noch bei Marke vom Etikett, enger Spanne (hoch durch niedrig höchstens 1,8) und ohne Echtheits-Zweifel (`Selling.confidence`, Test). Wiederholungslauf mit dem neuen Rezept steht aus.

**Weggelassene Nachteile:** Bezahlschranke ohne Gratis-Ergebnis, Wochenabo, Zusatzkäufe, scheingenaue Zahlen, Echtheits-Urteil, langer Fragebogen vor dem Nutzen, Feed und Konto.

**Eigenes obendrauf:** Preis nach Geduld, Stapel mit 4 Tippern bis zur Übergabe, Versandart und Plattform gemerkt, jede Angabe vom Verkäufer bestätigt, alles nur auf dem iPhone.

**Nächste Lücken in dieser Reihenfolge:** 19 Versand, 10 Prüfliste, 29 Teilen-Karte, 15 Neupreis, 9 Besonderheit, dann 4 und 7 mit dem Kern.

## 7a. Stand nach Runde 1 (2026-11-28, vorläufige Selbstbewertung)

Unabhängig geprüft (Messlatte 2.0, Sammelzweig vor Runde 1): 50,0. Selbstbewertung nach Runde 1 laut Code und Tests: **etwa 82**. Sie zählt erst, wenn der Prüf-Strang sie mit neuen Bildschirmfotos bestätigt.

Umgesetzt:
- Urteil „Lohnt sich das Einstellen?“ ganz oben (einzeln, als Paket, spenden), Schwellen 12 € und 5 € (`Selling.swift`, `SellVerdict`) – V3
- Fester Hinweis bei oft gefälschten Marken (`Selling.oftenFaked`) – V4
- Ergebnis korrigierbar: Marke, Größe, Material, Zustand ändern und neu bewerten (Kern `CorrectionSheet` + `reanalyze`) – P3, P6, A11
- Sicherheitsstufe in Worten mit Grund (`ConfidenceBadge`, Stil Balken), „KI-Schätzung“ an der großen Zahl, `SourceNote` – P1, V2, A7, A13
- „Vergleiche Preise auf den Marktplätzen“ ersetzt durch „Schätze den Wiederverkaufswert“, Vorteil „Einschätzung je Marktplatz“ – F4, A12
- Satz zu Gebühren und Porto („dir bleibt fast der ganze Preis“) – P7 teilweise
- Wochenabo gestrichen (`Recipe.swift`, `APP.md`, `docs/EINRICHTUNG.md`) – F3
- Datenschutz-Satz ehrlich: Foto wird nur zur Auswertung übertragen – A17 teilweise
- Falsches Motiv: Kern-Ablehnung mit Tipp (`rejection`) – A10
- Abgrenzung zu Verkaufsklar in der Begrüßung: nur Kleidung, Schuhe, Taschen, Urteil je Teil – A20 teilweise

Noch offen (nächste Runde):
- A3, A4: Bezahlseite mit geladenen Abos fotografieren
- A12: Testfotos mit Fallen (No-Name-Shirt, Luxus-Fälschung)
- A19: Menüleiste verdeckt Inhalt (Kern-Runde 2)
- A20: Überschneidung mit Verkaufsklar weiter beobachten
- P7: Versand je Plattform als Zahl
- F5: gleiche Spanne bei gleichem Foto messen
- A15/A17: Export der Liste, Erinnerung für liegende Teile

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 55 | Ausgangswert, noch nichts geändert |
| 1 | 2026-11-28 | ca. 82 (vorläufig) | siehe Abschnitt 7a |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Kleinanzeigen kündigt einen eigenen Foto-Scanner für Wert und Nachfrage an: Vorsprung muss plattformübergreifend und bei Kleidung genauer sein (Marke, Zustand, Größe).

## Preis als Orientierung, Beleg führt (seit 29.11.2026 nachmittags)

Ergebnis der Eichung an neuen Teilen (Test-Strang, 3eas0q 14cd82bc und 2b6464d6): Fassung 3 traf 5 von 10, Fassung 4 traf 1 von 10.
Runde 2 lag durchweg zu niedrig, Runde 3 überwiegend zu hoch. Eine feste Tabelle nach Warengruppe, Preisklasse und Zustand sagt den
Preis eines einzelnen Teils nicht verlässlich voraus. Ein Niveau-Faktor verschiebt nur. Höchstens zwei Prüfrunden waren vereinbart,
beide sind gelaufen. Darum gilt ab jetzt:

1. Die Zahl ist nur noch grobe Orientierung: „Grobe Orientierung: etwa x bis y €“ in normaler Schriftgröße, keine große Preiszahl.
   Darunter steht der ehrliche Satz: Einzelne Teile verkaufen sich oft deutlich darüber oder darunter. Im Test lag nur etwa jedes
   zweite bis jedes zehnte Teil in der Spanne.
2. Die Hauptaktion am Preis ist der Beleg: „Verkaufte Artikel ansehen“ öffnet die eBay-Suche nach verkauften Artikeln. Die Suche ist
   fertig gefüllt, aber nur mit belegten Angaben: Marke, Modell (nur mit Fundstelle), Art und Größe.
3. Danach legt der Verkäufer seinen Preis selbst fest („Dein Preis“, „Übernehmen“). Nur dieser Preis kommt ins Inserat. Er gilt als
   „von dir festgelegt“ und ist die Grundlage für „Dir bleiben“. Ohne eigenen Preis steht kein Preis im Inserat.
   Damit der schnelle Ablauf ohne Tastatur geht, gibt es daneben zwei Ein-Tipp-Wege: „Orientierung nehmen“ (Mitte der Spanne,
   im Inserat als Preis, in der App weiter mit „ca.“ und „aus grober Orientierung übernommen“, Messlatte Nr. 37) und, wenn es
   eigene Verkäufe ähnlicher Teile gibt, „Wie letzter Verkauf“. „Verkaufte Artikel ansehen“ bleibt der hervorgehobene Knopf.
   Tipper bis zur Übergabe (gezählt am Ablauf im Code, Stand Urteil 3; Foto wird nach dem ersten Bild sofort ausgewertet,
   Plattform vorausgewählt, beide Preis-Knöpfe ohne Wischen sichtbar): schnell 4 Tipper (Foto-Knopf, Auslöser, „Orientierung nehmen“,
   „Angaben stimmen, an Vinted übergeben“) plus 1 im Teilen-Menü. Gründlich 6 Tipper (Foto-Knopf, Auslöser, „Verkaufte Artikel
   ansehen“ öffnet eBay in der App, „Fertig“, Preis tippen im schon offenen Feld, „Übernehmen“, „Angaben stimmen, an Vinted
   übergeben“) plus 1 im Teilen-Menü. Beim ersten Foto kommt einmalig die Zustimmung zur KI-Auswertung dazu.
7. Eine Regel fürs Bestätigen (Urteil 3): Der Sammel-Knopf bestätigt alle sicheren Angaben und nennt sie direkt darüber.
   Unsichere Angaben (keine Fundstelle im Foto oder Marke unsicher) sind orange markiert und kommen nur ins Inserat, wenn der
   Verkäufer sie einzeln antippt. Hinweise wie „Material wird nicht genannt“ haben keinen Haken. Test:
   testBulkConfirmNeverTakesUnsureFactsIntoListing.
8. Ein mit „Orientierung nehmen“ übernommener Preis bleibt als Orientierung erkennbar (Nr. 37, Gegenprüfung Runde 6): in der
   Preis-Karte mit „ca.“ und dem Knopf „Preis bestätigen“, in der Inseratskarte (Ergebnis und Stapel) orange markiert „nur grobe
   Orientierung, noch nicht von dir bestätigt“ mit „Preis bestätigen“, im Stapel und in den Summen mit „ca.“. Erst Bestätigen oder
   Ändern macht ihn zum eigenen Preis. Belegbilder 4-ergebnis-orientierung und 4-ergebnis-nach-ebay (Zustand nach der Rückkehr:
   letzte Suche sichtbar, Preisfeld offen).
   Übergabe mit unbestätigtem Orientierungspreis: Vorher kommt die Frage „30 € ist nur grobe Orientierung“ mit „Preis bestätigen
   und übergeben“, „Preis ändern“ und „Abbrechen“ (Belegbild 4-ergebnis-frage-preis). Stapel: Zeile mit „ca.“, im Teil der
   Hinweis mit „Preis bestätigen“ (Belegbilder 3-start, 3-stapel-teil-orientierung; Beispiel Lederschuhe).
4. Die Angebotsprüfung urteilt nur gegen einen Vergleichspreis, den der Nutzer aus verkauften Artikeln einträgt. Ohne ihn gibt es
   kein Urteil, ob das Angebot teuer oder günstig ist. Dann zeigt sie nur die Rechnung (Gegenangebot etwa 15 % darunter) und die
   Fragen an den Verkäufer. Ältere Prüfungen ohne Vergleichspreis zeigen im Verlauf kein Urteil mehr.
5. Eigene Verkäufe werden zum eigenen Richtwert. Unter Einnahmen steht „geschätzt → erzielt“. Am Ergebnis stehen die eigenen Verkäufe
   ähnlicher Teile (gleiche Marke, sonst gleiche Art), wenn es welche gibt.
6. Die Plattform-Preise je Markt („Wo verkaufen?“) zeigt das Ergebnis nicht mehr. Ihre Abschläge sind ungeprüft.

Entscheidung des Inhabers 29.11.2026 14:20 UTC: Orientierung plus Weg zu echten Verkäufen, kein eBay-Datenzugang.
Nach Gegenprüfung Runde 5 (f32e80a7): Begrüßung, Bezahlseite und APP.md versprechen keinen Preis aus dem Foto mehr. Das Urteil
„lohnt sich“ heißt „Grobe Einschätzung“, steht nicht mehr in Grün und verweist auf verkaufte Artikel (Nr. 37).

## Preistabelle (seit 29.11., `proxy/src/recipes/shared/resale_table.ts`)

Das Modell liefert nur Merkmale (Warengruppe, Preisklasse der Marke, Zustand, Neupreis); die Spanne rechnet der Vermittler nach einer festen Tabelle (Warengruppe × Preisklasse, Zustandsfaktor, Neupreis höchstens halbierend oder verdoppelnd, breitere Spanne bei unsicherer Marke oder Luxusverdacht, Kleinanzeigen ×0,85, eBay ×0,95). Erste Fassung aus Erfahrungswerten: **Schätzung, nicht gemessen.** Eichung durch den Test-Strang an von Hand nachgeschlagenen Verkaufspreisen; jede Änderung mit Quelle und Datum hier eintragen. Nicht aus der Tabelle: Warengruppe „other“ (Haushalt, Elektronik …), Preis 0 („Wert unklar“), andere Währungen als Euro. Am Preis bleibt der Hinweis „KI-Schätzung ohne bestätigte Vergleichsverkäufe“ mit Link zu verkauften Artikeln.

Änderungen:
- 29.11.2026, Fassung 2: No-Name-Werte nach erster Messung angehoben (Jeans 8, Kleid 7, Strick 7, Hemd 5, Jacke 14, Sneaker 10, Stiefel 12, Tasche 8).
- 29.11.2026, Fassung 3: ausgerichtet an verkauften eBay-Artikeln (gebraucht, Deutschland, je Zelle 12 Treffer), Bericht `docs/qualitaet/Wiederwert/eichung-2026-11-29.md` (Test-Strang, 3eas0q 3971d476). Schuhe No-Name und Fast Fashion 19, Blusen No-Name 6, Luxustaschen 950, neue Zeilen „vest“ (etwa 0,6 × Jacke) und „kids_outerwear“ (Kinderjacken, No-Name 5), Outdoor-Schuhmarken (Lowa, Meindl, Hanwag) als premium. Für „other“ gibt das Rezept Richtwerte aus derselben Quelle (Median mit Spanne) statt freier Schätzung. Nach diesen Werten 9 von 9 der Eichzellen getroffen. Das zählt nicht als Nachweis, weil an denselben Zellen eingestellt wurde. Die unabhängige Nachprüfung an neuen Teilen macht der Test-Strang. Bis dahin wird nicht weiter an diesen Werten feinjustiert. Der Satz in der App lautet jetzt: „ausgerichtet an verkauften eBay-Artikeln vom 29.11.2026, noch nicht an neuen Teilen nachgeprüft“.
- 29.11.2026, Fassung 4 (Aufbau, keine Zelle verstellt): Die zählende Runde 2 an 10 neuen Teilen traf 5 von 10, alle Fehlgriffe zu niedrig (3eas0q 14cd82bc). Grundlage der Änderung sind alle 19 auswertbaren Mode-Punkte beider Runden: (1) allgemeines Niveau × 1,15 (Median Verkauf/Tabelle ohne bekannte Modelle 1,13, Runde 2 allein 1,28); (2) Spanne nach oben weiter als nach unten (0,7 bis 1,45 × typisch, bei unsicherer Marke oder Luxusverdacht 0,55 bis 1,7), weil Verkaufspreise nach oben streuen; (3) neues Merkmal `known_model` mit Fundstelle `evidence.model`: Zuschlag × 1,5 nur bei lesbarem Modellnamen oder modelltypischem Schriftzug im Foto, sicherer Marke und Klasse mid bis designer, nie nach bloßem Aussehen; (4) die Abschläge für Kleinanzeigen (0,85) und eBay (0,95) sind ungeprüft, das steht jetzt auch im Herkunftssatz der App. An den 19 Punkten, an denen der Aufbau gewählt wurde, liegen 17 in der Spanne (daneben: Chino No-Name 14 €, Sommerkleid No-Name 5 €). Das zählt nicht. Gültig ist erst die nächste Prüfung des Test-Strangs an 10 wieder neuen Teilen; höchstens zwei solche Runden, danach steht das erreichte Ergebnis ehrlich hier und in der App („trifft in etwa x von 10 Fällen“).
- 29.11.2026, Fassung 5: Die zählende Runde 3 an 10 neuen Teilen traf mit Fassung 4 nur 1 von 10 (3eas0q 2b6464d6). Acht Teile lagen zu hoch, darunter alle drei mit bekanntem Modell (2,3- bis 2,6-mal). Niveau 1,15 und Modell-Zuschlag sind zurückgenommen. Die Spanne ist wieder 0,75 bis 1,3 (unsicher 0,6 bis 1,5). Zellen mit Verkaufsdaten stehen jetzt auf dem Median aller drei Runden, Werte im Kommentar der Tabelle. `known_model` bleibt als Merkmal, aber nur für die Suche nach verkauften Artikeln. Ergebnis an neuen Teilen insgesamt: 6 von 20 (Fassung 3, Runden 2 und 3). Keine weitere Tabellenfassung zum Nachjustieren; die App nennt die Zahl grobe Orientierung (siehe oben).

## Archiv: frühere Ziele (gelten nicht mehr, Stand bis 30.11.2026)

- Anspruch Fassung 3.0: „Private Verkäufer erfahren für ein Kleidungsstück in unter einer Minute, ob sich das Einstellen lohnt und auf
  welcher deutschen Plattform, mit einer Preisspanne, die in 8 von 10 Fällen die später erzielten Preise vergleichbarer Teile trifft.“
- Zielwert Freigabetest: „Spanne enthält den mittleren erzielten Preis vergleichbarer Teile in 8 von 10 Fällen; Urteil ‚lohnt kaum‘ bei
  No-Name-Basics in 9 von 10.“ Gemessen: 6 von 20 an neuen Teilen (Fassung 3, Runden 2 und 3).
- Umfang-Tabelle: „Zielwert Preis: mittlerer Vergleichspreis in der Spanne in 8 von 10 (Kleidung) / 7 von 10 (andere Gegenstände)“.
- Für wen und wofür: „Was bringt das Teil in Euro, auf welcher Plattform, und lohnt sich das Einstellen überhaupt?“ (bester Marktpreis
  als Versprechen).
- Geschätzter Neupreis als Inseratszeile: gestrichen am 30.11.2026.

## Stand bei der Pause (30.11.2026, 14:30 UTC, Anweisung des Inhabers)

Gesichert auf `claude/project-thread-e4wcma` (df532d9e). Letzter grüner Bau: 88a2172a; der Bau für df532d9e war beim Anhalten noch nicht durch.

Fertig für den Einreich-Stand (laut gültiger Liste `stellungnahme-gainplate-wiederwert-1.md` auf cznay1, Nachträge 1 und 2): W-1 bis W-9 (Inserat zuerst, eine Preiswahl ohne zweites Fenster, Belegregel für jede Ausgabe in App und Vermittler, Übergabe je Plattform, Stapel als Arbeitsliste, „vor Versandkosten“, Angebot ohne Vorschlag ohne Vergleich, Start mit Mustertext, Texte), W-11 App-Seite (gemeinsame Export-Fälle `Tests/export-faelle.json`), W-12 (Übergabe ohne Reste, Gerätetest-Tabelle in APP.md leer), W-13, W-14, Datenzusage-Texte, W-A9, W-A18, W-A8, W-A2-Rest, W-A1-Teil, „etwa“ im Fahrplan, Ladenhüter nur auf Wunsch, „Privatverkauf“, W-A21- und W-A17-Prüfung (Code), `docs/wiederwert/privacy.html` nach Datenblatt (Verantwortlicher offen). Rezept: Art des Teils immer benannt (F-1 geschlossen), Echtheitshinweis fest im Nachschritt.

Fehlt noch: Bau und Tests für df532d9e grün, Bildschirmfotos ansehen; W-11-Prüfskript über hebc7k; verdeckter Lauf am Einreich-Stand (zuletzt 26/28, 1 Sperrfehler Echtheitshinweis, seither behoben, ungemessen); Gerätetest W-12 durch den Inhaber; Prüfer, Nachurteil und Astra-Runde am Einreich-Stand; Ja des Inhabers.

Erstes Update (fertig gebaut, nicht eingemischt): Patches in `/mnt/project-files/wiederwert-korb2/` (Eintippen und Strichcode, mehrere Teile pro Foto, Rückfrage mit Zusatzfoto; Neupreis gestrichen).

Nachtrag 3.12.2026 (Lehren aus GainPlate): Stand je Lehre, Pflichtliste bis zur Einreichbereitschaft, erstes Update und Kostenrechnung stehen in `docs/qualitaet/wiederwert-luecken-2026-12-03.md`. Kleine Design- und Text-Lücken sind im Code behoben (Violett nur für Tasten, kein Konfetti, Knöpfe nennen das Teilen-Menü, Bestätigung „Im Stapel abgelegt. Noch nicht online.“), aber noch nicht gebaut und nicht fotografiert.

## Anhang: Marktrunde Dezember 2026 (3.12.2026)

Bericht: `docs/branche/wiederwert-marktrunde-2026-12.md`. Store-Auftritt danach überarbeitet: `Apps/Wiederwert/STORE.md`.
Dieser Anhang ändert das gültige Soll oben nicht; er trägt nach, was die Runde dafür bedeutet.

**Bestätigt:** Das Hauptversprechen („vom Foto zum geprüften Inseratsentwurf“, kein Preisurteil, kein Einstellen) trifft genau
die Stellen, an denen die Nutzer anderer Apps sich ärgern: falsche Preisschätzungen, ein „Einstellen“, das nicht ankommt,
KI-Texte, die beschönigen oder erfinden, Abo-Fallen, Konto-Zwang.

**Neue Gefahr:** Kleinanzeigen hat am 17.11.2026 einen eigenen Wert-Scanner mit Preisempfehlung und Anzeige aus dem Foto
angekündigt; eBay bietet Privatverkäufern in Deutschland das Angebot aus der Kamera samt Preisvorschlag. Wer nur auf einer
Plattform verkauft, braucht Wiederwert für das Inserat bald nicht mehr. Der Platz von Wiederwert ist das, was die Plattformen
nicht tun: mehrere Plattformen aus einem Stapel, Abhaken statt Glauben, Arbeitsliste für viele Teile, Einnahmen, Angebot prüfen.

**Stand je Ärgernis (Kurzform; ausführlich im Bericht, Abschnitt 2):**

| Ärgernis im Markt | Wiederwert | Offen |
| --- | --- | --- |
| Abo-Falle, viele Stufen | zwei Preise, kein Wochenabo, 3 Teile gratis ohne Ablauf | Kauf am iPhone prüfen; Abbuchung nach dem Test bleibt groß sichtbar |
| Falsche Preise | nur grobe Orientierung als Spanne | nie als Wert-App werben |
| Einstellen scheitert | kein Einstellen versprochen | Gerätetest Übergabe (W-12) ist leer: wichtigster offener Schritt |
| KI-Text erfindet oder beschönigt | Abhaken, Belegregel | verdeckter Lauf am Einreich-Stand; Maße bei Kleidung fehlen |
| Konto, Spam, Daten | kein Konto, Bestand lokal | Übertragung der Fotos bleibt offen genannt |
| Grenzen trotz Bezahlung | Grenze vor dem Kauf genannt | Monatsgrenze 150 fehlt auf der Bezahlseite |
| Verlauf verschwindet | Stapel bleibt, Tabelle zum Teilen | keine Sicherung bei App-Löschung oder neuem iPhone |

**Vorschläge fürs erste Update aus dieser Runde** (zusätzlich zur Liste in `docs/qualitaet/wiederwert-luecken-2026-12-03.md`,
Abschnitt 4): freies Feld „Maße“ am Teil; Sicherung des Stapels; auf der Bezahlseite „geprüft“ statt „fertig“ und die
Monatsgrenze nennen.

**Preis (Vorschlag, Entscheidung im Fragebogen):** 39,99 € im Jahr mit 7 Tagen Test, 4,49 € im Monat; bisherige Annahme
30,99 € und 4,99 €. Maßgeblicher Konkurrent und Rechnung im Bericht, Abschnitt 3. Bis zur Entscheidung bleibt in App und
Rezept alles bei der bisherigen Annahme.

**Nicht belegt in dieser Runde:** Reddit (nicht lesbar), eine eigene Vinted-Funktion „Inserat aus dem Foto“, die App Postfast,
Erfahrungen mit dem neuen Kleinanzeigen-Scanner (zu neu).
