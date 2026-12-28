# Übergabe Hausakte (Scanner & PDF, Projekt-id scanner)

Stand 14.12.2026 ca. 20:00 Wien · Konto 2 · Chat „1 App-Programmierung › Scanner & PDF“ · Zweig `claude/scanner-leitbild`

## Stand 28.12.2026 (Nachprüfung Funktion)
- Neue Blätter und Rückfragen brauchen `.holdsIncoming()` (Inhalt eines Blatts, mit Hinweis) oder `.holdsIncoming(when:)` (Alarm, Blatt von iOS).
  Sonst schließt eine geteilte Datei sie, oder der Laufzettel kann nicht erscheinen.

## Stand 27.12.2026 (Nachprüfung N1–N4) – ZUERST LESEN
- Zugestellte Mitteilungen räumt `ReminderPlanner.run` nach jeder Änderung auf (`isOutdated`: Papier weg, Frist erledigt, entfernt oder geändert, anderer Titel).
  Geplant wird in der App selbst (`SystemReminderCenter.schedule`), weil der Kern kein Merkmal zur Frist mitgeben und Zugestelltes nicht entfernen kann.
- Verzeichnis nachladen immer mit `store.reload()`, nicht mit `load()`: Nur so läuft unterbrochene Texterkennung weiter.
- „Nur auf diesem iPhone“ steht in keinem Text mehr, weil das iPhone-Backup die Akte mitsichert. Die Hilfeseite nennt Knöpfe wörtlich, ein Test vergleicht sie.

- N5–N10: Seiten liegen je Papier in `Inbox/<Kennung>[.teil]`, jeder Dateiname nennt die Gesamtzahl; fehlt eine, sagt „Ablegen“ das (`ScanInbox.Gap`) und
  bietet „Neu scannen“. Die alten Seiten gehen erst, wenn die neuen gesichert sind. Die Kennung ist auch die des Papiers in der Akte.
- PDFs ohne Eintrag (`store.orphans`) erscheinen beim Start wieder zum Ablegen (`Recovery.next`); gelöschte Papiere merkt sich `index.trashed`, bis die PDF weg ist.
- Mehrere Fotos zeigen zuerst `PageOrderView`. Geteilt wird eine Kopie mit dem Namen des Papiers (`PaperShare`). `store.finish` übergeht den zweiten Tipp eines Doppeltipps.

- N11–N17: Der angefangene Ordner heißt `Inbox/<Kennung>.<Gesamtzahl>.teil`; ohne eine einzige Seite meldet der Start „0 von 20 Seiten gerettet“ (`lost`).
  Sichern, Melden und Räumen laufen über `Intake` (nicht direkt über `ScanInbox`): `unsaved` zeigt „Noch nicht gesichert“, `replacing` ist das Papier von
  „Neu scannen“. Nicht lesbar wegen gesperrtem iPhone ist keine Lücke, das Papier kommt beim nächsten Mal.
- Fotos: `-shotReady YES` in `screenshots.txt` lässt `scripts/screenshots.sh` auf das Kennzeichen der App warten (`ShotSignal`). Neue Ansichten, die lesen
  oder zeichnen, ihre Arbeit in `ShotSignal.during { }` einschließen.

- Dritte Runde (28.12.2026, E1–E8, R1–R5): Was auf Papier liegt, bekommt `onPaper()` und sieht im Dunkeln aus wie im Hellen; nur die frei stehende
  Zeile wird dunkel. Antwortzeilen, die gleich weiterführen, haben einen Pfeil (`.choice`); Kreise nur, wo danach ein Knopf bestätigt. Nebenaktionen
  neben Text sind Textknöpfe (`.textLink`). Knopf zum Abhaken heißt überall wie `Deadline.Kind.doneButton`.
- Die Reihenfolge-Seite ist eine Liste aus UIKit (`PageOrderList`), weil die Griffe in SwiftUI zu blass sind. Die Notfallmappe zeigt vier Seiten, „+N“ öffnet alle.
- Ablegen immer über `Intake.file`, Wiederanbieten über `Recovery.offer`: Nur so bleibt nach einem Abbruch kein ersetztes Papier übrig. `.weg` = zum Löschen umbenannt.

## Stand 24.12.2026, vierter Durchgang (Papier und Mappen)
- Bildwelt in `Views/Paper.swift`: `FolderStage` (Mappe aus Karton), `PageSheet`/`PaperPeek` (echte Seiten), `bracketed()` (Klammer). Keine weißen Karten mehr;
  Zeilen stehen mit `openRows()` direkt auf dem Grund. Die Bezahlseite ist selbst ein Papier, die Bedingung des Kaufs steht in der Klammer.
- Vollständigkeit zählt über `Doc.covers` nach Inhalt, auch in anderen Mappen. „Scannen“ an der Lücke: `nav.scanMissing(kind)`.
- Unsicher gelesene Aussteller (`Classifier.unsureIssuer`, `Reading.unsure`) kommen nie von selbst in den Titel, sondern über `NameSheet`.
- Erinnerungs-Schalter zeigen nur `ReminderStatus`; einschalten immer über `ReminderPlanner.enable`.

## Stand 24.12.2026, dritter Durchgang
- Schrift Hanken Grotesk liegt in `Resources/Fonts` (OFL) und wird nur über `Typo` benutzt. Titel und lange Namen über `Typo.fitting(…, inset:)`,
  sonst brechen deutsche Wörter bei großer Schrift mitten im Wort um. Größte Schrift: `Typo.largest`.
- Fristen werden als Kalendertag gespeichert (`day`, „2027-09-30“); alte Verzeichnisse mit `date` bleiben lesbar. Ältere App-Fassungen lesen das neue
  Format nicht. Resttage immer mit `nav.today` rechnen, damit sie nach Mitternacht stimmen.
- Neu: Abschnitt „Abgelaufen“, „Hat keine Frist“ (`Doc.noDeadline`, setzen über `setDeadline(nil)`), „Datum stimmt“ (`Certainty.checked`),
  Vorlauf wählbar, Tipp auf eine Erinnerung öffnet das Papier (`NotificationOpener`), Kontaktblatt über mehrere Seiten.
- Wiederherstellen über `restorePurchases()` und `RestoreNotice`. Eine Test-Erinnerung gibt es in Folenda nicht (kein Gratis-Test).
- Offen (Inhaber): Name, Anschrift, E-Mail auf docs/hausakte/privacy.html und support.html; Unterschrift.

## Stand 22.12.2026, zweiter Durchgang (Nachprüfung koordination/pruefung-apps/nachpruefung/Hausakte.md)
- Begrüßung (`WelcomeView`), Bezahlseite (`FullAccessView`) und „Ich“ (`MeView`) sind jetzt eigene Ansichten; Einstieg `AppRoot` statt `CoreRoot`.
  Grund: Die Kern-Fassungen zeigen ihre Texte in der iPhone-Sprache und nennen einen KI-Dienst; beides lässt sich von der App aus nicht abstellen.
  Im Kern fehlt dafür: Sprache für `CoreText` von außen setzbar (auch nach dem Start) und ein Schalter „App ohne KI-Auswertung“ in `CoreSettingsView`
  (ohne `settings.privacy.*`, Zustimmungszeile und Verweis auf den Dienst) sowie im Preis-Satz der Begrüßung (`onboarding.price.nofree*`).
- Fristen (`DeadlineFinder`): Zwischen Schlüsselwort und Datum dürfen nur Bezugs- und Füllwörter stehen (`link`), nach einer Zeitspanne nur
  Bezugswort + Artikel + Vertragsende (`isBound`). Neue Wörter dort eintragen, Gegenbeispiele in `testOtherTargetThanDateGivesNothing`.
- Erinnerungs-Anzeigen fragen immer `ReminderStatus` (Schalter und Erlaubnis); Planen über `ReminderPlanner.refresh(store:)`.
- „Alle Daten löschen“ läuft über `Cleanup.eraseEverything`; Teilen-Kopien liegen in tmp/Export und tmp/Notfallmappe und werden danach entfernt.
- Offen (Inhaber): Name, Anschrift, E-Mail auf docs/hausakte/privacy.html und support.html; Unterschrift.

## Stand 22.12.2026 (Prüfaufgaben P1–P8, D1–D5)
- Umgesetzt laut koordination/pruefung-apps/Hausakte.md und design/Hausakte.md (cznay1): Fristen-Rechnung, Erinnerung sofort und nachgeholt, Sperre als eigenes Fenster, Schutz vor Datenverlust mit Neuaufbau, Erkennung nachholen, Einlesen aus Fotos/Dateien, ZIP-Export, Ausschnitt mit Klammer.
- Offen: Unterschrift (braucht den Inhaber); mehrere Fristen je Papier, Seiten nachträglich ändern und Schwärzen haben keine Aufgabe und fehlen weiter.
- Prüfläufe weiter über `claude/scanner-lauf`: diesen Zweig dorthin mergen. Grün: CI 50950355855 (39 Tests); Fotos 50939004747 (alle), 50954122475 (nach Feinschliff).

## Erledigt
- Leitbild CamScanner (Aufgaben 1, 2 über Store-Auszüge, 3 teilweise, 4, 7, 8) – `LEITBILD.md`.
- Soll mit eigener Nische gegen Apple 4.3 („Hausakte“: Ablage + Fristen + Notfallmappe, alles auf dem Gerät) – `SOLL.md` (Aufgabe 9).
- Video-Auftrag gestellt (Aufgabe 5).
- Aufbau-Variante (Aufgabe 10), Hürden in koordination/HUERDEN.md.
- Astra-Entwurfsauftrag eingereiht (frage-design-hausakte-entwurf-1, Lauf Konzept-Gegenlesen per Hand gestartet 14.12. ~20:10 Wien); Ergebnis erscheint in docs/qualitaet/gegenlesen/ auf cznay1.
- Eigene Entwürfe v1 fertig: Apps/Hausakte/entwuerfe/ (entwuerfe.json, auswahl.html, bewertung.md, bilder/, generator/*.py zum Neu-Erzeugen). Empfehlung Stil „Registratur“ (Graphit + Zinnober-Reiter, Hanken Grotesk / Big Shoulders Display / JetBrains Mono). Platz 1: Akte „Regal mit Fristenleiste“ 92, Scannen „Kamera mit Seitenstreifen“ 89, Ablegen „Laufzettel“ 94, Dokument „Deckblatt“ 90, Fristen „Senkrechter Zeitstrahl“ 90, Notfallmappe „Ankreuzen mit Inhaltsverzeichnis“ 88, Ich „Haushaltsblatt“ 87. Frage koordination/projektseite/fragen/scanner-entwuerfe.json (offen). Stilregister eingetragen.
- Offen aus den Entwürfen: zweiter Bewerter ohne Vorwissen + Graustufen-Gegenprobe (in bewertung.md „steht aus“).

## Neu seit 20:20 Wien (auftraege.md) – zuerst erledigen
- 19:40/19:50: **Name + Marke zuerst** (SOLL.md Nachträge 19:40, 19:50): „Hausakte“ ist nur Arbeitsname und nicht international. Je ≥ 8 Namen + ≥ 3 Symbole
  von Claude und Astra, Prüfung (Marken, App Store, Domains, 8 Sprachen), blinde gemeinsame Bewertung bis 3 Runden, Ergebnis ohne Rückfrage übernehmen;
  Ablage Apps/Hausakte/marke/. Reihenfolge Name → Markenidee → Logo → Grundstile → Bildschirm-Varianten; Entwürfe v1 danach an die Markenidee anpassen
  (Generator Apps/Hausakte/entwuerfe/generator/build.py). Abschnitt „Marke und Gestaltung“ in SOLL.md aufnehmen. Ordnername bleibt bis zum Bau.
- 20:20: Astra wieder da. Läufe nie parallel: nur dispatchen (gh api …/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1), wenn kein
  Konzept-Gegenlesen-Lauf läuft und offene Zeilen da sind. Unsere Zeile frage-design-hausakte-entwurf-1 ist noch offen (Lauf 49341054840 war 17:55 Wien pending).

## Stand 03:15 UTC 15.12. (Teil 4) – ZUERST LESEN
- **Design Runde 2:** Claude-Entwürfe K Klammer / S Stapel / Z Zeitband (entwuerfe/claude-v2/, gen.py + render.js, png/, uebersicht.png). Claude-Unter-Agent blind: **K gewinnt 6/7** (Ablegen: Z-Held-Datum). Astra **frage-design-folenda-3** eingereiht (cznay1, Tafeln eingabe/design-folenda-3/, Schlüssel nur claude-v2/blind/schluessel.json) → Ergebnis abholen, entschlüsseln, in entwuerfe/abstimmung.md eintragen; bei Abweichung Runde 3.
- **K eingebaut** (Commit 85c1b259 auf leitbild, 18 Dateien). Prüflauf 49445785382 rot (DocumentView Compiler-Zeitlimit) → behoben, **Prüflauf 49446739251 grün** (c90cfbe3) auf scanner-lauf (a382e35b = leitbild + aktive_apps-Commit, Vorlage 9ba7dbeb; f9e558e2 gibt es lokal nicht mehr). Bei Fehlern: Log lesen, auf leitbild beheben, scanner-lauf neu aufsetzen.
  Nicht umgesetzt: eigene Kamera (VisionKit), Knöpfe „Kündigung vorbereiten/Erledigt“ (Funktion fehlt), mehrere Fristen je Dokument, Seite „Alle Mappen“.
- **Übersetzungen** nach Astra eingearbeitet (Commit auf leitbild, marke/uebersetzung-runde1.md): 353 übernommen; offen: 32 Mehrzahl-Zeilen brauchen .stringsdict (eigener Schritt), Kurz-Tab „Notfall“ braucht eigenen Schlüssel.
- **Notfallmappe ohne Vorauswahl** eingebaut (EmergencyView). Fristarten getrennt: erfüllt.
- Danach: Bildschirmfotos, TestFlight.

## Stand 02:25 UTC 15.12. (Teil 3 → Teil 4) – ZUERST LESEN
- Prüflauf 49411368164 (heller Stil, Folenda) **grün**. Danach auf leitbild nur [skip ci]-Commits: PDF-Systemschrift (3ec0ff5c), Datenschutz-Karte (56d0d399), **App-Symbol** (619409f1) → beim nächsten Prüflauf auf scanner-lauf nachziehen (rebase auf leitbild + Commit f9e558e2 „aktive_apps nur Hausakte“ oben).
- **Logo fertig:** Astra M1 „Fristmappe“ (volle Amethyst-Mappe + weiße Uhr), Einigung blind Runde 2 (marke/abstimmung.md); final/folenda-icon.svg, eingebaut als AppIcon.
- **Design Fassung 2:** Astra-Entwürfe gerendert (entwuerfe/astra/), Abstimmung entwuerfe/abstimmung.md: nur 1-a einig, Claude-Blindtest „KI-Standard“ → **Runde 2 nötig**: Claude-eigene Entwürfe (Generator entwuerfe/generator/ ist alter Stil – neu schreiben, gleiche HTML-Form wie Astra 390×844, Variablen wie Astra-„Fundlinie“), dann Astra frage-design-folenda-3 (blind, alle Entwürfe), Platz 1 bauen. Astras Sperrgründe (Fristarten getrennt, Notfallmappe ohne Vorauswahl) unabhängig davon in der App prüfen.
- Astra offen: frage-uebersetzung-folenda-1 (Übersetzungen). Ergebnisse in cznay1 docs/qualitaet/gegenlesen/. Läufe nie parallel dispatchen.
- Danach: Bildschirmfotos (screenshots.txt), TestFlight (testflight.yml), Fristen-Hürden.

## Stand 22:58 UTC (Teil 3)
- **Name: Folenda** (Astra 26/30 + Claude-Unter-Agent 25/30, beide Platz 1) – eingebaut in Config/Base.xcconfig, Recipe.swift AppBrand, docs/hausakte/*.html. Ordner/IDs bleiben „Hausakte“.
- **Aussehen nach Projektstandard Design (cznay1 koordination/DESIGN_STANDARD.md)**: Palette in Recipe.swift (Grund #F6F7F9, Karten weiß, Linien #ECEDF0, Akzent Amethyst #9A3BD9, Radius 20),
  Typo in Views/Brand.swift = Systemschrift (Zahlen gerundet), keine Versal-Titel, Karten mit feiner Linie + leichtem Schatten, Pillenknöpfe, Scannen-Knopf Amethyst. Commit 9ba7dbeb (auf scanner-lauf), Prüflauf 49411368164.
  Rest: Notfallmappen-PDF nutzt noch Big Shoulders/Hanken/JetBrains (EmergencyBinder.swift) → bei nächster Runde auf Systemschrift; MeView „Stempel“ entschärfen.
- Logo: alte L1–L7 fallen durch den Standard. Neu: marke/logo-v2 (K1 F mit Reiter, K2 Mappe mit Uhr, K3 Blatt mit Markierung) + Astra frage-logo-folenda-1 (eingereiht 22:55).
- Astra-Entwurf frage-design-hausakte-entwurf-1 **ersetzt** durch frage-design-folenda-2 (neuer Standard). Beide in cznay1 anfrage.txt; Lauf 49411215003 lief gerade → nicht parallel dispatchen, beim nächsten Wecker prüfen und ggf. dispatchen.
- 23:05: Claude-Logo blind K2 (Mappe mit Uhr) 25/30 → K2b verbessert. Astra-Übersetzungsprüfung frage-uebersetzung-folenda-1 eingereiht (Texte als Tabelle in cznay1 eingabe/). PDF-Schrift + Datenschutz-Karte umgestellt (auf leitbild, noch nicht im Prüflauf → nach Ergebnis 49411368164 auf scanner-lauf nachziehen).
- Danach: Astra-Ergebnisse abholen → blinde Abstimmung (Logo, Grundstil, Bildschirme) → Platz 1 einbauen → App-Symbol (Assets) aus Logo-Platz-1 → Bildschirmfotos → Übersetzungen gegenlesen → TestFlight.

## Stand 22:45 UTC (Teil 2)
- **Bau Runde 1 fertig, Prüflauf grün:** CI-Lauf 49393067677 auf Wegwerf-Zweig `claude/scanner-lauf` (Commit f9e558e2 = Code 3d250acd + scripts/aktive_apps.txt nur „Hausakte“; NIE einmischen) – App bauen ok, 19 Tests, 0 Fehler. Auf `scanner-leitbild` wird die App nicht gebaut (aktive_apps.txt), deshalb Prüfläufe immer über `scanner-lauf` (Code dorthin nachziehen: rebase/cherry-pick, aktive_apps-Commit oben behalten).
- Inhalt: Menü Akte·Fristen·[Scannen]·Notfallmappe·Ich; VisionKit, Vision-Texterkennung, Fristen mit Textstelle (8 Sprachen, nie raten), PDFKit, lokaler Speicher, Notfallmappe „Für wen?“ mit Inhaltsverzeichnis, Face ID, Sprachauswahl 8 Sprachen, Bezahlseite gratis 15 Papiere / Jahr 9,99 € (+ lifetime 19,99 € vorbereitet), Seiten sofort gesichert, Erkennung im Hintergrund, Titel-Bausteine.
- Anzeigename an einer Stelle: Config/Base.xcconfig APP_DISPLAY_NAME + Recipe.swift AppBrand.displayName (vorläufig „Clasio“ → nach Namensentscheid tauschen, wahrscheinlich „Folenda“).
- Offen: Bildschirmfotos ansehen (noch keine), Übersetzungen von Astra gegenlesen lassen, TestFlight (testflight.yml), Schwärzen, iCloud (2. Schritt), KI-Auslesen (Proxy-Rezept), privacy/support.html: Name/Adresse/E-Mail des Inhabers fehlen.
- Name: Runde 2 blind – Claude-Seite Folenda 25/30; Astra frage-name-hausakte-2 in der Warteschlange. Danach Logo-Runde (marke/logos-blind.png, L1–L7), dann Grundstil auf Name prüfen.
- Astra Entwurf frage-design-hausakte-entwurf-1 (mit Video-Katalog) noch offen → danach Design-Abstimmung (bis 3 Runden).

## Teil 2 (17:20 UTC)
- Astra-Auftrag frage-name-hausakte-1 eingereiht (cznay1 anfrage.txt). Laufender Konzept-Gegenlesen-Lauf 49337277988 (seit 16:38 UTC) + 49341054840 pending → nicht dispatchen.
- marke/namen-claude.md (10 Namen, Platz 1 Clasio, 2 Dossio, 3 Ordino), marke/logo/c1–c3 + vorschau.png. Netz: App-Store/RDAP gesperrt, Prüfung nur per Websuche → Hürde.
- Befund: Ablage-Apps mit Ablaufdaten existieren (Arkive, The Binder, Docs24, Papersort, Orrdo) → SOLL.md Konkurrenz ergänzt; Nische = Notfallmappe + Frist mit Textstelle + Vollständigkeit.
- Nächstes: Astra-Ergebnisse (Name, Entwurf) abholen → marke/abstimmung.md blind → Ergebnis übernehmen; parallel Bau beginnen (App-Ordner, project.yml, Recipe, L10n 8 Sprachen) mit Anzeigename aus einer Stelle (später tauschbar).

## Teil 2 (21:10 UTC)
- Bau: Helfer-Agent baut App (Zwischenstand Sources/Resources/Config/project.yml gepusht fd9da7d), war 18–20:10 UTC durch Nutzungslimit gestoppt, läuft wieder. Letzter Commit ohne [skip ci] → CI prüfen.
- Zwischenstand Platz 1: Akte Aktenplan (+Fristenleiste), Scannen Kamera mit Seitenstreifen, Ablegen Laufzettel, Dokument Deckblatt, Fristen Zeitstrahl, Notfallmappe „Für wen?“, Ich „Datenschutz zuerst“.
- Nachbesserung 23:40 nach 47 Videos: entwuerfe/abstimmung.md. Katalog an Astra-Entwurfsauftrag angehängt. Astra-Zeilen (Entwurf, Name) noch offen.

## Nächste Schritte
1. (erledigt) Aufbau-Variante: classic · counter · rows · straightToScan · calm · stepper · serif.
2. Astra-Ergebnis frage-design-hausakte-entwurf-1 in docs/qualitaet/gegenlesen/ (cznay1) holen, HTML nach Apps/Hausakte/entwuerfe/astra/ rendern, gemeinsame Bewertung (Auftrag design-hausakte-abstimmung, bis 3 Runden), Platz 1 sofort bauen. (Ursprünglich: STILREGISTER lesen, 5 Grundstile (Registratur, …), je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm, ≥ 1 Grundstil)
   über qa/gegenlesen.py; Abstimmung bis 3 Runden; Platz 1 sofort bauen. Bildschirme: Akte (Start), Scannen, Ablegen, Dokument, Fristen, Notfallmappe, Ich, Bezahlseite.
3. Bau nach Paketlotse-/Verabredet-Muster (XcodeGen, Recipe, L10n + Sprachauswahl, 8 Sprachen), VisionKit-Dokumentkamera, Vision-Texterkennung, Proxy-Rezept `hausakte`.
4. Prüflauf, TestFlight.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 16.12.2026 | ja |
| Erste Testversion (TestFlight) | 21.12.2026 | ja |
| Rückmeldung eingearbeitet | 08.01.2027 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 25.01.2027 | ja |
| Veröffentlichung im App Store | 05.02.2027 | ja |
