# Blattkunde (Sepalio) · claude/pflanzen-leitbild · a8c70d62c
**Urteil:** Bestimmen, Doktor, Herbar, Gießstreifen und Bezahl-Sperre sind echt gebaut. Aber der Gift-Hinweis blendet genau im Warnfall den Haushalt und „unbekannt“ aus, „Foto ergänzen“ wirft die Fotos weg, und Gieß-Erinnerungen sind ab Werk aus und werden nirgends angeboten.
Nur Quelltext gelesen (KI ungeprüft, OpenAI-Guthaben leer). Pfade relativ zu Apps/Blattkunde/Sources/, Kern = Packages/PhotoCore/Sources/PhotoCore/.

**Datenherkunft:** Name, Gift, Pflege, Diagnose = KI (proxy pflanzen.ts / pflanzen-doktor.ts); ohne Proxy-Adresse Demo-JSON (Resources/DemoPlant.json, nur deutsch) mit Marke „Beispiel“ (PlantResultView.swift:28). Garten/Herbar/Fälle = SwiftData auf dem Gerät (BlattkundeApp.swift:34), Haushalt = Fragebogen-Speicher. Licht = Belichtung der Rückkamera (LightMeter.swift:96). Beispiel-Garten nur mit `-seedDemo` (RootView.swift:101).
**Papiere widersprechen sich:** SOLL-Ergänzung „3 Bestimmungen je Tag gratis“, Code und Bezahlseite: 3 insgesamt (Purchases.swift:213, Recipe.swift:47).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Menüleiste 5 Reiter, Bestimmen mittig | Soll P1 | geht | RootView.swift:17-36; Foto 3-start |
| Bestimmen 1–4 Fotos, Mediathek | Soll P2 | halb (KI ungeprüft) | Recipe.swift:96; Kern ScanFlow |
| Ergebnis Name, 3 Balken, Steckbrief | Soll P3 | geht (Demo) | PlantResultView.swift:24-49; Foto 4-ergebnis |
| Gift-Ampel Kind/Hund/Katze + Quelle | Soll P4 | halb | Herbar.swift:255-277: bei einem Treffer verschwinden die anderen Felder, siehe P1 |
| Haushalt hervorheben | Soll V2, VORSTELLUNG | Schein (im Warnfall) | Garden.swift:84-91 nennt alle Betroffenen, ignoriert Haushalt; Hervorhebung nur im Raster ohne Warnung |
| Filter „giftig für meinen Haushalt“ | Soll V2 | halb | GardenView.swift:24 + Garden.swift:77: „unbekannt“ fällt raus |
| „Unsicher“: gezielte Foto-Bitte | Soll V1 | Schein (Knopf) | PlantResultView.swift:131 → Kern ScanFlow.swift:439 phase=.capture: alle Fotos weg, neue Gratis-Auswertung |
| „Erkannt an“ Merkmale | Soll V5, VORSTELLUNG „auf dem Foto“ | halb | PlantResultView.swift:71-91: nummerierte Liste unter dem Foto, keine Marken auf dem Foto |
| „Nicht verwechseln mit“ | Soll V6 | geht (Demo) | PlantResultView.swift:139; Foto 4-ergebnis |
| Doktor-Fallblatt A–C, Schritte | Soll P5/V7 | geht (Demo) | DoctorViews.swift:81-154; Foto 4-doktor-ergebnis |
| Nachkontrolle mit Foto + Erinnerung | Soll V7 | halb | DoctorViews.swift:198 „geplant“ auch bei verweigerter Mitteilung (:241); Fall hat keinen Kontrollfoto-Weg (:265-279) |
| Garten/Herbar speichern, nach Neustart da | Soll P6/V9 | halb | PlantResultView.swift:221-229, SwiftData; Foto 5-garten nur aus Beispieldaten |
| Gieß-Erinnerung | Soll P6, VORSTELLUNG | halb | ProfileScreen.swift:9 aus ab Werk; Garden.swift:57; überfällig → nichts (Kern Reminders.swift:61); siehe P4 |
| Dünge-Erinnerung | Soll P6 | fehlt | nur Text care.fertilize |
| Pflegeverlauf | Soll P6, LEITBILD 3.3 | fehlt | nur lastWatered (Models.swift:249) |
| Gießstreifen der Woche | Soll V8 | geht | Garden.swift:20; testWateringDueAndWeek; Foto 5-garten |
| Herbar-Belege mit Nummer | Soll V9 | geht | Garden.swift:109; testLedgerNumbers |
| Etikett teilen/drucken | Soll V4 | halb | GardenView.swift:176, 252 (ImageRenderer), kein Test |
| Lichtmesser | Soll P7 | halb (am Gerät ungeprüft) | LightMeter.swift:8 getestet (testLightMath); Simulator ohne Kamera zeigt „Zugriff erlauben“ (:75) |
| Licht passt zu dieser Pflanze? | Planta (Nr. 2) | fehlt | LightMeterView kennt die Pflanze nicht (GardenView.swift:205) |
| Eigener Name je Pflanze | APP.md „Monstera im Flur“ | fehlt | Models.swift:251 nickname ohne Eingabe |
| Erinnerung als Widget | PictureThis | fehlt | kein Widget-Ziel in project.yml |
| Bezahlseite nach 1. Ergebnis, 3 gratis, Doktor teilt | Soll P8/V3 | halb | Sperre echt: Kern ScanFlow.swift:353, Purchases.swift:215, RootView.swift:90; Kern-Texte nur de/en |
| 8 Sprachen + Umschalter | Soll P9 | halb | 221 Schlüssel × 8, InfoPlist 8; Kern Resources nur de/en.lproj; Kern-Seiten erst nach Neustart (L10n.swift:30-39) |
| Start: „Heute“-Kreis, 4 Foto-Plätze | Entwurf | Schein | StartView.swift:159 Kreis wie Haken, Tipp öffnet nur Garten; :100 Platz „Blatt“ gefüllt ohne Foto |
| Alles löschen | Kern/Profil | halb | ProfileScreen.swift:85 löscht Nachkontroll-Erinnerungen nicht |
| iCloud-Abgleich | Soll P11 | fehlt | zurückgestellt bis Ja des Inhabers (UEBERGABE 19.12.) |

**Zählung:** geht 7 · halb 12 · Schein 3 · fehlt 6

**Tests:** 10 Einheitstests (Tests/BlattkundeTests.swift) prüfen Wirkung von Rechenlogik: Demo-Dekodierung, unbekannt ≠ ungiftig, Gießtage, Belegnummer, Lichtformel, Haushalt-Risiko. Nicht: Gift-Anzeige im Ergebnis, Erinnerungen, Speichern/Neustart, Bezahl-Sperre, UI-Abläufe. Bildschirmfotos (16) nur mit Beispieldaten.

## Aufgaben
**Blattkunde-P1 Gift-Hinweis verschluckt Haushalt und „unbekannt“** · Problem: Ist eine Gruppe giftig, zeigt ToxicBand nur „Giftig für Katze, Hund, Kinder“ (alle, nicht der Haushalt) und blendet das Raster aus (Herbar.swift:259-276). Hund „unbekannt“ + Katze „giftig“ → Hundehalter sieht nichts zum Hund. Filter zählt „unbekannt“ nicht (Garden.swift:77). Kernversprechen V2. · Änderung: Herbar.swift ToxicBand: Raster immer unter der Warnung; Garden.swift warningTitle: Haushaltsmitglieder zuerst und markiert („in Ihrem Haushalt: Hund“); isRisk/Filter: „unbekannt“ bei Haushaltsmitglied zählt mit eigener Kennzeichnung. · Abnahme: Test cats=toxic, dogs=unknown, Haushalt Hund → Hund-Feld sichtbar, „unbekannt“, hervorgehoben, Pflanze im Filter. · nein

**Blattkunde-P2 „Foto ergänzen“ wirft Fotos weg** · Problem: Knopf (PlantResultView.swift:131) ruft scan.retake → leere Kamera (Kern ScanFlow.swift:439); erste Fotos weg, neue Auswertung kostet eine der 3 Gratis. · Änderung: sofort Texte more.button/more.body ehrlich („Neu aufnehmen: Blatt und Blüte“, texte/de_en.py + 6 JSON); Kern-Wunsch in APP.md „Foto zum Ergebnis hinzufügen, zählt nicht neu“, danach Knopf darauf umstellen. · Abnahme: Demo mit need_more=flower: Text passt zur Wirkung; nach Kern-Umbau freeScansUsed unverändert und 2 Fotos gesendet. · nein

**Blattkunde-P3 Start-Attrappen** · Problem: Kreis neben „Heute gießen“ sieht aus wie Abhaken, öffnet nur den Garten (StartView.swift:159-163); Platz „Blatt“ zeigt gefülltes Blatt ohne Foto (:100). · Änderung: Kreis = „Gegossen“ (lastWatered = jetzt, Watering.schedule); alle 4 Plätze leer. · Abnahme: UI-Test Tipp auf Kreis → Pflanze verschwindet aus „Heute“, Garten zeigt nächsten Termin. · nein

**Blattkunde-P4 Gieß-Erinnerung kommt meist nie** · Problem: Schalter ab Werk aus (ProfileScreen.swift:9), beim „In den Garten“ nicht angeboten (PlantResultView.swift:221); überfällig oder heute nach der Stunde → nichts geplant (Kern Reminders.swift:61); Gießabstand ändern plant nicht neu (GardenView.swift:227); nur eine Mitteilung, danach Stille; überfällig heißt „heute“ (Garden.swift:45). · Änderung: beim ersten Garten-Speichern Mitteilungen erfragen und Schalter setzen; überfällig → nächster Morgen; Stepper ruft schedule; bis „Gegossen“ täglich nachfassen (3 Kennungen); „seit 3 Tagen fällig“; verweigert → Hinweis mit Einstellungen-Link. · Abnahme: Test mit eingespeistem Datum (überfällig → Anfrage morgen 8:00); UI-Test zählt anstehende Mitteilungen. · nein

**Blattkunde-P5 Nachkontrolle nur halb** · Problem: „geplant“ steht auch bei verweigerten Mitteilungen (DoctorViews.swift:198, 241); im Fall gibt es nur „geheilt“, kein Kontrollfoto (:265-279), obwohl Text „Nachkontrolle · Foto am …“; Löschen-alles lässt pflanzen.recheck.* stehen (ProfileScreen.swift:85). · Änderung: Stempel aus Reminders.promise(); Knopf „Kontrollfoto“ öffnet Doktor-Ablauf und hängt Foto+Datum an den Fall (DoctorCase.followUps); deleteAll storniert recheck-Kennungen. · Abnahme: Mitteilungen aus → kein „geplant“; Fall zeigt 2 Fotos mit Datum. · nein

**Blattkunde-P6 Kern-Seiten nur deutsch/englisch** · Problem: Kern-Resources nur de/en.lproj; Bezahlseite, Zustimmung, Fehlerseiten in FR/ES/IT/PT/NL/PL nicht übersetzt; Sprachwechsel wirkt dort erst nach Neustart (L10n.swift:30). · Änderung: Kern-Commit 4e7bac5b8 (hebc7k, nur Packages/) übernehmen; prüfen, ob Kern die App-Sprache sofort liest, sonst Hinweis „gilt nach Neustart“ im Picker. · Abnahme: Simulator Sprache Polski → Bezahlseite polnisch. · nein

**Blattkunde-P7 Dünge-Erinnerung und Pflegeverlauf fehlen** · Problem: Soll P6 verspricht Gieß-/Dünge-Erinnerungen und Verlauf; es gibt nur lastWatered. · Änderung: Specimen fertilizeEveryDays/lastFertilized + Liste CareEvent (Gießen/Düngen mit Datum); Proxy-Feld care.fertilize_every_days (proxy/src/recipes/pflanzen.ts); Detail zeigt Verlauf. · Abnahme: Test Gießen 3× → 3 Einträge, nach Neustart noch da; Düngetermin im Streifen. · nein

**Blattkunde-P8 Planta-Vorsprung: Licht je Pflanze, eigener Name** · Problem: Lichtmesser kennt die Pflanze nicht; zwei Monsteras nicht unterscheidbar (nickname ohne Eingabe). · Änderung: Proxy-Feld care.light_level 0–4; LightMeterView(target:) sagt „passt / zu dunkel“; Textfeld Name+Standort in SpecimenDetailView. · Abnahme: Test LightMath.fits(level:target:); Simulator: Name ändern → Garten und Mitteilung zeigen ihn. · nein
