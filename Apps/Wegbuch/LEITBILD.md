# Leitbild: Wegbuch (Projekt „fahrtenbuch“)

Stand 14.12.2026 · Verfahren: `docs/LEITBILD_VERFAHREN.md` (Zweig `claude/project-thread-cznay1`) · Schritte 1 bis 2.
Alles in eigenen Worten. Keine Bilder, Logos, Texte oder Namen des Leitbilds werden übernommen (Apple 4.1).
Arbeitsname der App: **Wegbuch** (Entscheidung 4.12.2026, Soll vom 4.12., Untertitel im Store mit „Fahrtenbuch“).

**Einschränkung der Recherche:** In dieser Arbeitsumgebung sind App Store (apps.apple.com, itunes.apple.com), die
Hilfe-Seiten von Driversnote (driversnote.helpscoutdocs.com), driversnote.com/.de, Trustpilot, G2, appgoblin und
appfollow gesperrt (Abruf 14.12.2026 abgewiesen). Gelesen wurden Suchauszüge dieser Seiten (Websuche 14.12.2026),
die Konkurrenz-Erfassung vom 4.12. (`koordination/projektordner/konkurrenz-erfassen/apps/04-fahrtenbuch.md`) und
Vergleichsseiten Dritter. Was nicht belegt ist, steht als „vermutet“. Menüleiste und Startseite klärt der Video-Auftrag
(`docs/leitbild/videos/auftraege.md`, Block 14.12. Fahrtenbuch).

## 1. Branchenführer

| App | Markt | Bewertungen (Sterne / Anzahl) | Weitere Zahlen | Quelle, Abruf |
| --- | --- | --- | --- | --- |
| **Driversnote** („Fahrtenbuch von Driversnote“) | DE, AT, weltweit (11 Sprachen) | DE-Store 4,7 / 1.798 (Suchauszug 14.12.2026); 4.12.: 4,7 / 2.698 | führende Handy-App ohne Stecker im deutschsprachigen Raum; Rangliste: erste von drei DE-Apps (zusammen 10.702 DE-Bewertungen, Schnitt 4,62) | apps.apple.com/DE/app/id924418916 (Suchauszug), `rangliste-ohne-kapital.json` Eintrag `km` |
| MileIQ | nur US/Englisch | 4,76 bis 4,8 / ca. 116.000 bis 128.000 | weltweit größte Fahrtenbuch-App, ca. 23 Mio. $ US-Markt; Wisch-Einordnung | appgoblin.info/apps/578830929, adapty.io (Suchauszüge 14.12.2026) |
| Vimcar | DE | Store: unbekannt | deutscher Marktführer mit Stecker (OBD), 24,90 €/Monat netto | hackceleration.com (14.12.2026), Erfassung 4.12. |
| Meyer-Solutions „Fahrtenbuch“ | DE/AT | 4,5 / 881 (AT, 4.12.) | rein lokal, 9,99 € einmalig | Erfassung 4.12. |
| Tripbook, KFZ-Fahrtenbuch 7.0, tour | DE/AT | 4,4 / 27; 4,8 / 10; 3,2 / 38 | klein | Suchauszüge App Store 14.12.2026 |

**Entscheidung:** Leitbild ist **Driversnote**. Begründung: meistbewertete Fahrtenbuch-App im deutschen Store, die nur das
iPhone braucht (kein Stecker), mit deutschem Finanzamt-Modus (Änderungsprotokoll, 7-Tage-Hinweis) und genau dem Ablauf,
den unsere App braucht: Fahrt wird erkannt → Posteingang → einordnen → bestätigen → Bericht. MileIQ ist weltweit größer,
gibt es aber nur auf Englisch für US-Steuerregeln; es dient nur als **Abgleich für die Wisch-Einordnung**. Vimcar dient als
Abgleich für die deutsche Fristen-Logik (nach 7 Tagen gesperrt). Nicht übernommen wird bei Driversnote: Konto und Cloud,
Teams/Firmen-Verwaltung, Erstattungsberechnung für Arbeitgeber, Bluetooth-Zubehör (iBeacon).

## 2. Was das Leitbild macht

### Menüleiste (vermutet: vier Reiter plus Plus)
Belegt sind folgende Bereiche: **Posteingang** (Startseite, „Inbox“), **Fahrten** mit Unterreiter „Alle“, **Plus** für
eine Fahrt von Hand, **Bericht** („Report“-Reiter in der unteren Leiste) und **Einstellungen** (Fahrzeuge, Orte,
Arbeitszeiten, Berichtsdetails, Berichtszeiträume, Auto-Erfassung, Konto). Quellen: Hilfe-Artikel 418, 156, 517, 540,
60, 108 (driversnote.helpscoutdocs.com, Suchauszüge 14.12.2026). Reihenfolge und genaue Beschriftung: **vermutet**
(keine Quelle beschreibt alle Reiter zusammen) → Video-Auftrag.

### Startseite = Posteingang (oben nach unten)
1. Oben links Schalter „Auto-Erfassung an/aus“ (belegt, Artikel 418 und 444).
2. Liste der zuletzt erkannten Fahrten, je Karte: Strecke von–nach, Zeit, Kilometer, Einordnung geschäftlich/privat
   (belegt: „neueste Fahrten erscheinen im Posteingang, dort umordnen und bestätigen“, Artikel 156).
3. Knopf „Alle prüfen“ („Review all“): alle Fahrten im Posteingang in einem Schritt bestätigen (belegt, Artikel 106/156).
4. Überspringen ist erlaubt; bestätigte und übersprungene Fahrten liegen unter Fahrten → „Alle“ (belegt, Artikel 156).

### Kernablauf 1: Fahrt erkennen und einordnen (belegt bis auf Tipp-Zahl)
1. Einmalig: Standort „Immer“ + „Genauer Standort“, „Bewegung & Fitness“ an, Hintergrundaktualisierung an,
   Stromsparmodus aus (Artikel 418, 446). Auto-Erfassung per Bewegungserkennung oder per Bluetooth-Plakette (nicht beides).
2. Fahrt läuft von selbst mit; Mitteilung „Fahrt bitte prüfen“ (in DE innerhalb von 7 Tagen, Artikel 619).
3. App öffnen → Posteingang → Karte antippen → Zweck wählen (geschäftlich/privat; in den USA zusätzlich Ehrenamt,
   Arzt/Umzug) → ggf. Notiz, Fahrzeug, Ort → **Bestätigen**.
4. Alternativ „Alle prüfen“ → alle auf einmal.
Automatisch einordnen: nach Arbeitszeiten, „wie die letzte Fahrt“, „immer geschäftlich/privat“ oder nach gespeichertem
Ort (Artikel 446; „gespeicherte Orte ordnen Fahrten ein“, What's-new-Seite Nov. 2026).
Geschätzte Tipps: einzelne Fahrt 2 bis 3 (öffnen, Zweck, bestätigen); 10 Fahrten mit „Alle prüfen“ 2.
Abgleich MileIQ: Wisch nach links = privat, nach rechts = geschäftlich, 1 Wisch je Fahrt (Video-Titel und -Beschreibungen
YouTube BEfFkiNDuV0, 14.12.2026).

### Kernablauf 2: Fahrt von Hand (belegt, Artikel 540)
Plus → „Fahrt von Hand anlegen“ → Start- und Zielort → Karte zeigt vorgeschlagene Routen, eine wählen → Datum/Uhrzeit →
geschäftlich/privat → Fahrzeug → Speichern. Nicht weiter zurück als 2 Jahre. Geschätzt 7 bis 9 Tipps.

### Kernablauf 3: Kilometerstand (belegt, Artikel 373, 207)
Stand von Hand eintragen, empfohlen einmal im Monat; daraus rechnet die App Anfang und Ende je Fahrt. Ist ein neuer Stand
kleiner als die erfassten Kilometer seit dem letzten, wird die Unstimmigkeit **gelb markiert** und kann angetippt,
korrigiert oder gelöscht werden. Ein Tacho-Foto gibt es laut keiner Quelle.

### Kernablauf 4: Bericht (belegt, Artikel 517, 54, 522)
Bericht-Reiter → Plus oben rechts → Fahrzeug, Arbeitsplatz, Zeitraum, Fahrtart, Schlagworte, Kilometerstände zeigen
ja/nein → Vorschau (PDF) → Speichern → Herunterladen-Symbol oben rechts → PDF oder Excel → teilen/senden.
Ein Bericht je Fahrzeug. Spätere Änderungen erscheinen erst nach „Änderungen übernehmen“. Berichtszeiträume mit
Erinnerung (Einstellungen → Berichtszeiträume). Geschätzt 6 bis 8 Tipps.

### Finanzamt-Modus Deutschland (belegt, Artikel 619)
- Änderungsprotokoll („Edit Log“) ist für Nutzer in Deutschland ab Anmeldung an.
- Es listet als Anhang im Bericht: Änderungen, die mehr als 24 Stunden nach dem Anlegen einer Fahrt gemacht wurden,
  gelöschte Fahrten und (wenn eingeschaltet) Kilometerstände; jede Änderung mit Verzug, z. B. „+3 Tage“.
- Hinweis: Fahrten in Deutschland innerhalb von 7 Tagen prüfen; Erinnerung, wenn eine Fahrt noch offen ist.
- Schwäche (Erfassung 4.12.): Das Protokoll steht nur im PDF, nicht in der App selbst.

### Weitere Funktionen
Fahrzeuge (Name, Kennzeichen, Häufigkeit der Kilometerstände, Art; Land nicht änderbar, Artikel 60) · gespeicherte Orte
(Name, Adresse; auch aus einer Fahrt heraus, Artikel 108, 485) · Fahrt teilen (Artikel 588) · Schnellaktionen am
App-Symbol, Kurzbefehle/CarPlay zum Starten und Stoppen (Artikel 580, 151) · Erinnerungen und E-Mails (Artikel 146) ·
Web-Version mit Sammelbearbeitung (Blog 23.11.2026) · KI-Assistent für Fragen zu den Kilometern (What's new, Nov. 2026).

### Tipps je Kernaufgabe (geschätzt aus den Hilfe-Schritten)
| Aufgabe | Leitbild |
| --- | --- |
| Eine erkannte Fahrt einordnen und bestätigen | 2 bis 3 |
| Alle offenen Fahrten bestätigen | 2 |
| Fahrt von Hand | 7 bis 9 |
| Kilometerstand eintragen | 4 bis 5 |
| Monatsbericht als PDF | 6 bis 8 |
| Ersteinrichtung bis erste Fahrt | Konto + 4 Berechtigungen + Fahrzeug, ca. 12 bis 15 |

### Bezahlseite und Preise
- Gratis-Stufe als Testphase: alle Funktionen, aber **Berichte nur für 15 Fahrten im Monat** (Artikel 492). Keine
  zeitlich begrenzte Probezeit belegt; Abschluss im App über Apple möglich (Artikel 565).
- Preise DE App Store: 14,00 €/Monat, 150,00 €/Jahr (Suchauszug App Store; hackceleration.com 14.12.2026);
  Website 11 € netto/Monat; Jahresabo mit Bluetooth-Plakette (Erfassung 4.12.: 167,99 €).
- Ob und wann eine Bezahlseite nach dem Einstieg erscheint: **unbekannt** → Video-Auftrag.

### Bewertungen: Lob, Klagen, Wünsche (Suchauszüge 14.12.2026)
- Gelobt: einfache Bedienung, Auto-Erfassung „erfasst jede Fahrt“ (Trustpilot .dk, März/April 2026; G2).
- Beklagt: **Akkuverbrauch** im Dauer-Automodus (häufigste Klage: G2-Zusammenfassung, Trustpilot), **Preis** des
  Jahresabos „im oberen Bereich“, **Abo statt Einmalkauf** (G2), verpasste Fahrten je nach Handy-Einstellung
  (Timeero 2026: im März 2026 keine Lücken mehr gefunden).
- Gewünscht (aus Klagen abgeleitet): weniger Akku, Einmalkauf, günstiger.
Quellen: g2.com/products/driversnote/reviews, ch./ca./br.trustpilot.com/review/driversnote.dk, timeero.com/reviews/driversnote-review.

### Profil / Einstellungen
Konto (E-Mail, Pflicht), Abo, Fahrzeuge, Orte, Arbeitszeiten, Auto-Erfassung (Bewegung oder Plakette), Berichtsdetails
(Kilometerstand, Zeiten, Änderungsprotokoll), Berichtszeiträume, Mitteilungen (Artikel 418, 592, 520, 146).

## 3. Was wir übernehmen und was nicht (Vorgabe für das Soll)

| Leitbild | Wegbuch |
| --- | --- |
| Posteingang als Startseite, „Alle prüfen“ | **übernehmen** (Kernablauf unverändert) |
| Einordnen geschäftlich/privat (+ Arbeitsweg für DE) | übernehmen, zusätzlich Wisch wie MileIQ |
| Fahrt von Hand über Plus | übernehmen |
| Kilometerstand mit gelber Unstimmigkeit | übernehmen; eigener Zusatz: Tacho-Foto mit Bestätigung |
| Bericht PDF/Excel(CSV) je Fahrzeug, Vorschau | übernehmen |
| Änderungsprotokoll nur im PDF | **besser:** Protokoll auch in der App, Einträge mit Prüfsummen-Kette (Kern `SealedChain`) |
| 7-Tage-Hinweis | übernehmen + Fristen-Zähler am Reiter |
| Arbeitszeiten, gespeicherte Orte ordnen ein | übernehmen |
| Konto, Cloud, Web, Teams, KI-Assistent in der Cloud | **weglassen** (Daten bleiben auf dem iPhone) |
| Bluetooth-Plakette | weglassen |
| Gratis 15 Fahrten/Monat im Bericht | Grenze übernehmen (Entscheidung 4.12.: Buch von Hand bis 15 Fahrten) |

## 4. Offen (für den Video-Auftrag und am iPhone)
- Eigenes Aussehen seit 25.12.2026: „Die Strecke“ (Kilometerband statt Fahrt-Karten), Einzelheiten in `APP.md`.
- Reihenfolge und Namen der Reiter, Aussehen einer Fahrt-Karte, Startbildschirm beim ersten Öffnen.
- Ablauf des Einstiegs (Land, Fahrzeug, Berechtigungen, Konto) und ob danach eine Bezahlseite kommt.
- Aussehen des PDF-Berichts mit Änderungsprotokoll.

## 5. Quellen (alle Abruf 14.12.2026, Suchauszüge, da Seiten gesperrt)
- driversnote.helpscoutdocs.com Artikel 54, 60, 106, 108, 146, 156, 207, 373, 418, 444, 446, 485, 492, 517, 520, 522, 540, 565, 580, 588, 592, 619
- driversnote.com/blog/whats-new, /blog/introducing-driversnote-for-web-us, driversnote.de/blog/beste-fahrtenbuch-app
- apps.apple.com/DE/app/id924418916 · appgoblin.info/apps/578830929 · adapty.io/paywall-library/mileiq
- hackceleration.com/de/labs/funktion/fahrtenbuch-app-finanzamt · omr.com/de/reviews/contenthub/beste-fahrtenbuch-apps
- g2.com/products/driversnote/reviews · trustpilot.com/review/driversnote.dk · timeero.com/reviews/driversnote-review
- YouTube (Titel/Beschreibung): h1c1_mSK_LU, Xdb-QABnoMg, 4598oengG3g, qU46lpuZDd4, BEfFkiNDuV0
