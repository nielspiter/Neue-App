# Nachprüfung Wortlaut (Fonotinta) · Zweig claude/mitschrift-leitbild

## Lauf 1 · 22.12.2026 · Code 632f06c90 · CI 50991302829 grün (40 App-Tests) · Fotos 50979785060 (Stand 8eb9560ff)
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8,5 |
| menschlich statt KI | 7 | 8 |
| eigenständig | 7 | 8,5 |
| Klarheit | 8 | 8 |
| Handwerk | 5 | 7 |

Grundlage: 58 Bilder (Stand 8eb9560ff), Quelltext 632f06c90, Lauf 50991302829: 40 App-Tests und 105 Kern-Tests grün. Es gibt keinen einzigen UI-Test. Pfade ohne Zusatz: `Apps/Wortlaut/Sources`.

### 1. Noten (vor Teil B festgelegt)
- **Leicht/modern 8,5:** 3-start und 2-aufnahme sind luftig, mit feinen Linien, einer Farbe und einem Hauptknopf.
- **Menschlich 8:** Das Gesprächsband wirkt gestaltet (5-ordner). Einstieg und Bezahlseite (1-einstieg, 8-bezahlseite) sind Standard mit Häkchenliste und Systemschrift.
- **Eigenständig 8,5:** Band mit Fähnchen in Liste, Ordner und Abschrift; keine andere App des Hauses sieht so aus.
- **Klarheit 8:** Start und Aufnahme sind sofort klar. „Mehr Werkzeug“ (8-bezahlseite) sagt nicht, was man kauft.
- **Handwerk 7:** nl-3 kürzt die Abschrift („opnieuw…“), fr-5/pt-5 zeigen „Franç…“/„Portu…“, deutsche Anführungszeichen in allen Sprachen, „21. Dec“ in en-4.

### 2. Gestaltungsaufgaben
1. **8-bezahlseite:** Kein Vorteil ohne Scrollen sichtbar. Titel „Unbegrenzt mitschreiben“, darunter 3 Zeilen (unbegrenzt, PDF/Untertitel, Zusammenfassung); die drei Verweise in eine Zeile (spart rund 110 pt). Abnahme: 3 Vorteile, beide Preise und Knopf auf einem Bild.
2. **4-abschrift (Markenzeichen):** Alle Bilder zeigen fertig benannte Sprecher. Echte Aufnahmen beginnen mit grauem Band und „Wer?“ an jedem Absatz. Diesen Zustand gestalten: Band in #8C1C9A statt Grau, eine Zeile „Wer spricht? Namen vergeben“, danach färbt sich das Band. Abnahme: Bild „frisch aufgenommen, ohne Namen“.
3. **1-einstieg:** Sprechblase durch das Gesprächsband ersetzen, das sich füllt; Titel in Gantari statt Systemschrift. Abnahme: Band auf Bild 1.
4. **store-en/fr/…-1, -3, -4:** Datum in deutscher Form („Saturday, 19. December“, „Tue 22.12.“). Fotos mit passender Region aufnehmen. Abnahme: „Saturday 19 December“.
5. **2-aufnahme:** Ältere Zeilen #8B93A0 haben nur 2,97:1. Auf #6F7785 abdunkeln. Abnahme: mindestens 4,5:1.
6. **6-suche-leer, 0-start-leer:** rund 400–550 pt leer. In der Suche häufige Namen/Ordner als Einstieg zeigen. Abnahme: mindestens 3 antippbare Vorschläge.

### 3. Aufgaben
| ID | Urteil | Beleg |
|---|---|---|
| P1 | bestanden in der Simulation, Anruf nur am Gerät prüfbar | testCallInterruptsAndContinues, testHeadsetChangeRestartsMicrophone, testBlockedMicrophone… grün; Lücken siehe Fehler 4 |
| P2 | bestanden | testSilenceDoesNotEndTheTranscript, testNoRecognitionWhilePaused; wären mit dem alten Fehler rot |
| P3 | halb | 10+2 Wörter und Stopp-Warten grün; 60-Minuten-Datei mit ≥ 90 % fehlt (Gerät) |
| P4 | halb | testCrashedRecordingIsRescued grün, aber die Rettung kann Ton löschen (Fehler 1) |
| P5 | halb | testLateFactReachesTheSummary grün mit nachgebautem Modell; Fehleranzeige nur im Quelltext; echtes Modell ungeprüft |
| P6 | halb | testFileIsTranscribedAgain grün; Menü ohne Bild; Textverlust möglich (Fehler 2) |
| P7 | halb | 20.000 Wörter < 5 ms grün; „Speicher voll“ hat keinen Test |
| P8 | halb | testSubtitlesAreShort, testSpeakerScopes grün; „Einstellungen öffnen“ ohne Bild oder Lauf |
| D1, D2 | bestanden | 3-start: eine Kante bei 20 pt, genau ein Aufnahmeknopf |
| D3 | bestanden | 3-start, 4-abschrift-mitte (Zeiger), testBandIsToScale; ohne Namen nur grau |
| D4, D5, D6 | bestanden | 4-abschrift; 2-aufnahme; 5-ordner |

Nach den Bildern geändert, also gebaut ohne Bild: Anführungszeichen je Sprache, Sprachname ohne Kürzung, nl-Abschrift ohne „…“, „3 Gespräche je Woche“ statt „Gratis-Auswertungen zum Start: 3“. Die nl-Korrektur stellt nur die Textsprache auf Englisch; ob das wirkt, muss ein Bild zeigen.

### 4. Neue Fehler, schwerster zuerst
1. **Rettung kann den Ton endgültig löschen (aus dem Quelltext gelesen).** Scheitert das Zusammensetzen der Teilstücke, etwa bei vollem Speicher, legt `Rescue.swift:123-127` das Gespräch ohne Ton an oder gar nicht und löscht danach die noch guten Teilstücke. Ohne Text verschwindet alles stumm, mit Text steht dort „Zu diesem Beispiel gibt es keinen Ton“ (`TranscriptView:168`). Auch `RootView.swift:91` löscht die Teilstücke, ohne zu prüfen, ob die Hauptdatei lesbar ist; „Bis hierher ist alles gesichert“ ist damit nicht belegt. Abnahme: Test mit scheiterndem Zusammensetzen und mit kaputter Hauptdatei; Teilstücke bleiben, die App sagt es.
2. **„Abschrift neu erstellen“ kann vorhandenen Text verlieren.** Erst drei gescheiterte Stücke in Folge brechen ab (`FileTranscriber.swift:27-28`). Ein oder zwei (je rund 50 s) werden übersprungen, dann wird die alte Abschrift ohne Hinweis ersetzt (`TranscriptView:489`). Abnahme: Test mit einem gescheiterten Stück; alter Text bleibt dort oder Hinweis erscheint.
3. **„Alle Gespräche löschen“ ist unvollständig und unsicher.** Die letzten Suchbegriffe (z. B. Krankheiten) und der Rettungsordner bleiben (`ProfileView:239-244`). Fehler werden verschluckt, der Ton wird trotzdem gelöscht. Der eigene Kommentar in `RootView:152` nennt das benutzte Sammel-Löschen unzuverlässig. Rückfrage ist vorhanden, Test fehlt. Abnahme: Test, danach 0 Gespräche, 0 Ordner, 0 Dateien, 0 Suchbegriffe.
4. **Lücken ohne Spur.** Nach Anruf oder belegtem Mikrofon läuft die Aufnahme weiter, das fertige Gespräch zeigt die Lücke nirgends. Um die Erlaubnis für die Mitteilung „angehalten“ wird ohne Abo erst nach der zweiten Aufnahme gebeten (`RootView:95`), vorher kommt keine. Setzt die Erkennung ab dem 6. Fehler in Folge 16–24 s aus, werden nur 12 s Ton nachgeholt (`AudioTap:86`, `Recorder:429`); der Hinweis verschwindet mit dem nächsten Wort. Abnahme: Zeile „Hier fehlen n Minuten“ in der Abschrift und Angebot, sie neu zu erstellen.
5. **App-Sprache anders als iPhone-Sprache: Bezahlseite gemischt.** Kern-Texte folgen immer dem iPhone (`PhotoCore/Config/L10n.swift:16`; steht auch in `screenshots.txt`). Titel und Vorteile bleiben nach einem Wechsel bis zum Neustart in der alten Sprache (`Recipe.swift:105, 141`). Es gibt kein Bild der Bezahlseite außer Deutsch. Abnahme: Bezahlseite nach Wechsel auf Französisch, ein Bild, eine Sprache.
6. **Falsche Erkennungssprache ist nicht heilbar.** „Neu erstellen“ nimmt immer die Sprache der Aufnahme (`TranscriptView:485`). Abnahme: Sprachauswahl im Dialog.
7. **„Keine Cloud“ ist zu absolut.** Ton und Text gehen bei eingeschalteter iCloud-Sicherung mit. Die Datenschutzseite sagt das ehrlich, Einstieg und Datenblatt in der App nicht. Abnahme: ein Satz im Datenblatt.
8. **Kleiner:** Der Kern-Text ohne Preis duzt („Prüfe deine Internetverbindung“), die App siezt. Nach Löschen eines Gesprächs gibt es das Gratis-Kontingent zurück. 3-start blendet die Gratis-Zeile aus, die echte Nutzer sehen (`ConversationsView:23`).

**Aussagen geprüft und in Ordnung:** Erkennung streng auf dem Gerät (`requiresOnDeviceRecognition`), sonst nur Ton; kein Netzaufruf im App-Code; „Ich“ nennt keinen KI-Dienst (eigene Seite, nur im Quelltext geprüft). § 201 StGB ist richtig wiedergegeben, die anderen Sprachen sagen „in vielen Ländern“. Ohne Antwort von Apple steht kein erfundener Preis da, der Kaufknopf ist gesperrt, „Erneut“ ist vorhanden. Keine nicht öffentlichen iOS-Felder; nur undokumentierte Fehlernummern werden ausgewertet (`Speech.swift`, 203/1110). Automatische Sprecher-Trennung gibt es nicht; die Store-Texte sagen ehrlich „von Hand“, die Store-Bilder legen mehr nahe. Abschrift, Namen und Zusammenfassung in den Bildern sind Beispieldaten.

**Rundum belegt:** leerer Start, 8 Sprachen (5 Ansichten), dunkel (3 Ansichten), Bezahlseite Deutsch, größte Schrift nur auf der Bezahlseite. **Nur per Test, ohne Bild:** verweigertes Mikrofon, Absturz, Unterbrechung. **Nicht belegt:** abgelehnte Spracherkennung, „Ich“ unterer Teil, Löschen, große Schrift in Aufnahme und Abschrift.
**Größte fehlende Funktion (aus meinem Wissen):** automatische Sprecher-Erkennung wie bei Otter.

### 5. Nicht prüfbar
Echtes Mikrofon, Anruf, Sperrbildschirm, 60-Minuten-Aufnahme, Qualität von Abschrift und Zusammenfassung, Kauf bei Apple. **Braucht Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind noch Platzhalter.

Urteil: Noch nicht freigeben. Gestaltung stark (D1–D6 bestanden), aber Fehler 1–5 vorher beheben, dann Gerätetest mit Anruf und 60 Minuten.
