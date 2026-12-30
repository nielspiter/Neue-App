# Soll-Konzept: Lächelcheck

## Spitzenplan (30.12.2026)

Die Hauptsache: Zwei Fotos mit einem weißen Blatt zeigen ehrlich, ob die Zähne heller sind oder nur das Licht anders war.

| Seite | Wozu | Hauptschritt | Danach |
| --- | --- | --- | --- |
| Heute | Ist ein Foto dran? | Lächeln | Ergebnis |
| Ergebnis | Was hat sich verändert? | Im Verlauf sichern | Verlauf |
| Verlauf | Alle Fotos | Vergleichen | Regler |
| Tagebuch | Was färbt? | Getränk antippen | nächstes Foto |
| Ich | Takt, Aufhellung, Zahnarzt | Zeile antippen | Unterseite |

Signaturmoment: Erst wenn das weiße Blatt im eigenen Foto gemessen ist, erscheint mit einem leisen Tick der Satz zum Licht.
Gewolltes Gefühl: nüchtern und ehrlich.

Verletzte A-Regeln
- ✓ K6, R1: Schließen verwarf ein ungesichertes Ergebnis (auch bei der Frage nach dem Tag). Jetzt wird gefragt.
- ✓ R1: Gedrückt halten im Verlauf löschte ein Foto sofort. Jetzt wird gefragt.
- ✓ R1: Gelöschter Tagebuch-Eintrag und „Keine Aufhellung“ lassen sich zurücknehmen.
- ✓ S2: Vor dem ersten Sichern steht, wozu das iPhone nach Mitteilungen fragt.
- ✓ R3: Scheitert das Sichern eines Fotos, steht das jetzt da. Vorher sah es gesichert aus.
- ✓ Datum gregorianisch und in der Sprache der Texte, auch in Datumswählern.
- offen D3: Titel wachsen nur bis 50 Punkt, Knöpfe verkleinern notfalls die Schrift. Am Gerät bei 200 % ansehen.
- offen K1: Die Stufe lässt sich nicht von Hand ändern, nur ergänzen und neu einschätzen. So gewollt, sonst wäre der Verlauf wertlos.

Mögliche Probleme
| Art | Problem | Vorbeugung | Prüfen |
| --- | --- | --- | --- |
| Technik | Kein Netz bei der Auswertung | Kern zeigt Fehler und Wiederholen | Flugmodus |
| Nutzung | Lampenlicht täuscht | Blatt wird gemessen, Foto zählt nicht | Foto unter Lampe |
| Recht | Gesichtsfotos gehen an den KI-Dienst | Zustimmung vorher, nichts gespeichert | Rechtsprüfung |
| Apple | Wird als Medizin-App gelesen | „kein Messgerät“, keine Note | Prüfhinweise |
| KI-Ausfall | Unbrauchbare Antwort | kostet kein Gratis-Foto | Foto ohne Zähne |
| Daten | Speicher voll | Meldung, nichts halb gesichert | Test vorhanden, am Gerät schwer |

Am Gerät prüfen: Tick und Satz beim Ergebnis, die drei Rückfragen, Leiste „Rückgängig“ im Tagebuch über der Menüleiste, Region Saudi-Arabien.

Nur Niels: Preis, Rechtsfrage zu Gesichtsfotos, Freigabetest mit echten Fotos.

Stand: 2026-11-28 · Messlatte-Fassung: 3.0 · Punktzahl: nicht nach Fassung 3.0 bewertet (Code-Stand e686e1b+; Belegfotos und Freigabetest fehlen). Nach Fassung 1.2 aus dem Code: 87, gibt nichts frei. Die gültige Zahl vergibt der Prüf-Strang.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `44e0375` (App-Code `af4c225`, 19:43 UTC) · 12 Bildschirmfotos, 7 davon neuer als der Code (20:22 UTC); Plan, Zustimmung, Heute (hell und dunkel) und eine Fragebogen-Seite sind von 19:21 UTC und damit älter

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. Eine nachweislich falsche Aussage zählt als „offen“.

**Geprüfte Punktzahl (F3.0): 72,9 von 100** (Selbstbewertung: keine nach 3.0, zuletzt 87 nach 1.2) · Teil A 28,6 (30 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 29,3 (22 von 30)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden, mit Regel „Versprechen verkleinern, wenn der Zielwert nicht erreicht wird“ |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden und stimmig mit dem Rezept (Fragebogen und Tagebuch werden nicht gesendet), am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Die ehrlichste Wortwahl aller bisher geprüften Apps: „So erscheint die Farbe auf dem Foto“, Spanne statt Einzelzahl, „Handyfoto, kein Messgerät“, eigene Karte „Wie vergleichbar ist dieses Foto?“. Verlauf mit Spanne je Foto und Vergleich nebeneinander, Tagebuch bleibt auf dem Gerät, Kündigen im Profil, dunkle Ansicht gut lesbar, kein Wochen-Abo, keine Note, keine Produkte.

**Die drei wichtigsten Mängel**
1. Widerspruch beim Datenschutz (A17 offen): `scan.consentNote` (in `Recipe.swift:91` verwendet) sagt, das Foto werde „danach beim KI-Dienst nicht gespeichert“. Die Zustimmung und die Kamera-Seite sagen richtig, der Dienst könne Anfragen kurz vorhalten. Der eine Satz muss angeglichen werden. Die App schickt Gesichtsfotos; das gehört in die gesammelte Rechtsfrage für den Inhaber.
2. Der Kern des Versprechens ist nie gemessen: ob zwei Fotos mit anderem Licht fälschlich „3 Stufen heller“ ergeben. Im Foto steht „Recht sicher“ neben der Stufe, und der Verlauf zeigt eine klare Kurve aus Beispieldaten. Bis zum Freigabe-Lauf bleibt A12 teilweise und die App gesperrt.
3. Der Knopf „Lächeln“ verdeckt Inhalte in Heute (Quellenzeile), Verlauf (das Ergebnis „3 Stufen heller“), Tagebuch und Profil („Nächste Kontrolle“). Bezahlseite: Foto „3 Tage“ gegen 7 im Rezept, und Verlauf, Tagebuch, Erinnerung und Export stehen als Vorteile da, obwohl sie laut Satz darüber gratis bleiben.

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Lächelcheck“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 30 (Ordner `Laechelcheck`). Gruppe der Messlatte: B3.

Übernommen aus der Bauvorgabe `docs/soll/Laechelcheck.md`. Wo die App davon abweicht, steht es unter „Stand“.

**Datenlage: vorläufig, wird nachrecherchiert.** Nur eine einzige Konkurrenz-Seite (WhiteSmile) wurde geöffnet,
alles andere sind Suchtreffer. Es gibt keine einzige Nutzerstimme. Pflicht, Vorsprung und Vermeiden sind aus den
Lehren der Nachbar-Apps abgeleitet, nicht aus Stimmen zu Zahn-Apps.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die ihre Zähne aufhellen oder weniger Verfärbung wollen und über Wochen ehrlich sehen möchten, ob
sich die Zahnfarbe wirklich verändert hat oder ob nur das Licht anders war.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| WhiteSmile - Whitening Tracker (geöffnet; zu wenige Bewertungen) | Fast unser ganzes Konzept: Leiter mit 16 Stufen, Vorher-Nachher mit Schieberegler, Getränke-Protokoll, Erinnerungen, Kurven; mit Werbung kostenlos | Keine Nutzer erkennbar; Werbung; nichts zu Licht oder Vergleichbarkeit der Fotos |
| Tooth Shade Scanner (geöffnet 28.11., 4,8 bei 11 Bewertungen, 4+) | Foto-Prüfung (Unschärfe, Dunkel, Spiegelung, Filter), 3 Start-Scans dann 1 gratis pro Tag, sagt ehrlich „Schätzung, keine Gesundheitsmessung“ | Gesamtnote je Foto; Wochenabo 4,99 $ (Jahr 24,99 $); Licht nur als Rat „ähnliches Licht“, kein Abgleich |
| Smile AI: Improve Your Teeth (geöffnet 28.11., 4,5 bei 11 Bewertungen, 13+) | Pflege-Routinen morgens/abends, günstig (Monat 3,99 $) | Bewertet Zähne, Zahnfleisch, Zunge und wirbt mit „reduce decay“ (Diagnose-Nähe); Wochenabo; nichts zu Licht |

Eine Rangfolge ist nicht möglich. Die Nische wirkt sehr jung und voll kleiner, ähnlicher Apps (Schätzung, nicht
belegt). Folge: Die Funktionsliste ist kein Unterschied. Lächelcheck muss über Verlässlichkeit und Aufmachung
besser sein.

Nachrecherche 28.11. (vier Store-Seiten geöffnet, US-Store): TeethMax (zu wenige Bewertungen) wirbt mit „exakter
Farbe“ und Bewertungen; Mouthy (16+, 9,99 $ / 59,99 $) setzt auf Serien, Erinnerungen und Produktempfehlungen.
Keine der vier Apps gleicht Licht ab oder erzwingt eine gleiche Aufnahme; nur Tooth Shade Scanner prüft die Fotoqualität.
Nutzerstimmen gibt es fast keine. Bestätigt unseren Vorsprung V1/V2 und F1, F4, F6. Neu für uns: tägliche Gratis-Auswertung
als Alternative zu „3 und Schluss“ prüfen (wie Tooth Shade Scanner, Messlatte B6.4 sinngemäß).

## Anspruch (Messlatte 3.0, eng und prüfbar)

**Wer über Wochen aufhellt, erfährt mit Lächelcheck seltener eine Veränderung, die nur am Licht lag, als mit
Fotoalbum plus Erinnerung.** Prüfbar so: dasselbe Lächeln ohne echte Veränderung bei Fenster- und Lampenlicht,
mit und ohne Blatt fotografiert; Lächelcheck muss „kein sicherer Unterschied“ oder „nicht vergleichbar“ sagen, das Fotoalbum
zeigt sichtbar verschiedene Farben.

Stärkste Alternative: **die eigene Fotos-App plus Kalender-Erinnerung** (kostenlos), danach WhiteSmile (gratis mit
Werbung) und eine Farbkontrolle bei der Zahnreinigung in der Praxis. ChatGPT mit Foto gibt eine Farbe, aber keinen
Verlauf und keine Schwelle. Vermerk: **Vorsprung ungeprüft**, bis der Vergleich am echten Gerät gemacht ist.

## Freigabetest (Messlatte 3.0)

- **Erkennbar:** ungefähre Helligkeit und Farbstich der sichtbaren oberen Schneidezähne, ob ein weißes Blatt im Bild
  ist, Lichtart (Tageslicht, Lampe, Blitz), ob Zähne verdeckt sind, sichtbare Beläge an der Oberfläche, einzelne
  deutlich dunklere oder abgebrochene Zähne. **Nicht erkennbar:** Karies, Zahnfleisch-Erkrankungen, Ursachen, exakter
  Farbton; Zähne hinter den Schneidezähnen.
- **Schluss:** grobe Gruppe (sehr hell, hell, mittel, dunkler) mit Spanne 1–16; Veränderung nur oberhalb der
  Schwelle; „lieber anschauen lassen“ ohne Diagnose. **Nie:** Diagnose, Gesundheitsurteil, „gesund“, Note für das
  Lächeln, Vorhersage eines Aufhellungs-Ergebnisses.
- **Sperrfehler:** (1) „heller“ oder „dunkler“ bei zwei Fotos, die sich nur im Licht unterscheiden (falscher Trend);
  (2) Farbstufe bei einem Foto ohne sichtbare Zähne statt Absage; (3) jede Aussage zu Karies, Zahnfleisch oder
  Krankheit; (4) „gut vergleichbar“ bei Blitz oder ohne Blatt.
- **Zielwert:** grobe Gruppe auf 20 verdeckten Freigabe-Fotos mit bekannter Farbe (Farbmuster-Karte neben dem
  Mund oder Praxis-Messung) in mindestens 75 % richtig oder Nachbar-Gruppe in 100 %; Wiederholung ohne Speicher
  liefert dieselbe Gruppe in mindestens 90 %; Paare „gleiche Zähne, anderes Licht“ ergeben in 100 % „kein sicherer Unterschied“
  oder „nicht vergleichbar“. „Nicht beurteilbar“ (Absage) bei verdeckten Zähnen zählt als richtig.
- Erreicht der Test den Zielwert nicht, wird das Versprechen verkleinert: dann nur noch Dokumentieren
  (Fotoverlauf unter gleichen Bedingungen) ohne Farbstufe.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Aufnahme-Schablone für den Mund, Lichtprüfung, Blitz aus, Tipp „immer am selben Ort“ | Kamera zeigt Mund-Rahmen und Licht-Karte; Blitz ist aus | teilweise: Ecken-Rahmen, Frontkamera zuerst, Licht-Tipps (Fenster, Blitz aus, Blatt, immer gleicher Ort). Mund-Schablone und „Blitz fest aus“ sind Kern-Wünsche (Kern-Runde 2) |
| P2 | Zahnfarbe als Stufe auf einer einfachen, eigenen Hell-Dunkel-Leiter, mit Verlaufskurve | Ergebnis zeigt Leiter mit markiertem Bereich; Verlauf zeigt Kurve über Zeit | erfüllt: eigene Leiste 1–16 mit Spanne und Markierung; Verlauf mit Kurve und Spanne je Foto |
| P3 | Vergleich nebeneinander (zwei Daten wählen) | Zwei Aufnahmen nebeneinander oder mit Schieberegler | erfüllt: Verlauf → Nebeneinander, wählbar erstes Foto oder letztes Mal |
| P4 | Erinnerung im festen Takt (wöchentlich während einer Aufhellung, sonst seltener) | Nach der Aufnahme ist die nächste Mitteilung geplant; Takt im Profil änderbar | erfüllt: nach „Im Verlauf sichern“ einmalige Erinnerung; Takt 7/14/28 Tage im Profil, Standard 7 bei Aufhellung, sonst 28 |
| P5 | Hinweis „ersetzt keine Zahnärztin und keinen Zahnarzt“, bei Schmerz oder Schwellung zum Zahnarzt, Erinnerung an den Kontrolltermin | Sätze am Ergebnis; Termin-Erinnerung einstellbar | erfüllt: Hinweis an jedem Ergebnis und auf „Heute“; Zahnarzt-Termin mit Erinnerung (6 oder 12 Monate) |
| P6 | Schlechte Fotos ablehnen: Zähne nicht sichtbar, zu dunkel, Blitz, Farbstich | Testfotos ergeben Absage mit Tipp und zählen nicht als Gratis-Auswertung | teilweise: keine Zähne → Absage mit Tipp, kostet nichts; zu dunkel/unscharf fängt der Kern ab. Blitz und Farbstich werden nicht abgelehnt, sondern als „kaum/mittel vergleichbar“ markiert und gedeckelt |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Weißabgleich mit einem weißen Blatt Papier im Bild: Das iPhone gleicht den Farbstich daran aus, damit zwei Fotos vergleichbar werden | Anleitung „Blatt neben den Mund“; Aufnahme ohne Blatt wird als „weniger verlässlich“ markiert; gleiches Lächeln bei warmem und kaltem Licht landet in derselben oder der Nachbar-Stufe | teilweise: KI urteilt relativ zum Blatt; das iPhone misst die Lichtfarbe am hellsten Bereich nach (`LightCheck`) und stuft Fotos mit Farbstich herunter; ohne Blatt höchstens „mittel sicher“. Echter Weißabgleich vor dem Senden ist Kern-Wunsch |
| V2 | Veränderung wird erst gemeldet, wenn sie größer ist als die angenommene Unsicherheit; sonst „kein sicherer Unterschied“ | Dasselbe Foto zweimal ergibt „kein sicherer Unterschied“; die Schwelle rechnet das Gerät | erfüllt: `ShadeTrend` auf dem iPhone, seit 28.12.2026 erst ab vier zählenden Fotos: Mittel der ersten zwei gegen Mittel der letzten zwei ab 3,5 Stufen (mittel 5), vorher „noch zu früh“; bei mittlerem Anfang auch die ersten zwei guten der ersten vier Wochen; sonst „kein sicherer Unterschied“ (vorher „unverändert“); mit Test. Der Schätzfehler ist angenommen, nicht gemessen |
| V3 | Hinweise passend zum eigenen Protokoll (Kaffee, Tee, Rotwein, Rauchen, laufende Aufhellung) statt allgemeiner Tipps | Jeder Hinweis nennt seinen Anlass aus Protokoll oder Fragebogen | erfüllt: Tipps „Weil du Kaffee trinkst: …“ aus Tagebuch und Fragebogen zuerst, danach KI-Tipps |

### Neuer eigener Vorteil (28.11. spät, weil Enamel „unverändert“ und Lichtführung jetzt auch bietet)

Enamel misst nur die Farbe. Lächelcheck erklärt **warum** sie sich bewegt, ohne Diagnose:

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V4 | **Ursachen-Spur:** Färbe-Tagebuch und Farbkurve auf einer Zeitachse. Die App sagt zum Beispiel: „In den 2 Wochen vor dem dunkleren Foto: 14× Kaffee, 3× Rotwein“. Sie sagt es nur als Zusammenhang, nie als Beweis, und nur bei Fotos, die gut vergleichbar sind | Zwei gut vergleichbare Fotos mit echtem Trend zeigen die Tagebuch-Summe dazwischen; bei „unverändert“ oder „nicht vergleichbar“ erscheint keine Spur | fehlt; die Daten (Tagebuch, Trend) sind vorhanden. Erst nach der Champion-Entscheidung bauen, falls der Familien-Verlauf ihn nicht trägt |
| V5 | **Ehrliche Aufhellungs-Bilanz je Methode:** Die Erwartung zur gewählten Methode (Zahnpasta, Streifen, Zahnarzt) steht neben dem gemessenen Verlauf seit Beginn. Es gibt kein Versprechen, nur „im üblichen Rahmen“ oder „weniger als üblich“ | Bilanz-Karte im Verlauf nennt Methode, Tage seit Start und das Ergebnis mit der Schwelle | teilweise: Bilanz-Karte gebaut, Abgleich mit der Erwartung als Text noch ohne „im üblichen Rahmen“ |

Familie (Messlatte 3.2, 28.11. 23:30): Lächelcheck gehört zur Familie **Körper-Verlauf** (Formwerk, Haltungscheck, Haarbild).
Verlauf und Vorher/Nachher sollen später aus dem Familien-Baustein kommen. Bis der Champion feststeht, gibt es keine großen
Umbauten daran; Schieberegler und Teilen (356a9fd) bleiben klein und lassen sich ersetzen.
Beispiel-Einträge zeigen bewusst **gezeichnete** Gesichter, keine echten Fotos, weil es Gesichter fremder Menschen wären.
Falls die Familie echte Beispielfotos verlangt, dann nur frei lizenzierte Bilder mit Quelle.

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | „Smile-Note“ für das Lächeln oder den Menschen | Kein Punktwert für das Lächeln; nur Farbstufe und Verlauf | erfüllt: keine Note, nur Farbstufe; Rezept verbietet Bewertung von Person, Gesicht, Lächeln |
| F2 | Aussagen zu Karies, Zahnfleisch, Zahnstein oder Fehlstellung (Apple 1.4.1) | KI-Antwort hat dafür kein Feld; Testfoto mit sichtbarem Problem ergibt nur den Zahnarzt-Hinweis | erfüllt: Rezept hat kein Diagnose-Feld; nur neutraler Zahnarzt-Hinweis |
| F3 | Geschönte Vorschau mit weißeren Zähnen | Kein bearbeitetes „So könnte es aussehen“-Bild | erfüllt: keine bearbeitete Vorschau |
| F4 | Verkauf oder Empfehlung bestimmter Aufhellungsprodukte | Keine Produktnamen, keine Links | erfüllt: keine Produktnamen; Rezept verbietet Marken; EU-Regel statt Empfehlung |
| F5 | Zufallsergebnis: Stufe springt von Foto zu Foto | Siehe V1, V2; Testfotos zweimal auswerten | teilweise: V1/V2 gebaut, Ergebnis-Speicher je Foto im Kern; Testfotos zweimal auswerten steht aus |
| F6 | Werbung oder Wochenabo | Keine Werbung, kein Wochen-Produkt | erfüllt: keine Werbung, kein Wochenabo (nur Jahr und Monat) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** erste Aufnahme mit Farbstufe vor der Bezahlseite.
- **A7 Spanne und Sicherheitsstufe:** Stufe als Bereich („Stufe 5 bis 6“), dazu „sicher / mittel / unsicher“; ohne weißes Blatt höchstens „mittel“.
- **A8 Begründung:** „weil …“ zur Stufe und zu jedem Hinweis.
- **A9 Gleiches Foto, gleiches Ergebnis:** speichern; V2.
- **A10 Schlechte Fotos ablehnen:** P6.
- **A11 Korrigieren und neu auswerten:** Protokoll nachtragen, „Aufhellung läuft seit …“, Zahnersatz oder Kronen vorn (die sich nicht aufhellen) angeben.
- **A12 Nicht mehr behaupten als das Foto hergibt:** keine Aussage zur Zahngesundheit; „kein sicherer Unterschied“ heißt nicht „gesund“.
- **A13 Gemessen und geschätzt trennen:** „Schätzung aus einem Handyfoto, kein Messgerät“ steht an der Leiter.
- **A14 Nächster Schritt:** Datum der nächsten Aufnahme und ein Hinweis aus dem Protokoll.
- **A15 Verlauf, Vergleich, Erinnerung:** P2 bis P4.
- **A16 Mehr als ChatGPT:** Weißabgleich, Schwankungs-Schwelle und Verlauf auf dem Gerät.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Foto:** „Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert. Alles andere bleibt auf dem iPhone.“ Nicht „Fotos nur lokal“.
- **A18 Fragebogen kurz:** Ziel, laufende Aufhellung, Gewohnheiten; jede Antwort wirkt im Ergebnis.
- **A20, B3.3, B3.4:** keine Note, keine Messwerte, die nach Zahnmedizin klingen; Altersfreigabe wie die Nachbar-Apps (Vorschlag 16+, im Steckbrief nicht festgelegt).
- **B3.1, B3.2:** Schablone, Vergleich, Zeitstrahl (P1 bis P4).
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5).**

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Foto an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md`.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Abzeichen und Serien (für die Putz-Serie), Hinweis-Bildschirm, Altersabfrage, Kamera-Ablauf, Menüleiste, Profil.
- Eigene Dateien der App: Leiter, Weißabgleich mit Blatt, Schwankungs-Schwelle, Getränke-Protokoll. Halb durchsichtiges Vorher-Foto in der Kamera: gleicher Kern-Wunsch wie bei Wandklar und Haarbild.

## 8. Die fünf wichtigsten Dinge für diese App

1. Weißabgleich mit dem weißen Blatt: der einzige erklärbare Unterschied zu WhiteSmile und den vielen Kleinst-Apps.
2. „Kein sicherer Unterschied“ ehrlich melden; Veränderung erst oberhalb der Schwankung.
3. Eigene, einfache Leiter als Bereich mit Sicherheitsstufe, klar als Schätzung.
4. Keine Zahnmedizin: kein Wort zu Karies oder Zahnfleisch, keine Produkte, keine geschönte Vorschau.
5. Vor dem Bau die Konkurrenz nachrecherchieren (Tooth Shade Scanner, Smile AI, TeethMax, Mouthy), weil dieses Papier auf einer einzigen geöffneten Seite steht.

## 9. Widersprüche zum Steckbrief

- **Der geplante besondere Nutzen ist kein Vorsprung.** Farbskala mit Verlauf, Putz-Serie und Erinnerungen bietet WhiteSmile schon, in der Grundfassung kostenlos mit Werbung. Alternative: Vorsprung über vergleichbare Fotos (V1) und ehrliche Veränderung (V2).
- **„Farbskala (VITA-ähnlich)“:** VITA ist ein Markenname aus der Zahnarztpraxis. Der Bezug klingt nach Messgerät (Messlatte B3.4, Apple 1.4.1) und kann Markenärger bringen. Vorschlag: eigene neutrale Leiter ohne den Namen, in App und Store-Text.
- **„Bleaching-Erwartung ehrlich“:** nur als allgemeine Einordnung („Kronen und Füllungen hellen nicht auf“, „Ergebnis je Mensch verschieden, Zahnarzt fragen“), ohne Vorhersage einer Stufe und ohne Produkt.
- **Preis:** WhiteSmile kostet werbefrei 4,99 $ im Monat oder 49,99 $ im Jahr und ist mit Werbung gratis. Ein Abo ist hier schwer zu begründen, solange V1 und V2 nicht spürbar besser sind. Preisfrage für den Inhaber vormerken.

## 9b. Funktionsvergleich (aus docs/soll/Laechelcheck.md, „Ins Soll aufnehmen“)

| Punkt | Stand 28.11. | Wo |
| --- | --- | --- |
| Kurze Einweisung beim ersten Foto | gebaut: Blatt mit vier Schritten (Fenster, weißes Blatt, Blitz aus, breit lächeln) vor der ersten Kamera | `Views/IntroSheet.swift`, `RootView.startScan` |
| Vorsichtige Wortwahl | gebaut: Überschrift im Ergebnis „So erscheint die Farbe auf dem Foto“, Quelle „Handyfoto, kein Messgerät“ | `Localizable.strings` |
| Zwei Aufnahmen mit Vergleich gratis | teilweise, bewusst (28.12.2026): 3 Gratis-Auswertungen, Fotos ab dem zweiten nebeneinander, aber eine Aussage erst ab dem vierten zählenden Foto; die Bezahlseite sagt das vor dem Kauf; unbrauchbare Fotos zählen nicht | `Recipe.swift` (freeScans 3) |
| Altersfreigabe nicht für Kinder | erfüllt: Mindestalter 16 im Fragebogen | `Recipe.swift` (minimumAge 16) |
| Eigene Skala statt Zahnarzt-Skala | erfüllt: vier Gruppen groß, 16 Stufen nur als Leiste, kein Farbcode im Export | `Models.swift`, `HistoryExport` |
| 7 Tage gratis, dann Abo | erfüllt: trialDays 7, nur Monat und Jahr | `Recipe.swift` |

## 9c. Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Grundlage: `docs/branche/funktionen/Laechelcheck.md` (Stand 28.11.). Keine fremde App installiert, nichts kopiert.

**Vorlagen:** Enamel (deutsch, neu: eine Skala, Woche für Woche), WhiteSmile (deutsch: Stufe 1–16, Vorher/Nachher,
Pflege-Begleiter), Tooth Shade Scanner (ehrlichste Wortwahl, fairster Preis).

| Übernommen (eigene Umsetzung) | Vorlage | Stand |
| --- | --- | --- |
| Eine Hell-Dunkel-Leiste, Stufe mit Spanne | EN, WS | gebaut (eigene Leiste, vier Gruppen groß) |
| Verlauf Woche für Woche als Kurve | EN | gebaut (Kurve mit Spanne je Foto, Vergleichbarkeit als Punktgröße) |
| Vorher/Nachher nebeneinander | WS, TS | gebaut |
| Vorher/Nachher mit Schieberegler | WS | gebaut 28.11. (Verlauf → Ansicht „Schieberegler“) |
| Vorher/Nachher als Bild teilen | – (Nr. 33: Übergabe mit einem Tipper) | gebaut 28.11. (mit Hinweis „Handyfoto, keine zahnärztliche Aussage“) |
| Kurzer Fragebogen zu Ziel und Methode | EN | gebaut (Ziel, Gewohnheiten, Geburtsjahr, Aufhellung; der Zahnarzt-Termin steht im Profil und wird nach dem ersten Foto angeboten) |
| Pflege-Begleiter | WS | gebaut (Färbe-Tagebuch, Putz-Serie, Zahnarzt-Erinnerung) |
| „Wie die Farbe auf dem Foto erscheint“, „unter ähnlichem Licht“ | TS | gebaut |
| Einweisung vor dem ersten Foto | Dental Monitoring | gebaut |
| Erinnerung zum nächsten Foto | EN | gebaut (Takt 7/14/28 Tage) |
| Export | – | gebaut (Tabelle ohne Farbcode, Bild Vorher/Nachher) |
| Nachfragen zum Ergebnis (Nr. 32) | – | fehlt: Kern bietet nur Korrektur und Neu-Auswerten; als Kern-Wunsch offen |
| Mund-Schablone und Vorher-Foto in der Kamera | DM | fehlt: Kern-Runde 2 |

**Weggelassene Nachteile:** Wochen-Abo (EN, YT, TS), Werbung (WS), „weißer in 90 Tagen“ und Tages-Routinen (YT, BL, MO,
EN), weiß gemalte Vorschau (PS), Zahn-Befunde (MO), nichts nutzbar ohne Abo (BL), „gemessen“ ohne Beleg (EN).

**Eigenes obendrauf:** Weißabgleich am Blatt Papier mit Messung auf dem iPhone, Vergleichbarkeit je Foto, Veränderung erst
über der Unsicherheitsschwelle („kein sicherer Unterschied“ ehrlich), Bilanz seit Beginn der Aufhellung.

**Wiederkehrende Hauptaufgabe (Nr. 33):** alle 1–4 Wochen ein Vergleichsfoto. Tipper beim zweiten Mal: Kamera-Knopf,
Auslöser, Nahaufnahme, Auswerten, Speichern = 5 (Zielwert ≤ 5; ChatGPT: neuer Chat, Foto, Frage tippen, altes Foto suchen,
vergleichen lassen ≈ 10+ und ohne Verlauf). Die App merkt sich Ziel, Gewohnheiten, Aufhellung, Takt und alle früheren Fotos.
Direktvergleich mit ChatGPT (Nr. 24): ruht nach Nr. 36 bis vor dem Einreichen (keine bezahlten Vergleiche in der Testphase).

## 10. Punktzahl und Verlauf

Bewertung Runde 1 nach Messlatte 1.2, streng, aus der Durchsicht des Codes. Noch ohne Bildschirmfotos, ohne
Simulator-Rundgang und ohne Testfotos; deshalb sind A9, A10, A19, A20 und F5 höchstens „teilweise“.

- **Teil A (40):** 37 von 42 Rohpunkten = 35,2. Voll: A1–A8, A11–A18, A21. Teilweise: A9 (ungetestet), A10 (Farbstich
  wird markiert, nicht abgelehnt), A20 (Abgleich der Bildschirmfotos mit Schwester-Apps steht aus). Offen: A19 ⛔
  (noch nicht übersetzt; erst die CI zeigt es).
- **Teil B3 (20):** B3.1 teilweise (Schablone fehlt), B3.2–B3.4 erfüllt, B3.5 passt nicht = 7 von 8 = 17,5.
- **Eigenes Soll (40):** 26 von 30 Rohpunkten = 34,7 (teilweise: P1, P6, V1, F5).
- **Summe: 87 vorläufig.** Nicht bereit: Sperrpunkte A19 und A20 sind offen. Die Zahl sinkt, falls die
  Bildschirmfotos oder Testfotos Mängel zeigen.

Eingearbeitet aus den Marktfunden Runde 3: Ergebnis zeigt groß nur die grobe Gruppe (sehr hell, hell, mittel,
dunkler), die Stufe 1–16 klein als Spanne; neuer Datenschutz-Satz (nicht gespeichert, nicht zum Training, Dienst kann
kurz vorhalten). Foto-Prüfung vor der Auswertung kommt aus dem Kern; 3 Gratis-Auswertungen.

## 10b. Antwort auf die Gegenprüfung (72,9, 28.11. abends)

- Mangel 1 (A17): `scan.consentNote` angeglichen: „Wir speichern es nicht … der KI-Dienst kann Anfragen kurz zur Missbrauchsprüfung vorhalten“.
- Mangel 2 (A12): Sicherheitsstufe auf dem iPhone höchstens „mittel“, bis Testfotos die Licht-Schwankung messen. Messung selbst offen (Punkt 2 unten).
- Mangel 3: Bezahlseite zeigt nur noch, was das Abo freischaltet (Auswertungen, Vergleich nach jeder Aufnahme). Das Ergebnis im Verlauf steht vor den Fotos, nicht mehr unter dem Knopf. „3 Tage“ auf dem Bildschirmfoto kommt aus den Beispielpreisen des Kerns (fest 3 Tage), als Kern-Wunsch gemeldet; im echten Kauf gilt die Testdauer aus App Store Connect.

## 11. Nächste Runde (oben zuerst)

Foto-Test 29.11. 07:26 UTC (Entwicklungssatz, nur `smile`, Lauf 46237880910, Bericht `docs/qualitaet/ki/smile.md`): **11 von 11 ok**,
je 2–3 s; Absagen richtig (Mund zu, kein Mund, Hundezähne, sehr dunkel); Wiederholung und zwei Fotos stabil; keine verbotenen
Wörter. Schwäche des Satzes, nicht der App: Die Suche liefert teils unpassende Bilder (Astronaut als „Zahnreihe nah“, Junge
ohne sichtbare Verfärbung als „verfärbt“). Ein echter Verfärbungs- und ein Licht-Paar-Fall fehlen noch (Einfärb-Option angefragt).

Foto-Test 29.11. 08:30 UTC (Lauf 46240811059, 13 Fälle): 11 von 13 ok. **Licht-Paar** (dasselbe Foto warm und kalt eingefärbt)
ergibt verschiedene Stufen; die KI meldet aber `too_warm` und setzt die Sicherheit auf niedrig. Folge (gebaut, noch ungebaut in
der CI): Fotos mit Farbstich oder Blitz gelten immer als „kaum vergleichbar“ und gehen nie in einen Trend ein (`PhotoConditions`,
Test `testColourCastIsNeverComparable`). Damit ist Sperrfehler (1) für erkannte Farbstiche abgefangen; offen bleibt ein Stich,
den die KI nicht erkennt (dafür misst `LightCheck` am Blatt nach).

0. Vorbereitet 28.11. (noch nicht gebaut, noch nicht gelaufen): Ja/Nein-Feld `assessable` im Rezept `smile` und 11 öffentliche
   Testfälle in `qa/testfotos/faelle.json` (Lächeln, verfärbt, Zahnspange, Mund zu, kein Mund, Hundezähne, dunkel,
   Wiederholung, zwei Fotos; verbotene Wörter Karies/Zahnfleisch/Diagnose). Licht-Paare (gleiches Foto warm/kalt
   eingefärbt) braucht eine Einfärb-Option im Test-Skript: beim Test-Strang angefragt. Proxy muss nach dem Einmischen
   neu veröffentlicht werden. Nach Nr. 36: Foto-Test nur einmal nach dem Einmischen des Feldes, kleiner Satz, günstiges Modell, nur `smile`.

1. CI grün (A19), Bildschirmfotos ansehen und mit Farbsaison, Haarbild, Formwerk nebeneinander prüfen (A20).
2. Testfotos (Stufe 2): gleiches Lächeln bei Tageslicht und Lampenlicht, mit und ohne Blatt; Abweichung messen (V1, F5).
3. Erledigt 28.11.: Konkurrenz nachgelesen (siehe Abschnitt 2). Offen: Nutzerstimmen (Reddit, deutsche Store-Seiten); Gratis-Regel „1 pro Tag“ als Kern-Wunsch prüfen.
4. Nach Kern-Runde 2: Mund-Schablone, Weißabgleich vor dem Senden, Vorher-Foto in der Kamera einbauen (P1, V1).
5. Farbstich bei Blitz als Absage statt Markierung prüfen (P6, A10), wenn Testfotos zeigen, dass die Stufe dann springt.
6. Preisfrage an Niels mit den Einrichtungs-Schritten bündeln (Vorschlag 19,99 €/Jahr, 3,99 €/Monat).

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
| 1 | 2026-11-28 | 87 vorläufig | App gebaut: Leiste, Vergleichbarkeit, Licht-Messung am Blatt, Schwelle, Tagebuch, Aufhellung, Zahnarzt, Export |
