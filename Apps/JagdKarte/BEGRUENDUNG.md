# VentoMap (Ordner JagdKarte): Begründung je Bildschirm

Stand 20.12.2026 · Konto 1 (Besitzer) · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkte 8–11.
Bildschirmfotos der gewählten Fassung: echte App im Simulator (`docs/screenshots/JagdKarte-*.jpg`, Lauf „Bildschirmfotos“ 20.12.).
Alternativen als Bilder: `entwuerfe/bilder/` (erste Runde, 4 je Bildschirm), `entwuerfe/v3/bilder/` (5 Grundstile), `entwuerfe/v4`–`v8/bilder/`
(Nachbauten der gebauten Fassung, je Runde verbessert), `entwuerfe/astra/` (12 Entwürfe des zweiten Modells).
Leitbild: Jagdgefährte (Nr. 1 im deutschsprachigen Raum), Abgleich onX Hunt (Nr. 1 USA), HuntStand, Waidly (`LEITBILD.md`, `SOLL.md`).
Entscheidungsweg mit Datum: `koordination/entscheidungen/jagdkarte.md` (Zweig `claude/project-thread-cznay1`).

---

## Die ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (Bild) · wann besser | Vorbereitet |
|---|---|---|---|---|
| **Name** | **VentoMap** (Untertitel je Sprache „Revier & Wind“) | „Jagd-Karte“ ist deutsch und nicht schützbar; Name soll den Kern tragen: Wind am Sitz + Karte. Zwei unabhängige Bewerter (Claude, Astra) 22,0 von 25 (`marke/NAME.md`). | **Revira** (23,0, sagt „Revier“ in DE/NL/PL) – besser, wenn der Markt vor allem deutsch/polnisch ist. **Venato** (20,5) – besser für eine klassisch-jagdliche Marke. | Name steht zentral in `Recipe.swift` + `project.yml` + Texten: Tausch in Minuten. |
| **Logo** | Hochsitz mit Witterungskeil, Gelb #FFC700 auf Schwarz | Blindprüfung: beide Prüfer Platz 1 (19 bzw. 20 von 25); erkennbar bei 60 px, richtige Kategorie (Jagd, nicht Wetter/Golf) (`marke/SYMBOL.md`). | Revier mit Witterungsfahne (`marke/claude/`) – besser, wenn die Karte statt des Ansitzes im Vordergrund stehen soll. Gefaltetes V (`marke/astra/`) – besser für eine allgemeine Outdoor-Marke. Gesamtbild: `marke/alle-symbole.png`. | Alle Symbole als SVG; `icon_motif.py` erzeugt das App-Symbol neu. |
| **Grundstil** | Heller Stil nach `koordination/DESIGN_STANDARD.md`: weiß/kühl-hell, feine Karten, Systemschrift, große leichte Zahlen | Inhaber-Vorgabe für alle Apps (16.12.); Blindtest Runde 5: „leicht/modern“ ja, 7/10, „menschlich“ → bestanden (`entwuerfe/v8/blindtest.md`). | 5 Grundstile in `entwuerfe/v3/bilder/stil1–5.jpg`: **Drückjagd-Signal** (orange auf dunkel, bis 15.12. gebaut) – besser für reine Tageslicht-Nutzung im Wald; **Rotlicht** – besser für reine Nachtansitze (blendet nicht); **Messtischblatt** – besser für ältere Jäger, die amtliche Karten gewohnt sind. | Farben nur über `Recipe.swift` (`signal`, `ink`, `hairline`); Stilwechsel = eine Datei. |
| **Farbe (Akzent)** | Gelb #FFC700 „Warnlicht“ als Fläche, Schrift darauf schwarz; Hauptknopf schwarz; Grün nur für „Wind passt“ | Ein Akzent je App ohne Doppelung (Orange schon bei Zutatenklar/Estimaro vergeben, `koordination/STILREGISTER.md`); Gelb = Warnweste/Hutband der Drückjagd. | Rost/Dämmerblau (`entwuerfe/bilder/Gesamtbild-A1.jpg`) – unverwechselbar, besser vor dunklem Wald; Moosgrün/Birke (`Gesamtbild-B1.jpg`) – ruhiger, aber nah an den Mitbewerbern. Signal-Orange (`entwuerfe/v3/bilder/stil4.jpg`). | wie Grundstil. |
| **Bezahlmodell** | Abo 22,99 €/Jahr (7 Tage gratis) oder 2,99 €/Monat, kein Wochenabo. Gratis: 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt | Leitbild Jagdgefährte PLUS 24,99 €/Jahr (hunterco.de/pricing, 14.12.) – bis 10 % darunter; onX 34,99 $/Jahr; Waidly 12,99 € einmalig. Messlatte Nr. 23 (kein Wochenabo). Ehrliche Bezahlseite (Kern). | Einmalkauf ~14,99 € – besser, wenn Jäger Abos ablehnen (Waidly-Bewertungen). Höherer Preis 29,99 € – besser nach den ersten guten Bewertungen. | Preise legt Niels in App Store Connect fest (`koordination/FUER_NIELS_AM_ENDE.md`); im Code nur Produkt-IDs. |
| **Datenweg** | Alles nur auf dem iPhone (SwiftData), kein Konto. Sicherung als Datei (Sichern/Einlesen). Wind von Apple Wetter nur nach Einschalten, Standort auf ~1 km gerundet | Regel des Projekts (Daten lokal); Ärgernis im Markt: Konto-Pflicht und Datenverlust beim Gerätewechsel (Bewertungen Jagdgefährte/HuntStand, `SOLL.md`). | Web + Anmeldung mit Apple-ID + iCloud-Abgleich (`SOLL.md` 9b) – besser für Jäger mit mehreren Geräten und Revierpartnern; geplant als zweiter Schritt nach der Veröffentlichung. | Sicherungsformat (`Backup`) ist versioniert, Grundlage für späteren Abgleich. |
| **Sprachen** | 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL), Auswahl in der App („Wie das iPhone“ + 8) | Auftrag des Inhabers (SOLL 04:30/04:40); Jagdmärkte DE/AT/PL/FR/IT/ES. | nur DE/EN – günstiger, aber verschenkt PL/FR/IT. | `strings_gen.py` + `i18n/*.json`; neue Sprache = eine Datei. |

---

## 1 · Karte (Startbildschirm)

![Karte](../../docs/screenshots/JagdKarte-3-karte.jpg) ![Sitz geöffnet](../../docs/screenshots/JagdKarte-3-karte-sitz.jpg)

**Nutzerziel:** Auf einen Blick sehen, wo die Sitze stehen und welcher heute zum Wind passt; Sitz antippen → alles für den Ansitz.

**Warum so:** Jagdgefährte und onX öffnen beide auf der Karte; der Wind ist der Grund, warum Jäger vor dem Ansitz in die App schauen
(Bewertungen, Videos in `LEITBILD.md`). Daher oben eine feine Windkarte („SW 2 · Sitze passend: 2“), darunter die Sitze in einer
waagerechten Leiste, die Karte selbst gedämpft (Apple-Standardkarte „muted“), damit gelbe Grenze, Sitze und Marker hervortreten.
Sitz antippen zeigt Windrose, Witterung, Entfernungsringe 100/200/300 m und „Abschuss hier“ (Platz 1 der Entwurfsrunde, `entwuerfe/README.md`).
Abschuss-Marker als Fadenkreuz, Sichtungen als blasser Punkt (Restkritik Runde 5: „x“ wirkte wie Schließen).
**Annahmen:** Jäger nutzen tags die Standardkarte; Satellit nur zum Einzeichnen.

**Alternativen:**
- `entwuerfe/bilder/Karte-A1.jpg` – Windhinweis als Streifen, Sitze in Ampelfarben; besser, wenn viele Sitze (>10) auf einmal bewertet werden sollen.
- `entwuerfe/bilder/Karte-B2.jpg` – dunkle Karte mit offenem Ebenen-Feld; besser für Nachtnutzung.
- `entwuerfe/bilder/Karte-A2.jpg` – Büchsenlicht-Kasten auf der Karte; besser für reine Abendansitze.

**Vorbereitet:** Kartenart umschaltbar in der App (Standard / Hybrid / Satellit, `MapKind`); dunkles Aussehen folgt dem iPhone
(`docs/screenshots/JagdKarte-9-karte-dunkel.jpg`, `JagdKarte-9-ansitz-dunkel.jpg`).

## 2 · Plus-Menü (Neu eintragen)

![Plus](../../docs/screenshots/JagdKarte-4-plus.jpg)

**Nutzerziel:** Mit einem Tipp Abschuss, Sichtung, Einrichtung oder Grenze anlegen.

**Warum so:** Fünf Plätze unten mit Plus in der Mitte wie beim Leitbild; das Plus öffnet eine kurze Liste mit einer Zeile Erklärung je
Eintrag (am verständlichsten für Einsteiger, Platz 1 „Leiste-A1“). Abschuss steht oben und ist als einziger farbig, weil er am häufigsten ist.
Halbhohes Blatt, die Karte bleibt sichtbar.

**Alternativen:**
- `entwuerfe/bilder/Leiste-B1.jpg` – runde Pillen direkt über der Karte; besser, wenn nur 2–3 Eintragsarten bleiben.
- `entwuerfe/bilder/Leiste-B2.jpg` – 2×2-Raster „Neu anlegen“; besser für sehr schnelle Eingabe mit Handschuhen (größere Flächen).
- `entwuerfe/bilder/Leiste-A2.jpg` – Bogen aus runden Knöpfen; auffällig, ohne Erklärung.

**Vorbereitet:** Menüleiste ist Kern-Variante (`TabShell .dock`); andere Kern-Ausführungen per `LayoutVariants` wählbar.

## 3 · Abschuss eintragen (Kernablauf)

![Abschuss](../../docs/screenshots/JagdKarte-4-abschuss.jpg)

**Nutzerziel:** Erlegtes Stück in unter 20 Sekunden eintragen, richtig benannt („Rehbock, Jährling“), ohne Fachfehler.

**Warum so:** Reihenfolge des Leitbilds (Wildart → Geschlecht/Alter → Gewicht → Zeit/Ort/Sitz/Jagdart), aber Geschlecht und Alter als
**ein** Schritt mit weidmännischen Namen (Jährling, Schmalreh, Überläufer …), weil Jäger in diesen Namen denken. Groß oben steht das Ergebnis.
Zeit, Sitz, Jagdart und Ort sind vorausgefüllt (jetzt, nächster Sitz, Ansitz, Kartenmitte) und zugeklappt mit einer Zusammenfassung –
spart Tipps (Platz 1 „Abschuss-B1“, verbessert nach Blindtest Runde 3). Einträge lassen sich später antippen und ändern.
**Annahme:** Meist wird direkt nach dem Schuss am Sitz eingetragen.

**Alternativen:**
- `entwuerfe/bilder/Abschuss-A1.jpg` – alle Felder offen, Sichern oben; besser für Nachtrag am Abend zu Hause.
- `entwuerfe/bilder/Abschuss-A2.jpg` – vier Schritte mit großen Kacheln; besser für Einsteiger, braucht mehr Tipps.
- `entwuerfe/bilder/Abschuss-B2.jpg` – Blatt über der Karte, sehr kompakt; Felder klein.

**Vorbereitet:** Zugeklappte Einzelheiten sind ein `DisclosureGroup` – auf „immer offen“ umzustellen in einer Zeile.

## 4 · Strecke

![Strecke](../../docs/screenshots/JagdKarte-5-strecke.jpg)

**Nutzerziel:** Wissen, was im Jagdjahr erlegt wurde (für Abschussplan und Streckenmeldung), und es teilen.

**Warum so:** Große, leichte Stückzahl oben, je Wildart Zählchips mit Altersklasse, darunter die Liste nach Jagdjahr (1.4.–31.3.).
Teilen (Text gratis, CSV im Abo) im Menü oben rechts statt eigener Leiste (Blindtest: weniger Knöpfe = ruhiger).
Leitbild zeigt nur eine Liste; die Zählung je Altersklasse ist das, was die Behörde wissen will.

**Alternativen:**
- `entwuerfe/bilder/Strecke-A1.jpg` – drei Zahlen (Stück/Wildarten/Reh) und ruhige Liste, Teilen nur als Zeichen; besser für Jäger mit wenig Strecke.
- `entwuerfe/bilder/Strecke-B2.jpg` – Kacheln und schmale Zeilen, Teilen-Blatt mit Text oder Tabelle; besser für große Strecken (Drückjagd).
- `entwuerfe/bilder/Strecke-B1.jpg` – ursprünglicher Platz 1 mit Umschalter Abschüsse/Sichtungen und großem Teilen-Knopf; besser, wenn Teilen die Hauptsache ist.
- `entwuerfe/v7/bilder/4-strecke.png` – Fassung mit gelben Balken je Wildart (Vorgänger der Chips).

**Vorbereitet:** Zählung (`countLabel`) und Liste sind getrennt; Diagramm-Fassung liegt als Entwurf vor.

## 5 · Ansitz (welcher Sitz heute)

![Ansitz](../../docs/screenshots/JagdKarte-6-ansitz.jpg)

**Nutzerziel:** Vor dem Losgehen: welcher Sitz passt heute zum Wind, wann ist Büchsenlicht, wie steht der Mond.

**Warum so:** Oben der beste Sitz mit großer Windrose (grüne Sektoren = gute Windrichtungen), darunter die weiteren Sitze, dann
Büchsenlicht und Mond. Tag wählbar („Heute ▾“) für die Planung. Der Wind kommt nach Wahl aus Apple Wetter (Vorhersage) oder wird von Hand
gesetzt. Das ist der eigene Nutzen gegenüber dem Leitbild (dort Wind nur als Zahl, ohne Sitz-Bewertung) – Apple-Regel 4.3.

**Alternativen:**
- `entwuerfe/bilder/Ansitz-A1.jpg` – Sonne/Büchsenlicht/Mond in einer Zeile, Sitzliste grün/gelb/rot; besser bei vielen gleichwertigen Sitzen.
- `entwuerfe/bilder/Ansitz-B2.jpg` – Sitz-Ampel zuerst, darunter Tagesband 0–24 Uhr; besser für Planung über den ganzen Tag.
- `entwuerfe/v6/bilder/5-ansitz.png` – Fassung mit roten/grünen Sektoren (verworfen: Rot für „gut“ missverständlich).

**Vorbereitet:** Windquelle umschaltbar (Hand / Apple Wetter); `WindCompass` in zwei Größen.

## 6 · Ich (Profil)

![Ich](../../docs/screenshots/JagdKarte-7-ich.jpg)

**Nutzerziel:** Reviere verwalten, Sprache wählen, Daten sichern und einlesen, Abo, Rechtliches.

**Warum so:** Oben die Reviere mit kleinem Umriss und Hektarzahl (erkennbar ohne Namen), dann Sprache, Sicherung als zwei Knöpfe
als Zeilen (Sichern / Einlesen, seit 22.12.), dann Kern-Einstellungen. Restkritik Runde 5 („wirkt wie Vorlage“) ist bekannt; bewusst schlicht,
weil die Seite selten geöffnet wird.

**Alternativen:**
- `entwuerfe/bilder/Ich-B2.jpg` – Zahlenkacheln und Revier-Kacheln mit Mini-Karte; besser bei 3+ Revieren.
- `entwuerfe/bilder/Ich-A2.jpg` – Kopf mit Kürzel und Abo-Datum; besser, wenn das Abo im Vordergrund stehen soll.

**Vorbereitet:** `RevierOutline` als eigener Baustein, auch für Kacheln nutzbar.

## Fragebogen, Plan, Bezahlseite

![Begrüßung](../../docs/screenshots/JagdKarte-1-begruessung.jpg) ![Plan](../../docs/screenshots/JagdKarte-2-plan.jpg) ![Bezahlseite](../../docs/screenshots/JagdKarte-8-bezahlseite.jpg)

Kern-Bausteine (`OnboardingFlow` Kacheln zentriert, Einstieg „Plan, dann App“, Bezahlseite „Zeitleiste“ mit ehrlicher Gratis-Zeile).
Fragebogen nur Begrüßung (Bundesland- und Rollen-Frage am 22.12. entfernt, weil ohne Wirkung), weil Jäger sofort zur Karte wollen. Alternativen sind die übrigen
Kern-Ausführungen in `LayoutVariants` (`docs/VARIANTEN.md`).

## Offen / bekannt
- Jagdzeiten je Bundesland: erst nach Netzfreigabe für Gesetzestexte (geprüft, nicht aus dem Gedächtnis).
- Restkritik Blindtest Runde 5 (Plus-Menü gleichförmig, Ich wie Vorlage, Strecke-Kopfzeile) – kleinere Verfeinerungen nach TestFlight.
- Prüfung durch das zweite Modell (Astra) nachholen, sobald Guthaben da ist.
