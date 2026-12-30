# Soll-Konzept: Farbsaison

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: nicht nach Fassung 3.0 bewertet (Selbstbewertung nach 1.2: 87, gibt nichts frei) · Code-Stand: Zweig claude/project-thread-npwn79

> **Nachtrag 22.12.2026 (Umbau, Zweig `claude/pruefung-farbsaison`):** Aufbau, Menü, Farben und „Kleidung prüfen“ unten sind
> überholt; es gilt `APP.md`. Neu am 24.12.2026: Tücher-Test mit neun Paaren (eigener Weg zum Typ ohne KI), Musterbuch als Motiv, eigene Schrift. Bewertung und Prüfung unten beziehen sich auf den Stand vor dem Umbau.

## Spitzenplan (30.12.2026)

Hauptsache: Ein Farbtyp, der begründet ist und morgen noch derselbe, und die Farben direkt am eigenen Gesicht oder am Kleidungsstück.
Gefühl: ruhig und sicher.
Signaturmoment (schon gebaut, unverändert): Beim Prüfen fällt die eigene Farbe als Stoffstreifen mit der gemessenen aufs Foto des Kleidungsstücks.

### Hauptseiten: Zweck, Hauptaktion, nächster Schritt
- Typ: wer ich bin. Kleidung prüfen. Selfie bestätigen oder Farben ansehen.
- Ergebnis: Vorschau mit Sicherheit. Zur Palette. Vergleichen oder berichtigen.
- Farben: zwölf Farben. Farbe antippen. Im Laden danebenhalten.
- Anprobe: Farbe am Gesicht. Festhalten und vergleichen. Tücher-Test.
- Ich: Verlauf, Teile, Angaben, Abo. Antippen.

### Verstöße und Abhilfe
- ✓ Daten (Verlauf, Abbuchungstag, Tabelle) konnten mit Region Saudi-Arabien islamisch erscheinen: jetzt immer gregorianisch.
- ✓ „Gemerkt“ erschien auch, wenn das Sichern misslang: jetzt Meldung, nichts wird vorgetäuscht.
- ✓ R1 (A): Gemerktes Teil gelöscht ohne Rückweg: jetzt „Rückgängig“.
- ✓ T5 (A): Verlauf ließ sich nur durch Wischen löschen: jetzt auch über „Bearbeiten“.
- ✓ B6 (A): Fragebogen schob die Seiten auch bei „Bewegung reduzieren“: jetzt Überblendung.
- ✓ Schließen mitten im Tücher-Test verwarf die Auswahl still: jetzt Rückfrage.
- Offen: Andere Sicherungen (Selfie-Eintrag, Typwahl) melden einen Fehler beim Sichern nicht.
- Offen: „Tücher-Foto löschen“ und „Das bin nicht ich“ haben keinen Rückweg (bewusst: ausdrücklicher Wunsch).

### Mögliche Probleme, Vorbeugung, Prüfung
- KI falsch: Sicherheit in Worten, Typ wechselt nie still, Berichtigen gratis. Prüfen mit verschiedenen Hauttönen (ungemessen).
- KI oder Netz fällt aus: Meldung; Tücher-Test und Kleidungsprüfung gehen ohne Netz. Prüfen im Flugmodus.
- Daten: Gesichtsfoto wird nur auf Wunsch behalten.
- Recht und Schutz: Altersgrenze 16, Zustimmung vor dem Senden, „keine Messung“ bleibt stehen.
- Apple-Prüfung: eigener Nutzen ohne KI (Tücher-Test, Farbmessung).

### Am Gerät prüfen
Löschen und „Rückgängig“, „Bearbeiten“ im Verlauf, Rückfrage im Tücher-Test, Datum mit Region Saudi-Arabien, VoiceOver.

### Nur Niels
Preise, Name und Anschrift, Ja zum Einreichen.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `1f41d02` (App-Code `2056924`, 19:42 UTC) · 15 Bildschirmfotos, 14 davon neuer als der Code (19:58 UTC), eines alt (Haar-Frage, 17:35 UTC, nicht gezählt)

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. Eine nachweislich falsche Aussage zählt als „offen“.

**Geprüfte Punktzahl (F3.0): 68,0 von 100** (Selbstbewertung: keine nach 3.0, zuletzt 87 nach 1.2) · Teil A 26,7 (28 von 42) · Teil B 14,0 (7 von 10) · Eigenes Soll 27,3 (15 von 22)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden und stimmig mit `Recipe.swift`, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** ehrlicher Datenschutz-Satz vor dem Selfie und im Ergebnis („Deine Antworten aus dem Fragebogen gehen als Hinweis mit“), Zustimmung mit Namen des KI-Dienstes, gleiches Foto ergibt gleiches Ergebnis und zählt nicht doppelt (Foto und Test), Typ springt nicht bei jedem Selfie („Bestätigt: 3 Selfies“, Verlauf mit „anderer Typ“), Palette ohne Netz, Tücher-Foto bleibt auf dem Gerät, nur Farben und keine Note, kein Wochen-Abo.

**Die drei wichtigsten Mängel**
1. Falsche Aussage im Profil (A17 offen): Unter „Deine Angaben“ steht laut `profile.hints.footer` „Sie bleiben nur auf deinem iPhone“. Genau diese Angaben (Haar, gefärbt, Sonne, Adern, Augen) gehen laut `Recipe.swift:80` und Datenblatt als Hinweis mit. Der Satz widerspricht dem richtigen Satz an den anderen Stellen.
2. Die App verspricht mehr Sicherheit, als sie belegen kann: „Sicherheit: hoch“ im Ergebnis, „Dein Typ, sicher bestätigt“ auf der Bezahlseite, und auf der Typ-Seite steht für denselben Typ „Sicherheit: mittel“. Der eigene Zielwert liegt bei 70 % richtiger Jahreszeit und ist nie gemessen (A12 teilweise). Das Ergebnis im Foto ist ein Beispiel.
3. Bezahlseite: Foto „3 Tage“ gegen 7 Tage im Rezept; „Eigene Palette“ und „Tücher-Probe“ stehen als Kacheln da, obwohl sie laut Text darüber gratis bleiben; „Bester Preis“ ist abgeschnitten. Dunkle Ansicht: „Schließen“ kaum sichtbar, gewählter Reiter „Palette“ nicht lesbar. Zuschnitt des Gesichts ohne Prüfen (P6 offen). Tücher-Probe nur als leerer Bildschirm belegt.

Berichtigung 28.11., 20:45 UTC: A21 (Zustimmung mit Namen des KI-Dienstes) ist durch das Foto der Zustimmung belegt und zählt jetzt wie bei den anderen Apps als erfüllt. Die Zahl steigt dadurch um einen Punkt in Teil A.

Hinweis für den Inhaber: Die App schickt Gesichtsfotos an einen KI-Dienst in den USA. Das gehört mit Formwerk, Haarbild und Entdeckerfuchs in die gesammelte Rechtsfrage vor dem Einreichen.

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Farbsaison“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 23. Gruppe der Messlatte: B3 (dort Punkt 5: Farbsaison braucht einen
anderen Vorsprung als „Kleidung im Laden prüfen“).

Übernommen aus `docs/soll/Farbsaison.md` (Bauvorgabe) und hier bewertet. Datenlage: Die zwei größten Apps und ein Praxistest wurden geöffnet (US-Store); der Rest
sind nur Suchtreffer.

## 1. Für wen und wofür (ein Satz)

Für Menschen ab 16, die wissen wollen, welche Farben ihnen stehen, und dafür einen Farbtyp brauchen, der stimmt, der
begründet ist und der morgen noch derselbe ist.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Color Analysis - Dressika (4,3 bei 5.800 Bewertungen, US) | Reine Farb-App mit 12 Typen, 120 Farben je Typ, viele Funktionen, sehr günstig (12 Monate 12,49 $) | Ergebnis wechselt („bräuchte ein gleichbleibendes Ergebnis, bevor es das Bezahlen wert wäre“); wirbt mit „bis zu 97 Prozent Genauigkeit“ |
| Style DNA (4,3 bei 7.600 Bewertungen, US) | Farbtyp plus Figur plus Stil, Kleiderschrank, prüft per Foto, ob ein Teil im Laden passt | Im Praxistest falscher Farbtyp; Bildzuschnitt „grenzwertig unbenutzbar“; Palette kostet extra neben dem Abo |
| Palette - AI Color Analysis (nicht geöffnet, vorläufig, wird nachrecherchiert) | Laut Titel 12 Typen, Farb-Quiz, virtueller Kleiderschrank | Nicht geprüft |

Der Praxistest (Kettlewell, nicht neutral, verkauft selbst Farbberatung): Über alle getesteten Werkzeuge wurde die
grobe Jahreszeit nur in etwa der Hälfte der Fälle getroffen. Am nützlichsten waren Werkzeuge, bei denen man Farben
direkt neben dem eigenen Gesicht vergleichen kann.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Lichtprüfung vor dem Selfie: Tageslicht am Fenster, kein Filter, kein Blitz, möglichst ohne Make-up | Karte vor der Kamera; Testfotos (Kunstlicht gelb, starker Filter, Gegenlicht) werden mit Tipp abgelehnt | teilweise (1): Licht-Check-Karte vor dem ersten Selfie und nach einem abgelehnten Foto, danach Kurzhinweise in der Kamera (28.12.2026); KI meldet schwieriges Licht, App lehnt mit Tipp ab und zählt es nicht. Test mit echten Fallen-Fotos steht aus |
| P2 | Ergebnis mit Begründung: Hautunterton, Kontrast, Haar- und Augenfarbe, je mit „weil …“ | Ergebnis zeigt die drei Merkmale einzeln, nicht nur den Typ-Namen | erfüllt (2): Unterton, Kontrast, Tiefe, Leuchtkraft als Skala, dazu Haut, Augen, Haar je mit Satz |
| P3 | Gleiches Foto ergibt gleichen Typ | Testfotos zweimal auswerten: gleicher Typ, gleiche Palette | erfüllt (2): Fingerabdruck des Fotos; dasselbe Foto zeigt das gespeicherte Ergebnis und zählt nicht doppelt |
| P4 | Palette zum Mitnehmen: gespeichert, ohne Netz aufrufbar, als Bild teilbar, frei auch ohne Abo | Flugmodus: Palette öffnet; Teilen-Knopf erzeugt ein Bild | erfüllt (2): Palette liegt fest in der App, ohne Netz, Farbpass als Bild teilbar, ohne Abo |
| P5 | Typ und Palette im ersten Ergebnis kostenlos | Rundgang ohne Kauf bis Typ und Palette | erfüllt (2): Typ und Palette im ersten Ergebnis, 3 Gratis-Auswertungen |
| P6 | Sauberer Bildzuschnitt: Gesicht, Haaransatz und Hals bleiben im Bild | Zuschnitt lässt sich prüfen und verschieben; nichts Wichtiges abgeschnitten | offen (0): Zuschnitt kommt aus dem Kern, ohne Prüfen und Verschieben; Wunsch in APP.md |
| P7 | Nur Farben, keine Bewertung des Aussehens; 16+; Gesicht nur für die Analyse | Texte ohne Urteil über die Person; Altersabfrage; Datenschutz-Satz (siehe Abschnitt 6) | erfüllt (2): nur Farben, keine Note, 16+, Datenschutz-Satz vor dem Selfie |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Der Typ wird festgeschrieben und sichtbar bestätigt: „Bestätigt: n Selfies“. Weitere Selfies bei anderem Licht erhöhen die Zahl; der Typ springt nicht mehr bei jedem Foto. Weicht ein neues Selfie ab, sagt die App das und fragt, statt still zu wechseln | Zweites und drittes Selfie: Zähler steigt, Typ bleibt; abweichendes Testfoto ergibt Rückfrage, keinen neuen Typ | erfüllt (2): Typ festgeschrieben, „Bestätigt: n Selfies“, abweichendes Selfie mit Rückfrage statt Wechsel |
| V2 | Haupttyp und Nachbartyp, jeder mit Sicherheitsstufe, wenn es knapp ist, mit dem Merkmal, das den Unterschied macht | Ergebnis zeigt „Haupttyp (sicher/mittel/unsicher)“ und „Nachbartyp“ mit einem Satz zum Unterschied | erfüllt (2): Haupt- und Nachbartyp je mit Sicherheitsstufe und Satz zum Unterschied |
| V3 | Tücher-Probe am eigenen Foto: Farbfelder aus festen Paletten liegen direkt neben dem eigenen Gesicht, Haupttyp gegen Nachbartyp, zum Durchwischen | Ansicht mit eigenem Foto und Farbfläche darunter; funktioniert ohne Netz und ohne neue KI-Anfrage | erfüllt (2): eigener Reiter, eigenes Foto, Meine / Nachbartyp / Meiden zum Durchtippen, ohne Netz |
| V4 | Farbabstand wird auf dem iPhone gemessen, nicht von der KI geraten: Wie weit eine Farbe von der eigenen Palette entfernt ist, rechnet das Gerät aus festen Tabellen | Gleiche Farbe ergibt immer denselben Abstand und dieselbe Stufe („nah / mittel / weit“); Paletten liegen als feste Tabelle in der App | erfüllt (2): Lab-Abstand auf dem Gerät, Stufe nah / mittel / weit, gekennzeichnet „vom iPhone gerechnet“ |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Wechselnde Ergebnisse je Foto ohne Erklärung | Siehe P3 und V1 | vermieden (2): siehe P3 und V1 |
| F2 | Genauigkeits-Versprechen („97 Prozent“) | Kein Prozentwert in App, Store-Text und Bildern | vermieden (2): keine Prozentwerte, KI-Anweisung verbietet sie |
| F3 | Typ hinter der Bezahlschranke nach langem Fragebogen | Siehe P5; Fragebogen höchstens wenige Fragen | vermieden (2): 6 kurze Fragen, Typ ohne Kauf |
| F4 | Palette oder Typ-Details als Extra-Kauf neben dem Abo | Nur Abo-Produkte, keine Einzelkäufe | vermieden (2): nur Monats- und Jahresabo |
| F5 | Überladene App zum Start (Frisuren-Anprobe, Kleiderschrank, Stilberater-Chat) | Menü hat nur: Typ, Palette, Tücher-Probe, Verlauf der Selfies, Profil | vermieden (2): Menü genau Typ, Palette, Tücher-Probe, Verlauf, Profil |
| F6 | Urteil über das Aussehen der Person | Kein Satz wie „steht dir nicht“ über das Gesicht; nur „diese Farbe liegt nah / weit von deiner Palette“ | vermieden (2): Texte sprechen nur über Farben und Abstand zur Palette |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** Typ und Palette (P5).
- **A7 Spanne und Sicherheitsstufe:** Haupttyp und Nachbartyp mit Stufe (V2); Farbabstand als Stufe, nicht als Kommazahl.
- **A8 Begründung:** je Merkmal (P2).
- **A9 Gleiches Foto, gleiches Ergebnis:** P3 und V1; das ist hier der Kern des Vorsprungs.
- **A10 Schlechte Fotos ablehnen:** P1; Absagen zählen nicht als Gratis-Auswertung.
- **A11 Korrigieren und neu auswerten:** Haarfarbe „gefärbt, Naturton ist …“, Augenfarbe, Bräune lassen sich berichtigen; danach neue Auswertung. Den festgeschriebenen Typ kann der Nutzer selbst lösen und neu bestimmen.
- **A12 Nicht mehr behaupten als das Foto hergibt:** Farbtypen sind eine Stil-Lehre, keine Wissenschaft; das steht einmal ehrlich in der App. Kein „sicher“ ohne Bestätigung durch mehrere Selfies.
- **A13 Gemessen und geschätzt trennen:** Typ „KI-Einschätzung“, Farbabstand „vom iPhone gerechnet“, Paletten mit Stand.
- **A14 Nächster Schritt:** z. B. „Mach morgen ein zweites Selfie am Fenster, dann ist dein Typ bestätigt“ oder „Probier diese drei Farben zuerst“.
- **A15 Verlauf und Erinnerung:** Liste der Selfies mit Licht-Angabe; Erinnerung an das Bestätigungs-Selfie. Kein künstlicher Dauer-Takt.
- **A16 Mehr als ChatGPT:** feste Paletten, Farbabstand und Tücher-Probe auf dem Gerät; Palette als Bild.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Selfie:** Satz nach Messlatte 2.2 („von uns nicht gespeichert, nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten“), ergänzt um das Mitsenden der Fragebogen-Antworten.
- **A18 Fragebogen kurz:** nur Fragen, die das Ergebnis ändern (gefärbtes Haar, Naturton, Bräune).
- **A20, B3.3:** keine Note für den Menschen, 16+.
- **B3.1 Aufnahme-Schablone mit Licht-Tipp:** Gesichtsrahmen und Lichtprüfung (P1, P6).
- **B3.2 Vergleich und Zeitstrahl:** passt hier nur sinngemäß (Selfies bestätigen den Typ, das Gesicht ändert sich nicht alle paar Wochen).
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5):** kein Wochen-Produkt, keine Paletten-Einzelkäufe.

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Selfie an den KI-Dienst (A21): seit Kern-Runde 1 vorhanden.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Altersabfrage, Hinweis-Bildschirm, Kamera-Ablauf (`ScanFlowView`), Menüleiste, Profil.
- Eigene Dateien der App: feste Paletten-Tabellen, Farbabstand, Tücher-Probe, Festschreiben des Typs.

## 8. Die fünf wichtigsten Dinge für diese App

1. Verlässlichkeit sichtbar machen: festgeschriebener Typ, „Bestätigt: n Selfies“, gleiches Foto gleicher Typ. Das ist die größte belegte Lücke.
2. Tücher-Probe am eigenen Foto mit festen Paletten und auf dem Gerät gemessenem Farbabstand.
3. Haupttyp und Nachbartyp mit Sicherheitsstufe und Begründung, statt eines scheinsicheren Namens.
4. Lichtprüfung und sauberer Zuschnitt vor der Auswertung; schlechte Selfies ablehnen.
5. Typ und Palette gratis, Palette immer frei mitnehmbar, keine Extra-Käufe, kein Prozent-Versprechen.

## 9. Widersprüche zum Steckbrief

- **„Kleidung im Laden fotografieren → passt zu mir?“ ist kein Vorsprung.** Style DNA prüft Teile per Foto, Dressika prüft Farben in Online-Läden. Abgestimmte Alternative: Vorsprung über Verlässlichkeit (V1, V2) und die Tücher-Probe (V3, V4). Die Laden-Prüfung kann später als Zugabe kommen, weil der Farbabstand auf dem Gerät dafür schon da ist; sie ist nicht Teil der ersten Fassung und kein Werbeargument. Zusätzlich gilt: Ladenlicht verfälscht Farben, das müsste die App dann ehrlich sagen.
- **„Make-up-/Haarfarben-Hinweise“:** Der Marktbericht warnt vor einer überladenen App zum Start. Vorschlag: nur als kurze Textliste aus der festen Palette, ohne Anprobe-Funktion.
- **Preis:** Dressika kostet 12,49 $ für 12 Monate. Über den Preis gewinnt Farbsaison nicht; der Jahrespreis sollte trotzdem nicht weit darüber liegen. Preisfrage für den Inhaber vormerken.

## 16. Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Grundlage: `docs/branche/funktionen/Farbsaison.md` (Store-Seiten und Bewertungen, keine App installiert). Hauptvorteil
(Nr. 29): **ein Farbtyp, der bleibt**, bestätigt durch mehrere Selfies und prüfbar an der eigenen Tücher-Probe.

**Vorlagen:** My Best Colors (Tücher-Probe als Filter, gratis), Palette Hunt (Begründung mit Unterton und Kontrast,
Kleidung gegen die Palette prüfen, Tageslicht), Show My Colors (Paletten-Ansicht, ruhige Aufmachung; Klage: nur eine
Palette sichtbar). Dressika als Maßstab für Umfang und Preis.

| Übernommen (eigene Umsetzung) | Vorlage | Stand |
| --- | --- | --- |
| Selfie ergibt einen von 12 Typen mit fester Palette | alle | gebaut |
| Typ und Palette gratis | My Best Colors, Show My Colors | gebaut |
| Tücher-Probe am eigenen Foto, Farben durchtippen | My Best Colors | gebaut (eigener Reiter, offline, mit Nachbartyp und Meide-Farben) |
| Begründung: Unterton, Kontrast, Tiefe, Leuchtkraft, Haut, Augen, Haar | Palette Hunt | gebaut |
| Kleidung gegen die Palette prüfen, auch Fotos aus Online-Shops | Palette Hunt | gebaut als „Farbe prüfen“: Foto wählen, Stelle antippen, Abstand wird gerechnet (keine KI) |
| Hinweis „bei Tageslicht“ | Palette Hunt | gebaut (Licht-Check, Hinweis bei „Farbe prüfen“) |
| Palette speichern, teilen, ohne Netz | Dressika, Show My Colors | gebaut (Farbpass als Bild) |
| Make-up-, Haar-, Schmuck-Hinweise | Dressika, Vivaldi | gebaut als feste Kurztexte je Jahreszeit |
| Drumherum: Verlauf, Erinnerung, Export | (keine Vorlage zeigt es) | gebaut: Verlauf mit Licht, Erinnerung an Bestätigungs-Selfie, Verlauf als Tabelle teilen |
| Farbe bildschirmfüllend zeigen | My Best Colors („take your colors shopping“) | gebaut |
| Haar- und Augenfarbe ändern | Klage über zu wenige Haarfarben (Dressika, ColorLover) | gebaut: berichtigen und neu auswerten |
| Frontkamera für das Selfie | alle | gebaut (Kern) |
| Zuschnitt prüfen | Klage bei Style DNA | fehlt (Kern-Wunsch) |
| Palette an Stilfaden übergeben | Style DNA, Dressika (Kleiderschrank) | geklärt: kommt mit dem Familien-Baustein (Champion Stilfaden) |

**Weggelassene Nachteile:** Bezahlschranke erst nach dem Selfie; wechselnde Typen; Prozent-Versprechen; Werbung und
erzwungene Bewertungen; Paletten als Einzelkauf neben dem Abo; Wochenabo; Anprobe im Bild; Netzwerk; Kleiderschrank
in dieser App; Foto lädt nicht und die Auswertung ist trotzdem weg (abgelehnte Fotos zählen nicht).

**Eigene Zusätze:** Typ festschreiben mit „Bestätigt: n Selfies“; gleiches Foto, gleiches Ergebnis; Nachbartyp mit
Sicherheitsstufe und Grund, beide Paletten nebeneinander; Farbabstand vom iPhone gerechnet und so gekennzeichnet;
Licht-Ablehnung statt Raten; ehrlicher Hinweis „Stil-Methode, keine Wissenschaft“.

**Grundabläufe gegen die Vorlagen (Nr. 30):** Foto (Frontkamera oder Mediathek) gleich; Ergebnis mit mehr Begründung;
bearbeiten (Haar/Augen berichtigen, Typ selbst wählen) mehr als die Vorlagen; speichern automatisch lokal; teilen als
Bild und als Tabelle. Offen: Zuschnitt (Kern).

**Familie:** Farbsaison gehört zur Familie mit Champion Stilfaden; die Übergabe der Palette an Stilfaden ist damit
geklärt und kommt mit dem Familien-Baustein. Bis dahin nur Soll, Rezept-Qualität und Fehler, keine großen Umbauten.

**Muster aus der Wiederwert-Prüfung:** Der Selfie-Knopf in der Mitte der Menüleiste ist der einzige Hauptknopf; Knöpfe
im Inhalt, die dasselbe tun, sind nur noch Zweitknöpfe. Beispiel-Einträge: Für die Tücher-Probe wird bewusst ein
gezeichnetes Porträt statt eines echten Gesichts genutzt (Gesichtsfotos fremder Menschen nur mit Rechten); ein
lizenziertes Beispiel-Selfie ist eine Frage an den Inhaber.

**Nr. 37 (unsicher bleibt unsicher):** Ergebnis, Typ-Seite, Farbpass und Export lesen denselben Zustand
(`ColorInsights.status` und `currentCertainty`). Fester Testfall: `testUnconfirmedNeverLooksCertain` (ein Selfie mit
KI-Sicherheit „hoch“ erscheint überall als „noch nicht bestätigt, Sicherheit mittel“).

**Direktvergleich mit ChatGPT (Nr. 24):** ruht nach Nr. 36 bis vor dem Einreichen; Plan im Freigabetest (Abschnitt 11): zehn Selfies durch
App und ChatGPT, Wiederholbarkeit und Begründung vergleichen.

## 15. Funktionsvergleich: übernommen

- Beide Paletten nebeneinander (Haupt- und Nachbartyp): gebaut, Reiter „Palette“.
- Erkannte Haar- und Augenfarbe anzeigen und ändern: angezeigt im Ergebnis, „Haar oder Augen stimmen nicht?“ berichtigt
  und wertet neu aus; auch im Profil.
- Palette an Stilfaden übergeben: zurückgestellt, bis die Zusammenlegung im Bereich Stil entschieden ist.
- Bezahlform: 7 Tage gratis, dann Abo, Preis etwa 10 % unter der Konkurrenz (Entscheidung des Inhabers); kein Einmalkauf.

## 11. Freigabetest (Messlatte 3.0)

- **Erkennbar:** Farbwirkung von Haut, Haar und Augen auf einem Foto bei Tageslicht; Kontrast zwischen ihnen; ob das
  Licht brauchbar ist (Farbstich, Gegenlicht, Lampe, Filter). Nicht erkennbar: der „wahre“ Unterton unabhängig vom
  Licht, gefärbtes gegenüber natürlichem Haar ohne Angabe, Make-up-Schichten.
- **Schluss:** Die App darf sagen „dieses Foto spricht am ehesten für Typ X, knapp dahinter Y, Sicherheit gering /
  mittel / hoch“ und „diese Farbe liegt nah / weit an deiner Palette“ (gerechnet). Nie: eine Aussage über Schönheit,
  Alter, Herkunft oder den Körper; nie „sicher“ nach einem einzigen Selfie; nie Prozentangaben.
- **Sperrfehler:** (1) Ein Typ bei schlechtem Licht statt Ablehnung. (2) Gleiches Foto ergibt anderen Typ.
  (3) Sicherheit „hoch“ nach nur einem Selfie. (4) Jede wertende Aussage über das Aussehen. (5) Typ springt ohne
  Rückfrage nach einem abweichenden Selfie.
- **Zielwert:** Auf 20 verdeckten Freigabe-Fotos mit von Fachleuten bestimmter Jahreszeit: Jahreszeit (4 Klassen) in
  mindestens 70 % der beurteilten Fälle richtig; Untertyp (12 Klassen) richtig oder als Nachbartyp genannt in
  mindestens 60 %. Fallen-Fotos (Lampenlicht, Filter, Gegenlicht) zu 100 % abgelehnt. „Nicht beurteilbar“ (Ablehnung
  wegen Licht) zählt als richtig, wenn das Licht tatsächlich schlecht ist. Zwei verschiedene Fotos derselben Person:
  gleiche Jahreszeit in mindestens 80 %.

## 12. Anspruch und stärkste Alternative

**Anspruch:** Wer seinen Farbtyp wissen will, bekommt in Farbsaison nach zwei Selfies an verschiedenen Tagen einen
Typ, der beim dritten Selfie nicht springt, und kann ihn ohne Netz mit der Tücher-Probe am eigenen Gesicht gegen den
Nachbartyp prüfen.

**Stärkste Alternativen:** ChatGPT mit Selfie (kostenlos, aber jedes Mal ein neues Urteil, keine feste Palette, keine
Tücher-Probe); Dressika (12,49 $ im Jahr, viele Farben, Ergebnis wechselt laut Bewertungen); echte Farbberatung mit
Tüchern (etwa 100 bis 250 €, verlässlicher, einmalig). Prüfbar durch: dreimal fotografieren, Sprünge zählen,
gegenüber ChatGPT mit denselben Fotos. Bis zum Vergleich am Gerät gilt der Vermerk „Vorsprung ungeprüft“.

## 13. Bedarfsblatt

- **Wer zahlt wofür:** Menschen ab 16, meist Frauen 20–45, vor Einkäufen oder nach einem Video über Farbtypen. Sie
  zahlen für einen Typ, dem sie trauen, nicht für viele Auswertungen.
- **Wie oft:** einmaliger Anlass (Typ finden), danach selten (Haarfarbe geändert, Zweifel). Kein wöchentlicher Bedarf.
- **Heutige Alternative und Preis:** ChatGPT gratis, Dressika 12,49 $/Jahr, Farbberatung 100–250 € einmalig.
- **Bezahlform (Vorgabe des Inhabers, 28.11.):** 7 Tage gratis, dann Abo; kein Wochenabo, kein Einmalkauf. Preis etwa
  10 % unter der Konkurrenz: Jahresabo 10,99 € (Dressika 12,49 $), Monatsabo 2,99 €.
- **Zurückstellen, wenn:** der Freigabetest den Zielwert der Jahreszeit (70 %) nicht erreicht, oder wenn im Vergleich
  ChatGPT mit denselben Fotos gleich stabil ist.

## 14. Tabellen und Quellen

| Tabelle | Quelle | Nutzungsrecht | Geltungsbereich | Stand | Ablauf |
| --- | --- | --- | --- | --- | --- |
| 12 Paletten mit je 12 Farben und 4 Meide-Farben (`ColorTypes.swift`) | eigene Zusammenstellung nach dem verbreiteten 12-Typen-System der Farbberatung, keine fremde Tabelle kopiert | eigene Arbeit | Stil-Empfehlung, keine Wissenschaft | 2026-11-28 | 2027-11-28 prüfen |
| Abstandsstufen nah / etwas weg / weit (unter 15 / unter 30 / darüber, CIE76 im Lab-Raum) | Lab-Formeln nach CIE; Stufen eigene Festlegung | frei | nur Bildschirmfarben, nicht Stoff im Licht | 2026-11-28 | mit dem Freigabetest prüfen |
| Make-up-, Haar- und Schmuck-Hinweise je Jahreszeit | eigene Kurztexte | eigene Arbeit | Stil-Empfehlung | 2026-11-28 | 2027-11-28 prüfen |

## 10. Punktzahl und Verlauf

Selbstbewertung nach Messlatte 1.2, streng: Was nur mit echten Testfotos oder Bildschirmfotos belegt werden kann,
zählt höchstens „teilweise“.

**Teil A (40):** A1 2 · A2 0 (Preis erst auf der Bezahlseite) · A3 2 · A4 2 · A5 2 · A6 2 (Kern) · A7 2 · A8 2 · A9 2 ·
A10 2 · A11 1 (Angaben im Profil änderbar, wirken aber erst beim nächsten Selfie) · A12 2 · A13 1 (KI-Einschätzung und
„vom iPhone gerechnet“ getrennt, Stand der Paletten nicht sichtbar) · A14 2 · A15 2 · A16 2 · A17 1 (neuer Satz nach 2.2 überall gleich, nennt das Mitsenden der Fragebogen-Antworten; kein Export des Verlaufs) · A21 ⛔ 2 (Zustimmungs-Seite aus dem Kern, Runde 1) · A18 2 · A19 ⛔ 1 (Bildschirmfotos und Prüfung stehen aus) ·
A20 ⛔ 1 (eigene Variante, Abgleich mit Schwester-Apps steht aus). Zusammen 35 von 42 = **33 von 40**.

**Teil B3 (20):** B3.1 2 · B3.2 1 (Verlauf mit Erinnerung, kein Vergleich nebeneinander) · B3.3 2 · B3.4 2 · B3.5 2.
Zusammen 9 von 10 = **18 von 20**.

**Eigenes Soll (40):** Pflicht 11 von 14, Vorsprung 8 von 8, Vermeiden 12 von 12. Zusammen 31 von 34 = **36 von 40**.

**Summe nach Fassung 1.2: 87. Nach Fassung 3.0: nicht bewertet, gibt nichts frei.** Nach Messlatte 2.2 zählt „steht im Code“ nicht: Belege kommen mit den Bildschirmfotos des nächsten CI-Laufs, die maßgebliche Zahl setzt die Gegenprüfung. Nicht einreichbar, solange A19 / A20 nicht mit Bildschirmfotos belegt sind und die unabhängige
Gegenprüfung fehlt.

Nächste Runde: Zuschnitt prüfen und verschieben (P6, Kern), Vorderkamera (Kern), Preis früher zeigen (A2), Verlauf
als Datei exportieren (A17), „Stand der Paletten“ sichtbar machen (A13), Test mit Fallen-Fotos (P1, A10).

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
| 1 | 2026-11-28 | 87 (nach 1.2, selbst); 67,0 nach 3.0 (Gegenprüfung auf 1f41d02) | Laden-Prüfung entfernt; Typ festschreiben mit Bestätigung, gleiches Foto gleiches Ergebnis, Nachbartyp mit Grund, Tücher-Probe als eigener Reiter mit Nachbartyp und Farbabstand, Licht-Ablehnung, Verlauf, kürzerer Fragebogen, kein Wochenabo |
| 2 | 2026-11-28 | noch nicht geprüft | Mängel der Gegenprüfung behoben: Profil-Fußnote nennt das Mitsenden der Angaben (A17); Sicherheit überall gleich („mittel“ im Beispiel, kein „sicher“ in Texten, Bezahlseite ohne „sicher bestätigt“); Bezahlseite nur mit dem, was Premium wirklich bringt (unbegrenzte Selfies); helleres Pflaume im dunklen Modus; Frontkamera; Beispiel-Foto für die Tücher-Probe mit Tuch. Offen: „3 Tage“ auf dem Bezahlseiten-Foto kommt aus der StoreKit-Testdatei des Kerns, „Bester Preis“ abgeschnitten (Kern), P6 Zuschnitt (Kern), Zielwert 70 % (Freigabetest) |
