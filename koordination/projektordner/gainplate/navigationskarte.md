# GainPlate: Navigationskarte (Fassung 4.1, 30.11.2026)

**Fassung 4.1 ist die letzte Papierrunde; danach wird gebaut.** Sie ersetzt Fassung 4 (Kopie:
`navigationskarte-fassung4.md`) und arbeitet das zweite Gegenlesen ein (`navigationskarte-urteil-openai-2.md`).
Fassung 4 ersetzte Fassung 3 (Kopie: `navigationskarte-fassung3.md`). Grundlagen: Fassung 3, das Gegenlesen von Fassung 3 durch das
zweite Modell (`navigationskarte-urteil-openai.md`, „Astra"), die zehn Vorgaben der Prüfer vom 30.11.2026, das
Kaskaden-Prinzip (Messlatte Nr. 41, Leitfaden 3a), die Liste aller 211 MacroFactor-Funktionen, die Pflichtpunkte G-24 bis
G-45, `streich-kandidaten.md` (noch nicht entschieden) und der Vorschlag zum Bezahlmodell (noch nicht entschieden).
Der Code-Stand je Zeile ist aus Fassung 3 übernommen (Zweig `claude/project-thread-rszyxa`, Stand `547d6346`); wo
Fassung 4 das Soll ändert, steht der Unterschied im Hinweis. „Gebaut" heißt weiterhin: im Code mit Test oder
Bildschirmfoto belegt, die Prüfung am iPhone steht aus (G-35). Reine Dokumentation, kein Code.

**Was gilt, wenn zwei Teile sich widersprechen:** Teil C (Routenvertrag) gilt. Teil B (Baum), die Einstellungssuche und
die App-Karte im Hilfe-Center werden aus C abgeleitet und dürfen nichts enthalten, was in C fehlt.

**Was sich in Fassung 4.1 gegenüber Fassung 4 ändert**

| Thema | Fassung 4 | Fassung 4.1 |
|---|---|---|
| Schutz | Vorrang als Rangfolge; Heute im Schutzfall „Hilfe oder geplante Mahlzeit"; Standards teils „Vorschlag" | **Ein Vorrangvertrag** (V3): Einschränkungen aller aktiven Zustände gelten zusammen; im Schutzfall zeigt Heute die Hilfe, eine fällige Mahlzeit bleibt im Tagebuch. Schutz sperrt auch **Auslösen** (Ziel übernehmen, Bilanz wieder einschalten u. a.). Weitere Ausgaben in der Matrix. **Verbindliche Standards**: Erinnerungen aus, Abzeichen im Schutzfall überall aus, Wasser- und Schrittziel aus |
| Offene Funktionen | teils als Zeile oder Schalter sichtbar (Profilname, Serien, Schritte verrechnen) | **Keine sichtbare Zeile, kein Schalter, kein Suchtreffer** bis zur Entscheidung (A 3). Seit 30.11.2026 entschieden und sichtbar: Profilname (34, `AD-NAME`), Schritte in der Verbrauchsrechnung (121, Schalter ab Werk aus), Ziel vorausdenken (122) |
| Datenwirkung | „Für: …" mit `TB-EIN` verknüpft; Planungsmodus nicht durchgereicht | „Für: …" ändert **nur den Entwurf**; Modus „für Planung auswählen" bis zur Portion, bucht dort nie; Planpositions-ID durch `EI` hindurch; Rückgängig für ganzen Teller und erledigte Planposition; Konfliktfälle in V2 |
| Rückwege | `TB-EIN` „Zum Tag / zurück"; Wiegung außerhalb der Prüfwoche ohne Nachweis | `TB-EIN` schließt nach dem Speichern **automatisch** zum Tag; Wiegung außerhalb zeigt in `FS-ABG-GR` „nicht berücksichtigt, weil …" |
| Mittelknopf | heute; Mediathek setzt Tag aus Aufnahmezeit | heute ist Vorbelegung; Aufnahmezeit darf einen anderen Tag **anbieten**, nie still setzen |
| Zeilenarten | Funktion, Sammelanforderung, Prüfung gemischt | Drei Zeilenarten; 18, 28, 76, 145, 147 berichtigt; 131 „teilweise"; 184 in F richtig benannt; Suche nur auf vorhandene Bedienelemente |
| Umbau-Liste | F1–F4 „in Arbeit" | **Konkrete Bau-Reihenfolge**: zuerst Nachbesserungen an F1–F4 (gebaut), dann F5 … |

**Was sich gegenüber Fassung 3 ändert (Kurzfassung)**

| Thema | Fassung 3 | Fassung 4 |
|---|---|---|
| Bauanweisung | Pfadprosa je Zeile | **Routenvertrag**: je Funktions-ID ein Editor, benannte Verknüpfungen, Eingabekontext, Ausgang, Rücksprung (C) |
| Schutz | Hilfekarte auf Plan, „Bilanz aus" auf Heute, Zahlenarm erst in F9 | **Schutzmatrix** über alle Ausgaben inkl. Suche, Direktlink, Widget, Siri, Uhr; zahlenarm sofort (V3, F5) |
| Buchen | Regeln je Quelle verstreut | **Ein Buchungsvertrag** für Foto, Scanner, Suche, Favorit, Idee, Teller; Zieltag und Platz am Ergebnis sichtbar (V1) |
| Tag | „Mehr zum Tag (7)" mischt Bearbeiten, Planen, Status | **Planposition, gegessen, Erfassungsstand, Tagessumme** getrennt; Restaurant ohne Kalorien planbar; am Tag „Gegessen eintragen" oder „Entfällt" (V2) |
| Heute | sieben Teile unter dem Kern | **Fester Kern plus genau ein situativer Schritt**, alles andere zuschaltbar, nichts entfernt |
| Fortschritt | acht gleich gebaute Bereiche mit Zählern | **Gewicht, Wochen-Abgleich, Essverlauf direkt**; Rest gruppiert; eine Bilanz, eine Nährstoffübersicht, ein Gewichtseditor; „Grundlage ansehen" je Wiegung |
| Eigene Speisen | Pflege nur in Eintragen › Bibliothek | **Pflege unter Plan**, Auswahl über Eintragen, dieselben Objekte und Editoren |
| Erster Start | nur Fragebogen | **„Vorhandene Sicherung einlesen"** schon im ersten Start |
| Beschriftung | Zähler „(7)", „(48)" | **Inhalt nennen statt zählen** (Messlatte 41c) |
| Voreinstellungen | teils offen | **Aus**: Wasser- und Schrittziel, Körperfotos, Zyklus, Bilanzmodul, Serien; „Fastentag" nur rückblickend als „nichts gegessen". **Abzeichen bleiben an.** |
| Bezahlung | „7 Tage gratis", „Gratis-Fotos" | nichts setzt ein bestimmtes Modell voraus (Vorschlag: freier Kern, 14 Tage Test; nicht entschieden) |
| Kamera | F11 zusätzlicher Kameraweg (freiwillig) | **F11 gestrichen** |

---

## A. Grundsätze, Begriffe und Menüleiste

**Grundsätze**

1. **Drei Ebenen wie auf dem iPhone (Kaskaden-Prinzip).** Ebene 1: wenige Dinge für jeden Tag, sofort sichtbar.
   Ebene 2: benannte Seiten, jede mit Zweck-Zeile („wozu"). Ebene 3: Feineinstellungen und seltene Werkzeuge, erreichbar
   über eine Ebene-2-Seite oder über die Suche in „App und Daten". Sonderorte: **S** = erster Start, **A** = außerhalb
   der App (Widget, Uhr, Siri, App-Symbol, Mitteilung, Direktlink). Deren Einstellungen liegen an einem Platz in der App.
2. **Jede Funktion hat genau einen Stammplatz (Editor).** Andere Stellen sind benannte Verknüpfungen auf denselben
   Editor oder reine Anzeigen. Das steht je Funktions-ID in C.
3. **Nichts wird bewusst gestrichen.** Was nicht gebaut wird, steht als „vorgemerkt später" oder „Entscheidung offen"
   in C, ohne sichtbaren Platzhalter in der App. Aufwand bestimmt die Reihenfolge, nicht den Umfang.
   (Seit der Entscheidung vom 30.11.2026 sind die Streich-Kandidaten entschieden; 121 und 122 sind sichtbare Schalter,
   153 bleibt ohne Anzeige, siehe C.)
   **Offene Funktionen bekommen bis zur Entscheidung keine sichtbare Zeile, keinen Schalter und keinen Suchtreffer**,
   auch wenn Code dafür existiert: Serien (153), Schritte in der Verbrauchsrechnung (121), Ziel vorausdenken (122),
   Profilname (34), Untergrenze (12), Ernährungsform-Vorlagen (11), Spiel (155), Vorher-nachher als Bild zum Teilen
   (164), Trainingserfahrung (7), Speisekarte (48), Mehrere Packungen (49), Gericht aus Foto oder Text (80), echter
   Rezeptlink-Import (79), Melden an Open Food Facts (74, 75), Gemeinschaft und Newsletter (200, 201), wählbares
   Verfahren (119, 125), Körperfett aus Bildern (4). Was heute schon im Gebrauch ist und offen bleibt, bleibt **so wie
   gebaut**, ohne Erweiterung: Heute-Teile ordnen (23, 25), Alkohol (33, Schalter nur in `AD-EIN`), Kalorien ohne
   Makros (52), Halten und Pause (136), Zyklus (166, Werkseinstellung aus), Austausch über Apple Health (173).
   Ein Eintrag in C0 bedeutet nicht von selbst Sichtbarkeit in Baum, Suche oder App-Karte.
4. **Voreinstellungen tragen.** Wer nie Ebene 3 öffnet, hat eine vollständige, sichere App (Voreinstellungen: V4).
5. **Jede Seite hat eine Hauptaktion und einen benannten nächsten Schritt je Zustand** (C0). Leere Zustände bekommen die
   passende Handlung, nicht alle die Kamera.
6. **Auf „Heute" genau ein farbiger Foto-Zugang:** der Mittelknopf der Menüleiste. Alles andere ist neutral.
7. **Schutz wirkt vor dem Anzeigen und vor dem Auslösen**, auf allen Ausgaben (V3). Schutz schlägt Personalisierung,
   Suche, zugeschaltete Teile und frühere Einstellungen.
8. **Inhalt nennen statt zählen (Messlatte 41c).** Beschriftungen sagen, was drin ist („Zielberechnung anpassen ·
   Wochenverteilung, Abgleich, Verbrauch"), nicht wie viel. Zahlen nur, wo sie eine Frage beantworten („4 Wiegungen im
   Zeitraum", „3 passende Rezepte nach deinen Filtern").
9. **Datenwege (Wortlaut für das Datenblatt, ersetzt den Pauschalsatz aus Fassung 3):** Dein Tagebuch, deine Ziele,
   Wiegungen und eigenen Gerichte werden auf diesem iPhone geführt. Es gibt vier Wege nach außen, jeder nur auf deine
   Handlung: (a) **Tellerfoto oder Beschreibung zur Auswertung**, erst nach deiner Zustimmung, die vor dem ersten
   Senden gefragt wird, egal ob du mit Foto oder mit Beschreiben beginnst; (b) **Produktsuche und Strichcode**: der
   Suchbegriff bzw. Code geht an die Produktdatenbank (Open Food Facts), nicht dein Tagebuch; (c) **Apple Health**,
   nur die Datenarten, die du erlaubst; (d) **Teilen, Export, Sicherung, Melden**: nur, wenn du es auslöst, mit
   Vorschau. Kein Konto; Kauf über Apple.
10. **Nicht in der App, aber nicht vergessen:** Trainings-App-Funktionen Nr. 203–211 („vorgemerkt, später", kein
    Menüpunkt, auch kein grauer); Liga, Freunde, Challenges, Einladungsprämie (O-1 bis O-4, offen beim Inhaber).
11. **Bezahlmodell offen:** Die Karte setzt kein Modell voraus (keine festen „3 Fotos", keine „7 Tage"). Es gibt einen
    Ort „Abo" und eine Regel für ein erreichtes Foto-Kontingent (V1, Zustand K). Der Vorschlag (freier Kern, 14 Tage Test)
    ist nicht entschieden.

**Begriffe (gelten in der ganzen Karte)**

| Begriff | Bedeutung |
|---|---|
| **Ebene** | Nur Sichtbarkeit und Tiefe: 1 = auf der Reiterseite sofort sichtbar; 2 = eine Seite, ein Tipp von Ebene 1; 3 = Seite oder Abschnitt hinter einer Ebene-2-Seite. Nicht: Art der Funktion. |
| **Seite** | Ein eigener Bildschirm mit Titel und Zweck-Zeile. Hat eine ID in C0 (z. B. `PL-TZ`). |
| **Blatt** | Seite, die von unten aufgeht (Eintragen, Portion, Wiegung). |
| **Abschnitt** | Teil einer Seite mit Überschrift; Sprungziel `#Name` (z. B. `PL-ZB#Verbrauch`). |
| **Gruppenüberschrift** | Nicht tippbare Überschrift über mehreren Zeilen (z. B. „Mein Essen", „Deine Daten"). **Steht nie in einem Pfad.** |
| **Aktion** | Taste mit Wortlaut in Anführungszeichen („Ins Tagebuch eintragen"). |
| **Editor (Stammplatz)** | Die eine Seite, in der eine Funktion ausgeführt oder geändert wird. |
| **Verknüpfung** | Benannte Taste an anderer Stelle, die **denselben Editor** öffnet, mit Kontext. Kein zweiter Editor. |
| **Anzeige** | Nur lesen (z. B. Tageskarte zeigt Werte aus dem Tagebuch). Kein Stammplatz. |
| **Kontext** | Was der Editor beim Öffnen schon weiß: Tag, Platz (Mahlzeitenplatz), Uhrzeit, Zeitraum, Objekt (Eintrag, Nährstoff, Wiegung, Gericht). |
| **Ausgang** | Was nach der Hauptaktion passiert ist (gebucht, gespeichert, geplant). |
| **Rücksprung** | Wohin „Fertig" bzw. Zurück führt. Standard: zur Seite, von der aus geöffnet wurde, im selben Zustand (Tag, Scrollstelle). |
| **Regel (R)** | Gilt über viele Seiten, hat keinen eigenen Editor; geprüft durch Abnahme (C4, E). |
| **Externer Auslöser (A)** | Widget, Uhr, Siri, App-Symbol, Mitteilung, Direktlink. Öffnet einen Editor aus C0 mit Kontext und Schutzprüfung (C4). |
| **Zeilenart** | In C gibt es drei Arten. **Funktion**: genau ein Editor aus C0. **Sammelanforderung** (Editor-Spalte beginnt mit „Sammel:"): fasst Funktionen zusammen, hat keinen eigenen Editor und verweist auf die Zeilen, die sie erfüllen. **Prüfung** (Editor-Spalte „Prüfung" oder „Regel"): Abnahme, Betrieb oder Regel, kein Bildschirm. Nur Funktionen werden zu Suchtreffern. |
| **Pfad** | Nur tippbare Schritte: `Reiter › Seite › Seite #Abschnitt`. „App und Daten" ist kurz für `Plan › App und Daten`. |

**Menüleiste (Reiter)** – kommt aus dem Kern, GainPlate ändert nur Namen und Inhalt.

| Reiter | Frage der Person | Zweck-Zeile |
|---|---|---|
| **Heute** | „Wie steht mein Tag?" | Dein Tag auf einen Blick und der nächste Schritt. |
| **Tagebuch** | „Was habe ich gegessen, und stimmt es?" | Alles, was du eingetragen hast, Tag für Tag. Hier berichtigst du. |
| **Foto** (Mitte, farbig) | „Ich will etwas eintragen." | Teller fotografieren, Menge bestätigen, eintragen. |
| **Fortschritt** | „Wirkt es?" | Ob dein Gewicht sich bewegt, und worauf das beruht. |
| **Plan** | „Wohin will ich, und was esse ich dafür?" | Dein Ziel, dein Essen für die Woche und deine eigenen Gerichte. |

Roter Faden: **Eintragen (Foto) → sehen, wo der Tag steht (Heute) → prüfen und berichtigen (Tagebuch) → sehen, ob es
wirkt (Fortschritt) → Ziel oder Essen anpassen (Plan) → zurück zu Heute.**

---

## B. Baum: Ebene 1 / 2 / 3 je Reiter (abgeleitet aus C)

Schreibweise: **Zweck** = Zweck-Zeile. **Haupt** = Hauptaktion. **Weiter** = benannter nächster Schritt, je Zustand.
IDs in Klammern verweisen auf C0. Gruppenüberschriften sind *kursiv* und nicht tippbar.

### B1. Heute (`H`)

**Fester Kern, ohne Scrollen, nicht abschaltbar:**
- **Tageskarte** (Anzeige): gegessen (kcal und Eiweiß), „noch etwa …" als Spanne, Trainingstag-Vermerk. Zahlenarm und
  Schutzfall nach V3.
- **Eintrag-Zeile**, neutral: „Suchen" · „Strichcode" · „Anders eintragen" → Blatt Eintragen (`EI`) mit Kontext
  *heute, Platz nach Uhrzeit* (V1). Braucht keine Kamera-Erlaubnis.
- **Letzter Eintrag**: eine Zeile „Mittag · Nudeln mit Hähnchen · Im Tagebuch prüfen" → `TB-EIN` dieses Eintrags.
- **Genau ein situativer Schritt** (eine Zeile, neutral). Welcher, entscheidet diese feste Vorrangliste; der erste
  zutreffende wird gezeigt, nie zwei:
  1. Schutzfall: „Hilfe und Unterstützung" → `AD-ES`. **Im Schutzfall ist das immer der Schritt**; eine fällige
     geplante Mahlzeit bleibt mit „Gegessen eintragen" / „Entfällt" im Tagebuch (Vorrangvertrag V3).
  2. Heute geplante Mahlzeit fällig: „Abend geplant: Restaurant · Gegessen eintragen" → `EI` (Tag, Platz, Planposition), daneben „Entfällt".
  3. Morgens, einmal je Tag, wenn gestern „nicht erfasst" oder „teilweise": „War gestern vollständig eingetragen?" mit „Ja" · „Nachtragen" (→ `TB` gestern) · „Unvollständig lassen". Schreibt nur den Erfassungsstand (V2), verschiebt nichts.
  4. Wiegetag und Wiegeerinnerung eingeschaltet (nicht im Schutzfall): „Heute wiegen" → `FS-WIEG` (heute).
  5. Noch nichts eingetragen: „Erste Mahlzeit eintragen" → `EI`.
  6. Ideen eingeschaltet **und Ideenkarte nicht zugeschaltet**: eine Idee aus „Dein Tag" mit „Heute nichts
     vorschlagen" gleich gewichtet (E-07). Ist die Ideenkarte zugeschaltet, entfällt dieser Schritt (nie zweimal Ideen).
  7. Sonst: nichts (keine Füllzeile).
- **Neutrale Verknüpfung „Diese Woche"** → `FS-ESS` mit Zeitraum *diese Woche*.
- Farbiger Foto-Zugang: nur der Mittelknopf.

**Zuschaltbare Teile unter dem Kern** (Werkseinstellung aus, nichts entfernt; Editor `AD-UEB#Heute`, unten auf Heute
die Verknüpfung „Heute anpassen"): Oft gegessen (Leiste, öffnet die Portion) · Dein Tag (Ideenkarte, bis zu zwei Ideen) ·
Mahlzeiten heute (Liste) · Wasser mit einem Tipp (nur wenn Wasser eingeschaltet) · Essenswoche als Kachel.
Reihenfolge der zugeschalteten Teile frei; der Kern bleibt oben und gleich.

- **Haupt:** Foto (Mittelknopf) → nach dem Eintragen zurück auf Heute mit Leiste „Eingetragen in Mittag · Rückgängig".
  **Weiter:** der situative Schritt; ohne ihn „Im Tagebuch prüfen" am letzten Eintrag.

### B2. Tagebuch (`TB`)

**Ebene 1** (Kontext: gewählter Tag): Tagesleiste Mo … So mit Kalender-Symbol; kompakte Tagessumme (kcal und Eiweiß
mit Spanne; Fett, Kohlenhydrate und Herkunft auf Tippen); Mahlzeitenplätze mit Einträgen und „+" je Platz (lange
Plätze zeigen drei Einträge und „weitere anzeigen", damit Mittag sichtbar bleibt); Planpositionen als eigene Zeile
„Geplant: …" mit „Gegessen eintragen" · „Entfällt" (ab dem geplanten Tag); Erfassungsstand des Tages als Wort; Tagesnotiz
als Zeile, wenn vorhanden. Wischen wechselt den Tag.
- **Haupt:** „+" am Platz → Eintragen mit Tag und Platz (vergangener oder heutiger Tag) bzw. „Mahlzeit einplanen"
  (künftiger Tag). **Weiter:** nach dem Buchen der neue Eintrag am selben Platz hervorgehoben (prüfen).
  Am vergangenen Tag mit Lücke: „Nachtragen" und „Unvollständig lassen", gleich gewichtet.
- Menü „…" oben: „Tag bearbeiten" · „Erfassungsstand" · „Tagessumme eintragen" · „Alle Nährwerte des Tages" · „Darstellung".

**Ebene 2**
- **Eintrag** (`TB-EIN`) – *Fehler in Sekunden beheben, ohne neu anzufangen.* Haupt „Menge berichtigen". Weiter „Zum Tag".
- **Kalender** (`TB-KAL`) – *Jeder Tag auf einen Blick, auch als Liste.* Umschalter „Kalender / Tagesliste".
- **Tag bearbeiten** (`TB-TAG`) – *Auswählen, kopieren, einfügen, Notiz, als eigenes Gericht sichern.*
- **Erfassungsstand** (`TB-STAND`) – *Ist dieser Tag vollständig eingetragen?*
- **Tagessumme eintragen** (`TB-SUM`) – *Nur die Summe eines Tages kennen.*
- **Darstellung** (`TB-DAR`) – *So, wie du deinen Tag lieber liest.* Liste oder Zeitleiste, Stunden, Uhrzeit,
  Händigkeit, Wochenleiste, Kacheln, Restzahlen und Überschreitungen, Mahlzeitenplätze.
- „Alle Nährwerte des Tages" ist eine Verknüpfung auf `FS-NAE` mit Datum.

### B3. Foto (`FO-KAM`, `FO-ERG`) und Eintragen (`EI`)

**Ebene 1: Kamera** (`FO-KAM`, Kern) „Teller aufnehmen" → Auswertung → **Ergebnis** (`FO-ERG`) als Teller-Etikett:
Foto, gezählter Wert, Spanne, Sicherheitsstufe, Grund, höchstens eine Rückfrage, „Wie viel hast du gegessen? Alles /
Etwa die Hälfte / Teile ändern", **Kopfzeile „Für: Heute · Mittag ▾"** (änderbar, nie Zukunft). Heute ist die
Vorbelegung, auch wenn das Tagebuch gerade einen anderen Tag zeigt. Liegt die Aufnahmezeit an einem anderen Tag
(Mediathek), bietet der Kopf an: „Aufgenommen am Mo 28.11. · Für diesen Tag eintragen?" – nie still gesetzt.
- **Haupt:** „Ins Tagebuch eintragen" (bucht genau einmal) → zurück zum Reiter, von dem die Kamera geöffnet wurde, mit
  Leiste „Eingetragen in Mittag · Rückgängig · Ansehen". **Weiter:** „Heute ansehen".
- Neben der Hauptaktion nur: „Zum Teller" (sammelt, bucht nicht) und „Etwas stimmt nicht?". „Teller aufwerten" und
  „Teilen" im Menü „…", nicht als gleichrangige Leiste.
- Eigene Zustände ohne erfundene Zahl: Kamera abgelehnt, Zustimmung abgelehnt, keine Auswertung möglich, kein Netz,
  Foto-Kontingent erreicht (V1).

**Ebene 2: Eintragen** (Blatt `EI`) – *Wenn ein Foto nicht passt: suchen, scannen, beschreiben, eine Zahl tippen oder
aus deinen eigenen wählen.* Kopf „Für: Mi 30.11. · Mittag ▾". Reiter **Suchen** (Zuletzt, Passt zu dieser Uhrzeit,
Favoriten-Leiste, eigene Treffer oben, Datenbank) · **Strichcode** · **Beschreiben** · **Schnellwert** · **Meine**
(Favoriten, eigene Lebensmittel, eigene Gerichte; zum Auswählen). Unten die Leiste **Teller**.
- **Haupt:** „Ins Tagebuch eintragen" (in der Portion, `EI-POR`). **Weiter:** „Zum Tag" (Tagebuch, Tag und Platz).
- **Ebene 3 in Eintragen:** Portion (`EI-POR`), Produkt und Wertequelle (`EI-PROD`), Etikett lesen (`EI-ETI`).
  Bearbeiten eines eigenen Objekts öffnet den Editor aus Plan (`PL-LM`, `PL-GER`) als Blatt und kehrt zurück.
  „Einstellungen" → `AD-EIN`.

### B4. Fortschritt (`FS`)

**Ebene 1:** Gewichtstrend mit Zeitraum, Veränderung je Woche und Grundlage („aus 9 Wiegungen in 3 Wochen"); ohne
genug Wiegungen „Noch kein belastbarer Trend", keine Ersatzzahl. Darunter der Stand des Wochen-Abgleichs mit Datum
**oder** Grund, warum noch nicht. Darunter drei direkte Einstiege:
- **Gewicht** (`FS-GEW`) – *Wie sich dein Gewicht entwickelt, ohne Tagesschwankungen.*
- **Wochen-Abgleich** (`FS-ABG`) – *Prüft einmal pro Woche mit der Waage, ob dein Ziel passt, und zeigt, worauf.*
- **Essverlauf** (`FS-ESS`) – *Was du über Tage und Wochen gegessen hast, gegen dein Essensziel.*

*Weitere Auswertungen* (ruhige Liste, ohne Zähler, Inhalt genannt):
- **Nährstoffe** (`FS-NAE`) – die eine Nährstoffübersicht (Tag, Woche, Monat).
- **Körper** (`FS-KOE`) – Körperfett gemessen, Maße; Körperfotos und Zyklus nur, wenn eingeschaltet.
- **Verbrauch und Bilanz** (`FS-VB`) – geschätzter Verbrauch; Bilanz nur, wenn eingeschaltet (Werkseinstellung aus; im Schutzfall nicht einschaltbar).
- **Alltag** (`FS-ALL`) – Schritte und Wasser.
- **Zeiträume und Berichte** (`FS-BER`) – Wochen, Monate, Jahresrückblick, Bericht fürs Arztgespräch.
- **Abzeichen** (`FS-ABZ`) – Abzeichen (an; im Schutzfall ausgeblendet). Serien sind offen und erscheinen nicht.

- **Haupt:** „Gewicht eintragen" → `FS-WIEG` (heute). **Weiter:** nach dem Speichern immer „Im Wochen-Abgleich
  ansehen" → `FS-ABG-GR` mit der Wiegung markiert: im Prüfzeitraum mit „berücksichtigt" bzw. Grund; außerhalb mit
  „nicht berücksichtigt, weil außerhalb des Prüfzeitraums (… bis …)" bzw. „zählt in der Prüfung am …".
- Jede Seite ist so gebaut, wie ihr Inhalt es braucht (Abgleich: Entscheidung und Grundlage; Körper: Messungen und
  Fotopaar; Abzeichen: Sammlung). Es gibt keine Pflicht-Vorlage „Hauptzahl und Diagramm" für alle.
- Einstellungen je Seite unten („Einstellungen" → Abschnitt derselben Seite). Wochen-Abgleich › „Einstellungen" ist
  nur eine Verknüpfung auf `PL-ZB#Abgleich`.

### B5. Plan (`PL`)

**Ebene 1:** Kopf „Mein Ziel" (Zielgewicht, Tempo, Zustand: zunehmen / halten / Pause / gesperrt; voraussichtliches
Datum nur bei belastbarer Grundlage, nie bei Halten und nie im Schutzfall); „Heute essen": heutige oder nächste
geplante Mahlzeit bzw. Vorschlag aus dem Wochenplan; oben rechts beschriftet **„App und Daten"**. Im Schutzfall steht
die Hilfe als erste Karte.
- **Haupt je Zustand:** zunehmen → „Ziel ändern" (→ `PL-ZIEL`, Ausgang: „So sehen deine Tagesziele jetzt aus");
  halten → „Ziel ändern" ohne Zieldatum; Pause → „Pause beenden"; gesperrt → „Sperre ansehen"; Schutzfall →
  „Hilfe und Unterstützung". **Weiter:** „Wochenplan".
- **Sperre und Pause wirken in jedem Editor, nicht nur im Kopf:** gesperrt → `PL-ZIEL`, `PL-TZ`, `PL-ZB` nur lesen,
  mit Grund und „Sperre ansehen"; `FS-ABG` „Übernehmen" nicht möglich (Vorschlag wird nur gezeigt). Pause → `FS-ABG`
  macht keinen Vorschlag; `PL-ZIEL` fragt zuerst „Pause beenden?".

*Mein Ziel* – Wohin du willst, wie schnell und mit welchen Tageszielen.
- **Ziel und Tempo** (`PL-ZIEL`) · **Tagesziele** (`PL-TZ`, mit „Weitere Nährstoffziele" und „Wer die Zahlen festlegt") ·
  **Trainingstage** (`PL-TRAIN`) · **Halten, Pause und Sperre** (`PL-ZUST`) · **Zielverlauf** (`PL-ZV`, Filter
  Tagesziel / Nährstoff) · **Zielberechnung anpassen · Wochenverteilung, Abgleich, Verbrauch** (`PL-ZB`).

*Mein Essen* – Was du diese Woche isst und was du selbst angelegt hast.
- **Wochenplan** (`PL-WO`) · **Rezepte · nach Zeit, Budget, Zutaten** (`PL-REZ`) · **Einkaufsliste** (`PL-EINK`) ·
  **Feste Mahlzeiten · einmal oder jede Woche** (`PL-FEST`) · **Eigene Lebensmittel und Gerichte** (`PL-EIG`) ·
  **Das esse ich nicht** (`PL-NICHT`) · **Ideen und Plan-Vorlieben** (`PL-VORL`).

**App und Daten** (`AD`, Ebene 2, oben Suche „Einstellungen und Funktionen durchsuchen") – *Hilfe, Abo, Verbindungen,
Darstellung und deine Daten.* Gruppen (nicht tippbar), jede Zeile öffnet eine Ebene-3-Seite:
1. *Hilfe* (zuoberst): Hilfe-Center (`AD-HILFE`) · Unterstützung bei Essstörung (`AD-ES`) · Wunsch oder Fehler melden (`AD-MELD`) · Quellen und Methoden (`AD-QUEL`).
2. *Abo*: Abo (`AD-ABO`; Kauf, Test, Verwalten, Käufe wiederherstellen mit Hinweis „stellt keine Mahlzeiten wieder her").
3. *Erinnerungen*: Erinnerungen und Mitteilungen (`AD-ERI`).
4. *Verbindungen*: Apple Health (`AD-HEALTH`) · Apple Watch (`AD-WATCH`) · Widgets (`AD-WIDG`) · Siri und Kurzbefehle (`AD-SIRI`).
5. *Darstellung*: Heute und Fortschritt anpassen (`AD-UEB`) · Tagebuch-Darstellung (Verknüpfung auf `TB-DAR`) · Eintrag-Zeile (`AD-LEISTE`) · Zahlenarme Ansicht (`AD-ZAHL`) · Vibration (Schalter in der Zeile) · Einheiten, Sprache, Land (`AD-EINH`). (Profilname ist offen und erscheint nicht.)
6. *Eintragen*: Eintrage-Einstellungen (`AD-EIN`).
7. *Deine Daten*: Was dein iPhone verlässt (`AD-DATEN`) · Sicherung (`AD-SICH`) · Export (`AD-EXP`) · Bericht fürs Arztgespräch (Verknüpfung auf `FS-BER#Arzt`) · Alle Daten löschen (`AD-DEL`).
- **Haupt:** Suche. **Weiter:** „Hilfe-Center". Kern-Einstellungen bieten Abo und Löschen nicht ein zweites Mal an.

---
## C. Routenvertrag (gilt vor B)

Der Routenvertrag ist die eine Tabelle, aus der alles andere folgt. Er besteht aus dem **Bildschirm-Register C0**
(jede Seite einmal, mit Standard-Kontext, Hauptaktion, Ausgang und Rücksprung) und den **Funktionszeilen C1–C3** (jede
Funktions-ID genau einmal, mit genau einem Editor aus C0). Regeln und externe Auslöser stehen getrennt in C4.

**Abgeleitet wird:** der Baum B (Seiten aus C0, Verknüpfungen aus C1–C3), die **Einstellungs- und Funktionssuche**
(jede Zeile mit Stand gebaut oder teilweise und Editor auf Ebene 2 oder 3 wird ein Treffer: Funktionsname, Pfad aus C0,
Sprung zum Anker, Suchwörter; vor dem Anzeigen Schutz- und Verfügbarkeitsprüfung nach V3) und die **App-Karte** im
Hilfe-Center (B in Lesefassung). Zeilen „fehlt", „vorgemerkt später" und „Entscheidung offen" erzeugen **keinen**
Treffer und keinen Platzhalter.

**Abnahme des Vertrags (statt „Skript zählt doppelte Pfade"):** Jede Zeile der Art *Funktion* hat genau einen Editor; Sammelanforderungen und Prüfungen haben keinen (A, Zeilenart). Mehrere IDs
dürfen denselben Editor haben (z. B. 14 und 129). Jede Verknüpfung zeigt auf einen Editor aus C0. Jeder Editor hat
Kontext, Ausgang und Rücksprung. Kein Editor taucht als Verknüpfung seiner selbst an anderer Stelle mit eigenem
Speichern auf.

**Zählung (mit Skript aus den Tabellen C1–C3 gezählt; Sammelanforderungen 18, 28, 76, 145, 147 zählen mit ihrem Stand)**

| Teil | Zeilen | gebaut | teilweise | fehlt | vorgemerkt später | Entscheidung offen |
|---|---|---|---|---|---|---|
| MacroFactor 1–211 (mit 76a, 76b) | 213 | 111 | 51 | 15 | 9 | 27 |
| Eigene E-01–E-49 | 49 | 25 | 12 | 11 | 1 | – |
| Offen O-1–O-4 | 4 | – | – | – | – | 4 |
| Pflichtpunkte G-24–G-45 | 22 | 4 | 15 | 3 | – | – |

Die 27 „Entscheidung offen" sind die 29 Streich-Kandidaten ohne Nr. 1 und 181 (dort steht der lokale Weg fest; offen
ist nur ein Konto- oder Cloud-Weg). **Nachtrag 30.11.2026 abends:** Der Inhaber hat die Streich-Kandidaten entschieden
(A: nicht in der Form von MacroFactor, Ersatz steht in der Zeile; B: lokal; C: gebaut, 155 „später“). Die Zeilen in C
tragen jetzt den Stand „gebaut“, „entschieden, Ersatz“, „entschieden, ohne eigene Zeile“, „entschieden, lokal“ oder
„vorgemerkt später“; die Zählung oben ist der Stand vor dieser Entscheidung (Kopie: `navigationskarte-fassung4-1.md`).
Offen bleiben nur O-1 bis O-4 und der echte Rezeptlink-Import (79). Gegenüber Fassung 3 sind einige Zeilen von „gebaut" auf „teilweise" gerückt, weil
Fassung 4 mehr verlangt (z. B. 67, G-24, G-30, G-41, E-14; in 4.1 auch 131); das ist keine Verschlechterung im Code.

| Ebene | MacroFactor | Eigene | Pflichtpunkte |
|---|---|---|---|
| S (erster Start) | 7 | 2 | – |
| 1 | 10 | 7 | – |
| 2 | 101 | 23 | 6 |
| 3 | 59 | 9 | 4 |
| A (außerhalb der App) | 9 | 3 | – |
| R (Regel) | 5 | 4 | 6 |
| – (kein Editor) | 22 | 1 (+4 offen) | 6 (Prüfung, Betrieb, Karte) |

### C0. Bildschirm-Register

Spalten: **Kontext** = was beim Öffnen übergeben wird (sonst Standard in Klammern). **Haupt → Ausgang** = Hauptaktion
und ihr Ergebnis. **Weiter / zurück** = benannter nächster Schritt; „zurück" = Rücksprung. Standard-Rücksprung (A):
zur öffnenden Seite im selben Zustand.

| ID | Seite (Titel in der App) | Eb. | Geöffnet von | Kontext | Haupt → Ausgang | Weiter / zurück |
|---|---|---|---|---|---|---|
| `S-START` | Willkommen | S | erster Start | – | „Neu starten" → Fragebogen; „Vorhandene Sicherung einlesen" → `AD-SICH-EIN` (Modus erster Start) | nach Einlesen: Heute mit Meldung „Eingelesen: Tagebuch bis …" |
| `S-FRAGE` | Fragebogen | S | `S-START` | – | „Plan erstellen" → Ziel und Tagesziele gespeichert | Bezahlseite nach Bezahlmodell, dann Heute |
| `S-ZUST` | Zustimmung zur Auswertung | S | erstes Senden aus `FO-KAM` oder `EI#Beschreiben` | Quelle | „Zustimmen" → Senden erlaubt; „Ablehnen" → Zustand Z (V1) | zurück zur Quelle |
| `H` | Heute | 1 | Reiter | (heute) | Mittelknopf Foto | situativer Schritt (B1) |
| `TB` | Tagebuch | 1 | Reiter; Verknüpfungen mit Tag | Tag (heute) | „+" am Platz → `EI` bzw. `PL-PLAN` | neuer Eintrag hervorgehoben |
| `TB-EIN` | Eintrag | 2 | Eintrag antippen; „Im Tagebuch prüfen"; Bestätigungsleiste „Ansehen" | Eintrag | „Menge berichtigen" bzw. „Tag und Uhrzeit" → **derselbe gespeicherte Eintrag** geändert; „Speichern" | schließt nach „Speichern" **automatisch** → `TB` am (ggf. neuen) Tag des Eintrags, Eintrag hervorgehoben; ohne Änderung: Zurück |
| `TB-KAL` | Kalender | 2 | Kalender-Symbol; Verknüpfungen | Monat (aktuell) | Tag antippen → `TB` an diesem Tag | Umschalter „Tagesliste" |
| `TB-TAG` | Tag bearbeiten | 2 | `TB` „…" | Tag | Auswahl kopieren / einfügen / Notiz speichern | zurück zu `TB` |
| `TB-STAND` | Erfassungsstand | 2 | `TB` „…"; Gestern-Frage; `FS-ABG-GR` „Klären" | Tag | Stand setzen → nur Erfassungsstand geändert | zurück |
| `TB-SUM` | Tagessumme eintragen | 2 | `TB` „…" | Tag | „Summe eintragen" → Einzelwerte des Tages werden nach Bestätigung durch die Summe ersetzt, nie addiert | zurück zu `TB` |
| `TB-DAR` | Tagebuch-Darstellung | 2 | `TB` „…"; `AD` Zeile „Tagebuch-Darstellung" | – | Einstellungen wirken sofort | zurück |
| `FO-KAM` | Kamera | 1 | Mittelknopf; Widget „Foto"; Siri; App-Symbol | Tag heute (Vorbelegung, auch wenn das Tagebuch einen anderen Tag zeigt), Platz nach Uhrzeit; Mediathek: anderer Aufnahmetag wird nur **angeboten** | „Teller aufnehmen" → Auswertung | `FO-ERG` |
| `FO-ERG` | Ergebnis | 1 | nach Auswertung | Tag, Platz | „Ins Tagebuch eintragen" → genau ein Eintrag | zurück zum öffnenden Reiter mit Leiste; „Heute ansehen" |
| `FO-KORR` | Etwas stimmt nicht? | 2 | `FO-ERG` | Ergebnis | „Neu schätzen" → neues Ergebnis, noch nicht gebucht | zurück zu `FO-ERG` |
| `FO-TEILE` | Teile ändern | 2 | `FO-ERG` | Ergebnis | Teile an/ab, Mengen → Ergebnis geändert | zurück zu `FO-ERG` |
| `EI` | Eintragen (Blatt) | 2 | Eintrag-Zeile; `TB` „+"; Rettungsweg; Widget; Siri; App-Symbol; Uhr; „Gegessen eintragen"; `PL-PLAN` „Lebensmittel oder Gericht wählen" | Tag, Platz, **Modus** (eintragen / für Planung auswählen), **Planpositions-ID** (optional) – alles wird an `EI-POR` weitergereicht | Treffer wählen → `EI-POR` | „Fertig" → zurück |
| `EI-POR` | Portion | 3 | jeder Treffer, „+", Favorit, Idee, Rezept „Jetzt eintragen", „Gegessen eintragen" | Tag, Platz, Objekt, Modus, Planpositions-ID (optional) | Modus eintragen: „Ins Tagebuch eintragen" → genau ein Eintrag (mit Planposition: diese wird erledigt). Modus für Planung: Taste heißt „Auswählen", **bucht nie**, übergibt Objekt und Menge → zurück zu `PL-PLAN` | Leiste „Eingetragen in … · Rückgängig"; „Zum Tag" |
| `EI-PROD` | Produkt und Wertequelle | 3 | `EI-POR` Zeile „Werte von …" | Produkt | „Als eigenes Lebensmittel speichern" → `PL-LM` (neu, vorbelegt) | zurück zu `EI-POR` |
| `EI-ETI` | Etikett lesen | 3 | `EI#Strichcode` unbekannter Code; `PL-LM` „Vom Etikett" | Code (optional) | „Übernehmen" → Werte in `PL-LM` | nach Speichern zurück in **dieselbe** Portion mit Tag und Platz |
| `EI-TEL` | Teller | 2 | Leiste unten in `EI`; `FO-ERG` „Zum Teller" | Tag, Platz | „Ins Tagebuch eintragen" → ein Eintrag je Teil, als eine Mahlzeit; **ein** „Rückgängig" entfernt alle Teile dieser Buchung. „Als Gericht merken" → `PL-GER` (neu), bucht nicht | zurück |
| `FS` | Fortschritt | 1 | Reiter | (letzte 4 Wochen) | „Gewicht eintragen" → `FS-WIEG` | „Im Wochen-Abgleich ansehen" |
| `FS-GEW` | Gewicht | 2 | `FS` | Zeitraum | „Gewicht eintragen" → `FS-WIEG` | „Wochen-Abgleich" |
| `FS-WIEG` | Wiegung (der eine Gewichtseditor) | 2 (Blatt) | `FS`, `FS-GEW` „Gewicht eintragen" / „Frühere Wiegung nachtragen" / Zeile in „Alle Wiegungen"; `FS-ABG` „Jetzt wiegen"; Heute-Schritt; Uhr; App-Symbol | Datum (heute), Wiegung (optional) | „Speichern" → Wiegung gespeichert, Trend und Abgleich neu gerechnet | immer „Im Wochen-Abgleich ansehen" → `FS-ABG-GR` mit dieser Wiegung; „Fertig" → zurück |
| `FS-ABG` | Wochen-Abgleich | 2 | `FS`; Mitteilung | Prüfwoche | „Vorschlag ansehen" (wenn da) → „Übernehmen" ändert Tagesziele ab Datum / „Ablehnen" folgenlos | „Grundlage ansehen"; nach Übernehmen „Neue Tagesziele" (`PL-TZ`) |
| `FS-ABG-GR` | Grundlage ansehen | 3 | `FS-ABG`; nach Speichern in `FS-WIEG` | Prüfwoche **oder** Wiegung (dann die Prüfwoche, in die sie fällt) | je Wiegung und je Tag: „berücksichtigt" / „nicht berücksichtigt, weil …" (z. B. „außerhalb des Prüfzeitraums 21.–27.11.", „zählt in der Prüfung am 4.12.", „zweite Wiegung am selben Tag"); „Klären" → `TB-STAND` bzw. `FS-WIEG` | zurück zu `FS-ABG` |
| `FS-ESS` | Essverlauf | 2 | `FS`; Heute „Diese Woche"; `TB-KAL` | Zeitraum (diese Woche / 4 Wochen / …) | Tag antippen → `TB` an diesem Tag | „Nährstoffe" |
| `FS-NAE` | Nährstoffe | 2 | `FS`; `TB` „Alle Nährwerte des Tages" | Datum oder Zeitraum | Nährstoff antippen → `FS-NAE-D` | „Übersicht anpassen" |
| `FS-NAE-D` | Nährstoff | 3 | `FS-NAE`; `TB-EIN` Nährwertzeile | Nährstoff, Zeitraum | Zeitraum wählen | „Ziel ändern" → `PL-TZ#Weitere`; „Frühere Ziele" → `PL-ZV` gefiltert |
| `FS-KOE` | Körper | 2 | `FS` | Zeitraum | „Messung eintragen" → `FS-MESS` | zurück |
| `FS-MESS` | Messung (Körperfett, Maße) | 3 (Blatt) | `FS-KOE` | Datum, Art | „Speichern" | zurück |
| `FS-VB` | Verbrauch und Bilanz | 2 | `FS`; `FS-ESS` „Bilanz dieses Zeitraums" (nur wenn Bilanz an) | Zeitraum | „Zeitraum wählen"; Bilanz aus → „Bilanz einschalten" mit Erklärung (im Schutzfall nicht möglich) | „Wie GainPlate rechnet" (`AD-QUEL`) |
| `FS-ALL` | Alltag | 2 | `FS` | Zeitraum | „Schritte eintragen" / „Wasser eintragen" (nur wenn eingeschaltet) | „Einstellungen" (Abschnitt) |
| `FS-BER` | Zeiträume und Berichte | 2 | `FS`; `AD` Zeile „Bericht fürs Arztgespräch" | Zeitraum | „Zeitraum wählen"; `#Arzt` „Bericht erstellen" → Vorschau, dann Teilen | zurück |
| `FS-ABZ` | Abzeichen | 2 | `FS` | – | Abzeichen ansehen | „Einstellungen" (Abzeichen an/aus); im Schutzfall ausgeblendet |
| `PL` | Plan | 1 | Reiter | – | je Zustand (B5) | „Wochenplan" |
| `PL-ZIEL` | Ziel und Tempo | 2 | `PL` „Ziel ändern" | – | „Übernehmen" (zeigt vorher „Was sich ändert" und „Gilt ab …") → neues Ziel, alte Fassung im Zielverlauf | „So sehen deine Tagesziele jetzt aus" (`PL-TZ`) |
| `PL-TZ` | Tagesziele | 2 | `PL`; `FS-ABG` nach Übernehmen; `FS-NAE-D` „Ziel ändern" | Wochentag, Nährstoff (optional) | „Speichern" → Ziele ab Datum | „Zielverlauf" |
| `PL-TRAIN` | Trainingstage | 2 | `PL` | – | Tage und Zuschlag speichern; ist „Wochensumme umverteilen" aktiv: Zuschlag gesperrt mit Grund und „Wochenverteilung ändern" → `PL-ZB#Woche` | zurück |
| `PL-ZUST` | Halten, Pause und Sperre | 2 | `PL` | Zustand | Zustand wechseln (mit „Was sich ändert") | zurück zu `PL` |
| `PL-ZV` | Zielverlauf | 2 | `PL`; `FS-NAE-D` „Frühere Ziele" | Filter (alle / Tagesziel / Nährstoff) | Fassung antippen → lesen | zurück |
| `PL-ZB` | Zielberechnung anpassen | 2 | `PL`; `FS-ABG` „Einstellungen"; `PL-TRAIN` | Abschnitt | Abschnitte: `#Woche` (wie sich die Woche verteilt), `#Abgleich` (wann wird mein Ziel geprüft?), `#Verbrauch` (wie wird mein Verbrauch geschätzt?), `#Untergrenze`, `#Anteile`, `#Verteilung`, `#Grunddaten` | zurück |
| `PL-WO` | Wochenplan | 2 | `PL` | Woche | „Gericht ansehen" → `PL-REZ-D`; „Einplanen" → `PL-PLAN` | „Einkaufsliste" |
| `PL-REZ` | Rezepte | 2 | `PL`; `PL-WO` ohne passendes Gericht | Filter | „Rezept öffnen" → `PL-REZ-D` | „Filter ändern" |
| `PL-REZ-D` | Rezept | 3 | `PL-REZ`, `PL-WO` | Rezept | „In den Wochenplan" (primär) / „Jetzt eintragen" → `EI-POR` (heute, Platz nach Uhrzeit) | zurück |
| `PL-EINK` | Einkaufsliste | 2 | `PL`, `PL-WO` | Woche | abhaken | „Teilen" |
| `PL-FEST` | Feste Mahlzeiten | 2 | `PL` | – | „Mahlzeit einplanen" → `PL-PLAN` | Liste aller kommenden Planpositionen |
| `PL-PLAN` | Mahlzeit einplanen (der eine Planungs-Editor) | 3 (Blatt) | `PL-FEST`; `TB` „+" an künftigem Tag; `PL-WO` „Einplanen"; `PL-REZ-D` „In den Wochenplan" mit Tag | Tag, Platz, Wiederholung, Inhalt (optional) | „Einplanen" → Planposition (V2), zählt nicht als gegessen | Vorschau „Was das für den Rest bedeutet"; zurück |
| `PL-EIG` | Eigene Lebensmittel und Gerichte | 2 | `PL`; `EI#Meine` „Verwalten" | Filter (Lebensmittel / Gerichte / Favoriten) | „Neu" → `PL-LM` oder `PL-GER` | Objekt antippen → Editor |
| `PL-LM` | Lebensmittel (Editor) | 3 | `PL-EIG`; `EI` „Bearbeiten"; `EI-PROD`; `EI-ETI` | Lebensmittel (neu oder vorhanden) | „Speichern" | zurück zur öffnenden Seite; aus `EI` in dieselbe Portion |
| `PL-GER` | Gericht (Editor) | 3 | `PL-EIG`; `EI` „Bearbeiten"; `EI-TEL` „Als Gericht merken"; `TB-TAG` „Als eigenes Gericht sichern" | Gericht (neu, ggf. mit Zutaten vorbelegt) | „Speichern" | zurück zur öffnenden Seite |
| `PL-NICHT` | Das esse ich nicht | 2 | `PL`; `PL-WO` „Plan anpassen" | – | Zutat ausschließen | zurück |
| `PL-VORL` | Ideen und Plan-Vorlieben | 2 | `PL`; Heute „Heute nichts vorschlagen" › „Dauerhaft ausschalten" | – | Ideen an / pausieren / aus; Kochaufwand, Budget, Abwechslung; `#Appetit` „Ich habe oft wenig Appetit" | zurück |
| `AD` | App und Daten | 2 | `PL` „App und Daten" | – | Suche | „Hilfe-Center" |
| `AD-HILFE` | Hilfe-Center | 3 | `AD` | – | Artikel suchen; App-Karte | zurück |
| `AD-ES` | Unterstützung bei Essstörung | 3 | `AD`; Plan im Schutzfall; Heute-Schritt im Schutzfall | – | Hilfe-Angebote | zurück |
| `AD-MELD` | Wunsch oder Fehler melden | 3 | `AD` | – | „Senden" (Mail, mit Vorschau) | zurück |
| `AD-QUEL` | Quellen und Methoden | 3 | `AD`; „Wie GainPlate rechnet" auf Detailseiten | Artikel | lesen | zurück |
| `AD-ABO` | Abo | 3 | `AD`; Bezahlseite | – | Kaufen / Test / Verwalten / „Käufe wiederherstellen" | zurück |
| `AD-ERI` | Erinnerungen und Mitteilungen | 3 | `AD` | – | je Erinnerung an/aus, Uhrzeit, Pause | zurück |
| `AD-HEALTH` | Apple Health (die eine Verbindungsverwaltung) | 3 | `AD`; `FS-GEW` „Wiegungen aus Apple Health übernehmen" (Anker `#Gewicht`) | Datenart (optional) | Lesen/Schreiben je Datenart, Vorrang der Quelle, „Jetzt abgleichen" | zurück zur öffnenden Seite |
| `AD-WATCH` | Apple Watch | 3 | `AD` | – | Einstellungen und Erklärung | zurück |
| `AD-WIDG` | Widgets | 3 | `AD` | – | Vorschau aller Widgets, Inhalt wählen | zurück |
| `AD-SIRI` | Siri und Kurzbefehle | 3 | `AD` | – | Kurzbefehle hinzufügen, App-Symbol-Erklärung | zurück |
| `AD-UEB` | Heute und Fortschritt anpassen | 3 | `AD`; Heute „Heute anpassen" (`#Heute`) | Abschnitt | Teile an/aus, Reihenfolge, „Zurücksetzen" | zurück zur öffnenden Seite |
| `AD-LEISTE` | Eintrag-Zeile | 3 | `AD` | – | Stil, Kürzel, Ausblenden beim Scrollen | zurück |
| `AD-ZAHL` | Zahlenarme Ansicht | 3 | `AD`; Fragebogen; Hilfe im Schutzfall | – | an/aus mit Vorschau (im Schutzfall fest an) | zurück |
| `AD-EINH` | Einheiten, Sprache, Land | 3 | `AD` | – | wählen | zurück |
| `AD-NAME` | Profilname (offen: registriert, **nicht sichtbar**) | 3 | – | – | – | – |
| `AD-EIN` | Eintrage-Einstellungen | 3 | `AD`; `EI` „Einstellungen" | – | Lieblingseinheiten, nach jedem Treffer, Trefferkacheln, Alkohol | zurück zur öffnenden Seite |
| `AD-DATEN` | Was dein iPhone verlässt | 3 | `AD`; `S-ZUST` „Mehr dazu" | – | lesen (vier Datenwege, A 9) | zurück |
| `AD-SICH` | Sicherung | 3 | `AD` | – | „Sicherung erstellen" → Datei; „Sicherung einlesen" → `AD-SICH-EIN` | zurück |
| `AD-SICH-EIN` | Sicherung einlesen (der eine Import) | 3 | `AD-SICH`; `S-START` | Modus (erster Start / laufende App) | Datei wählen → entsperren → **Vorschau** (Zeitraum, Einträge, Wiegungen, eigene Gerichte, Ziel) → „Wiederherstellen" | Erfolg: Heute mit Datenbestand. Fehler (Datei ungültig, falscher Schlüssel): Meldung, nichts geändert. Vorhandene Daten: „Ersetzen" oder „Abbrechen" (Abbruch ohne Verlust) |
| `AD-EXP` | Export | 3 | `AD` | Umfang | „Exportieren" → Datei mit Vorschau | zurück |
| `AD-DEL` | Alle Daten löschen | 3 | `AD` | – | doppelt bestätigt löschen | Willkommen |

### C1. MacroFactor-Funktionen 1–211

Spalten: **Eb.** = Ebene des Editors auf dem Stammpfad (S, 1, 2, 3, A, R, –). **Editor** = die eine Seite aus C0, mit
Abschnitt. **Verknüpfungen** = benannte Tasten an anderer Stelle, die denselben Editor öffnen (Anzeigen sind als solche
markiert). **Kontext** und **Ausgang → zurück**: „Reg." = wie im Register C0 für diesen Editor. **Stand** = Code-Stand
gegen das Soll von Fassung 4: gebaut · teilweise · fehlt · vorgemerkt später · Entscheidung offen. „Weg neu" = Code ist
da, liegt aber noch am Ort von Fassung 3. „Zehn" = eine der zehn schwer auffindbaren Zeilen aus Astras Abschnitt 3.

| Nr | Funktion | Eb. | Editor | Verknüpfungen | Kontext | Ausgang → zurück | Stand | Hinweis |
|---|---|---|---|---|---|---|---|---|
| 1 | Ohne Konto starten, Kauf über Apple | S | `S-START` | `AD-ABO` „Käufe wiederherstellen" | – | Reg. | gebaut | Streich-Liste B. Der lokale Weg steht fest; offen wäre nur ein späterer Kontoweg. Fassung 3: „Entscheidung offen". |
| 2 | Apple Health verbinden, Wiegungen der letzten 30 Tage übernehmen | 3 | `AD-HEALTH#Gewicht` | `FS-GEW` „Wiegungen aus Apple Health übernehmen" | Datenart Gewicht | Erlaubnis → Wiegungen übernommen → zurück zu `FS-GEW` | gebaut | Eine Verbindungsverwaltung; Gewicht ist nur Einstieg. Weg neu. |
| 3 | Grunddaten (Geschlecht, Geburt, Größe, Gewicht) | S | `S-FRAGE` | `PL-ZB#Grunddaten` „Grunddaten neu beantworten" | – | Reg. | gebaut | Ab 18 Jahren. |
| 4 | Körperfett mit Vergleichsbildern | – | kein Editor | – | – | – | entschieden, ohne eigene Zeile | Entschieden 30.11.2026 (Streich-Liste A): nicht als Verfahren (D-23); Körperfett nur gemessen (157). Kein Platzhalter. |
| 5 | Training pro Woche | S | `S-FRAGE` | `PL-TRAIN` | – | Reg. | gebaut | |
| 6 | Alltagsaktivität | S | `S-FRAGE` | `PL-ZB#Grunddaten` | – | Reg. | teilweise | Stufen ohne Schrittzahlen. |
| 7 | Trainingserfahrung | S | `S-FRAGE` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut. Frage „Wie lange trainierst du schon mit Gewichten?“ nach den Trainingstagen; die Antwort ändert sichtbar Eiweiß je kg und, wenn Muskeln Ziel sind, Überschuss und Tempo; der Plan nennt die Änderung. |
| 8 | Start-Verbrauch per Formel, eigener Wert | 2 | `PL-ZB#Verbrauch` | `S-FRAGE` (Startwert) | – | Reg. | gebaut | |
| 9 | Ernährungsgrundlagen in kurzen Schritten | S | `S-FRAGE` (Lernseiten) | `AD-HILFE` Artikel | – | – | teilweise | Heute nur als Hilfe-Artikel. |
| 10 | Ziel, Zielgewicht, Tempo-Regler mit Empfehlung | 2 | `PL-ZIEL` | `PL` „Ziel ändern"; `S-FRAGE` | – | Reg. | gebaut | |
| 11 | Ernährungsform-Vorlagen | 2 | `PL-ZB#Verteilung` | `PL-TZ` (Regler) | – | Reg. | entschieden, Ersatz | Entschieden 30.11.2026 (Streich-Liste A): keine Vorlagen in der Form von MacroFactor, kein „keto“. Ersatz: Regler in `PL-TZ` und Programm; Suchtreffer „Nährstoff-Aufteilung“. |
| 12 | Kalorien-Untergrenze | 2 | `PL-ZB#Untergrenze` | – | – | Reg. | gebaut | Entschieden 30.11.2026: gebaut. Stufe wählbar (Standard 1,2 / höher 1,35 / am höchsten 1,5 × Grundumsatz), nie „keine“; gilt für Wochen-Abgleich, Ziel und Tempo und Definieren. |
| 13 | Trainingsart für die Eiweiß-Empfehlung | S | `S-FRAGE` | `PL-TZ#Eiweiß` | – | – | fehlt | |
| 14 | Wochensumme auf Tage umverteilen | 2 | `PL-ZB#Woche` | `PL-TRAIN` „Wochenverteilung ändern" (nur im gesperrten Zustand) | – | Auswahl gespeichert; Trainingszuschlag damit aus → zurück | gebaut | Eine von drei Arten: „Jeden Tag gleich" / „Mehr an Trainingstagen" / „Wochensumme umverteilen". Verweis D-13 (Fassung 3: falsch G-29). |
| 15 | Eiweiß-Vorliebe | 2 | `PL-TZ#Eiweiß` | `S-FRAGE` | – | Reg. | teilweise | Nicht im Start, keine Stufen-Knöpfe. |
| 16 | Frühere Wiegungen nachtragen | 2 | `FS-WIEG` (Datumsfeld) | `FS-GEW` „Frühere Wiegung nachtragen"; „Alle Wiegungen" › „+" | Datum (wählen) | Reg. | gebaut | Essen nachtragen: 55, 111. |
| 17 | Kostenlos testen | 3 | `AD-ABO` | Bezahlseite | – | Reg. | gebaut | Code: 7 Tage. Länge und Bedingungen folgen dem Bezahlmodell (Vorschlag 14 Tage, nicht entschieden). |
| 18 | Startseite mit Bereichen | 1 | Sammel: Kern und Teile von Heute (21, 24, E-47, E-48) und Liste in Fortschritt (F4) | – | – | – | teilweise | Sammelanforderung, kein eigener Editor. Stand folgt den genannten Zeilen. |
| 19 | Woche je Tag gegen Ziel | 2 | `FS-ESS` (Zeitraum Woche) | `H` „Diese Woche" | Zeitraum diese Woche | Tag antippen → `TB` | gebaut | Code: Wisch-Seite im Heute-Kopf (D-4). F3 baut `MyWeekView`; das ist diese Ansicht. |
| 20 | Bilanz-Karte | 2 | `FS-VB` | `FS-ESS` „Bilanz dieses Zeitraums" (nur wenn an) | Zeitraum | Reg. | gebaut | **Eine** Bilanz. Werkseinstellung aus; Schutzfall aus (V3). Weg neu. |
| 21 | Tagesstand groß | 1 | `H` Tageskarte (Anzeige) | Widget, Uhr (C4) | – | – | gebaut | Werte aus dem Tagebuch. |
| 22 | Gegessen ↔ Noch offen | 2 | `FS-ESS` (Umschalter) | – | Zeitraum | – | gebaut | Zahlenarm und Schutzfall: kein „noch offen" (V3). Weg neu. |
| 23 | Kopf-Seiten ordnen und ausblenden | 3 | `AD-UEB#Heute` | `H` „Heute anpassen" | – | Reg. | gebaut | Entschieden 30.11.2026: geprüft, gebaut („Heute anpassen“: zuschaltbare Teile ordnen und ausblenden, Kern fest). |
| 24 | Teile ein/aus und ordnen | 3 | `AD-UEB` | `H` „Heute anpassen" | Abschnitt | Reg. | teilweise | Heute ja, Fortschritt-Liste nein. |
| 25 | Bereiche untereinander ordnen | 3 | `AD-UEB` | – | Abschnitt | Reg. | gebaut | Entschieden 30.11.2026: geprüft, gebaut. Kern fest. |
| 26 | Details je Kachel, Kachel wegwischen | 3 | `AD-UEB#Heute` | – | – | Reg. | fehlt | |
| 27 | Übersicht zurücksetzen | 3 | `AD-UEB` „Zurücksetzen" | – | – | Reg. | gebaut | |
| 28 | „Alle anzeigen" je Bereich | 2 | Sammel: Liste „Alle Werte" auf `FS-GEW` (Alle Wiegungen, 156), `FS-KOE` (Alle Messungen, 158), `TB-KAL` (Tagesliste, 150) | – | Zeitraum | – | fehlt | Sammelanforderung. Ohne Zähler in der Beschriftung (41c). |
| 29 | Nährstoffe anheften | 2 | `FS-NAE` „Übersicht anpassen" | – | – | Reg. | teilweise | **Zehn Nr. 9.** Anheften direkt in der Liste, nicht im Einzelwert. Körpermaße anheften fehlt. |
| 30 | Anzeige je Nährstoff (% / gegessen / offen) | 2 | `FS-NAE` „Übersicht anpassen" | – | – | Reg. | fehlt | |
| 31 | Wochen-Durchschnitte | 2 | `FS-ESS` | `FS-BER` (Zusammenfassung) | Zeitraum | – | gebaut | Weg neu (Fassung 3: Rückblick). |
| 32 | Überschreitungen zeigen | 2 | `TB-DAR#Restzahlen` | – | – | – | gebaut | Werkseinstellung: nicht hervorgehoben, keine Warnfarbe; Schutzfall nie (V3). |
| 33 | Alkohol erfassen, abschaltbar | 3 | `AD-EIN#Alkohol` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut. Beide Schalter nur unter `AD-EIN` (Feld beim Eintragen, ab Werk aus; Zeile in der Nährstoff-Übersicht, ab Werk an); aus dem Schnellwert entfernt (D-33). |
| 34 | Profilname | 3 | `AD-NAME` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut. Nur für die Anrede auf „Heute“; liegt nur auf dem iPhone, nie zur Auswertung, nur in der eigenen Sicherung. |
| 35 | Suche über Verlauf, Eigenes und Datenbank | 2 | `EI#Suchen` | `H` „Suchen"; `TB` „+"; Siri „Essen eintragen" | Tag, Platz | Treffer → `EI-POR` | teilweise | Ohne amtliche Grundliste (86). |
| 36 | Eigene Treffer zuerst | 2 | `EI#Suchen` | – | – | – | gebaut | |
| 37 | Zuletzt eingetragen | 2 | `EI#Suchen` | – | Tag, Platz | → `EI-POR` | gebaut | |
| 38 | Vorschläge nach Uhrzeit, ausblendbar | 2 | `EI#Suchen` „Passt zu dieser Uhrzeit" | – | Platz | → `EI-POR` | gebaut | Nicht dasselbe wie „Oft gegessen" (70) oder „Heute wieder" (E-23). |
| 39 | „+" direkt aus der Trefferliste | 2 | `EI#Suchen` | – | Tag, Platz | Treffer-„+" → `EI-POR` | gebaut | Bucht nie ohne Portion (V1). |
| 40 | Strichcode scannen | 2 | `EI#Strichcode` | `H` „Strichcode"; Widget „Schnell eintragen" | Tag, Platz | bekannt → `EI-POR`; unbekannt → `EI-ETI`; Kamera verweigert → `EI#Suchen` mit Hinweis | gebaut | Kamera nur am iPhone prüfbar. |
| 41 | Etikett lesen, unbekannter Code → Etikett | 3 | `EI-ETI` | `PL-LM` „Vom Etikett" | Code, Tag, Platz | Reg. | gebaut | Ein Werkzeug, zwei Einstiege. Auf dem iPhone, ohne KI. |
| 42 | Etiketten vieler Formate | 3 | `EI-ETI` | – | – | – | teilweise | Einfache Tabellen. |
| 43 | Licht im Scanner | 2 | `EI#Strichcode` „Licht" | – | – | – | fehlt | |
| 44 | Teller fotografieren | 1 | `FO-KAM` | Widget „Foto", Siri, App-Symbol (C4) | Tag heute, Platz nach Uhrzeit | → `FO-ERG` | gebaut | G-15 nicht bestanden (Genauigkeit). |
| 45 | Mehrere Fotos und Text | 1 | `FO-KAM#Beschreibung` | `EI#Beschreiben` | – | – | teilweise | Ein Foto plus Text; der Kern erlaubt bis zu vier. |
| 46 | Foto aus der Mediathek | 1 | `FO-KAM` „Mediathek" | – | heute vorbelegt; liegt die Aufnahmezeit an einem anderen Tag, wird dieser im Kopf **angeboten**, nie still gesetzt | → `FO-ERG` | gebaut | |
| 47 | Hinweise an die Auswertung | 2 | `FO-KORR` | `FO-KAM#Beschreibung` | Ergebnis | Reg. | teilweise | Kein Hervorheben/Ausschließen im Bild. |
| 48 | Speisekarte fotografieren | – | kein Editor (Soll: `FO-KAM` Art „Speisekarte") | – | – | – | gebaut | Entschieden 30.11.2026: gebaut unter `EI` › Foto/KI › „Weitere Foto-Arten“ (gleicher Foto-Ablauf, Art `menu`). Nur Vorschlag; gebucht wird nur, was angehakt ist. |
| 49 | Mehrere Packungen auf einem Foto | – | kein Editor (Soll: `FO-ERG`) | – | – | – | gebaut | Entschieden 30.11.2026: gebaut unter `EI` › Foto/KI › „Weitere Foto-Arten“ (Art `products`). Jeder Treffer einzeln anhakbar, ab Werk nichts gewählt. |
| 50 | Ergebnis als änderbare Teile | 2 | `FO-TEILE` | `TB-EIN` „Teile" | Ergebnis bzw. Eintrag | Reg. | teilweise | Mengen nur über Neu-Schätzen. |
| 51 | Beschreiben oder diktieren | 2 | `EI#Beschreiben` | Siri „Essen eintragen" mit Text | Tag, Platz | erstes Senden → `S-ZUST`; Ergebnis → `EI-POR` | gebaut | Datenweg (a): Zustimmung auch hier. |
| 52 | Nur Kalorien bekannt | 2 | `EI#Schnellwert` | – | Tag, Platz | Eintrag, Eiweiß „unbekannt" | entschieden, Ersatz | Entschieden 30.11.2026 (Streich-Liste A): Schnellwert mit Eiweiß „unbekannt“ ist der Ersatz; keine eigene Funktion. |
| 53 | Schnellwert mit Alkohol | 2 | `EI#Schnellwert` | – | Tag, Platz | Eintrag | gebaut | |
| 54 | Menge aus Zielwert rechnen | 3 | `EI-POR` „Menge aus Zielwert" | – | Objekt | – | teilweise | Nur kcal aus Makros. |
| 55 | Tag als Summe | 2 | `TB-SUM` | `TB` „…" | Tag | Reg. | gebaut | Buchung, kein Status (V2). Weg neu (Fassung 3: Mehr zum Tag). |
| 56 | Teller: sammeln, dann eintragen | 2 | `EI-TEL` | `FO-ERG` „Zum Teller" | Tag, Platz | Reg. | teilweise | „Zum Teller" im Ergebnis fehlt. |
| 57 | Teller prüfen, Summe | 2 | `EI-TEL` | – | – | – | teilweise | Alle Nährstoffe des Tellers fehlen. |
| 58 | Gericht auf dem Teller ändern | 2 | `EI-TEL` | – | – | – | gebaut | |
| 59 | In Zutaten aufteilen | 2 | `EI-TEL` „In Zutaten aufteilen" | – | – | – | gebaut | |
| 60 | Anderer Tag, andere Uhrzeit (gespeicherter Eintrag) | 2 | `TB-EIN#Tag und Uhrzeit` | – | Eintrag | derselbe gespeicherte Eintrag verschoben; nie Zukunft → automatisch zum neuen Tag | gebaut | Der Kopf „Für: … ▾" vor dem Buchen ist **nicht** diese Funktion: er ändert nur den Entwurf (V1). Zukunft = Planposition (112). |
| 61 | Kopf beim Eintragen | 2 | `EI` Kopfzeile (Anzeige) | – | Tag, Platz | – | teilweise | Zeigt Tag und Platz (V1); Tageswert nach V3. |
| 62 | Zwei Lieblingseinheiten | 3 | `AD-EIN` | – | – | – | fehlt | |
| 63 | Kacheln: Dichte und Inhalte | 2 | `TB-DAR#Kacheln` | – | – | – | teilweise | Dichte fehlt. |
| 64 | Hervorgehobenes je Treffer | 3 | `AD-EIN#Trefferkacheln` | – | – | – | fehlt | |
| 65 | Nach jedem Treffer: schnell oder mit Überblick | 3 | `AD-EIN` | – | – | „schnell" schließt das Blatt nach dem Buchen; die Portion wird **immer** bestätigt | fehlt | |
| 66 | Einheiten je Produkt | 3 | `EI-POR` (Menge wählen) | `PL-LM#Portionen` | Objekt | – | teilweise | Keine Haushaltsmaße. |
| 67 | Viele Einstiege ins Eintragen | 2 | `EI` | `H` Eintrag-Zeile; `TB` „+"; Stunden-„+"; Rettungsweg; extern C4 | Tag, Platz je Einstieg (V1) | Reg. | teilweise | Fassung 3: „gebaut". Widget „Schnell eintragen" und Siri „Essen eintragen" fehlen; „+" ohne Platz auf Heute lebt (D-25). |
| 68 | Eigene Lebensmittel und Gerichte durchsuchen und ordnen | 2 | `PL-EIG` | `EI#Meine` „Verwalten" (Auswahl bleibt in `EI#Meine`) | Filter | – | gebaut | Vorgabe 7: Pflege unter Plan, Auswahl über Eintragen. Weg neu. |
| 69 | Favorit mit Portion, mehrfach | 2 | `PL-EIG` Filter „Favoriten" | `TB-EIN` „Als Favorit"; `EI#Meine` | Objekt, Portion | – | teilweise | Mehrere Mengen desselben Essens nicht belegt. |
| 70 | Leiste „Favoriten und oft gegessen", ordnen | 2 | `EI#Suchen` (Leiste) | `H` Teil „Oft gegessen" (zuschaltbar, aus); Ordnen in `PL-EIG` | Tag, Platz | Tipp → `EI-POR` mit zuletzt bestätigter Portion | gebaut | Favoriten zuerst, dann häufige. Fußtext D-29 berichtigen. |
| 71 | Eigenes Lebensmittel anlegen, ändern, kopieren, löschen | 3 | `PL-LM` | `PL-EIG` „Neu"; `EI#Meine` „Bearbeiten" | Lebensmittel | Reg. | gebaut | Weg neu (Fassung 3: Eintragen › Bibliothek). |
| 72 | Produkt als eigene Kopie | 3 | `PL-LM` (neu, vorbelegt) | `EI-PROD` „Als eigenes Lebensmittel speichern" | Produkt | gespeichert → zurück in `EI-POR` | gebaut | |
| 73 | Eigenes Lebensmittel vom Etikett | 3 | `PL-LM#Etikett` (mit Werkzeug `EI-ETI`) | `EI#Strichcode` unbekannt | – | Reg. | gebaut | |
| 74 | Etiketten an Open Food Facts geben | – | kein Editor (Soll: `AD-EIN#Melden`) | – | – | – | entschieden, lokal | Entschieden 30.11.2026 (Streich-Liste B): bleibt lokal, kein Weg nach außen. Ein späterer Weg (d) wäre eine neue Entscheidung. Nicht navigierbar. |
| 75 | Fehler eines Produkts melden | – | kein Editor (Soll: `EI-PROD` „Produktdaten melden", mit Empfänger und Vorschau) | – | Produkt | – | entschieden, lokal | Entschieden 30.11.2026 (Streich-Liste B): bleibt lokal, kein zweites Formular, kein Weg nach außen. Ein späterer Weg (d) wäre eine neue Entscheidung. |
| 76 | Lebensmittel und Gerichte als Datei teilen | 3 | Sammel: 76a und 76b | – | – | – | fehlt | **Zehn Nr. 4.** Sammelanforderung. |
| 76a | Eigenes Lebensmittel als Datei teilen | 3 | `PL-LM` Menü „Als Datei teilen" | `EI#Meine` „Bearbeiten" (öffnet denselben Editor) | Lebensmittel | Teilen-Menü mit Vorschau → zurück | fehlt | |
| 76b | Eigenes Gericht als Datei teilen | 3 | `PL-GER` Menü „Als Datei teilen" | `EI#Meine` „Bearbeiten" (öffnet denselben Editor) | Gericht | Teilen-Menü mit Vorschau → zurück | fehlt | |
| 77 | Eigenes Gericht anlegen, ändern, kopieren, verschachteln | 3 | `PL-GER` | `PL-EIG` „Neu"; `EI#Meine` „Bearbeiten" | Gericht | Reg. | gebaut | Weg neu. |
| 78 | Nach dem Kochen wiegen | 3 | `PL-GER#Portionen` „Fertiges Gesamtgewicht" | – | Gericht | – | gebaut | **Zehn Nr. 5.** Direkt bei der Portionsausbeute. Weg neu. |
| 79 | Gericht aus einem Link | 3 | `PL-GER#Quelle` „Quelle hinzufügen (Link)" | – | Gericht | Link gespeichert | teilweise | **Zehn Nr. 7.** Beschriftung verspricht nur, was der Code tut. Echter Import „Neu › Aus Rezeptlink" = Entscheidung offen, nicht navigierbar. Fassung 3: „fehlt". |
| 80 | Gericht aus Foto oder Text | – | kein Editor (Soll: `PL-EIG` „Neu › Aus Foto oder Text") | – | – | – | gebaut | Entschieden 30.11.2026: gebaut in `PL-EIG` „Neu › Aus Foto oder Text“: Rezept fotografieren oder eintippen, Zutaten und Mengen vor dem Speichern prüfbar, Portionen; speichert ein eigenes Gericht, bucht nichts. |
| 81 | Gericht aus Eingetragenem | 3 | `PL-GER` (neu, Zutaten vorbelegt) | `TB` Platz-Menü und `TB-TAG` „Als eigenes Gericht sichern"; `EI-TEL` „Als Gericht merken"; `PL-EIG` „Neu › Aus Eingetragenem" | Tag, Platz bzw. Auswahl | gespeichert, nichts gebucht → zurück | gebaut | **Zehn Nr. 1.** Ein Speicherdialog für alle drei Wege. Weg neu. |
| 82 | Symbol und Quelle je Gericht | 3 | `PL-GER` | – | – | – | gebaut | |
| 83 | Zutaten und Schritte ordnen | 3 | `PL-GER` (Reihenfolge direkt in der Liste, ziehen) | – | – | – | teilweise | **Zehn Nr. 6.** Kein eigener „Ordnen"-Weg. Schritte für eigene Gerichte fehlen; bis dahin keine Ordnen-Aktion für Schritte. |
| 84 | Ganzes Gericht / eine Portion | 3 | `EI-POR` | – | Objekt | – | gebaut | |
| 85 | Große Lebensmittel-Datenbank | 2 | `EI#Suchen` | – | – | – | teilweise | Open Food Facts, ungeprüft, nur mit Netz; Datenweg (b). |
| 86 | Grundlebensmittel mit allen Nährwerten | 2 | `EI#Suchen` | – | – | – | fehlt | Amtliche Liste auf dem iPhone (Nutzungsrecht prüfen). |
| 87 | Produkte je Land | 3 | `AD-EINH#Land` | – | – | – | teilweise | |
| 88 | Symbole für Lebensmittel | R | Regel (C4) | – | – | – | teilweise | |
| 89 | Rund 60 Nährstoffe | 2 | `FS-NAE` | `TB-EIN#Nährwerte` (Werte dieses Eintrags, Anzeige) | Datum oder Zeitraum | – | teilweise | Rund 35 gespeichert. |
| 90 | Netto-Kohlenhydrate, Alkohol, Zuckeralkohole | 2 | `FS-NAE` | – | – | – | gebaut | |
| 91 | Untergrenze, Richtwert, Obergrenze | 3 | `FS-NAE-D` (Anzeige; Pflege 92) | – | Nährstoff | – | gebaut | |
| 92 | Eigene Nährstoff-Ziele | 2 | `PL-TZ#Weitere` „Weitere Nährstoffziele" | `FS-NAE-D` „Ziel ändern" | Nährstoff | gespeichert ab Datum → zurück zur öffnenden Seite | gebaut | **Zehn Nr. 8.** Weg neu. |
| 93 | Frühere Nährstoff-Ziele | 2 | `PL-ZV` (Filter „Nährstoff") | `FS-NAE-D` „Frühere Ziele" (vorgefiltert) | Filter, Nährstoff | – | gebaut | **Zehn Nr. 2.** Weg neu. |
| 94 | Verlauf je Nährstoff | 3 | `FS-NAE-D` | – | Nährstoff, Zeitraum | – | gebaut | |
| 95 | Woher ein Nährstoff kommt | 3 | `FS-NAE-D#Woher` | – | – | – | gebaut | |
| 96 | Nährstoff über den Tag verteilt | 3 | `FS-NAE-D#Über den Tag` | – | Nährstoff, Datum | – | gebaut | Nicht dasselbe wie die Stundensummen im Tagebuch (99). |
| 97 | Vollständigkeit der Angaben | 3 | `FS-NAE-D` („Angaben bei x von y Einträgen") | – | – | – | gebaut | G-31. Zahl beantwortet eine Frage (41c). |
| 98 | Alle Nährwerte eines Tages | 2 | `FS-NAE` (Zeitraum Tag) | `TB` „…" › „Alle Nährwerte des Tages" (mit Datum) | Datum | – | gebaut | **Eine** Nährstoffübersicht; Fassung 3 hatte hier einen zweiten Stammplatz. Weg neu. |
| 99 | Zeitleiste nach Stunden | 2 | `TB-DAR` | – | – | – | gebaut | |
| 100 | Stundenbereich, leere Stunden | 2 | `TB-DAR` | – | – | – | gebaut | |
| 101 | Links- oder Rechtshänder | 2 | `TB-DAR#Händigkeit` | – | – | – | gebaut | |
| 102 | „+" an der Stunde | 1 | `TB` (Zeitleiste) | – | Tag, Platz aus der Stunde, Uhrzeit | → `EI` | gebaut | |
| 103 | Genaue Uhrzeit oder Stunde | 2 | `TB-DAR` | – | – | – | gebaut | |
| 104 | Wochenleiste zeigen oder ausblenden | 2 | `TB-DAR` | – | – | – | gebaut | |
| 105 | In andere Stunde verschieben | 2 | `TB-EIN#Tag und Uhrzeit` | – | Eintrag | – | gebaut | |
| 106 | Kachel-Gestaltung mit Vorschau | 2 | `TB-DAR#Kacheln` | – | – | – | gebaut | |
| 107 | Details je Eintrag ein/aus | 2 | `TB-DAR#Kacheln` | – | – | – | teilweise | Nur für alle gemeinsam. |
| 108 | Menge ändern, Werte, löschen | 2 | `TB-EIN` | – | Eintrag | derselbe Eintrag geändert; Löschen mit Rückgängig | gebaut | |
| 109 | Kopieren (Eintrag, Stunde, Tag, Auswahl) | 2 | `TB-TAG` „Auswählen" / „Kopieren" | `TB-EIN` „Kopieren" | Tag, Auswahl | – | gebaut | |
| 110 | Einfügen (jetzt, Datum, mehrere Tage) | 2 | `TB-TAG` „Einfügen" | – | Ziel-Tag | vergangener/heutiger Tag: Einträge; künftiger Tag: Planpositionen | gebaut | Regel für künftige Tage neu. |
| 111 | Frühere Tage ansehen und nachtragen | 1 | `TB` (Tagesleiste) | `TB-KAL` | Tag | – | gebaut | Nicht mehr auf Heute (D-24; Fassung 3: falsch D-22). |
| 112 | Künftige Tage vorplanen | 3 | `PL-PLAN` | `TB` „+" an künftigem Tag; `PL-FEST` „Mahlzeit einplanen"; `PL-WO` „Einplanen" | Tag, Platz | Planposition (V2) | teilweise | Ein Editor für Vorplanen und feste Mahlzeiten. Code: Vorplanen im Tagebuch gebaut; Name ohne Werte, „Gegessen eintragen" / „Entfällt" fehlen. |
| 113 | Tagesnotiz | 2 | `TB-TAG#Notiz` | `TB` Notiz-Zeile (Anzeige, antippen öffnet den Editor) | Tag | – | gebaut | |
| 114 | Fastentag | 2 | `TB-STAND` „Nichts gegessen" | `FS-ABG-GR` „Klären" | Tag (nur vergangen) | Erfassungsstand „nichts gegessen" | teilweise | Vorgabe 10: nur rückblickend, ausdrücklich bestätigt; kein Wort „Fastentag", keine Serie, nie im Voraus. Code: Status „Fastentag" unter Tag als Summe (D-22). |
| 115 | Tag als unvollständig | 2 | `TB-STAND` „Unvollständig" | `H` Gestern-Frage; `TB` Lücke „Unvollständig lassen"; `FS-ABG-GR` | Tag | nur Erfassungsstand | gebaut | Verschiebt keinen Eintrag. Weg neu. |
| 116 | Mitlaufender Verbrauch | 2 | `FS-VB` | – | Zeitraum | – | gebaut | „Geschätzter Verbrauch" als Spanne. |
| 117 | Verbrauch über Zeit | 2 | `FS-VB` | – | Zeitraum | – | gebaut | |
| 118 | Geglätteter Gewichtstrend | 1 | `FS` Kopf (Anzeige) | `FS-GEW` | Zeitraum | – | gebaut | Mit Grundlage; sonst „Noch kein belastbarer Trend". |
| 119 | Trend mit wählbarer Grundlage | – | kein Editor | – | – | – | entschieden, ohne eigene Zeile | Entschieden 30.11.2026 (Streich-Liste A): ein Verfahren, kein Schalter. |
| 120 | Veränderung je Woche | 1 | `FS` Kopf (Anzeige) | – | – | – | gebaut | |
| 121 | Schritte in der Verbrauchsrechnung | 2 | `PL-ZB#Verbrauch` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut als sichtbarer Schalter, ab Werk aus. Ändert nur den Aktivitätsfaktor der Formel (Schnitt der Schritte aus 14 Tagen), nie eine Gutschrift je Tag; im Schutzfall gesperrt und ohne Wirkung. |
| 122 | Ziel vorausdenken | 2 | `PL-ZB#Verbrauch` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut als sichtbarer Schalter, ab Werk aus. Nur bei Vorschlägen zum Erhöhen beim Zunehmen; der vorausgedachte Anteil steht im Vorschlag. |
| 123 | Startwert und Startdatum | 2 | `PL-ZB#Verbrauch` | – | – | – | gebaut | |
| 124 | Verbrauch fest statt mitlaufend | 2 | `PL-ZB#Verbrauch` | – | – | – | gebaut | |
| 125 | Rechenverfahren wählen | – | kein Editor | – | – | – | entschieden, ohne eigene Zeile | Entschieden 30.11.2026 (Streich-Liste A): entfällt ohne Verlust (ein Verfahren). |
| 126 | Keine Strafe für Lücken | R | Regel (C4) | `AD-QUEL`; `FS-ABG-GR` zeigt sie | – | – | gebaut | Fehlendes ist unbekannt, nie null. |
| 127 | Drei Steuerungsarten | 2 | `PL-TZ#Wer` „Wer die Zahlen festlegt" | – | – | – | gebaut | |
| 128 | Steuerung wechseln ohne Verlust | 2 | `PL-TZ#Wer` | – | – | – | gebaut | |
| 129 | Wochenbudget | 2 | `PL-ZB#Woche` | wie 14 | – | Reg. | gebaut | Gleiche Funktion wie 14. |
| 130 | Ziele je Wochentag | 2 | `PL-TZ` | – | Wochentag | – | gebaut | Säulen Mo–So nicht mehr auf Plan Ebene 1. |
| 131 | Ziel ändern, frühere Ziele | 2 | `PL-ZIEL` | `PL-ZV` (frühere Fassungen, Anzeige) | – | „Gilt ab …" vor dem Speichern → `PL-TZ` | teilweise | Fassung 4: „gebaut". Der geforderte Ausgang „Gilt ab …" fehlt (G-33). |
| 132 | Tempo-Empfehlung überstimmen | 2 | `PL-ZIEL` | – | – | – | gebaut | Im Schutzfall begrenzt. |
| 133 | Tagesziele anlegen und ändern | 2 | `PL-TZ` | `PL-ZIEL` Ausgang „So sehen deine Tagesziele jetzt aus" | – | Reg. | gebaut | |
| 134 | Voraussichtliches Zieldatum | 1 | `PL` Kopf (Anzeige) | `FS-GEW` | – | – | gebaut | Nur bei belastbarer Grundlage; nicht bei Halten, Pause, Schutzfall (V3). |
| 135 | Zielfortschritt je Woche | 2 | `FS-GEW#Zielfortschritt` | – | Zeitraum | – | teilweise | Etappen gehören hierher, nicht zu Abzeichen. Schutzfall aus. |
| 136 | Diätpausen, Refeeds, Carb-Cycling | 2 | `PL-ZUST` | – | – | – | entschieden, Ersatz | Entschieden 30.11.2026: Halten, Pause und neu „Kurz definieren“ (Entscheidung 9, begrenzte Dauer, gedeckelter Abstand, nie im Schutzfall) in `PL-ZUST`; Refeeds und Carb-Cycling nicht. |
| 137 | Wochen-Abgleich mit Vorschlag | 2 | `FS-ABG` | `FS` Kopf (Anzeige); Mitteilung | Prüfwoche | Reg. | gebaut | Erste Rückschau nach 7 Tagen, erste Zielanpassung frühestens nach 14 Tagen; vorher Datum und Grund statt „Vorschlag ansehen". |
| 138 | Zähler, früher prüfen, Wochentag | 2 | `PL-ZB#Abgleich` (nur Einstellungen) | `FS-ABG` „Einstellungen" | – | – | gebaut | Zähler und Begründung sind Anzeige in `FS-ABG` (D-27). |
| 139 | Baustein Lücken | 3 | `FS-ABG-GR` | – | Prüfzeitraum | – | gebaut | |
| 140 | Baustein Wiegen | 2 | `FS-WIEG` | `FS-ABG` „Jetzt wiegen" | Datum heute | gespeichert → zurück zu `FS-ABG` | gebaut | Kein zweites Wiegen. |
| 141 | Baustein leere Tage klären | 2 | `TB-STAND` | `FS-ABG-GR` „Klären" | Tag | → zurück zu `FS-ABG-GR` | teilweise | Nur für gestern bzw. von Hand. |
| 142 | Baustein Pause | 2 | `PL-ZB#Abgleich` „Zielprüfung aussetzen" | – | – | – | gebaut | Nicht dasselbe wie „Zunehmen pausieren" (E-28). |
| 143 | Baustein neue Ziele | 2 | `FS-ABG` „Übernehmen" | – | Vorschlag | Ziele ab Datum → „Neue Tagesziele" (`PL-TZ`) | gebaut | Ablehnen folgenlos. |
| 144 | Bausteine abschalten, kurzer Abgleich | 2 | `PL-ZB#Abgleich` | – | – | – | teilweise | Kurzer Abgleich fehlt. |
| 145 | Zeiträume 1 Woche bis alles | 2 | Sammel: Zeitraumwahl auf `FS-GEW`, `FS-ESS`, `FS-NAE`, `FS-NAE-D`, `FS-KOE`, `FS-VB`, `FS-ALL`, `FS-BER` | – | Zeitraum | – | gebaut | Sammelanforderung. |
| 146 | Zusammenfassung je Woche, Monat | 2 | `FS-BER` | – | Zeitraum | – | gebaut | |
| 147 | Großes Diagramm, Werte antippen | 2 | Sammel: Diagramme auf `FS-GEW`, `FS-ESS`, `FS-NAE-D`, `FS-KOE`, `FS-VB`, `FS-ALL` | – | – | – | teilweise | Sammelanforderung. Vollbild/Zoom nicht überall. |
| 148 | Bilanz für jeden Zeitraum | 2 | `FS-VB` | `FS-ESS` „Bilanz dieses Zeitraums" (wenn an) | Zeitraum | – | gebaut | Aufnahme gegen geschätzten Verbrauch. Aufnahme gegen Essensziel ist `FS-ESS`. |
| 149 | Durchschnitte Woche, Monat, länger | 2 | `FS-ESS` | – | Zeitraum | – | gebaut | |
| 150 | Alle Tage als Liste prüfen | 2 | `TB-KAL` Umschalter „Tagesliste" | `FS-ESS` „Alle Tage" | Monat | Tag antippen → `TB` | teilweise | **Zehn Nr. 3.** Liste fehlt. |
| 151 | Jahresrückblick | 2 | `FS-BER#Jahr` | – | – | – | gebaut | Lokal gerechnet. |
| 152 | Kalender zum Nachtragen | 2 | `TB-KAL` | `FS-ABG-GR` | Monat | Reg. | teilweise | Zustände nach V2 (G-42). |
| 153 | Serien | 2 | `FS-ABZ#Serien` | – | – | – | entschieden, ohne eigene Zeile | Entschieden 30.11.2026 (Streich-Liste A): keine Serien-Anzeige, kein Schalter; Ersatz: Kalender zum Nachtragen ohne Verlust. |
| 154 | Waage und Tagebuch je Woche | 3 | `FS-ABG-GR` | – | Prüfzeitraum | – | gebaut | Weg neu: Fassung 3 hatte Alltag › Regelmäßigkeit; ein Klärablauf statt zwei. Code: noch auf Heute (D-6). |
| 155 | Kleines Spiel als Belohnung | – | kein Editor | – | – | – | vorgemerkt später | Entschieden 30.11.2026: später. Keine Zeile, kein Schalter. Abzeichen (E-26) bleiben. |
| 156 | Gewicht eintragen, ändern, löschen | 2 | `FS-WIEG` | `FS` „Gewicht eintragen"; `FS-GEW` „Alle Wiegungen"; `FS-ABG` „Jetzt wiegen"; `H` Schritt „Heute wiegen"; Uhr; App-Symbol | Datum, Wiegung | Reg. | gebaut | **Der eine Gewichtseditor.** |
| 157 | Körperfett eintragen | 3 | `FS-MESS` (Art Körperfett) | `AD-HEALTH#Lesen` | Datum | – | gebaut | Gemessen, mit Methode. |
| 158 | Umfangsmaße | 3 | `FS-MESS` | – | Datum, Maß | – | teilweise | 17 von 24. |
| 159 | Was verfolgt wird | 2 | `FS-KOE#Einstellungen` | – | – | – | gebaut | Körperfotos, Zyklus Werkseinstellung aus. Code: liegt im Profil (D-28). |
| 160 | Verlauf je Maß | 2 | `FS-KOE` | – | Maß | – | gebaut | |
| 161 | Ein Tag: alle Maße | 2 | `FS-KOE#Ein Tag` | – | Datum | – | gebaut | |
| 162 | Zwei Tage vergleichen | 2 | `FS-KOE#Vergleichen` | – | – | – | gebaut | |
| 163 | Fortschrittsfotos aus drei Winkeln | 2 | `FS-KOE#Fotos` (nur wenn eingeschaltet) | – | – | – | teilweise | Ein Winkel. Nie in die Teller-Auswertung. |
| 164 | Vorher-nachher-Bild | 2 | `FS-KOE#Fotos` | – | – | – | gebaut | Entschieden 30.11.2026: gebaut. Knopf „Vorher-Nachher-Bild“ in der Fotokarte; das Bild entsteht nur auf dem iPhone, Gewicht nur auf Wunsch, Teilen nur über „Teilen“ mit Vorschau; im Schutzfall nie. |
| 165 | Tipps fürs Messen | 2 | `FS-KOE` (je Abschnitt) | – | – | – | gebaut | |
| 166 | Zyklus eintragen | 2 | `FS-KOE#Zyklus` (nur wenn eingeschaltet) | `FS-KOE#Einstellungen` | – | – | gebaut | Entschieden 30.11.2026: geprüft, gebaut, ab Werk aus (Karte „Zyklus“). |
| 167 | Schritte anzeigen | 2 | `FS-ALL#Schritte` | – | Zeitraum | – | teilweise | Nur aus Apple Health. |
| 168 | Apple Health in beide Richtungen | 3 | `AD-HEALTH` | – | – | – | gebaut | |
| 169 | Quelle je Datenart wählen | 3 | `AD-HEALTH#Vorrang` | – | – | – | gebaut | Lesen erlauben (`#Lesen`) und Vorrang (`#Vorrang`) sind zwei Prüfungen. |
| 170 | Eigene Eingabe geht vor | R | Regel (C4) | `AD-HEALTH` Erklärung | – | – | gebaut | |
| 171 | Abgleich von Hand | 3 | `AD-HEALTH` „Jetzt abgleichen" | – | – | – | gebaut | |
| 172 | Kein Verbrauch von der Uhr | R | Regel (C4) | `AD-QUEL` | – | – | gebaut | |
| 173 | Austausch mit Trainings-App | 3 | `AD-HEALTH` | – | – | – | entschieden, Ersatz | Entschieden 30.11.2026 (Streich-Liste A): Austausch über Apple Health. |
| 174 | Metrisch oder imperial | 3 | `AD-EINH` | – | – | – | gebaut | |
| 175 | Sprachen | 3 | `AD-EINH` | – | – | – | teilweise | Deutsch und Englisch. |
| 176 | Hell und dunkel | R | Regel (folgt dem iPhone) | – | – | – | gebaut | |
| 177 | iPad und Mac | – | kein Editor | – | – | – | fehlt | Bewusst außerhalb des Projekts (nur iPhone), kein Platzhalter. |
| 178 | Export kurz | 3 | `AD-EXP` | – | Umfang | – | teilweise | Trend, Verbrauch, Ziele fehlen. |
| 179 | Export ausführlich | 3 | `AD-EXP` | – | Umfang | – | teilweise | Maße, Ziele fehlen. |
| 180 | Alle Daten löschen | 3 | `AD-DEL` | – | – | – | gebaut | Ohne Konto: auf dem iPhone. |
| 181 | Auf neues Gerät mitnehmen | 3 | `AD-SICH-EIN` | `S-START` „Vorhandene Sicherung einlesen"; `AD-SICH` „Sicherung einlesen" | Modus | Reg. | teilweise | Lokale Sicherung steht fest (G-30). Offen ist nur ein Cloud-Weg wie bei MacroFactor (Streich-Liste B). Einlesen im ersten Start, Vorschau und Fehlerzustände fehlen; zweites iPhone ungeprüft. Fassung 3: „Entscheidung offen". |
| 182 | Eintrag-Zeile in Stilen | 3 | `AD-LEISTE` | – | – | – | teilweise | Ein Stil. |
| 183 | Kürzel-Blatt | 3 | `AD-LEISTE#Kürzel` | – | – | – | fehlt | |
| 184 | Leiste blendet beim Scrollen aus | 3 | `AD-LEISTE#Scrollen` | – | – | – | fehlt | |
| 185 | App-Symbol lange drücken | A | extern (C4) | `AD-SIRI` (Erklärung) | – | – | gebaut | Foto, Anders eintragen, Gewicht. |
| 186 | Widgets für den Startbildschirm | A | extern (C4) | `AD-WIDG` | – | – | teilweise | 2 von 4 Widgets (E-35). |
| 187 | Widgets für den Sperrbildschirm | A | extern (C4) | `AD-WIDG` | – | – | gebaut | Schutzmatrix gilt. |
| 188 | Essen auf der Uhr eintragen | A | extern (C4) | `AD-WATCH` | – | – | teilweise | Sprache mit KI fehlt. |
| 189 | Favoriten auf der Uhr | A | extern (C4) | – | – | – | teilweise | Gerichte fehlen. |
| 190 | Portion auf der Uhr ändern | A | extern (C4) | – | – | – | teilweise | Entfernen fehlt. |
| 191 | Tag auf der Uhr | A | extern (C4) | – | – | – | gebaut | |
| 192 | Zifferblatt-Anzeigen | A | extern (C4) | – | – | – | gebaut | |
| 193 | Gewicht auf der Uhr | A | extern (C4) | – | – | – | teilweise | Trend fehlt. |
| 194 | Hinweis zum Abgleich | 3 | `AD-ERI#Abgleich` | – | – | – | gebaut | |
| 195 | Abo-Laufzeiten | 3 | `AD-ABO` | – | – | – | teilweise | Laufzeiten und Preise nach Bezahlmodell. |
| 196 | Abo verwalten | 3 | `AD-ABO` „Verwalten" | – | – | – | gebaut | Über den Kern. |
| 197 | E-Mail und Passwort | – | kein Editor | – | – | – | entschieden, ohne eigene Zeile | Entschieden 30.11.2026 (Streich-Liste A): kein Konto, nichts nötig. |
| 198 | Wissen und Erklärungen | 3 | `AD-HILFE` | „Wie GainPlate rechnet" auf Detailseiten → `AD-QUEL` | Artikel | – | teilweise | Rund ein Dutzend Artikel. |
| 199 | Hilfe per Mail, Wunsch, Fehler | 3 | `AD-MELD` | – | – | – | teilweise | |
| 200 | Gemeinschaft | – | kein Editor | – | – | – | entschieden, lokal | Entschieden 30.11.2026 (Streich-Liste B): Hilfe in der App, kein Link-Platzhalter. |
| 201 | Newsletter und Fachartikel | – | kein Editor | – | – | – | entschieden, lokal | Entschieden 30.11.2026 (Streich-Liste B): Hilfe in der App, kein Link-Platzhalter. |
| 202 | Werbefrei, Datenwege | 3 | `AD-DATEN` | `S-ZUST` „Mehr dazu" | – | – | gebaut | Wortlaut nach A 9 statt „keine Datenweitergabe". |
| 203 | Kraft-Programm mit Steigerung | – | kein Menüpunkt | – | – | – | vorgemerkt später | Trainingstag-Vermerk bleibt (`PL-TRAIN`). |
| 204 | Programme selbst bauen | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 205 | Sätze erfassen | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 206 | Pausen-Timer | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 207 | Übungen mit Videos | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 208 | Studio-Profile, Scheibenrechner | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 209 | Auswertungen je Muskel | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 210 | Programme teilen | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| 211 | Ausdauer, Uhr, Health fürs Training | – | kein Menüpunkt | – | – | – | vorgemerkt später | |

### C2. Eigene Funktionen von GainPlate und offene Punkte

E-44 bis E-49 sind neu in Fassung 4 (aus den Vorgaben 3 bis 6 und Astras Abschnitt 2).

| Nr | Funktion | Eb. | Editor | Verknüpfungen | Kontext | Ausgang → zurück | Stand | Hinweis |
|---|---|---|---|---|---|---|---|---|
| E-01 | Ehrliche Spanne und Sicherheitsstufe | 1 | `FO-ERG` (Anzeige) | Anzeige in `TB-EIN`, `H`, Widget, Export | Ergebnis | – | gebaut | |
| E-02 | Höchstens eine Rückfrage je Teller | 1 | `FO-ERG` | – | Ergebnis | – | gebaut | |
| E-03 | Ergänzen und neu schätzen | 2 | `FO-KORR` | – | Ergebnis | Reg. | gebaut | |
| E-04 | Gegessen statt serviert | 1 | `FO-ERG` „Wie viel hast du gegessen?" | `EI-POR` | Ergebnis | – | teilweise | „Hälfte" bezieht sich immer auf die servierte Menge, auch beim späteren Berichtigen (G-25). Rest fotografieren fehlt. |
| E-05 | Herkunft je Wert | 2 | `TB-EIN#Herkunft` | Kurzform an jeder Zeile (Anzeige) | Eintrag | – | gebaut | |
| E-06 | Teller aufwerten (+ kcal mit Zahl) | 2 | `FO-ERG` Menü „…" › „Teller aufwerten" | – | Ergebnis | – | gebaut | Schutzfall: aus; zahlenarm: ohne Zahl (V3). |
| E-07 | Dein Tag: höchstens zwei Ideen, „Heute nichts vorschlagen" | 1 | `H` (situativer Schritt 6, zuschaltbare Karte) | `PL-VORL` | Platz nach Uhrzeit | Idee → `EI-POR`; „Heute nichts vorschlagen" ohne Nachteil | gebaut | Schutzfall: keine Ideen (V3). |
| E-08 | Wenig Appetit: eigene verträgliche Speisen | 2 | `PL-EIG` Markierung „Verträglich" am Objekt | `H` Dein Tag zeigt sie zuerst | Objekt | – | teilweise | Pflegeort neu (Astra). Code: feste Liste „Trinkbares zuerst". |
| E-09 | Wochenplan | 2 | `PL-WO` | `PL` „Heute essen" (Anzeige) | Woche | Reg. | gebaut | Vorschläge sind keine Planpositionen (V2). |
| E-10 | Rezepte mit Zubereitung und Filtern | 2 | `PL-REZ` | – | Filter | Reg. | gebaut | 48 Gerichte im Code; Zahl nicht in der Beschriftung. |
| E-11 | Einkaufsliste nach Ladenbereichen | 2 | `PL-EINK` | `PL-WO` „Einkaufsliste" | Woche | – | gebaut | |
| E-12 | Das esse ich nicht | 2 | `PL-NICHT` | `PL-WO` „Plan anpassen" | – | – | gebaut | Code: liegt im Profil-Teil. |
| E-13 | Feste Mahlzeiten einplanen | 3 | `PL-PLAN` | `PL-FEST`; `TB` „+" an künftigem Tag | Tag, Platz, Wiederholung | Reg. | teilweise | Wiederkehrend, Name ohne Werte und Folgen-Vorschau fehlen (G-38). |
| E-14 | Schutz mit Vorrangregel | R | Regel V3 | `AD-ES`; `PL` Hilfe oben im Schutzfall | – | – | teilweise | Fassung 3: „gebaut". Vorrang gebaut; Matrix über alle Ausgaben fehlt teilweise. |
| E-15 | Altersgrenze 18 | S | `S-FRAGE` | `AD-SICH-EIN` (Alter aus der Sicherung) | – | – | gebaut | |
| E-16 | Erinnerungen Essen und Wiegen | 3 | `AD-ERI` | `S-FRAGE` (Angebot) | – | – | teilweise | **Werkseinstellung aus (verbindlich)**, im Fragebogen angeboten. Eigene Uhrzeit, Pause fehlen. |
| E-17 | Persönliche Appetit-Zeiten | 3 | `AD-ERI#Appetit` | – | – | – | fehlt | |
| E-18 | Siri: fotografieren, Heute, „Wie steht mein Tag" | A | extern (C4) | `AD-SIRI` | – | – | gebaut | |
| E-19 | Siri „Essen eintragen" | A | extern (C4) | `AD-SIRI` | – | – | fehlt | |
| E-20 | Etikett auf dem iPhone lesen | 3 | `EI-ETI` | – | – | – | gebaut | Ohne Senden. |
| E-21 | Rettungsweg bei Fehler | R | Regel V1 (Zustand F) | → `EI#Suchen` | – | – | gebaut | |
| E-22 | Rückgängig nach Eintragen und Löschen | R | Regel V1 (Leiste über der Menüleiste) | – | – | – | gebaut | Gemeinsames Muster, kein Editor. |
| E-23 | Heute wieder (Menge anpassbar) | 2 | `TB-EIN` „Heute wieder" | – | Eintrag | → `EI-POR` (heute, Platz des Originals) | gebaut | Original bleibt. Nicht „Oft gegessen". |
| E-24 | Zu gestern verschieben | 2 | `TB-EIN` „Zu gestern" | – | Eintrag | – | gebaut | Getrennt von der Gestern-Frage (115). |
| E-25 | Quellen und Methoden | 3 | `AD-QUEL` | „Wie GainPlate rechnet" auf Detailseiten | Artikel | – | gebaut | |
| E-26 | Abzeichen | 2 | `FS-ABZ` | – | – | – | gebaut | **Werkseinstellung an** (Vorgabe 10, Ausnahme zu Astra). **Im Schutzfall überall aus**: Sammlung, Suche, Direktlink, Mitteilungen; gespeicherte bleiben erhalten. Etappen: `FS-GEW#Zielfortschritt` (135). |
| E-27 | Ziel sperren | 2 | `PL-ZUST` | – | – | – | gebaut | |
| E-28 | Halten und Pause | 2 | `PL-ZUST` | – | – | – | gebaut | „Zunehmen pausieren" ≠ „Zielprüfung aussetzen" (142). |
| E-29 | Zwei Wege: Muskeln oder Gewicht zurückgewinnen | S | `S-FRAGE` | `PL-ZIEL#Weg` | – | – | teilweise | Pflege des Wegs in `PL-ZIEL`. |
| E-30 | Bericht fürs Arztgespräch | 2 | `FS-BER#Arzt` | `AD` Zeile „Bericht fürs Arztgespräch" | Zeitraum | Vorschau → Teilen | fehlt | |
| E-31 | Zahlenarme Ansicht | 3 | `AD-ZAHL` | `S-FRAGE` (Angebot); im Schutzfall automatisch | – | – | fehlt | Nicht vertagt (F5). |
| E-32 | Teilen-Karte eines Ergebnisses | 2 | `FO-ERG` Menü „…" › „Teilen" | – | Ergebnis | Vorschau; Nährwerte nur, wenn eingeblendet | gebaut | |
| E-33 | Wasser mit einem Tipp | 2 | `FS-ALL#Wasser` („Wasser eintragen", der eine Dialog) | `H` Teil „Wasser" (+1 Glas, nur wenn eingeschaltet) | Tag | – | fehlt | Wasser und Wasserziel Werkseinstellung aus. |
| E-34 | Schrittziel und Schritte von Hand | 2 | `FS-ALL#Schritte` | – | Tag | – | fehlt | Schrittziel Werkseinstellung aus. Keine Kalorien-Gutschrift. |
| E-35 | Vier Widgets mit Vorschau | A | extern (C4) | `AD-WIDG` | – | – | teilweise | Gebaut: „Mein Tag", „Foto". Fehlt: „Diese Woche", „Schnell eintragen". |
| E-36 | Vibration ein/aus | 2 | `AD` Schalter in der Zeile | – | – | – | fehlt | |
| E-37 | Mahlzeitenanteile am Tagesziel | 2 | `PL-ZB#Anteile` | – | – | – | fehlt | |
| E-38 | Mahlzeitenplätze ergänzen und umbenennen | 2 | `TB-DAR#Plätze` | – | – | – | fehlt | G-40. |
| E-39 | Hilfe-Center mit Suche und App-Karte | 3 | `AD-HILFE` | – | – | – | gebaut | App-Karte aus B abgeleitet (V5). |
| E-40 | Einstellungen und Funktionen durchsuchen | 2 | `AD` (Suche) | – | Suchwort | Treffer → Anker des Editors | teilweise | Gebaut in F2; Nachbesserung F-A 2. Aus C abgeleitet (V5). |
| E-41 | Trainingstag-Vermerk und Zuschlag | 2 | `PL-TRAIN` | `H` Tageskarte (Anzeige) | – | Reg. | gebaut | |
| E-42 | Was dein iPhone verlässt (Datenblatt) | 3 | `AD-DATEN` | `S-ZUST` „Mehr dazu" | – | – | gebaut | Wortlaut nach A 9 anpassen. |
| E-43 | Portion mit dem Tiefensensor | – | kein Menüpunkt | – | – | – | vorgemerkt später | |
| E-44 | Planposition am Tag: „Gegessen eintragen" oder „Entfällt" | 1 | `TB` Zeile der Planposition | `H` situativer Schritt 2 | Tag, Platz, Planposition | „Gegessen eintragen" → `EI` bzw. `EI-POR` (vorbelegt); die Buchung ersetzt die Planzeile. „Entfällt" → Planposition entfallen | fehlt | Neu (Vorgabe 4). |
| E-45 | Erfassungsstand des Tages | 2 | `TB-STAND` | `H` Gestern-Frage; `TB` Lücke; `FS-ABG-GR` „Klären" | Tag | Reg. | teilweise | Neu als eigene Funktion. Code: Status unter „Tag als Summe". |
| E-46 | Grundlage ansehen je Wiegung und Tag | 3 | `FS-ABG-GR` | `FS-WIEG` nach Speichern „Im Wochen-Abgleich ansehen" | Prüfzeitraum, Wiegung | Reg. | teilweise | Neu (Vorgabe 6). Code: Zähler nennt Tage, Wiegungen, Grund; „berücksichtigt, weil …" je Wiegung fehlt. |
| E-47 | Situativer Schritt auf Heute | 1 | `H` | – | heute | je Schritt (B1) | fehlt | Neu (Vorgabe 5). |
| E-48 | Letzter Eintrag „Im Tagebuch prüfen" | 1 | `H` (Anzeige) | → `TB-EIN` | Eintrag | – | teilweise | Code: letzte drei Mahlzeiten. |
| E-49 | Foto-Kontingent erreicht | R | Regel V1 (Zustand K) | `AD-ABO` | – | → `EI#Suchen` | teilweise | Wortlaut neutral; Umfang nach Bezahlmodell. |
| O-1 | Liga | – | kein Platz in der App | – | – | – | Entscheidung offen | Frage 6 an den Inhaber. |
| O-2 | Freunde | – | kein Platz in der App | – | – | – | Entscheidung offen | Frage 6. |
| O-3 | Challenges | – | kein Platz in der App | – | – | – | Entscheidung offen | Frage 6. |
| O-4 | Einladungsprämie | – | kein Platz in der App | – | – | – | Entscheidung offen | Frage 6. |

### C3. Pflichtpunkte G-24 bis G-45

| Nr | Pflicht | Eb. | Editor bzw. Ort | Verknüpfungen | Stand | Hinweis |
|---|---|---|---|---|---|---|
| G-24 | Buchungsregel: genau eine Buchung, Menge vorher bestätigen | R | V1 | alle Quellen | teilweise | Fassung 3: „gebaut". Neu dazu: Tag und Platz sichtbar am Ergebnis; Kamera verweigert. Text D-29 noch falsch. |
| G-25 | Jeder Eintrag bewahrt seine Geschichte | R | `TB-EIN` | Sicherung | teilweise | Menge und Einheit je Eintrag nicht durchgängig gespeichert. |
| G-26 | Datenwege und Zustimmung | R | `S-ZUST` | `AD-DATEN` | gebaut | Prüfen, dass auch vor dem ersten Beschreiben gefragt wird. |
| G-27 | Foto-Abnahme mit Resten | – | Prüfung | – | fehlt | G-15 nicht bestanden. |
| G-28 | Einzel- und Sammelbuchung, eigenes Produkt | 2 | `EI`, `EI-TEL` | `H` Eintrag-Zeile | gebaut | |
| G-29 | Berichtigen (Menge, Zeit, Tag, Gewicht) | 2 | `TB-EIN` (Essen); `FS-WIEG` (Gewicht) | – | gebaut | Zwei Objekte, zwei Editoren; Rückgängig ist ein gemeinsames Muster (E-22). |
| G-30 | Sicherung | 3 | `AD-SICH`, `AD-SICH-EIN` | `S-START` | teilweise | Fassung 3: „gebaut". Einlesen im ersten Start, Vorschau, Fehlerzustände fehlen; zweites iPhone offen. |
| G-31 | Nährwerte ehrlich summieren | R | `FS-NAE` | `TB` | gebaut | |
| G-32 | Schutz mit Vorrangregel | R | V3 | – | teilweise | Wie E-14. |
| G-33 | Ziel und Plan ohne Fragebogen | 2 | `PL-ZIEL` | – | teilweise | „Gilt ab …" fehlt. |
| G-34 | Kauf und Hilfe als Zustände | 3 | `AD-ABO`; `AD-HILFE` | – | teilweise | Abläufe am Gerät offen. |
| G-35 | Abnahme am Gerät | – | Prüfung | – | fehlt | |
| G-36 | Liste als Abnahmeverzeichnis | – | diese Karte, Teil C | – | teilweise | Belege künftig an die Funktions-ID. |
| G-37 | Kosten- und Ausfallgrenze | – | Betrieb | – | teilweise | Ausfallverhalten = Zustand F in V1. |
| G-38 | Mahlzeit fest einplanen | 3 | `PL-PLAN` | `PL-FEST`; `TB` „+" künftig | teilweise | Wie E-13. |
| G-39 | Kein passendes Gericht | 2 | `PL-WO` | `PL-REZ` | teilweise | Platz fällt im Wochenplan still weg; Soll: Grund, „Filter ändern", „Eigenes Gericht" (`PL-GER`). |
| G-40 | Eintragen kennt den Zusammenhang | R | V1 | `TB` „+", `H` | teilweise | „+" auf Heute ohne Platz lebt (D-25); Plätze umbenennen fehlt. |
| G-41 | Gewicht berichtigen, wo die App es verlangt | 3 | `FS-WIEG` über `FS-ABG-GR` | – | teilweise | Fassung 3: „gebaut". „Grundlage ansehen" je Wiegung fehlt (E-46). |
| G-42 | Kalender mit Zuständen | 2 | `TB-KAL` | – | teilweise | Zustände nach V2. |
| G-43 | Rezepte nach Auswahlqualität | 2 | `PL-REZ` | – | teilweise | 48 Gerichte; Musterwochen-Prüfung fehlt. |
| G-44 | Widerspruchsfreie Bauanweisung | – | diese Karte | – | teilweise | Fassung 4; Freigabepunkt in E. |
| G-45 | Randzustände in der Abnahme | – | Prüfung | – | fehlt | Liste in E. |

### C4. Regeln und externe Auslöser (getrennt von den Funktionen)

**Regeln** (kein eigener Editor, geprüft in E):

| Regel | Funktionen | Gilt wo | Geprüft durch |
|---|---|---|---|
| Buchungsvertrag | G-24, G-28, G-40, E-21, E-22, E-49 | jede Buchung | V1, Aufgaben a und b in E |
| Geschichte des Eintrags | G-25 | `TB-EIN`, Sicherung, Export | Aufgabe b |
| Tageszustände getrennt | 55, 112, 114, 115, E-44, E-45 | `TB`, `TB-KAL`, `FS-ABG-GR` | V2, Aufgabe d |
| Schutzmatrix | E-14, G-32 | jede Ausgabe | V3, Zustandsmatrix in E |
| Datenwege und Zustimmung | G-26, 202 | `S-ZUST`, `AD-DATEN` | A 9 |
| Ehrlich summieren, Lücken sind unbekannt | G-31, 126 | `FS-NAE`, `FS-ABG` | Test |
| Eigene Eingabe geht vor | 170 | Apple Health | Test |
| Kein Verbrauch von der Uhr | 172 | `FS-VB` | Test |
| Symbole, hell und dunkel | 88, 176 | überall | Bildschirmfotos |

**Externe Auslöser** (jeder öffnet eine Seite aus C0 oder ist eine reine Ausgabe ohne Seite – Siri-Antwort, eigene Uhr-Seiten; vor dem Anzeigen und Auslösen läuft die Schutzprüfung V3):

| Auslöser | Was | Öffnet | Kontext | Rücksprung |
|---|---|---|---|---|
| App-Symbol lange drücken (185) | „Foto" · „Anders eintragen" · „Gewicht" | `FO-KAM` · `EI#Suchen` · `FS-WIEG` | heute, Platz nach Uhrzeit · dito · Datum heute | nach Buchen bzw. Speichern: Heute |
| Widget „Mein Tag" (186, 187) | Anzeige Tagesstand | `H` | heute | – |
| Widget „Foto" | Kamera | `FO-KAM` | heute, Platz nach Uhrzeit | Heute |
| Widget „Diese Woche" (E-35) | Anzeige Woche gegen Essensziel | `FS-ESS` | Zeitraum diese Woche | – |
| Widget „Schnell eintragen" (E-35) | Suchen, Strichcode | `EI#Suchen` / `EI#Strichcode` | heute, Platz nach Uhrzeit | Heute |
| Siri „Teller fotografieren", „Heute" (E-18) | | `FO-KAM`, `H` | heute | – |
| Siri „Wie steht mein Tag" (E-18) | gesprochene Antwort | – | heute | Inhalt nach V3 |
| Siri „Essen eintragen" (E-19) | ohne Text / mit Text | `EI#Suchen` / `EI#Beschreiben` (Zustimmung) | heute, Platz nach Uhrzeit | Heute |
| Apple Watch (188–193) | eintragen (Zahl, Favorit), Portion, Tag, Zifferblatt, Gewicht | Uhr-Seiten; Buchung nach V1 | heute, Platz nach Uhrzeit, Portion bestätigen | Uhr-Tag |
| Mitteilungen (E-16, 194) | Essen · Wiegen · Abgleich | `EI` · `FS-WIEG` · `FS-ABG` | Platz der Erinnerung · heute · Prüfwoche | Heute |
| Direktlinks | nur auf IDs aus C0 | Ziel-ID | wie übergeben | Ziel gesperrt oder unbekannt: Heute mit neutraler Zeile, keine gesperrte Ausgabe |

---
## V. Verträge, Schutzmatrix, Voreinstellungen, Suche

### V1. Buchungsvertrag (Foto, Scanner, Suche, Favorit, Idee, Teller)

Ein Vertrag für jede Quelle. Was hier steht, gilt auch für Schnellwert, Beschreiben, „Heute wieder", Planposition und Uhr.

| Feld | Regel |
|---|---|
| **Zieltag** | Kommt aus dem Einstieg (Tabelle unten). **Immer sichtbar** als Kopf „Für: Heute · Mittag ▾" an Ergebnis (`FO-ERG`), Eintragen (`EI`), Portion (`EI-POR`) und Teller (`EI-TEL`). **Vor dem Buchen ändert der Kopf nur den Entwurf**; ein gespeicherter Eintrag wird nur in `TB-EIN` verschoben (60). Im Modus *eintragen* ist ein künftiger Tag im Kopf nicht wählbar (Hinweis „Für einen künftigen Tag planen" → `PL-PLAN`). Im Modus *für Planung auswählen* (aus `PL-PLAN`) gelten Tag und Platz der Planposition; die Portion zeigt „Auswählen" und bucht nie. |
| **Platz** | Übernommen („+" am Platz, Planposition, Mitteilung) oder nach Uhrzeit aus den Zeitfenstern der Mahlzeitenplätze (E-38). Immer sichtbar und änderbar wie der Tag. |
| **Uhrzeit** | Jetzt; Rettungsweg: Zeit des Versuchs; Mediathek: Aufnahmezeit; Stunden-„+": diese Stunde. |
| **Portion** | Wird **immer** vor dem Buchen bestätigt; die gemeinsame Regel ist *Bestätigung vor Buchung*, nicht ein bestimmter Bildschirm (Ergebnis: „Wie viel hast du gegessen?"; Schnellwert: im Reiter selbst; Teller: `EI-TEL`; sonst `EI-POR`). Gespeichert werden Menge, Einheit, Anteil von der servierten Menge (G-25). „Schnell" (65) schließt nur das Blatt danach. |
| **Herkunft** | Foto, Strichcode, Datenbank, Eigenes, Beschreiben, Schnellwert; je Wert sichtbar (E-05). |
| **Einmal buchen** | „Ins Tagebuch eintragen" bucht genau einmal; die Taste wird danach zu „Eingetragen". Doppeltes Tippen erzeugt keinen zweiten Eintrag. |
| **Rückgängig** | Leiste über der Menüleiste: „Eingetragen in Mittag · Rückgängig · Ansehen" („Ansehen" → `TB-EIN`, freiwilliger Abzweig, kein automatischer Rücksprung). **Teller:** ein „Rückgängig" entfernt alle Teile dieser Buchung zusammen. **Erledigte Planposition:** „Rückgängig" entfernt den Eintrag und setzt die Planposition wieder auf „offen". **„Entfällt"** hat ebenfalls „Rückgängig" (zurück auf „offen"). |
| **Spätere Korrektur** | Immer **derselbe** Eintrag in `TB-EIN`. Kein neues Schätzen und kein zweites Buchen nötig. Bild, ursprüngliche Schätzung und gegessener Anteil bleiben. |
| **Planposition** | Wird über „Gegessen eintragen" gebucht. Die **Planpositions-ID** wird über `EI` bis `EI-POR` durchgereicht; der Eintrag ersetzt die Planzeile, die Planposition gilt als erledigt. Kein zweiter Eintrag. Wird der Eintrag später gelöscht, ist die Planposition wieder „offen". |

| Quelle | Einstiege | Tag und Platz | Bestätigt in | Nach dem Buchen |
|---|---|---|---|---|
| Foto | Mittelknopf, Widget, Siri, App-Symbol | heute vorbelegt, Platz nach Uhrzeit; anderer Aufnahmetag (Mediathek) wird angeboten, nie still gesetzt | `FO-ERG` | zurück zum öffnenden Reiter, Leiste; „Heute ansehen" |
| Strichcode | Heute „Strichcode", Tagebuch „+", Widget | aus dem Einstieg | `EI-POR` | Blatt bleibt offen (Werkseinstellung „mit Überblick"); „Fertig" → zurück zum Einstieg |
| Suche, Beschreiben, Schnellwert | Heute, Tagebuch „+", Siri, Widget | aus dem Einstieg | `EI-POR` (Schnellwert: im Reiter selbst) | wie Strichcode |
| Favorit, oft gegessen | Leiste in `EI#Suchen`, Heute-Teil, Uhr | aus dem Einstieg | `EI-POR` mit zuletzt bestätigter Portion | wie Strichcode |
| Heute wieder | `TB-EIN` | heute, Platz des Originals | `EI-POR` | zurück zu `TB` heute |
| Idee | Heute „Dein Tag", Rezept „Jetzt eintragen" | heute, Platz nach Uhrzeit | `EI-POR` | zurück zur Idee bzw. zum Rezept, Leiste |
| Planposition | „Gegessen eintragen" (Tagebuch, Heute) | Tag und Platz der Planposition | `EI-POR` (mit Inhalt) bzw. `EI` (nur Name) | zurück zu `TB` an diesem Tag |
| Teller | `EI-TEL`, `FO-ERG` „Zum Teller" | einmal am Teller festgelegt, gilt für alle Teile | `EI-TEL` | ein Eintrag je Teil, als eine Mahlzeit gruppiert |

**Sonderzustände** (jeder mit eigenem Bildschirm-Zustand, **ohne erfundene Zahl**; der Rettungsweg zur Suche gilt in allen vier Fällen, nicht nur bei F):

| Zustand | Foto | Strichcode | Beschreiben |
|---|---|---|---|
| **Kamera verweigert** | „Kamera ist aus · In Einstellungen erlauben" und „Ohne Foto eintragen" → `EI#Suchen` mit Kontext | „Kamera ist aus" und „Nummer eintippen" → `EI#Suchen`; nie erneut den Scanner | – |
| **Z: Zustimmung abgelehnt** | → `EI#Suchen` mit Kontext | nicht betroffen | Reiter erklärt, warum, mit „Zustimmung geben" |
| **F: keine Auswertung, Fehler, kein Netz** | „Konnte nicht ausgewertet werden" · „Erneut versuchen" · Rettungsweg → `EI#Suchen` (Uhrzeit des Versuchs, Platz) | Datenbank ohne Netz: eigene, zuletzt, Favoriten gehen weiter, Hinweis | wie Foto |
| **Unbekannter Code** | – | → `EI-ETI` → `PL-LM` speichern → zurück in **dieselbe** Portion mit Tag und Platz | – |
| **K: Foto-Kontingent erreicht** | „Deine Foto-Schätzungen für diesen Zeitraum sind genutzt. Du kannst weiter von Hand eintragen." → `EI#Suchen`. Umfang nach Bezahlmodell; kein Zähler, kein „nur noch heute", im Schutzfall kein Kaufhinweis | – | wie Foto |

### V2. Planung und Tageszustände (vier getrennte Dinge)

| Ding | Was es ist | Entsteht durch | Editor | Zählt als gegessen? | Wo sichtbar |
|---|---|---|---|---|---|
| **Planposition** | Vorhaben an Tag und Platz: Name, Inhalt **optional** (Lebensmittel oder Gericht mit Werten, oder nur ein Name ohne Werte wie „Restaurant"), einmal oder wöchentlich | `PL-PLAN` (aus Feste Mahlzeiten, Tagebuch „+" an künftigem Tag, Wochenplan „Einplanen", Einfügen in künftige Tage) | `PL-PLAN` | **Nein**, nie | `TB` als „Geplant: …"; Kalender Plan-Punkt; Heute Schritt 2 am Tag; Plan „Heute essen" |
| **Gegessen (Eintrag)** | Was tatsächlich gegessen wurde | nur über V1 | `TB-EIN` | Ja | `TB`, Summen, Auswertungen |
| **Erfassungsstand** | Wie vollständig ein Tag eingetragen ist | automatisch: „nicht erfasst" (nichts, keine Angabe), „teilweise" (Einträge, nicht bestätigt); von Hand: „vollständig", „unvollständig", „nichts gegessen" (nur vergangene Tage, rückblickend, mit Bestätigung „Ich habe an diesem Tag nichts gegessen") | `TB-STAND` | – | `TB` als Wort; Kalender als Zeichen und Wort; `FS-ABG-GR` |
| **Tagessumme** | Eine Buchung für den ganzen Tag, wenn nur die Summe bekannt ist | `TB-SUM` | `TB-SUM` | Ja (ersetzt nach Bestätigung die Einzelwerte, nie addiert); setzt den Stand auf „vollständig" | `TB` |

Regeln:
- **Planposition am Tag:** ab dem geplanten Tag zeigt die Zeile „Gegessen eintragen" und „Entfällt". „Gegessen
  eintragen" bucht nach V1; die Planzeile verschwindet zugunsten des Eintrags. „Entfällt" markiert sie als entfallen.
  Bleibt sie offen, steht sie nach dem Tag grau als „geplant, nicht eingetragen" da und ändert weder Summe noch
  Erfassungsstand.
- **Vorschau beim Einplanen** („Was das für den Rest bedeutet"): mit Werten „Für die anderen Mahlzeiten bleiben etwa …"
  (Spanne; nicht zahlenarm, nicht im Schutzfall); ohne Werte „Ohne Werte geplant. Dein Tagesziel bleibt gleich; nach dem
  Essen trägst du ein, was du hattest." **Kein rechnerischer Ausgleich** vorher oder danach.
- **Wochenplan-Vorschläge** sind keine Planpositionen, bis man „Einplanen" wählt. Für Plätze mit Planposition schlägt
  der Wochenplan nichts vor.
- **Kein „Fastentag".** „Nichts gegessen" gibt es nur rückblickend, nie für heute oder die Zukunft, nie als Serie, nie
  als Aufforderung. Unbekannt ist nie null. Kein Ausgleich am Folgetag.
- **Kalender** (`TB-KAL`) zeigt den Erfassungsstand als Zeichen und Wort (fünf Werte), dazu getrennt einen Plan-Punkt
  und einen Wiege-Punkt. „Geplant" ist kein Erfassungsstand; ein Tag kann geplant **und** teilweise erfasst sein.
**Konfliktfälle (verbindlich):**

| Fall | Verhalten |
|---|---|
| „Nichts gegessen" an einem Tag mit Einträgen | Nicht wählbar; `TB-STAND` zeigt den Grund „An diesem Tag gibt es Einträge". |
| Eintrag kommt an einen Tag, der „nichts gegessen" ist | Vor dem Buchen Hinweis; nach dem Buchen wird der Stand automatisch „teilweise" (mit Rückgängig). |
| Nachtragen an einem Tag mit Tagessumme | Nie addieren. Vor dem Buchen Wahl: „Summe anpassen" (→ `TB-SUM`, Eintrag nicht gebucht) oder „Summe durch einzelne Einträge ersetzen" (Summe wird entfernt, Eintrag gebucht, Stand „teilweise"). |
| Tagessumme an einem Tag mit Einträgen | Bestätigung „Ersetzt 5 Einträge"; die Einträge bleiben im Rückgängig und in der Sicherung erhalten, zählen aber nicht. |
| Planposition storniert vor dem Tag | „Löschen" in `PL-PLAN`; bei wöchentlich: „Nur dieses Mal" oder „Ganze Reihe beenden". |
| Planposition am Tag „Entfällt" | Nur dieses Vorkommen; Rückgängig möglich; nichts gebucht. |
| Eintrag einer erledigten Planposition gelöscht | Planposition wieder „offen". |
| „Vollständig" gesetzt, danach neuer Eintrag | Stand bleibt „vollständig"; kein Rückfrage-Druck. |

- **Wochen-Abgleich** rechnet mit „vollständig", „nichts gegessen" und Tagessummen; „teilweise", „unvollständig" und
  „nicht erfasst" gelten als unbekannt (126).

### V3. Schutzmatrix (gilt vor dem Anzeigen und vor dem Auslösen)

**Zustände:** *Normal*. *Wenig Appetit* (Angabe im Fragebogen, änderbar in `PL-VORL`; ist keine Essstörung und sperrt
keine freiwillige Unterstützung). *Zahlenarm* (`AD-ZAHL`, frei wählbar: keine Kalorien- und Nährstoffzahlen, keine
Reste und Differenzen; Gewicht nur auf der Seite Gewicht). *Schutzfall* (Essstörungs-Hinweis aus dem Kern; schaltet
Zahlenarm fest ein; beenden nur bewusst in `AD-ES`).

**Vorrangvertrag (einer für alles):**
1. Die Zustände sind **Bündel von Einschränkungen**, keine bloße Rangfolge. Sind mehrere aktiv, gelten ihre
   Einschränkungen **zusammen**; widersprechen sich zwei, gilt die strengere. Beispiel: wenig Appetit und zahlenarm →
   verträgliche Speisen zuerst **und** keine Zahlen.
2. **Schutzfall vor allem:** Er schlägt Personalisierung, Suche, zugeschaltete Teile, Direktlinks und frühere
   Einstellungen, auch eingelesene. **Auf Heute zeigt er die Hilfe als einzigen Schritt; eine fällige geplante Mahlzeit
   bleibt im Tagebuch** (mit „Gegessen eintragen" / „Entfällt").
3. **Schutz sperrt Anzeigen und Auslösen.** Im Schutzfall nicht möglich: Zielvorschlag „Übernehmen" (`FS-ABG`),
   Tempo über die Grenze erhöhen (`PL-ZIEL`), Bilanz wieder einschalten (`FS-VB`), Körperfotos, Vorher-nachher, Wasser-
   oder Schrittziel einschalten, Abzeichen einschalten, „Teller aufwerten", Rezeptfilter „viel …". Eine früher
   eingeschaltete Schrittverrechnung (121) wirkt nicht. Gesperrte Tasten erscheinen nicht; wo ein Platz leer bliebe,
   steht ein ruhiger Satz mit Hilfe-Verknüpfung.
4. **Prüfzeitpunkt:** vor dem Zeichnen jeder Seite, jedes Widgets, jeder Uhr-Anzeige, jeder Siri-Antwort, jedes
   Suchtreffers und Direktlinks, und vor dem Planen jeder Mitteilung. Beim **Einlesen einer Sicherung** gilt der
   Schutzstand vor der ersten Anzeige; eingelesene Einstellungen werden danach gefiltert.
5. **Wechsel:** Widgets und Uhr sofort neu laden, geplante Mitteilungen neu planen oder löschen, offene Seiten neu
   zeichnen – auch ein offenes Foto-Ergebnis oder eine offene Export-Vorschau. **Schutzende** nur bewusst in `AD-ES`;
   danach gelten wieder die eigenen Einstellungen (nichts wird automatisch eingeschaltet, was im Schutzfall gesperrt war,
   außer es war vorher an).

| Ausgabe | Normal | Wenig Appetit | Zahlenarm | Schutzfall |
|---|---|---|---|---|
| Heute: Tageskarte | gegessen (kcal, Eiweiß), „noch etwa …" als Spanne | wie normal, ruhige Farben, kein Rot | gegessen als Mahlzeiten („3 Mahlzeiten eingetragen"), keine Zahlen | wie zahlenarm, ruhige Karte mit Hilfe |
| Heute: situativer Schritt | Vorrangliste B1 | Idee zeigt eigene verträgliche Speisen zuerst; kein Trinkhinweis | ohne Zahlen | **nur** Schritt 1 (Hilfe); geplante Mahlzeit bleibt im Tagebuch; keine Gestern-Frage, kein Wiegen, keine Idee |
| Tagebuch: Summen, Rest, Überschreitung | Spanne, Rest; Überschreitung nicht hervorgehoben | wie normal | Einträge mit Namen und Menge, keine Summen | wie zahlenarm; keine Rest-, Differenz-, Aufholzahlen |
| Foto-Ergebnis, Teller aufwerten | Wert mit Spanne; Aufwerten im Menü „…" | Aufwerten als Angebot; „Ein halber Teller ist eine gültige Buchung" | Portion und Teile ohne kcal | wie zahlenarm; kein Aufwerten, keine Optimierungsaufforderung |
| Eintragen, Suchtreffer | kcal je Treffer | wie normal | ohne kcal | ohne kcal; keine Filter „viel …" |
| Ideen, Wochenplan, Rezepte | normal; „Gerichte mit viel …" | verträgliche Speisen zuerst; „Heute nichts vorschlagen" ohne Nachteil | ohne Zahlen | keine Ideen, kein „Gerichte mit viel …", kein Ausgleich nach Restaurant; Wochenplan nur auf Wunsch, ohne Zahlen |
| Fortschritt: Trend, Prognose, Zieldatum, Etappen | mit Grundlage; Prognose nur bei belastbarer Grundlage | wie normal | Richtung in Worten, kein Datum | kein Trend, keine Prognose, kein Zieldatum, keine Prozent-Etappen; eine gewünschte Wiegung bleibt sachlich möglich |
| Wochen-Abgleich | Vorschlag mit Grundlage | wie normal | ohne Zahlen | ausgesetzt, Hinweis auf Hilfe |
| Verbrauch und Bilanz | Modul aus; wenn an: Spanne | wie normal | Seite zeigt nur Erklärung | ausgeblendet, auch kein Verbrauch |
| Nährstoffe | Werte | wie normal | Worte statt Zahlen (viel / wenig / unbekannt) | ausgeblendet |
| Körper: Fotos, Vorher-nachher, Zyklus | aus; wenn an: normal | wie normal | Maße ohne Vergleich | Fotos und Vergleiche ausgeblendet; Daten bleiben gespeichert |
| Alltag: Wasser, Schritte | aus; Ziele aus | kein Trinkziel, keine Trinkaufforderung neben der nächsten Mahlzeit | ohne Zahlen | keine Ziele, keine Aufforderungen |
| Abzeichen (Serien offen, nicht sichtbar) | Abzeichen an | wie normal | Abzeichen ohne Zahlen | **überall aus**: Sammlung, Suche, Direktlink, Mitteilungen; gespeicherte bleiben erhalten |
| Plan: Kopf | Ziel, Tempo, Datum (wenn belastbar) | wie normal | Ziel in Worten | Hilfe-Karte zuerst; Haupt „Hilfe und Unterstützung"; Tempo begrenzt |
| Zielregler (`PL-ZIEL`) | Empfehlung und Bereich | wie normal | Tempo in Worten (ruhig / mittel) | Tempo begrenzt, kein Zieldatum, Übernehmen nur innerhalb der Grenze |
| Zielverlauf (`PL-ZV`) | Fassungen mit Werten | wie normal | Fassungen mit Datum, ohne Zahlen | nur Datum und Art der Änderung |
| Essverlauf (`FS-ESS`), Wochenkachel, Widget „Diese Woche" | Säulen gegen Essensziel, „noch offen" | wie normal | Tage als eingetragen / teilweise, keine Zahlen | wie zahlenarm, kein „noch offen", keine Ziel-Linie |
| Eintrag, Portion, Teller (`TB-EIN`, `EI-POR`, `EI-TEL`) | Werte, Herkunft, Spanne | wie normal | Name, Menge, Herkunft; Werte auf Tippen | Name und Menge; keine Werte, keine Summe |
| Kalender (`TB-KAL`) | Stand, Plan-Punkt, Wiege-Punkt | wie normal | wie normal | Stand und Plan-Punkt; kein Wiege-Punkt, keine Farben für „unvollständig" |
| App-Karte, Widget-Vorschau (`AD-HILFE`, `AD-WIDG`) | alles laut B | wie normal | Vorschau ohne Zahlen | gesperrte Teile fehlen in Karte und Vorschau |
| Einstellungs- und Hilfe-Suche | Treffer laut C | wie normal | Treffer führen auf zahlenarme Seiten | keine Treffer auf ausgeblendete Ausgaben (Bilanz, Aufwerten, Serien, Prognose); Hilfe immer |
| Direktlink | Ziel öffnen | wie normal | Ziel in zahlenarmer Form | gesperrtes Ziel → Heute mit neutraler Zeile |
| Widget Startbildschirm | Zahlen nach Wahl | wie normal | ohne Zahlen | ohne Kalorien- und Gewichtsangaben; nur „Eintragen" |
| Widget Sperrbildschirm | **ohne Zahlen**, Zahlen nur nach Wahl | wie normal | ohne Zahlen | ohne Zahlen |
| Siri „Wie steht mein Tag" | „etwa 1.800 kcal, noch etwa 600 bis 800" | sanfter Wortlaut | „Du hast heute drei Mahlzeiten eingetragen." | wie zahlenarm |
| Apple Watch (Tag, Zifferblatt, Gewicht) | Zahlen | wie normal | ohne Zahlen | ohne Zahlen, kein Gewichtstrend |
| Mitteilungen | alle Werkseinstellung aus; nur nach Wahl | keine Trinkaufforderungen | ohne Zahlen | keine Wiege-, Abgleich-, Abzeichen-Mitteilungen; Essens-Erinnerung nur, wenn ausdrücklich gewählt, neutral |
| Teilen, Export, Arztbericht, Import-Vorschau | **Gespeichert** bleibt alles; **angezeigt** wird nach Zustand; **geteilt** wird nur, was die Vorschau zeigt und die Person bestätigt | wie normal | Vorschau ohne Zahlen, Export auf Wunsch vollständig (Hinweis) | Teilen-Karte ohne Zahlen; Export und Arztbericht nur mit Vorschau, Zahlen erst nach ausdrücklichem „Werte einschließen"; Import-Vorschau nennt Mengen (Einträge, Tage), keine Gewichte und kcal |
| Kaufhinweise, Bezahlseite | neutral; nie nach Gewicht, verfehltem Ziel, ausgelassener Mahlzeit | wie normal | wie normal | keine Kaufhinweise |
| Hilfe | immer erreichbar, nicht hinter Kauf | wie normal | wie normal | zusätzlich oben auf Plan und als Heute-Schritt 1 |

### V4. Voreinstellungen (Werkseinstellung)

| Teil | Werkseinstellung | Grund | Einschalten in |
|---|---|---|---|
| Wasser erfassen, Wasserziel, Trinkaufforderungen | aus | Vorgabe 10 | `FS-ALL#Einstellungen` |
| Schrittziel | aus | Vorgabe 10 | `FS-ALL#Einstellungen` |
| Körperfotos, Vorher-nachher | aus | Vorgabe 10 | `FS-KOE#Einstellungen` |
| Zyklus | aus | Vorgabe 10 | `FS-KOE#Einstellungen` |
| Bilanz (Verbrauch gegen Aufnahme) | aus | Vorgabe 10 | `FS-VB` „Bilanz einschalten" |
| Serien | offen: kein Schalter, nicht sichtbar (A 3) | Vorgabe 10 | – |
| „Fastentag" | gibt es nicht; nur rückblickend „nichts gegessen" | Vorgabe 10 | `TB-STAND` |
| **Abzeichen** | **an**; im Schutzfall überall aus (Sammlung, Suche, Direktlink, Mitteilungen), gespeicherte bleiben | Vorgabe 10, Ausnahme zu Astra | `FS-ABZ#Einstellungen` |
| Zuschaltbare Teile auf Heute | alle aus | Vorgabe 5 | `AD-UEB#Heute` |
| Ideen („Dein Tag") | an, nur als situativer Schritt; Ideenkarte aus | Vorgabe 5 | `PL-VORL` |
| Überschreitungen hervorheben | aus | Astra 6 | `TB-DAR#Restzahlen` |
| Sperrbildschirm-Widget | ohne Zahlen | Astra 6 | `AD-WIDG` |
| Zahlenarme Ansicht | aus (Angebot im Fragebogen); im Schutzfall fest an | Vorgabe 2 | `AD-ZAHL` |
| Erinnerungen Essen und Wiegen | **aus (verbindlich)**, im Fragebogen angeboten | Prüfer 4.1 | `AD-ERI` |
| Mitteilungen zu Abgleich und Abzeichen | aus | Prüfer 4.1 | `AD-ERI` |
| Startbildschirm-Widget „Mein Tag" | mit Zahlen (die Person stellt es bewusst auf); nach V3 gefiltert | Prüfer 4.1 | `AD-WIDG` |
| Uhr-Zifferblatt, Siri-Antwort | mit Zahlen nur, weil bewusst hinzugefügt bzw. gefragt; nach V3 gefiltert | Prüfer 4.1 | `AD-WATCH`, `AD-SIRI` |
| Schritte in der Verbrauchsrechnung (121), Profilname (34) | entschieden 30.11.2026: sichtbar; 121 als Schalter ab Werk aus, im Schutzfall gesperrt (siehe C1 Nr. 121) | Prüfer 4.1 | `PL-ZB#Verbrauch`, `AD-NAME` |
| Nach jedem Treffer | mit Überblick | – | `AD-EIN` |

### V5. Suche, Hilfe-Suche und App-Karte (abgeleitet aus C)

Drei verschiedene Dinge mit verschiedenen Quellen:

| Was | Wo | Quelle | Treffer |
|---|---|---|---|
| **Einstellungen und Funktionen durchsuchen** (E-40) | oben in `AD` | Teil C: jede Zeile mit Stand gebaut oder teilweise und Editor auf Ebene 2 oder 3, mit Funktionsname, Pfad aus C0, Anker, Suchwörtern DE und EN | Name und Pfad; Tipp springt **zum Bedienelement**, nicht nur zum Seitenkopf; Zurück führt in die Trefferliste mit dem Suchwort |
| **Hilfe-Suche** | `AD-HILFE` | Hilfe-Artikel | Artikel; ein Artikel darf auf einen Anker aus C verweisen |
| **App-Karte** | `AD-HILFE` | Teil B in Lesefassung, aus C erzeugt | lesbarer Baum, keine eigenen Einträge |

- Keine Treffer auf Zeilen „fehlt", „vorgemerkt später" oder „Entscheidung offen", auf Sammelanforderungen und
  Prüfungen. **Verfügbarkeit wird am Bedienelement geprüft**, nicht am Stand der Zeile: eine Zeile „teilweise" gibt
  nur einen Treffer, wenn ihr Anker im Code wirklich existiert (z. B. 150 erst, wenn die Tagesliste gebaut ist).
- Vor dem Anzeigen: Schutz- und Verfügbarkeitsprüfung (V3); ein ausgeschaltetes Modul erscheint als „… (aus) ·
  Einschalten", wenn es im Zustand erlaubt ist.
- Suchwörter enthalten Alltagswörter, z. B. „umziehen", „Backup", „neues iPhone" → `AD-SICH-EIN`; „Linkshänder" →
  `TB-DAR#Händigkeit`; „früher wiegen", „Gewicht nachtragen" → `FS-WIEG`; „Fastentag" → `TB-STAND` „Nichts gegessen";
  „Restaurant", „vorplanen" → `PL-PLAN`. Wörter für noch nicht gebaute Teile (z. B. „Datei teilen" → 76a/76b,
  „Tagesliste" → 150) werden erst mit dem Bedienelement freigeschaltet.
- **Bewusst nicht festgeschrieben:** die technische Form des Suchverzeichnisses. Es darf kein zweites, von Hand
  gepflegtes Pfadverzeichnis werden; jeder Eintrag trägt die Funktions-ID und die Bildschirm-ID aus C, damit Suche,
  App-Karte und Karte nicht auseinanderlaufen.

---
## D. Gestrichene Altwege

**Aus Fassung 2** (Ersatz an Fassung 4 angepasst)

| Nr | Altweg | Ersetzt durch |
|---|---|---|
| D-1 | „Anders eintragen" per langem Druck auf die Foto-Taste | Eintrag-Zeile auf Heute, „+" im Tagebuch. Langer Druck aufs App-Symbol ist etwas anderes und bleibt. |
| D-2 | „Anders eintragen" über Ergebnis- oder Fehlerseite als Regelweg | Nur Rettungsweg (V1: Kamera verweigert, Zustimmung abgelehnt, keine Auswertung, Kontingent erreicht). |
| D-3 | „Oft gegessen: ein Tipp bucht" | Ein Tipp öffnet die Portion; erst „Ins Tagebuch eintragen" bucht. |
| D-4 | Wischbarer Kopf Heute/Woche/Bilanz | Heute zeigt den Tag; Woche über „Diese Woche" (`FS-ESS`); Bilanz nur `FS-VB`. |
| D-5 | Regler „Übersicht zusammenstellen" auf Heute | `AD-UEB`, auf Heute nur die Verknüpfung „Heute anpassen" unten. |
| D-6 | Gewohnheiten auf Heute | Waage und Tagebuch je Woche in `FS-ABG-GR`. |
| D-7 | Rezepte, Wochenplan, Einkauf als eine Zeile zwischen Zielen | Gruppe *Mein Essen* auf Plan. |
| D-8 | Name „Profil", Mischung aus Zielen und Einstellungen | „Plan" mit *Mein Ziel*, *Mein Essen* und Seite „App und Daten". |
| D-9 | Unbeschriftetes Personen-Symbol | Beschriftete Taste „App und Daten". |
| D-10 | Hilfe, Abo, Löschen an wechselnden Orten | Ein Ort: App und Daten, Hilfe zuoberst. |
| D-11 | Tipp-Zählung „Plan → Hilfe: 2 Tipps" | Heute → Plan → App und Daten → Hilfe-Center = 3. |
| D-12 | Zielgewicht und Tempo nur über „Plan neu erstellen" | `PL-ZIEL`; Fragebogen nur für geänderte Grunddaten. |
| D-13 | „Mehr an Trainingstagen, Summe der Woche bleibt" | Drei Arten in `PL-ZB#Woche`, genau eine aktiv. |
| D-14 | Schritte unter „Einblicke" ohne Stand | `FS-ALL#Schritte`, Ziel aus, keine Gutschrift. |
| D-15 | Widgets, Kurzbefehle, Uhr als eine Zeile | Drei Zeilen unter *Verbindungen*. |
| D-16 | „Deine Daten … bleiben auf dem iPhone" | Vier Datenwege (A 9). |
| D-17 | „Gewicht eintragen" doppelt (Taste und Karte) | Eine Hauptaktion; ein Gewichtseditor `FS-WIEG`. |
| D-18 | „Genau ein nächster Schritt", alle leeren Zustände zur Kamera | Nächster Schritt je Zustand (C0), leere Zustände aufgabengerecht. |
| D-19 | „Woche 1: erster Abgleich" | Rückschau nach 7 Tagen, Zielanpassung frühestens nach 14 Tagen. |
| D-20 | Nährstoffe mit zwei Stammplätzen | Eine Übersicht `FS-NAE`; Tagebuch nur Verknüpfung mit Datum. |
| D-21 | Ideen wieder einschalten „im Profil" | `PL-VORL`. |
| D-22 | „Fastentag" als Funktion oder Tagesstatus | Nur rückblickend „Nichts gegessen" in `TB-STAND`. |
| D-23 | Körperfett ohne Herkunft | Nur gemessen oder selbst eingetragen mit Methode, nie aus Foto oder Gewicht. |

**Aus dem Code (beim Umbau entfernen)**

| Nr | Altweg im Code | Ersetzt durch |
|---|---|---|
| D-24 | Heute: Tag vor/zurück und Kalender | Frühere Tage im Tagebuch. |
| D-25 | Heute: drei Wege ohne Foto, „+" je Tageszeit ohne Platz | Eine Eintrag-Zeile mit Kontext (V1); „+" am Platz nur im Tagebuch. |
| D-26 | Heute: Karte „Ernährung: Rezepte und Plan" | Plan › *Mein Essen*; auf Heute höchstens eine Idee als Schritt, nie im Schutzfall. |
| D-27 | Abgleich-Einstellungen an zwei Orten | `PL-ZB#Abgleich`; Fortschritt nur Verknüpfung, Zähler nur Anzeige. |
| D-28 | Körper-Einstellungen, Einheiten, Export, Sicherung, Widgets, Siri im Profil | `FS-KOE` bzw. App und Daten. |
| D-29 | Fußtext „Ein Tipp trägt das Gericht ein" | „Ein Tipp öffnet die Portion; eingetragen wird erst nach Bestätigung." |

**Aus Fassung 3 (neu gestrichen)**

| Nr | Altweg | Ersetzt durch |
|---|---|---|
| D-30 | Zähler in Beschriftungen („(7)", „(10)", „(6)", „(48)", „Mehr zum Tag (7)") | Inhalt nennen (Messlatte 41c). |
| D-31 | „Mehr zum Tag" mischt Bearbeiten, Planen, Status | `TB-TAG`, `TB-STAND`, `TB-SUM`; Planen in `PL-PLAN`. |
| D-32 | Bilanz zweimal (Meine Woche › Bilanz und Fortschritt › Energie) | Eine Bilanz `FS-VB`. |
| D-33 | Alkohol-Schalter im Schnellwert | `AD-EIN#Alkohol`. |
| D-34 | Tagebuch › Vorplanen und Plan › Feste Mahlzeiten verweisen aufeinander | Ein Editor `PL-PLAN`. |
| D-35 | Pflege eigener Gerichte nur in Eintragen › Bibliothek | `PL-EIG`; `EI#Meine` nur zum Auswählen. |
| D-36 | Alltag › Regelmäßigkeit als zweiter Klärort | `FS-ABG-GR`. |
| D-37 | „Energie · Was du wirklich verbrauchst" | „Verbrauch und Bilanz", geschätzter Verbrauch als Spanne. |
| D-38 | F11: zusätzlicher Kameraweg „Anders eintragen" auf dem Kamerabildschirm | Gestrichen; Wege sind Eintrag-Zeile, Tagebuch „+", Rettungsweg. |
| D-39 | „7 Tage gratis testen", „Abo und Gratis-Fotos" | „Abo"; Bedingungen nach Bezahlmodell. |
| D-40 | Gestern-Frage verbunden mit „Zu gestern verschieben" | Die Frage schreibt nur den Erfassungsstand. |
| D-41 | Frühere Nährstoffziele hinter „Ziel ändern"; Nährstoffziele unter Auswertungen | `PL-ZV` gefiltert; `PL-TZ#Weitere`. |
| D-42 | Pauschalsatz „keine Datenweitergabe" | Vier Datenwege (A 9). |
| D-43 | Acht gleichrangige Fortschritt-Bereiche, alle „Hauptzahl und Diagramm", Zähler je Bereich | Drei direkte Einstiege, ruhige Liste, Bau nach Inhalt. |
| D-44 | Plan Ebene 1 mit Säulen Mo–So und Zieldatum als Pflicht | Ziel, Zustand, heutige oder nächste Mahlzeit. |
| D-45 | Einstellungssuche als getrennt gepflegtes Pfadverzeichnis | Aus C abgeleitet (V5). |
| D-46 | „Jedes ‚+' öffnet zuerst die Portion" | Platz-„+" öffnet Eintragen mit Kontext; nur Treffer-„+" öffnet die Portion. |
| D-47 | „Oft gegessen" zugleich als Favoriten-Leiste und als „Heute wieder" | Getrennt: 70 und E-23. |
| D-48 | Körperfett „mit Vergleichsbildern" als geplanter Eingabeweg | Kein Weg bis zur Entscheidung (Nr. 4). |

---

## E. Abnahme

**1. Fünf-Sekunden-Prüfung der Ebene 1.** Bildschirm fünf Sekunden zeigen, dann fragen; bestanden, wenn die Antwort
ohne Tippen und ohne Scrollen stimmt. Jede Prüfung in fünf Lagen: kleines iPhone, große Schrift, erster Tag ohne Daten,
viele Frühstückseinträge, Schutzfall.

| Reiter | Frage | Muss ohne Scrollen sichtbar sein |
|---|---|---|
| Heute | „Wie viel hast du heute gegessen, und wie trägst du die nächste Mahlzeit ein?" | Tageskarte (nach V3), genau ein farbiger Zugang (Mittelknopf), Eintrag-Zeile, höchstens ein situativer Schritt. Kein zweiter farbiger Knopf, kein Regler, keine Wochenzahl. |
| Tagebuch | „Was hast du heute zum Mittag gegessen, und wo trägst du etwas nach?" | Tagesleiste, kompakte Summe, Mittag mit Einträgen und „+", auch bei langem Frühstück. |
| Foto (Kamera) | „Wie trägst du deinen Teller ein?" | „Teller aufnehmen". |
| Foto (Ergebnis) | „Was wird gezählt, für welchen Tag und welche Mahlzeit?" | Gezählter Wert mit Spanne (zahlenarm und Schutzfall: Portion und Teile), „Für: Heute · Mittag", „Ins Tagebuch eintragen" als einzige Hauptaktion. |
| Fortschritt | „Nimmst du zu, worauf beruht das, und wann prüft GainPlate dein Ziel?" | Trend mit Zeitraum und Grundlage (oder „Noch kein belastbarer Trend"), Abgleich mit Datum oder Grund, „Gewicht eintragen". **Im Schutzfall andere Prüffrage:** „Wo trägst du ein Gewicht ein, und wo findest du Hilfe?" – ohne Trend, ohne Ergebniszahl. |
| Plan | „Was ist dein Ziel, und wo änderst du es?" | Ziel und Zustand, Hauptaktion des Zustands, heutige oder nächste Mahlzeit, „App und Daten". |

**2. Fünf Aufgaben = Freigabepunkt für G-44.** Zwei Entwickler müssen unabhängig denselben Editor, dieselbe
Buchungswirkung und denselben Rücksprung nennen; die Tabelle ist die Lösung. Gezählt wird jeder Tipp ab Heute
(Reiterwechsel, Auswählen, Speichern), ohne Tastatur und Systemdialoge. Soll-Werte, noch nicht gemessen.

| Aufgabe | Weg (Tipps) | Editor | Wirkung | Rücksprung |
|---|---|---|---|---|
| **a) Packung zur richtigen Mahlzeit** | Tagebuch (1) → „+" bei Mittag (2) → „Strichcode" (3) → scannen, Portion zeigt „Für: Heute · Mittag" → „Ins Tagebuch eintragen" (4) | `EI-POR` | ein Eintrag in Mittag, Herkunft Strichcode | Blatt mit Leiste; „Fertig" (5) → Tagebuch, Mittag, neuer Eintrag hervorgehoben. Von Heute aus: Platz nach Uhrzeit, vor dem Buchen über „▾" änderbar. Unbekannter Code → Etikett → eigenes Lebensmittel → dieselbe Portion. Kamera aus → Suche. |
| **b) Halber Teller, abends berichtigen** | Foto (1) → „Teller aufnehmen" (2) → „Etwa die Hälfte" (3) → „Ins Tagebuch eintragen" (4). Abends: Tagebuch (5) → Eintrag (6) → „Menge berichtigen" (7) → neue Menge (8) → „Speichern" (9) | `FO-ERG`, dann `TB-EIN` | ein Eintrag; später **derselbe** Eintrag geändert; Anteil bezogen auf die servierte Menge; Bild und Schätzung bleiben | morgens: Heute mit Leiste; abends: `TB-EIN` **schließt nach „Speichern" automatisch** → Tagebuch am Tag des Eintrags, Eintrag hervorgehoben |
| **c) Gewicht von vorgestern, Nachweis im Abgleich** | Fortschritt (1) → „Gewicht eintragen" (2) → Datum (3) → vorgestern (4) → Wert, „Speichern" (5) → „Im Wochen-Abgleich ansehen" (6) | `FS-WIEG`, dann `FS-ABG-GR` | Wiegung gespeichert, Trend und Abgleich neu gerechnet. `FS-ABG-GR` öffnet die Prüfwoche, in die die Wiegung fällt, mit der Wiegung markiert: „berücksichtigt" bzw. „nicht berücksichtigt, weil …"; liegt sie außerhalb jeder Prüfwoche: „nicht berücksichtigt, weil außerhalb des Prüfzeitraums (… bis …)" bzw. „zählt in der Prüfung am …". Beide Fälle werden getestet. | Grundlage → Zurück → Wochen-Abgleich |
| **d) Restaurant am Samstag fest einplanen** | Plan (1) → „Feste Mahlzeiten" (2) → „Mahlzeit einplanen" (3) → Samstag (4) → Abend (5) → Name „Restaurant", ohne Werte, einmal → „Einplanen" (6). Oder: Tagebuch (1) → Samstag (2) → „+" bei Abend (3) → Name → „Einplanen" (4) | `PL-PLAN` | Planposition ohne Kalorien; zählt nicht; Vorschau „Dein Tagesziel bleibt gleich" | zurück zur öffnenden Seite. Am Samstag: Tagebuch-Zeile bzw. Heute-Schritt „Gegessen eintragen" (Eintrag ersetzt die Planzeile) oder „Entfällt"; kein zweiter Restaurant-Eintrag |
| **e) Sicherung aufs neue iPhone** | Neues iPhone: Willkommen → „Vorhandene Sicherung einlesen" (1) → Datei wählen (2) → entsperren → Vorschau → „Wiederherstellen" (3). Laufende App: Plan (1) → „App und Daten" (2) → „Sicherung" (3) → „Sicherung einlesen" (4) → Datei (5) → Vorschau → „Ersetzen" (6) | `AD-SICH-EIN` | Daten wiederhergestellt; bei falschem Schlüssel oder ungültiger Datei nichts geändert; „Abbrechen" ohne Verlust | Heute mit „Eingelesen: Tagebuch bis …". „Käufe wiederherstellen" ist getrennt und stellt keine Mahlzeiten wieder her. Abnahme auf einem zweiten iPhone. |

**3. Ebene-3-Proben** (Start Heute, jeder Tipp zählt):
1. **Nr. 100 Stundenbereich:** Tagebuch (1) → „…" (2) → „Darstellung" (3); „Von / Bis" steht dort.
2. **Nr. 124 Verbrauch fest statt mitlaufend:** Plan (1) → „Zielberechnung anpassen" (2) → Abschnitt „Wie wird mein
   Verbrauch geschätzt?", Schalter „Fester Wert" (3).
3. **Nr. 169 Körperfett aus Apple Health, Quelle wählen:** Plan (1) → „App und Daten" (2) → „Apple Health" (3) →
   Abschnitt „Vorrang", Körperfett (4). Erlauben (`#Lesen`) wird getrennt geprüft.

**4. Suchproben:** Plan → App und Daten → Suchwort. „umziehen", „Backup" → Sicherung einlesen; „Linkshänder" →
Händigkeit; „früher wiegen" → Wiegung mit Datumsfeld; „Fastentag" → „Nichts gegessen"; „Restaurant" → Mahlzeit
einplanen; „Körperfett" → Apple Health › Vorrang. Jeder Treffer landet am Bedienelement; Zurück führt zur Trefferliste.
Im Schutzfall liefert „Bilanz" keinen Treffer auf die Bilanz.

**5. Schutzmatrix als Zustandstest:** jede Zeile aus V3 in allen vier Zuständen, dazu: vorher eingerichtetes Widget,
gespeicherter Direktlink, Siri-Antwort, Uhr, geplante Mitteilung beim Wechsel in den Schutzfall. **Kombinationen:**
wenig Appetit **und** zahlenarm (verträgliche Speisen zuerst und keine Zahlen); Schutzwechsel bei offenem Foto-Ergebnis
und bei offener Export-Vorschau (neu gezeichnet, nichts geteilt); Einlesen einer Sicherung mit alten Einstellungen
(Bilanz an, Abzeichen an) bei aktivem Schutz – vor der ersten Anzeige gefiltert; bewusstes Schutzende in `AD-ES`.
**Gesperrtes Auslösen:** im Schutzfall lassen sich Zielvorschlag übernehmen, Bilanz einschalten, Abzeichen einschalten
und Tempo über die Grenze nicht auslösen – weder über die Seite noch über Suche oder Direktlink.

**6. Randzustände (G-45):** Kamera verweigert (Foto und Strichcode), Zustimmung abgelehnt (Foto und Beschreiben), keine
Auswertung, kein Netz, Foto-Kontingent erreicht, unbekannter Code, erster Tag, leerer Tag, Woche ohne passendes
Rezept, Pause, Sperre, Import mit falschem Schlüssel, Import bei vorhandenen Daten.

**7. Vertragsprüfung (Skript über C):** jede Funktions-ID genau ein Editor; jeder Editor und jede Verknüpfung ist eine
ID aus C0; jede Ebene-2-Seite hat Zweck-Zeile, Hauptaktion, Rücksprung; Zählung unten stimmt.

Freigabe nach der Freigaberegel der Messlatte (Fassung 3.1 Nr. 11) und nur mit dem Ja des Inhabers; Punktzahl und
Freigabe bleiben getrennt.

---

## F. Bau-Reihenfolge für den Code

Nur App-Dateien unter `Apps/GainPlate`; der Kern bleibt unverändert. Jeder Schritt mit Texten DE und EN
(`scripts/check_strings.py`), Tests und Bildschirmfotos; nach jedem Push die CI prüfen und erst bei grüner CI den
nächsten Schritt beginnen. Belege (Test, Bildschirmfoto) werden an die Funktions-IDs aus C gehängt (G-36). Soll, Code und
Gerätetest bleiben getrennt: ein grüner Test ist kein bestandener Gerätetest (G-35).

**Schritt 0 – Grundlage für alle folgenden Schritte (zuerst):**
- Eine Datei mit den Bildschirm-IDs aus C0 und je Funktions-ID dem Editor und Anker (Form frei, z. B. eine Aufzählung
  im App-Code). Suche, App-Karte und Direktlinks lesen daraus; offene Funktionen sind dort als nicht sichtbar markiert.
- Eine zentrale Schutzprüfung „darf angezeigt / ausgelöst werden?" (Eingabe: Ausgabe-Art, Zustände), die alle
  Schritte unten benutzen. Ihre Tests sind die Zustandsmatrix aus E 5.

### F-A. Nachbesserungen an den schon gebauten Schritten F1 bis F4

F1 bis F4 sind nach Fassung 3/4 gebaut. Hier steht nur, was am gebauten Stand **zu ändern** ist. Was davon schon so
ist, wird nur geprüft und belegt.

1. **F1 Plan und App und Daten**
   - Beschriftungen ohne Zähler (D-30); Gruppenüberschriften nicht tippbar.
   - Profilname-Zeile, Serien-Schalter, Schalter „Schritte berücksichtigen", Untergrenze, Ernährungsform-Vorlagen,
     „Ziel vorausdenken" **ausblenden** (A 3; Code bleibt). **Überholt am 30.11.2026** durch die Entscheidung zu den
     Streich-Kandidaten: Profilname, „Schritte berücksichtigen" (121, ab Werk aus) und „Ziel vorausdenken" sind sichtbar;
     maßgeblich ist C1.
   - „Abo" statt „Abo und Gratis-Fotos"; kein „7 Tage" im Text (D-39). Kern-Einstellungen ohne zweites Abo/Löschen.
   - Hauptaktion je Zielzustand (B5); bei Sperre `PL-ZIEL`, `PL-TZ`, `PL-ZB` nur lesen mit Grund; bei Pause Rückfrage.
   - „Zielberechnung anpassen" mit den sieben Abschnitten; `PL-TRAIN` mit gesperrtem Zuschlag und Grund, wenn
     „Wochensumme umverteilen" aktiv ist.
2. **F2 Suche**
   - Treffer aus der Datei aus Schritt 0 statt aus einer eigenen Pfadliste; nur Funktionen, nur vorhandene Anker
     (V5); Schutzprüfung vor dem Anzeigen; Zurück zur Trefferliste.
   - Suchwörter für die Proben E 4 ergänzen; Treffer für offene Funktionen entfernen.
3. **F3 Heute**
   - Situativer Schritt mit Vorrangliste B1; im Schutzfall nur Hilfe; Idee nie doppelt mit zugeschalteter Ideenkarte.
   - „Letzter Eintrag · Im Tagebuch prüfen"; zuschaltbare Teile Werkseinstellung aus.
   - „Diese Woche" öffnet die Wochenansicht des Essverlaufs; `MyWeekView` ohne eigene Bilanz-Seite (D-32).
   - Altwege belegt entfernt: D-4, D-5, D-6, D-24, D-25 (kein „+" ohne Platz), D-26, D-29 (Fußtext).
4. **F4 Fortschritt**
   - Kopf mit Zeitraum und Grundlage, drei direkte Einstiege, ruhige Liste; keine Zähler, keine Pflicht-Vorlage.
   - `FS-WIEG` als einziger Gewichtseditor; nach dem Speichern immer „Im Wochen-Abgleich ansehen".
   - `FS-ABG-GR` mit „berücksichtigt / nicht berücksichtigt, weil …" je Wiegung und je Tag, auch außerhalb der
     Prüfwoche; Waage und Tagebuch je Woche dorthin (154).
   - Bilanz Werkseinstellung aus, im Schutzfall nicht einschaltbar; Abzeichen im Schutzfall ausgeblendet; Serien nicht
     sichtbar.

### F-B. Neue Schritte (in dieser Reihenfolge)

5. **F5 Schutz und Voreinstellungen** (E-14, E-31, G-32): Schutzprüfung aus Schritt 0 an alle Ausgaben anschließen
   (Seiten, Widgets, Uhr, Siri, Mitteilungen, Direktlinks, Export, Import-Vorschau); gesperrtes Auslösen; Wechsel
   aktualisiert alles; zahlenarme Ansicht `AD-ZAHL`; Werkseinstellungen V4 (Erinnerungen aus, Abgleich- und
   Abzeichen-Mitteilungen aus, Sperrbildschirm ohne Zahlen, Wasser- und Schrittziel aus).
6. **F6 Buchungsvertrag** (G-24, G-25, G-40): Kopf „Für: Tag · Platz ▾" als Entwurf in `EI`, `EI-POR`, `FO-ERG`,
   `EI-TEL`; Mittelknopf heute vorbelegt, Aufnahmetag nur angeboten; Modus und Planpositions-ID durch `EI` bis `EI-POR`;
   „Auswählen" im Planungsmodus bucht nie; Rückgängig für ganzen Teller; Sonderzustände V1 (Kamera verweigert auch beim
   Scanner, Zustimmung auch vor Beschreiben, Kontingent); „Zum Teller" im Ergebnis (56); Aufwerten und Teilen ins Menü;
   Licht (43); Menge, Einheit und Anteil von serviert je Eintrag speichern; `TB-EIN` schließt nach Speichern zum Tag.
7. **F7 Tag und Planung** (V2): `TB-TAG`, `TB-STAND`, `TB-SUM` statt „Mehr zum Tag"; „Nichts gegessen" rückblickend;
   Konfliktfälle V2; `PL-PLAN` als ein Editor (einmal/wöchentlich, Name ohne Werte, Vorschau, „Nur dieses Mal" /
   „Ganze Reihe beenden"); Planzeile mit „Gegessen eintragen" / „Entfällt" und Rückgängig; Kalender mit Stand,
   Plan-Punkt, Wiege-Punkt und Tagesliste (150); Mahlzeitenplätze (E-38); „Als eigenes Gericht sichern" (81).
8. **F8 Plan-Zuständigkeiten und eigene Speisen** (68, 71, 76a, 76b, 77–79, 83, 92, 93, E-08, G-33, G-39):
   `PL-TZ#Weitere`; `PL-ZV` mit Filter; „Gilt ab …" (131); `PL-EIG` mit `PL-LM` und `PL-GER` unter Plan
   (Fertiges Gesamtgewicht, „Quelle hinzufügen (Link)", Reihenfolge in der Liste, Als Datei teilen, „Verträglich");
   `EI#Meine` nur zum Auswählen; Wochenplan ohne passendes Gericht mit Grund und zwei Auswegen.
9. **F9 Erster Start und Sicherung** (181, G-26, G-30, E-42): `S-START` mit „Vorhandene Sicherung einlesen";
   `AD-SICH-EIN` mit Vorschau, Fehlern, Ersetzen/Abbrechen, Schutzfilter vor der ersten Anzeige; Datenblatt nach A 9;
   Hinweis an „Käufe wiederherstellen". Abnahme auf zweitem iPhone.
10. **F10 Neu im Umfang und restliche Ebene-3-Teile** nach Wirkung: Wasser und Schritte von Hand (Ziele aus; E-33,
    E-34), Widgets „Diese Woche" und „Schnell eintragen" (E-35), Siri „Essen eintragen" (E-19), Vibration (E-36),
    Mahlzeitenanteile (E-37), Lieblingseinheiten, Erfass-Stil, Trefferkacheln (62, 64, 65), Anheften und Anzeige je
    Nährstoff (29, 30), Kürzel-Blatt (183), Ausblenden der Leiste beim Scrollen (184), Export vollständig (178, 179),
    Arztbericht (E-30), Appetit-Zeiten (E-17).
11. **Abnahme** nach E: fünf Aufgaben von zwei Entwicklern unabhängig nachgelesen (G-44), Zustandsmatrix, Randzustände,
    Gerätetest (G-35), Foto mit Resten (G-27), zweites iPhone (G-30). Freigabe nur nach Messlatte 3.1 Nr. 11 und mit
    dem Ja des Inhabers.

**Getrennt, reine Dokumentation:** `SOLL.md` von 12 auf 48 Gerichte berichtigen; Hilfe-Text mit den Reitern nach
Fassung 4.1 (Befund 7 der Bildschirmfotos).
**Nach Entscheidung des Inhabers:** die Zeilen „Entscheidung offen", O-1 bis O-4. Die Zeilen 203–211 werden nur auf
Nachfrage nach Erweiterungen wieder vorgelegt.
**Gestrichen:** der frühere Punkt F11 (zusätzlicher Kameraweg, D-38).

---

## Offene Fragen an den Inhaber

Entschieden in Fassung 4.1 (keine Fragen mehr): Erinnerungen an Essen und Wiegen sind aus und werden im Fragebogen
angeboten; Abzeichen sind im Schutzfall überall aus, gesammelte bleiben gespeichert.

1. **Die Streich-Kandidaten** (`streich-kandidaten.md`): je Zeile bauen, lokal ersetzen oder weglassen. Bei Nr. 1 und
   181 steht der lokale Weg fest; offen ist nur ein Konto- oder Cloud-Weg. Bis zur Entscheidung sind offene Funktionen
   in der App nicht sichtbar (A 3).
2. **Liga, Freunde, Challenges, Einladungsprämie** (Frage 6 der Stellungnahme).
3. **Bezahlmodell**: welches Modell gilt (Vorschlag: freier Kern, 14 Tage Test), und welche Funktionen bekommen ein
   Premium-Zeichen. Die Karte setzt nichts davon voraus.
4. **Gericht aus Link** (79): nur den Link merken (so ist es gebaut) oder echtes Einlesen eines Rezepts? **Produktdaten
   melden** (74, 75): ja oder nein, weil dabei Daten das iPhone verlassen.
5. Fragen 1 bis 5 und 7 der Stellungnahme (Umfang, Einreichen, Modell-Vergleich, Trainingstag, Datenschutz-Satz,
   besondere Mahlzeit).
