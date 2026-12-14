# Leitbild aus Videos: Zyklus

Grundlage: 10 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:17 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammengefasste, sachliche Auswertung der 10 Video-Analysen zur Flo-App gemäß den Vorgaben des Projekt-Chats (`docs/leitbild/videos/Zyklus/`).

---

## Kurzurteil

Die Flo-App kombiniert ein zentrales Zyklus-Tracking mit täglichen Gesundheits-Einblicken, modular strukturierten Symptom-Eingaben und granularen Erinnerungsfunktionen. Der Einstieg erfolgt über einen sehr ausführlichen, mit Vertrauenselementen angereicherten Fragebogen, während die tägliche Nutzung über ein prägnantes Kreis-Widget auf der Startseite mit sofortiger Berechnungs-Rückmeldung gelöst ist. Für unsere eigene App bieten sich insbesondere der visuell klare Tagesstatus, die gestaffelte Symptom-Eingabe sowie die Anonymitäts- und Datenschutzfunktionen als Vorbild an, während aufdringliche Paywalls und zu lange Onboarding-Strecken vermieden werden sollten.

---

## Menüleiste

Die Menüleiste am unteren Bildschirmrand unterscheidet sich je nach App-Version, Betriebssystem (Android vs. iOS) und Erscheinungsjahr. Die neuere Android-Fassung (Video 5, 2026) nutzt 5 Reiter, während auf iOS-Geräten teils 4 Reiter (Video 4, Video 6) oder abweichende Benennungen zu sehen sind. 

*Wägung:* Es gilt die neuere Fassung von 2026 bzw. v9.105.0 (Video 5, Video 7).

| Position | Name original | Deutsch (Übersetzung) | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Today | Heute | Haupt-Dashboard, Zykluskreis, Tages-Einblicke | Video 1 (00:32), Video 4 (00:16), Video 5 (00:08), Video 7 (00:01), Video 9 (00:14), Video 10 (07:24) |
| 2 | Insights | Einblicke | Artikel, Ratgeber, Analysen und Gesundheitswissen | Video 1 (00:32), Video 4 (00:16), Video 5 (00:08), Video 7 (00:01), Video 9 (00:14) |
| 3 | Secret Chat(s) | Geheime Chats | Anonyme Community-Foren und Diskussionen | Video 1 (00:32), Video 4 (00:16), Video 5 (00:08), Video 7 (00:01), Video 9 (00:14) |
| 4 | Messages / My partner / Explore | Nachrichten / Mein Partner / Entdecken | Partner-Kopplung (V1, V5, V7) oder Wissensbereich (V9) | Video 1 (00:32), Video 5 (00:08), Video 7 (00:01), Video 9 (00:14) |
| 5 | Partner / More | Partner / Mehr | Einstellungen, Profilzugang, Zusatzfunktionen | Video 1 (00:32), Video 4 (00:16), Video 5 (00:08) |

### Widersprüche in den Menüleisten:
- **Reiter-Anzahl & Namen:** Video 1 (2024/2025, Android, 00:32) zeigt *Today, Insights, Secret Chat, Messages, Partner*. Video 4 (iOS, 00:16) zeigt nur 4 Reiter: *Today, Secret Chats, Insights, More*. Video 5 (2026, Android, 00:08) zeigt 5 Reiter: *Today, Insights, Secret Chats, My partner, More*. Video 9 (iOS, 00:14) zeigt an Position 4 *Explore* und an Position 5 *Partner*. 
- *Auflösung:* Auf Android ist die 5-Reiter-Struktur mit Partner-Einbindung der neuere Standard (Video 5), während iOS-Fassungen teilweise kompaktere 4-Reiter-Menüs nutzen.

---

## Startseite (von oben nach unten)

Die Startseite („Heute“) gliedert sich vertikal wie folgt:

1. **Kopfbereich:**
   - **Oben links:** Profil-/Avatar-Icon (Zugang zu Einstellungen und Erinnerungen; Video 1, 00:32; Video 6, 00:15; Video 10, 07:24).
   - **Oben Mitte:** Datumsanzeige des ausgewählten Tages (z. B. „June 29“ in Video 5, 00:08; „December 2“ in Video 4, 00:16; „April“ in Video 10, 07:24).
   - **Oben rechts:** Kalender-Icon zum Aufruf der Monatsansicht (Video 1, 00:32; Video 5, 00:13) sowie teilweise Chat-/Benachrichtigungssymbole.
2. **Datumsleiste (Wochenband):**
   - Horizontale Tagesleiste mit Datumswerten (z. B. 27–4), wobei der gewählte Tag eingekreist ist (Video 1, 00:32; Video 5, 00:08; Video 10, 07:24).
3. **Zentraler Zykluskreis (Hauptbereich):**
   - **Status vor Eintragung:** Text zum Status („Period in X days“ / „Periode in 3 Tage“ / „Period in 1 day“; Video 4, 00:16; Video 5, 00:08; Video 10, 07:24).
   - **Subtext:** Angabe zur Schwangerschaftschance („Low/High chances of getting pregnant“ / „Geringe Chance schwanger zu werden“; Video 5, 00:08; Video 10, 07:24).
   - **Zentraler Knopf:** Rosa Button „Log period“ / „Periode eingeben“ (Video 1, 00:32; Video 4, 00:16; Video 10, 07:24).
   - **Status nach Eintragung:** Kreissegment füllt sich rosa; Text wechselt zu „Period Day X“ (Video 1, 00:40; Video 4, 00:38). Nach der Neuberechnung erscheint kurz die Rückmeldung „Updating predictions...“ / „Predictions updated“ (Video 4, 00:30; Video 9, 00:31).
4. **Knopf unter dem Kreis:**
   - Sobald eine Periode aktiv ist, wechselt der Button zu „Edit period dates“ (*Periodentage bearbeiten*) (Video 1, 00:40; Video 4, 00:38; Video 7, 00:01; Video 8, 00:36).
5. **Kacheln unter dem Kreis („My daily insights - Today“ / Tägliche Einblicke):**
   - Kachel „Log your symptoms“ mit Plus-Symbol (Video 1, 00:45; Video 4, 00:16; Video 5, 00:08; Video 10, 07:24).
   - Erfassungs-Kacheln in der deutschen Fassung (Video 10, 07:24): Kacheln für „Gewicht“ (z. B. 59,1 kg), „Schlaf“ (7 Std. 40 Min.), „Schritte“ (12.775) und „Wasser“.
   - Aufklärungs- und Vorschau-Kacheln („Today's chance of pregnancy“, „Symptoms to expect“, „Your free gift!“; Video 1, 00:45; Video 4, 00:16; Video 5, 00:08).
   - Nach der Periodeneingabe/Eisprung-Neuberechnung schaltet der Bereich auf spezifische Themen um (z. B. Schnell-Karussell „Signs around ovulation“ oder Bereich „During your period“; Video 1, 00:50; Video 5, 00:41).
6. **Unterer Bereich (beim Scrollen nach unten):**
   - Artikel-Kacheln („Based on your current cycle“; Video 1, 00:51), Symptom-Checker (PCOS-Selbsteinschätzung; Video 1, 00:52), Zyklus-Verlauf („My cycles“) und Zyklus-Zusammenfassung mit Status-Labels (Video 1, 00:54).

---

## Kernabläufe

### 1. Ablauf „Periode eintragen“
- **Schritt 1:** Auf der Startseite auf den rosa Knopf „Log period“ / „Periode eingeben“ im Hauptkreis tippen (Video 1, 00:34; Video 4, 00:19; Video 9, 00:15) (**1 Tipp**).
- **Schritt 2:** Im geöffneten Kalender die gewünschten Periodentage durch Antippen auswählen bzw. markieren (Video 1, 00:35; Video 4, 00:27; Video 9, 00:27) (**ca. 1 bis 6 Tipps**).
- **Schritt 3:** Unten rechts auf den Knopf „Save“ (*Speichern*) tippen (Video 1, 00:38; Video 4, 00:28; Video 9, 00:30) (**1 Tipp**). Die App kehrt zur Startseite zurück und blendet kurz „Updating predictions...“ ein (Video 4, 00:30; Video 9, 00:31).
- **Gesamtzahl der Tipps:** 3 Tipps (Video 4) bis ca. 8 Tipps (Video 1).
- **Quellen:** Video 1 (00:34–00:38), Video 4 (00:19–00:38), Video 9 (00:15–00:31).

### 2. Ablauf „Periodentage im Kalender bearbeiten / Historie nachtragen“
- **Schritt 1:** Auf der Startseite auf das Kalender-Icon oben rechts tippen (Video 5, 00:13) oder direkt unter dem Hauptkreis auf „Edit period dates“ tippen (Video 1, 00:40) (**1 Tipp**).
- **Schritt 2:** In der Kalenderansicht auf den Knopf „Edit period dates“ unter dem Monatsraster tippen (Video 5, 00:21) oder in vergangene Monate scrollen (Video 9, 00:16) (**1 Tipp / 1 Wischgeste**).
- **Schritt 3:** Alte Tage durch Abwahlen deaktivieren (Video 5, 00:25) (**ca. 5 Tipps**).
- **Schritt 4:** Neue Periodentage durch Antippen/Wischen auswählen (Video 5, 00:28; Video 9, 00:27) (**ca. 1 bis 5 Tipps**).
- **Schritt 5:** Unten rechts auf „Save“ (*Speichern*) tippen (Video 5, 00:30; Video 9, 00:30) (**1 Tipp**).
- **Schritt 6:** Kalender über das Schließen-Symbol (`X`) verlassen oder automatisch zurückkehren (Video 5, 00:37) (**1 Tipp**). Das System zeigt die Bestätigung „Cycle predictions have been improved!“ (Video 5, 00:37).
- **Gesamtzahl der Tipps:** ca. 4–5 Tipps (Video 9) bis ca. 15 Tipps (Video 5).
- **Quellen:** Video 1 (00:40), Video 5 (00:13–00:37), Video 9 (00:15–00:31).

### 3. Ablauf „Symptome eintragen“
Es existieren zwei Wege: eine Schnellabfrage auf der Startseite sowie das vollständige Menü.

- **Ablauf A: Schnellabfrage auf der Startseite:**
  - Nach dem Eintragen der Periode erscheint ein Banner („Have you noticed any menstrual symptoms today?“). Symptom wählen („Cramps“, „Backache“, „Fatigue“) und auf „Apply“ tippen (Video 1, 00:39) (**1 Tipp**).
- **Ablauf B: Vollständiges Menü (deutsche UI, Video 10):**
  - **Schritt 1:** Auf der Startseite unten rechts auf das türkise Plus-Symbol `+` tippen (Video 10, 07:26) (**1 Tipp**).
  - **Schritt 2:** Es öffnet sich die Detailseite des Tages („Zyklustag 26“) (Video 10, 07:27).
  - **Schritt 3:** Durch die Gruppen scrollen und Eintrags-Kacheln auswählen (Video 10, 08:02–10:37):
    - *Sex und Lust auf Sex:* Ich hatte keinen Sex, Geschützter Sex, Ungeschützter Sex, Große Lust auf Sex, Masturbation.
    - *Stimmung:* Gelassen, Glücklich, Dynamisch, Verspielt, Stimmungsschwankungen, Gereizt, Traurig, Schuldig fühlen, Verwirrt, Zwangsgedanken, Lustlos, Sehr selbstkritisch.
    - *Symptome:* Alles ist gut, Krämpfe, Empfindliche Brust, Kopfweh, Kreuzschmerzen, Akne, Übelkeit, Müdigkeit.
    - *Scheidenausfluss:* Kein Ausfluss, Schmierblutung, Klebrig, Cremig, Eiweißartig, Wässrig.
    - *Anderes:* Reise, Stress, Krankheit oder Verletzung, Alkohol.
    - *Notizen:* Freitextfeld.
    - *Körperliche Aktivität:* Nicht gelaufen, Laufen, Radfahren, Fitness, Aerobic & Tanzen, Yoga, Teamsport, Gewichtheben.
    - *Mehr Parameter (über Zusatz-Button):* Basaltemperatur (Graph-Eingabe), Schwangerschaftstest (Positiv/Negativ), Eisprungtest (Positiv/Negativ), Orale Verhütungsmittel/OK (Pille genommen/vergessen), Andere Pillen.
    - *Englische Kategorien (Video 7, 00:05):* Mood (Calm, Mood swings, Happy, Energetic), Symptoms (Everything is fine, Cramps, Tender breasts, Fatigue, Acne, Backache, Headache, Craving), Vaginal discharge (No discharge, Eggwhite, Spotting, Sticky).
  - **Schritt 4:** Unten auf „Symptome anwenden“ / „Speichern“ tippen (Video 10, 11:42) (**1 Tipp**).
- **Gesamtzahl der Tipps:** 1 Tipp (Schnellleiste, Video 1) bzw. ca. 8 Tipps im Live-Beispiel (Video 10).
- **Quellen:** Video 1 (00:39), Video 7 (00:05), Video 10 (07:26–11:42).

---

## Weitere Bildschirme

### Kalender (Zeichen und Legende)
- **Visuelle Zeichen:**
  - *Periodentag:* Rosa gefüllter Kreis mit weißem Tropfen-Symbol (Video 4, 00:27; Video 5, 00:14; Video 9, 00:27).
  - *Aktuell gewählter Tag in Bearbeitung:* Rosa gefüllter Kreis mit weißem Häkchen `✓` (Video 1, 00:35; Video 5, 00:23; Video 9, 00:27).
  - *Vorhergesagte Periode:* Gestrichelte/punktierte graue Kreise (Video 5, 00:14; Video 9, 00:16).
  - *Fruchtbarkeitsfenster / Eisprung:* Durchgezogene schwarze Kreise (Video 5, 00:14) bzw. grüner Kreis mit Text „OVULATION 11“ (Video 7, 00:03).
  - *Heutiger Tag:* Rot/Rosa eingekreist mit Beschriftung „TODAY“ über dem Kreis (Video 1, 00:35).
  - *Scroll-Hilfe:* Button „Back to Today“ (*Zurück zu Heute*) oben im Kalender (Video 4, 00:22; Video 9, 00:16).
- **Legende:** Eine eigene Zeichenerklärung/Legende wird in keinem der Videos auf der Kalenderseite eingeblendet.

### Zyklus-Verlauf / Grafiken
- **Textuelle Zusammenfassung:** Unter „My cycles“ steht der aktuelle Status („Current cycle: 1 day“) und unter „Cycle summary“ gibt es Kacheln mit Farbsymbolen und Badges: „ABNORMAL“ (gelb), „NORMAL“ (grün), „IRREGULAR“ (gelb) (Video 1, 00:54).
- **Grafiken:** Im Onboarding wird eine schematische Hormonkurve (Östrogen/Progesteron) gezeigt (Video 2, 00:48). Im Symptom-Menü existiert eine kleine Eingabegrafik für die Basaltemperatur (Video 10, 10:40). Eine Vollbild-Zykluskurve im laufenden Tracking-Betrieb zeigen die Videos nicht.

### Erinnerungen
- **Zugang:** Profil-Icon → „Settings“ → „Reminders“ (Video 5, 00:06; Video 6, 00:19) (**2 Tipps**).
- **Strukturierte Kategorien (Video 6, 00:20–00:39):**
  - *Secret Chats:* Push-Benachrichtigungen (Kippschalter).
  - *Cycle:* „Period in a couple of days“ (mit Zeit 10:00 AM), „Period end“, „Period start“ (Zeit 10:00 AM), „Ovulation“ (Zeit 8:00 PM). Zeigt jeweils Ein/Aus-Schalter, Vorschautext und Uhrzeit.
  - *Medication and Contraception:* „Contraception“ sowie Direkt-Link „Add a pill reminder“.
  - *Lifestyle:* „Log weight“, „Log sleep“, „Log temperature“.
- In Video 10 (07:39, 11:34) existieren direkte Verlinkungen zu den Erinnerungen aus den Eingabemasken für Wasser und Verhütungsmittel.

### Ziel wechseln (Zyklus → Kinderwunsch)
- **Onboarding:** Zielauswahl erfolgt zu Beginn („What are your goals?“ / „Get pregnant“, „Track my period“, „Track my pregnancy“; Video 2, 00:30; Video 3, 00:30).
- **Einstellungen:** Im Einstellungsmenü unter „My goal:“ stehen drei Optionen bereit: „Track cycle“, „Get pregnant“, „Track pregnancy“ (Video 6, 00:17). Der aktive Umschaltvorgang wird im Video nicht ausgeführt. Video 7 (00:08) zeigt die Schwangerschaftsansicht („Follow your baby's development“ mit Wochen-Reitern „7 weeks“, „8 weeks“).

---

## Einstieg und Bezahlseite

### Fragebogen beim ersten Start (Seite für Seite)
Der Ersteinrichtungs-Ablauf ist ein mehrstufiger Prozess (ca. 13 bis 25 Tipps), der Datenabfragestufen mit Marketing- und Trust-Elementen verbindet:
1. **Willkommen & Datenschutz:** Vertrauens-Info („#1 female OB-GYN-recommended app“), AGB- und Datenschutz-Einwilligung („Privacy first“; Video 2, 00:15; Video 3, 00:23).
2. **Konto-Erstellung:** Google-Login, E-Mail oder „I'll register later“ (Video 3, 00:20).
3. **Nutzungstyp & Herkunft:** „Are you using Flo for yourself?“ (Ja / Partner-Code) und Herkunftsumfrage („Skip“-Option; Video 1, 00:19; Video 2, 00:24; Video 3, 00:27).
4. **Stammdaten & Ziele:** Geburtsjahr (Scrollrad), Hauptziel („Track my period“, „Get pregnant“, „Understand my body“; Video 2, 00:30; Video 3, 00:28), Körpergewicht (Video 1, 00:27).
5. **Social Proof & Feature-Slides:** Zwischenschaltung von Statistiken („Tracked over 2.2 billion cycles“, „3.5M+ 5 star ratings“; Video 2, 00:35, 00:43; Video 3, 00:32, 00:40) sowie Feature-Vorschauen („Well-being battery“, Hormonschwankungen; Video 2, 00:44–00:48).
6. **Spezifische Themen & Einstellung:** Abfrage persönlicher Anliegen („Spot signs of PCOS“, „Decode my discharge“, Einstellung zur Periode; Video 1, 00:21; Video 2, 00:39; Video 3, 00:35).
7. **Letzte Periode:** Kalendereingabe des letzten Periodenstarts mit Ausweichknopf „I don't remember“ (Video 3, 00:42).
8. **Analyse & Ladebildschirm:** Prozentanzeige („Know your data is safe - ISO 27001 Certified“, 98%) und Übergang („Welcome to Flo!“; Video 1, 00:28–00:30).

### Bezahlseite
- **Wann:** Poppt teils direkt beim Öffnen der App als Overlay auf (Video 4, 00:15) oder ist über den App Store / Einstellungen einsehbar (Video 6, 00:16; Video 7, 00:29).
- **Tarife & Preise (Video 4, 00:15):**
  - *Yearly Plan (Jahrestarif):* 59,99 $ / Jahr (entspricht 5,00 $ / Monat).
  - *Flo Family Plan (Familientarif 1–5 Personen):* 79,99 $ / Jahr (entspricht 6,67 $ / Monat).
- **Testzeit:** Umschalter „Not sure yet? Enable free trial.“ (Video 4, 00:15; Video 7, 00:29). Die genaue Tagesanzahl der Testphase wird nicht genannt.
- **Was gratis bleibt:** Das grundlegende Zyklustracking bleibt dauerhaft kostenlos (Video 8, 00:18).
- **Kostenpflichtig (Premium):** Personalisierte Gesundheitsberichte, erweiterte Symptom-Analysen, geführte Wellness-Pläne und tiefergehende Inhalte sind hinter einer Paywall gesperrt (Video 7, 01:08; Video 8, 00:26).

---

## Stärken und Beschwerden laut Videos

### Stärken:
- **Sofortiges visuelles Status-Feedback:** Die direkte Aktualisierung des Hauptkreises („Period Day 1“ / „Ovulation in 1 day“) und der Banner-Hinweis „Predictions updated“ nach der Eingabe geben hohe Nutzersicherheit (Video 1, Video 4, Video 5, Video 9).
- **Anonymer Modus („Anonymous Mode“):** Ermöglicht die Nutzung der App ohne Verknüpfung von Namen oder E-Mail-Adresse, was Bedenken bezüglich sensibler Gesundheitsdaten ausräumt (Video 7, Video 8).
- **Gestaffelte Symptom-Erfassung:** Die Trennung in Alltags-Symptome und erweiterte Parameter („Mehr Parameter“ für Basaltemperatur/Pille) hält das Interface übersichtlich (Video 10).
- **Gute Kalender-Navigation:** Der Button „Back to Today“ erleichtert das Orientieren beim Nachtragen historischer Daten enorm (Video 4, Video 9).
- **Modular gegliederte Erinnerungen:** Übersichtliche Trennung in Zyklus, Verhütung und Lebensstil mit klarer Vorschau von Benachrichtigungstext und Uhrzeit (Video 6).

### Beschwerden / Schwächen:
- **Harte Paywall-Unterbrechungen:** Das automatische Aufpoppen von Bezahlschranken beim App-Start hemmt den Arbeitsfluss (Video 4).
- **Hohe Premium-Einschränkung:** Ein Großteil vertiefender Gesundheitsberichte und Analysen ist gesperrt („locked behind premium“; Video 7, Video 8).
- **Sehr langer Fragebogen:** Mit über 20 Einzelschritten im Onboarding besteht das Risiko von Abbrüchen (Video 2).
- **Ungenauigkeiten bei unregelmäßigen Zyklen:** Nutzer kritisieren ungenaue Eisprung-Vorhersagen bei abweichenden Zykluslängen (Video 7).
- **Historische Datenschutz-Bedenken:** Erwähnung von FTC-Vergleichen und Sammelklagen bzgl. Datenweitergabe bei älteren App-Fassungen (Video 8).

---

## Empfehlungen für unsere App

1. **Dynamischer Hauptkreis mit Vorhersage-Status:** Ein zentrales Element auf der Startseite nutzen, das sowohl den aktuellen Zyklustag als auch die primäre Aktion („Periode eintragen“ / „Bearbeiten“) vereint und nach Eingabe sofort den aktualisierten Status anzeigt.
2. **Datenschutz durch anonymen Modus:** Einen vollwertigen „Anonymen Modus“ ohne Registrierungspflicht anbieten, um maximale Datensicherheit für sensible Gesundheitsdaten zu gewährleisten.
3. **Zwei-Stufen-Symptom-Interface:** Standard-Symptome (Stimmung, Krämpfe, Ausfluss) direkt erreichbar machen, während medizinische Spezialdaten (Basaltemperatur, Ovu-Tests, Pille) unter einem erweiterbaren Bereich („Mehr Parameter“) abgelegt werden.
4. **System-Rückmeldung bei Berechnungen:** Visuelle Bestätigungen wie „Zyklusvorhersage aktualisiert“ nach der Dateneingabe anzeigen, um Vertrauen in die Algorithmen zu schaffen.
5. **Schnelles Nachtragen mit Navigationshilfe:** Kalender als vertikal scrollbares Raster gestalten und zwingend eine Schaltfläche „Zurück zu Heute“ anbieten.
6. **Erinnerungen mit Text-Vorschau:** In den Einstellungen nicht nur Schalter anbieten, sondern den genauen Push-Text und die Uhrzeit transparent anzeigen.
7. **Schlankes Onboarding mit Skip-Optionen:** Das Ersteinrichtungs-Menü auf essenzielle Daten begrenzen und bei persönlichen Fragen stets eine „Überspringen“-Schaltfläche bereitstellen.
8. **Statistische Zyklus-Labels:** Abweichungen verständlich mit Status-Badges („Normal“, „Unregelmäßig“) kennzeichnen und Sonderfälle bei unregelmäßigen Zyklen transparent erklären.

---

## Lücken (was kein Video zeigt)

- **Kalender-Legende:** Kein Video zeigt eine aufrufbare Zeichenerklärung oder Legende innerhalb der Monats-Kalenderansicht.
- **Interaktive Vollbild-Zykluskurve:** Kein Video zeigt eine interaktive, visuelle Verlaufsgrafik der Zykluslängen oder Hormonwerte im normalen Tracking-Betrieb (außer Onboarding-Erklärgrafik und NFP-Temperaturtabelle).
- **Vollständiger Ziel-Wechsel im Betrieb:** Der tatsächliche Ablauf des Ziel-Wechsels (z. B. Wechsel von Zyklus-Tracking zu Kinderwunsch) im laufenden Menü wird in keinem Video aktiv durchgeklickt.
- **Genaue Gratis-Grenzen:** Die exakte Dauer der kostenlosen Testphase auf der Bezahlseite (z. B. 7 oder 14 Tage) wird in den Videos nicht namentlich genannt oder gezeigt.
- **Durchgängige Menü-Interaktion:** Kein Video klickt alle Reiter der unteren Menüleiste nacheinander live durch.
