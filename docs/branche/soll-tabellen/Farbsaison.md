# Soll-Tabelle: Farbsaison

Stand 2026-11-30 · erzeugt aus `daten/Farbsaison.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Selfie: Welcher Farbtyp bin ich, welche Farben stehen mir, passt dieses Teil zu mir? (ab 16)

Die Nische hat den schlechtesten Ruf aller zwanzig: Die Sterne stehen bei 4,1 bis 4,7, die geschriebenen Bewertungen oft bei 1 bis 2. Die Klagen sind immer dieselben: Bezahlen erst nach dem Selfie, Foto lädt nicht und das Geld ist weg, der Typ wechselt bei jedem Foto, Werbung. Verglichen wird mit den beiden großen in Deutschland (Dressika mit dem größten Umfang, Style DNA mit Kleiderschrank), mit My Best Colors (Tücher-Probe gratis), Show My Colors (ruhigste Palette, beste Noten, Einmalkauf) und Palette Hunt (Begründung und Kleidung gegen die Palette prüfen).

**Unser Preis:** Vorschlag: Monat 2,99 €, Jahr 10,99 €, 7 Tage kostenlos (Jahr etwa 10 % unter Dressika; fehlt in PREISE.md, so im Steckbrief) · **Geprüfte Punktzahl:** 68,0 von 100 (unabhängiger Prüfer, 28.11.; nach Berichtigung etwa ein Punkt mehr), seitdem Mängel behoben, noch nicht neu geprüft

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Dressika | Deutschland / international | 4,1 Sterne (570 DE), 4,3 (5.836 USA), geschrieben DE 2,2 | Woche 4,90 €, Monat 5,49–9,79 €, Jahr 12,49 €, Einzelkäufe | Größter Umfang: Tücher, Make-up, Haare, Kleidung prüfen |
| Style DNA | Deutschland / international | 3,9 Sterne (564 DE), 4,3 (7.561 USA), geschrieben 1,9 / 2,6 | Monat 7,99–19,99 €, Jahr 29,99–39,99 €, Palette extra | Meiste Bewertungen, mit Kleiderschrank |
| My Best Colors | international | 4,7 Sterne (2.796 USA), 4,5 (111 DE), geschrieben 2,3 | einmalig 24,90 und 39,90 € | Tücher-Probe als Filter, jetzt gratis |
| Show My Colors | international, auf Deutsch | 4,7 Sterne (267 USA), geschrieben 4,2 | drei Paletten je 4,99 € einmalig | Ruhigste Palette, beste geschriebene Noten |
| Palette Hunt | international, auf Deutsch | 4,3 Sterne (17 USA), geschrieben 4,3 | Woche 9,99 €, Jahr 59,99 € | Begründung, Kleidung gegen die Palette prüfen |

## Design und Optik

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhige Palette als Farbwand mit Namen | k. A. | k. A. | k. A. | ●●● fünf Paletten je Typ | k. A. | Feste Palette je Typ mit Namen, Farben zum Meiden getrennt | **Umgesetzt** | Bild „5-palette“ |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau), auch dunkel lesbar | k. A. | k. A. | k. A. | k. A. | k. A. | Pflaume als Akzent, Karten mit Rand, dunkle Ansicht lesbar | **Gebaut, Test offen** | Dunkle Ansicht nach Prüfer-Mangel verbessert; Urteil von Niels am iPhone steht aus |
| Tonfall | Nur Farben, kein Urteil über das Aussehen | ● bearbeitete Gesichter | k. A. | k. A. | k. A. | k. A. | „Diese Farbe liegt nah an deiner Palette“, nie „steht dir nicht“ | **Umgesetzt** |  |
| Tonfall | Kein Genauigkeits-Versprechen in Prozent | ● „Treffer 85 %“ | k. A. | k. A. | k. A. | k. A. | Keine Prozentwerte, „Stil-Methode, keine Wissenschaft“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Typ und Palette gratis im ersten Ergebnis | ● harte Bezahlschranke | ● Palette extra | ●● jetzt gratis | ●● | ● Bezahlseite nach dem Selfie | Typ, Palette und Tücher-Probe immer frei; drei Gratis-Auswertungen | **Umgesetzt** |  |
| Einstieg | Ohne Konto, keine Anmeldung per Mail | k. A. | k. A. | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●●● | ●●● | – | ●● | ●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Kurzer Fragebogen | k. A. | k. A. | k. A. | k. A. | ● erst Fragen, dann Bezahlseite | Sechs kurze Fragen (Haar, gefärbt, Sonne, Adern, Augen) | **Umgesetzt** | Bilder „1-fragebogen“ |
| Ablauf | Lichtprüfung vor dem Selfie | k. A. | k. A. | k. A. | k. A. | ●● „bei Tageslicht“ | Licht-Check-Karte vor jeder Kamera, schlechtes Licht wird mit Tipp abgelehnt | **Teilweise** | Test mit Fallen-Fotos fehlt |
| Ablauf | Zuschnitt des Gesichts prüfen | k. A. | ● schneidet ab | k. A. | k. A. | k. A. | Gesicht, Haaransatz und Hals bleiben im Bild, Zuschnitt verschiebbar | **Geplant** | Wartet auf den Kern |
| Ablauf | Wenige Tipper bis zum Urteil über ein Teil | ●● etwa 2–3 | k. A. | k. A. | – kein Prüfen | ●● | Foto wählen, Stelle antippen, Urteil | **Umgesetzt** | Im Code und mit Test |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Gleiches Foto, gleicher Typ | ● „nicht als Evangelium nehmen“ | k. A. | k. A. | k. A. | ● falscher Typ trotz mehrerer Fotos | Fingerabdruck des Fotos: gleiches Foto zeigt das gespeicherte Ergebnis, zählt nicht doppelt | **Umgesetzt** | Test und Bild |
| Auswertung | Typ bleibt, wird bestätigt | k. A. | k. A. | k. A. | k. A. | k. A. | „Bestätigt: n Selfies“, abweichendes Selfie führt zur Rückfrage statt zum Wechsel | **Umgesetzt** | Test |
| Auswertung | Typ stimmt (richtige Jahreszeit) | ● | k. A. | k. A. | k. A. | ● | In 7 von 10 Fällen die richtige Jahreszeit, sonst der Nachbartyp | **Teilweise** | Nie gemessen; günstiges Testmodell, Modellwahl vor dem Einreichen |
| Auswertung | Foto lädt nicht: klare Meldung, kein Abzug | k. A. | k. A. | k. A. | k. A. | k. A. | Abgelehnte und fehlgeschlagene Fotos zählen nicht | **Umgesetzt** | Test für Ablehnung |
| Auswertung | Ergebnis in Sekunden | ●● „in 25 Sekunden“ | k. A. | k. A. | k. A. | k. A. | Ergebnis in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Daten | Palette ohne Netz | k. A. | k. A. | k. A. | ●● | k. A. | Paletten liegen fest in der App | **Umgesetzt** |  |
| Daten | Tücher-Foto bleibt auf dem Gerät | k. A. | k. A. | k. A. | k. A. | k. A. | Tücher-Probe ohne neue Anfrage | **Umgesetzt** | Vom Prüfer belegt |
| Daten | Alle Daten löschen mit einem Knopf | k. A. | k. A. | k. A. | k. A. | k. A. | Löscht Selfies, Typ, Verlauf, Abzeichen | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Farbtyp | Selfie ergibt einen von 12 Typen mit Palette | ●● | ●● | ●● | ● per Fragebogen | ●● | Selfie, Typ, feste Palette | **Umgesetzt** |  |
| Farbtyp | Begründung: Unterton, Kontrast, Haar, Augen | ● drei Punkte ohne Grund | k. A. | k. A. | ●● | ●● | Unterton, Kontrast, Tiefe, Leuchtkraft, je mit „weil“ | **Umgesetzt** | Bild „4-ergebnis“ |
| Farbtyp | Erkannte Haar- und Augenfarbe ändern | ●●● Regler | k. A. | k. A. | k. A. | k. A. | „Haar oder Augen stimmen nicht?“ berichtigt und wertet neu aus | **Teilweise** | Angaben werden gespeichert, danach öffnet sich die Kamera; das Foto muss neu gewählt werden, kein direktes Neu-Auswerten |
| Farbtyp | Typ selbst wählen | ●● Test von Hand | k. A. | k. A. | k. A. | k. A. | Typ von Hand festlegen | **Umgesetzt** |  |
| Farbtyp | Haupttyp und Nachbartyp, beide Paletten | k. A. | k. A. | k. A. | ● nur eine Palette | k. A. | Nachbartyp mit Sicherheit und Satz zum Unterschied, Paletten nebeneinander | **Umgesetzt** |  |
| Farbtyp | Sicherheit überall gleich | k. A. | k. A. | k. A. | k. A. | k. A. | Unbestätigt heißt überall „Sicherheit mittel“ | **Umgesetzt** | Test |
| Tücher-Probe | Farbtücher am eigenen Gesicht | ●●● in Echtzeit | k. A. | ●●● als Filter, gratis | k. A. | k. A. | Eigener Reiter: eigenes Foto, darunter Farbfläche; Meine, Nachbartyp, Meiden zum Durchtippen | **Umgesetzt** | Bild „5-tuecher-probe“ |
| Teil prüfen | Kleidungsstück gegen die Palette prüfen | ●● „Treffer 85 %“ | k. A. | ●● „colors shopping“ | k. A. | ●●● auch aus Pinterest | „Farbe prüfen“: Foto, Stelle antippen, Abstand nah, mittel, weit vom iPhone gerechnet | **Umgesetzt** | Test |
| Teil prüfen | Im Laden direkt mit der Kamera prüfen | k. A. | k. A. | k. A. | k. A. | k. A. | Kamera öffnen, Teil antippen, Urteil | **Teilweise** | Heute nur Foto aus der Mediathek |
| Teil prüfen | Verlauf der geprüften Teile und Favoriten | ●● Herz | k. A. | k. A. | ●● Favoriten | k. A. | Geprüfte Teile mit Urteil merken, Lieblingsfarben markieren | **Geplant** | Übernahme-Liste Nr. 5; nicht gebaut |
| Teil prüfen | Farbe bildschirmfüllend zeigen | k. A. | k. A. | k. A. | k. A. | k. A. | Eine Farbe groß, zum Vergleichen im Laden | **Umgesetzt** |  |
| Mehr als Kleidung | Make-up-, Haar- und Schmuck-Hinweise | ●● | k. A. | k. A. | ●● Make-up-Paletten | k. A. | Feste Kurztexte je Jahreszeit, keine Produkte | **Umgesetzt** |  |
| Mehr als Kleidung | Make-up und Haarfarbe am eigenen Bild anprobieren | ●● 180 Haartöne | ●● | k. A. | k. A. | k. A. | Bewusst nicht: bearbeitete Gesichter, „Betrug“-Klagen | **Bewusst nicht** |  |
| Mehr als Kleidung | Kleiderschrank, Outfit-Planer | ●● | ● | k. A. | k. A. | k. A. | Bewusst nicht: das ist Stilfaden; Palette dorthin übergeben | **Bewusst nicht** |  |
| Mehr als Kleidung | Netzwerk, Feed | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: lenkt ab | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Verlauf der Selfies mit Licht und Bestätigung | k. A. | k. A. | k. A. | k. A. | k. A. | Liste mit Datum, Licht, „anderer Typ“ markiert | **Umgesetzt** | Bild „5-verlauf“ |
| Verlauf und Weitergeben | Erinnerung an ein Bestätigungs-Selfie | k. A. | k. A. | k. A. | k. A. | k. A. | Erinnerung „noch ein Selfie bei anderem Licht“ | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Verlauf und Weitergeben | Farbpass als Bild teilen | ●● | k. A. | k. A. | ●● | k. A. | Farbpass mit Palette und Meide-Farben als Bild, ohne Abo | **Gebaut, Test offen** | Teilen an andere Apps nur am iPhone prüfbar |
| Verlauf und Weitergeben | Palette als Hintergrundbild fürs Handy | – | k. A. | k. A. | – | k. A. | Farbpass im Format des Sperrbildschirms speichern | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; im Funktionsvergleich als Lücke aller Apps genannt |
| Verlauf und Weitergeben | Export | k. A. | k. A. | k. A. | k. A. | k. A. | Verlauf als Tabelle teilen | **Umgesetzt** | Test |
| Verlauf und Weitergeben | Palette an Stilfaden übergeben | k. A. | ●● Kleiderschrank | k. A. | k. A. | k. A. | Farbtyp und Palette mit einem Tipp nach Stilfaden | **Geplant** | Kommt mit dem Familien-Baustein |
| Verlauf und Weitergeben | Abzeichen | k. A. | k. A. | k. A. | k. A. | k. A. | Abzeichen für Teilen, Tücher-Probe, Nachbartyp | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 5,49–9,79 € | 7,99–19,99 € | einmalig 24,90 € | einmalig 4,99 € je Palette | Woche 9,99 € | 2,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; bei Apple noch nicht angelegt |
| Preis | Preis im Jahr | 12,49 € | 29,99–39,99 € | einmalig 39,90 € | einmalig 4,99 € je Palette | 59,99 € | 10,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag als Datum | **Umgesetzt** |  |
| Fairness | Keine Einzelkäufe neben dem Abo, kein Wochenabo | ● Wochenabo und Einzelkäufe | ● Palette extra | ●●● einmal zahlen | ●●● | ● Wochenabo | Nur Monat und Jahr, nichts extra | **Umgesetzt** |  |
| Fairness | Einmal zahlen statt Abo | – | – | ●●● | ●●● | – | Bewusst nicht: Vorgabe des Inhabers, Abo mit 7 Tagen gratis | **Bewusst nicht** |  |
| Fairness | Keine Werbung, keine erzwungene Bewertung | k. A. | k. A. | k. A. | k. A. | k. A. | Nie Werbung, nie um Sterne bitten vor dem Ergebnis | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Ab 16, Gesicht nur für die Analyse | k. A. | k. A. | k. A. | k. A. | k. A. | Altersgrenze 16, Datenschutz-Satz vor dem Selfie, Zustimmung mit Namen des KI-Dienstes | **Umgesetzt** | Vom Prüfer belegt |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Dressika | Style DNA | My Best Colors | Show My Colors | Palette Hunt | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ein Farbtyp, dem man trauen kann | Ein Typ, der bleibt, mit jedem Selfie bestätigt | – | – | – | – | – | „Bestätigt: 3 Selfies“ | **Umgesetzt** |  |
| Ein Farbtyp, dem man trauen kann | Farbabstand gerechnet, nicht geraten | ● Prozent ohne Herkunft | – | – | – | ● | „Vom iPhone gerechnet“ | **Umgesetzt** |  |
| Ein Farbtyp, dem man trauen kann | Lichtprüfung statt Raten | – | – | – | – | ● | Schlechtes Licht wird abgelehnt und zählt nicht | **Teilweise** | Fallen-Fotos fehlen |
| Ein Farbtyp, dem man trauen kann | Schneller als ein neuer Chat mit ChatGPT | – | – | – | – | – | Typ, Palette und Haarfarbe sind gemerkt; Teil prüfen ohne neue Erklärung | **Umgesetzt** | Direktvergleich mit ChatGPT ruht bis vor dem Einreichen |

## Widersprüche und Auswahl

- Großer Umfang mit Anprobe und Kleiderschrank (Dressika, Style DNA) gegen Vertrauen: Gerade dort kommen die „Betrug“-Klagen her. Wir bleiben bei Typ, Palette, Tücher-Probe und „Teil prüfen“; Kleiderschrank gehört zu Stilfaden.
- Einmal zahlen (My Best Colors, Show My Colors) gegen Abo: Einmalkauf passt zu einer selten geöffneten App, der Inhaber hat sich aber für 7 Tage gratis, dann Abo entschieden. Dafür bleiben Typ und Palette immer frei.
- Treffer in Prozent (Dressika) gegen ehrliche Stufe: Wir zeigen „nah, mittel, weit“, vom iPhone gerechnet, statt einer Zahl, die genauer wirkt, als sie ist.
