# Funktionsliste des Marktführers Flo, Bedienwege, Design, Chancen

Stand 2026-12-14. Quellen-Nummern beziehen sich auf `QUELLEN.md` (Q1 … Q78). Unser Stand nach `SOLL.md`, `LEITBILD.md` und dem
Code in `Sources/` (Report.swift, ReminderPlan.swift, CycleMath.swift, Views). **Status:** haben wir = im Soll Pflicht und im Code
angelegt · besser = haben wir, und ehrlich besser als Flo · später = gewollt, nicht in Fassung 1 · bewusst nicht = verstößt gegen
unsere Grenzen (Daten bleiben auf dem iPhone, keine Diagnose, keine Verhütung, keine Gemeinschaft, Schwangerschaft = Geschwister-App).
F1–F19 = Nummern aus `LEITBILD.md`.

## 1. Funktionsliste (52 Punkte)

### Einstieg und Konto
| Nr. | Funktion bei Flo | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 1 | Ziel wählen: Zyklus · Schwanger werden · Schwangerschaft · Perimenopause | gratis (Perimenopause-Werkzeuge Premium) | Q26, Q28, Leitbild | **haben wir** für Zyklus/Kinderwunsch; Schwangerschaft = Geschwister-App; Perimenopause **später** (Text-Hinweis) |
| 2 | Langer Fragebogen (bis 159 Bildschirme, 2024), Vertrauens-Sätze, Tracking-Abfrage mitten drin | – | Q57 | **besser**: kurzer Fragebogen ohne Tracking-Abfrage (es gibt kein Tracking) |
| 3 | Konto (E-Mail/Apple/Google), Anmeldung für Gerätewechsel | gratis | Q13, B-Nr. 26/37 | **bewusst nicht** – kein Konto; Gerätewechsel über iPhone-Backup + eigene Datei-Sicherung (**später** prüfen) |
| 4 | Anonymer Modus (ohne Name/E-Mail/IP; dann ohne Partner, Web-Abo, Wearables) | gratis | Q4, Q38, Q63 | **besser** (entfällt: alles anonym, weil nichts das Gerät verlässt) |
| 5 | Altersabfrage / Geburtsjahr | gratis | Leitbild (vermutet) | **haben wir** (Kern-Schutz Alter, ab 16) |

### Eintragen
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 6 | Periode eintragen per Knopf am Kreis (F1) | gratis | Q12-Leitbild, Video 1/4/9 | **besser**: 1 Tipp „Periode beginnt heute“ statt 3–8 |
| 7 | Periodentage im Kalender bearbeiten / nachtragen | gratis | Leitbild, Video 5 | **haben wir** |
| 8 | Blutungsstärke (3 Stufen) | gratis | B-Nr. 51 | **besser**: 4 Stufen inkl. Schmierblutung |
| 9 | 70+ Symptome/Stimmungen in Gruppen (Sex, Stimmung, Symptome, Ausfluss, Anderes, Aktivität, Notiz) (F4) | gratis | Q4, Video-Zusammenfassung | **haben wir** (ca. 40 in 8–10 Gruppen, Chips) |
| 10 | Schmerz-Skala | fehlt (Nutzerwunsch) | B-Nr. 51 | **später** (Chance, kleine Arbeit) |
| 11 | Basaltemperatur eintragen (F7) | gratis | Q26 | **haben wir** |
| 12 | LH-/Eisprungtest eintragen (F7) | gratis | Q26 | **haben wir**; **besser**, wenn positiver LH die Schätzung sichtbar beeinflusst (Klage B-Nr. 34) |
| 13 | Schwangerschaftstest eintragen | gratis | Video-Zusammenfassung „Mehr Parameter“ | **haben wir** (positiver Test beendet die Vorausschau, Hinweis Geschwister-App) |
| 14 | Pille/Verhütung eintragen („+“ → OC → Taken on time → Apply) | gratis | Q18 | **haben wir** (Pille genommen, 1 Chip) |
| 15 | Verhütungs-Erinnerung blendet Eisprung/Fenster aus; Kupferspirale grauer Kreis | gratis | Q18 | **besser**: Pille blendet nicht den ganzen Zyklus aus; fruchtbare Tage ohnehin „geschätzt, nicht zur Verhütung“ (Klage B-Nr. 14) |
| 16 | Gewicht, Wasser, Schlaf, Schritte (Kacheln, teils aus Health) | gratis | Video 10 | Schlaf & Energie **haben wir**; Gewicht/Wasser/Schritte **bewusst nicht** (kein Fitness-Tagebuch) |
| 17 | Fehlgeburt / ausgebliebene Periode eintragen | schwach (Klage) | B-Nr. 36 | **später** (einfühlsamer Eintrag „Zyklus ausnehmen“) |
| 18 | Notiz je Tag | gratis | Video-Zusammenfassung | **haben wir** |

### Vorausschau und Anzeige
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 19 | Vorausschau nächste Periode (F2) | gratis | Q4, Q27 | **haben wir** (Mittel bis 6 Zyklen) |
| 20 | Eisprung + fruchtbares Fenster, „Chance schwanger zu werden niedrig/hoch“ (F2) | gratis | Video 5/10 | **haben wir** als „geschätzt“, ohne Wahrscheinlichkeits-Wort (Schalter `FertileWindow.enabled`) |
| 21 | Unregelmäßige Zyklen: Fenster wird auf ca. 14 Tage verbreitert (F3) | gratis | Q17 | **besser**: ehrliche Spanne „zwischen 3. und 9. Mai“ statt stillem Verbreitern |
| 22 | Symptome verändern die Vorausschau (Algorithmus, „KI“) | gratis | Q17, Q77 | **bewusst nicht** (nachvollziehbare Rechnung, erklärt im Verlauf) |
| 23 | „Vorausschau aktualisiert“-Rückmeldung | gratis | Video 4/5/9 | **haben wir** (übernommen 14.12.) |
| 24 | Kalender mit Zeichen (Periode, gestrichelte Vorausschau, Fenster, Eisprung, Verspätung grau), **ohne Legende** | gratis | Leitbild, Video-Zusammenfassung | **besser**: mit Legende |
| 25 | „Zurück zu heute“ im Kalender | gratis | Video-Zusammenfassung | **haben wir** |
| 26 | Startseite: Wochenband, Kreis mit Hauptsatz, Knopf, Kacheln | gratis | Video-Zusammenfassung | **haben wir** in eigener Form (Ring/Taschenkalender, eigene Farben) |
| 27 | Widget (Startbildschirm) – unter iOS 18 zeitweise weg | gratis | B-Nr. 28 | **später** (Chance) |
| 28 | Apple Watch-App, Temperatur und Schlaf von der Uhr (F14) | gratis | Q8, Q9 | **später** (Health lesen, nur auf dem Gerät) |
| 29 | Apple Health lesen/schreiben (F14) | gratis | Q4 | **später** |
| 30 | Google-Health-/Wearable-Anbindung (F19) | angekündigt | Q33 | **bewusst nicht** |

### Auswertung und Bericht
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 31 | Zyklus-Verlauf: Dauer, Periodendauer, Schwankung (F16) | gratis | Q14 | **haben wir** |
| 32 | Zyklustrends / Muster („cycle trends“) | Premium | Q10, Q11 | **haben wir** (Symptome je Phase) – Teil unseres Abos, Grundverlauf gratis |
| 33 | Arzt-Bericht PDF (letzte 6 Zyklen, Muster, Top-5-Symptome), nur iOS, nicht in Schwangerschaft (F18) | **Premium** | Q12 | **besser**: Grundbericht (3 Zyklen) gratis, beliebige Zeiträume im Abo, PDF **und** CSV |
| 34 | Monatlicher Gesundheitsbericht mit Grafiken | Premium | Q10 | **später** (Monatsrückblick lokal) |
| 35 | Datenexport gesamt – nur per Support-Anfrage, Rohdaten, Konto nötig | gratis, umständlich | Q13 | **besser**: Export selbst in 3 Tipps (CSV), Löschen in „Ich“ |
| 36 | Jahresrückblick „Your Year in Flo“ mit Figur und „Zuständen“ (F17) | gratis | Q31 | **später** (ohne Figur, ohne Spiel-Etiketten) |

### Erinnerungen
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 37 | Zyklus-Erinnerungen: Periode bald/Beginn/Ende, Eisprung mit Uhrzeit (F6) | gratis | Q19, Video 6 | **haben wir** (lokal) |
| 38 | Pillen-/Verhütungs-Erinnerung mit Pause-Logik | gratis | Q18 | **haben wir** (Pille täglich); Pausen-Logik **später** |
| 39 | Lebensstil-, Inhalts- und „Sonderangebot“-Mitteilungen; Werbung nur gemeinsam mit allem abschaltbar | gratis | Q19, B-Nr. 35 | **besser**: keine Werbe-Mitteilungen, nie |

### Inhalte, KI, Gemeinschaft
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 40 | „Meine täglichen Einblicke“ (Geschichten-Kacheln) (F5) | Premium | Q4, Q10 | **haben wir** in eigener Form: kurzer eigener Text je Phase, ohne Netz |
| 41 | Artikel / Bibliothek, 100+ Fachleute | teils Premium | Q4, Q29 | **bewusst nicht** (fremde Inhalte) – eigene Kurztexte |
| 42 | Experten-Videos, Kurse, „Guided Journey“ (F15) | Premium | Q4, Q10 | **bewusst nicht** |
| 43 | Health Assistant (Chatbot, „erkennt Muster“) (F10) | gratis kurz, Premium voll | Q10, Q35, B-Nr. 32/38 | **bewusst nicht** (Daten verlassen das Gerät, KI-Gesundheitsrat) |
| 44 | Symptom-Prüfer PCOS/Endometriose/Myome, nicht EU/UK (F9) | Premium | Q4, Q10 | **bewusst nicht** (Diagnose) |
| 45 | Perimenopause-Score und -Symptom-Prüfer (2025/2026) | Premium | Q28, Q29, Q30 | **bewusst nicht** (Diagnose-Nähe); Hinweis-Text **später** |
| 46 | Secret Chats (anonyme Gemeinschaft) (F11) | gratis | Q38, Q64 | **bewusst nicht** |
| 47 | Flo for Partners (Code-Kopplung, Kalender nur lesend) (F12) | Premium (DE-Seite) / „alle“ (Hilfe) | Q11, Q20 | **bewusst nicht** über Netz; **später** „Stand als Bild teilen“ |
| 48 | Schwangerschafts-Modus (Wochen, Baby-Größe) (F8) | Premium-Tiefe | Q4, Video 9jdm5E | **bewusst nicht** (Geschwister-App „Schwangerschaft“) |
| 49 | Telemedizin „Flo Clinic“ (Elektra Health) | geplant | Q32 | **bewusst nicht** |

### Bezahlung
| Nr. | Funktion | Gratis/Premium | Quelle | Wir |
|---|---|---|---|---|
| 50 | Bezahlseite nach dem Fragebogen und beim Öffnen; Jahr vorgewählt 59,99 $ (US 10/2026), Monat 14,99 $, Familie 79,99 $ (bis 5), Test 3 oder 14 Tage, Test-Schalter **aus** vorgewählt; Austritts-Rabatt („77 % OFF FOREVER“ → 39,99 $); DE-In-App-Liste 16,49–39,99 € | – | Q1, Q56, Q58, Q59, Q60 | **besser**: `.calm`-Bezahlseite erst nach erstem Eintrag, Abbuchungstag sichtbar, „was gratis bleibt“, kein Rabatt-Theater, kein Familien-Anker |
| 51 | Web-Abo neben App-Store-Abo (Kündigungs-Falle) | – | B-Nr. 10/11/18 | **bewusst nicht** (nur App-Store-Abo, Kündigen-Knopf in „Ich“) |
| 52 | HSA/FSA-fähig (US) | – | Q4 | **bewusst nicht** (DE-Markt) |

**Zählung:** 52 Funktionen. haben wir 20 · besser 11 · bewusst nicht 14 · später 7 (gezählt nach dem ersten Status je Zeile; einige Zeilen nennen zusätzlich „später“).

## 2. Bedienwege-Karte (Tipps bis erledigt)

Flo: aus Video-Auswertung (10 Videos, cznay1) und Hilfe-Artikeln; „Avatar“ = Profilbild oben links. Wir: Soll/Code.

| Aufgabe | Flo – Weg | Flo Tipps | Wir – Weg | Wir Tipps |
|---|---|---|---|---|
| Periode heute eintragen | Heute → „Periode eingeben“ → Tage im Kalender → Speichern | 3–8 | Heute → „Periode beginnt heute“ | **1** |
| Vergangene Periode nachtragen | Kalender-Symbol → „Periodentage bearbeiten“ → alte Tage ab, neue an → Speichern → X | 4–15 | Kalender → „Periodentage bearbeiten“ → Tage → Speichern | 3 + Tage |
| 3 Symptome eintragen | „+“/Kachel „Symptome eintragen“ → Gruppe → 3 Chips → Übernehmen | 5–6 | Eintragen-Knopf → 3 Chips → Speichern | **5** |
| Pille genommen | „+“ → Oral contraceptives → Taken on time → Apply | 4 | Eintragen → Chip „Pille genommen“ → Speichern | 3 |
| Vorausschau sehen | Heute: Kreis-Satz (0); Monat: Kalender-Symbol | 0 / 1 | Heute: Ring-Satz (0); Kalender-Reiter | 0 / 1 |
| Bericht für die Ärztin | Avatar → „Report for a doctor“ → (Premium-Schranke) → Erstellen → Teilen; nur iOS, 6 Zyklen | 3–4 + Abo | Verlauf → „Bericht teilen“ → PDF/CSV → Teilen-Blatt | 3, gratis (3 Zyklen) |
| Alle Daten exportieren | Avatar → Help → Contact us → Nachricht schreiben → Antwort abwarten (Tage) | 4 + Wartezeit | Ich → Daten exportieren → Teilen | 3 |
| Zykluslänge ändern | Avatar → „Cycle & Ovulation settings“ → Feld → Wert → Speichern (wirkt nur indirekt) | ca. 5 | Ich → übliche Längen → Wert → fertig | ca. 3 |
| Pillen-Erinnerung an | Avatar → Reminders → Contraception (an) → Typ → Uhrzeit | 5 | Ich → Erinnerungen → Pille täglich → Uhrzeit | 4 |
| Ziel wechseln (Zyklus → Kinderwunsch) | Avatar → „My goal“ → Ziel → Fragen | 3 + Fragen | Ich → Ziel → Kinderwunsch | 3 |
| Abo kündigen | iPhone-Einstellungen → Apple-ID → Abos → Flo (Web-Abo separat auf Website!) | 5+ | Ich → Abo verwalten → (Apple-Blatt) | 3 |

## 3. Design-Merkmale des Marktführers (nur beschreiben, **nie übernehmen** – Liste „nie ähnlich“ in LEITBILD.md)
- Großer zentraler Kreis als Bildzeichen auf „Heute“, Füllung nach Phase; Hauptsatz groß in der Mitte, Knopf direkt im Kreis.
- Farben: Rosa/Pink für Periode, Türkis für fruchtbare Tage, gestrichelte Kreise für Vorhersagen, Grau für Verspätung.
- Wochenband oben, Profilbild links, Kalender rechts; 4–5 Reiter (Heute · Einblicke · Geheime Chats · Partner · Mehr).
- Geschichten-Kacheln im Instagram-Stil („Meine täglichen Einblicke“), Karussells, viele Illustrationen, Figur „Flori“ (Jahresrückblick).
- Bezahlseite: Sternebewertung oben, Jahr vorgewählt, durchgestrichener Preis, Prozent-Rabatt, Familien-Anker (Q56).
- Weiche Rundungen, viel Weiß, Verläufe; Sprache warm, „KI“-Betonung, Rückmeldungen wie „Vorausschau verbessert!“.
- Keine Legende im Kalender – Bedeutung muss man kennen.

## 4. Schwächen = unsere Chancen
1. **Vertrauen und Datenschutz** (FTC, Facebook 2019, US-Prozess, Mozilla „umfangreichste Vorgeschichte“): wir ohne Konto, ohne Server, „nichts verlässt das iPhone“ – im Store-Text und Fragebogen klar sagen.
2. **Abo-Ärger** (häufigste Klage): nur App-Store-Abo, Abbuchungstag sichtbar, Erinnerung vor Testende, Kündigen-Knopf in „Ich“, kein Web-Abo, kein Familien-Anker, kein Austritts-Rabatt.
3. **Bezahlschranke wandert, Werbung bei jedem Öffnen**: fest zusagen, was immer gratis bleibt (Eintragen, Kalender, Vorausschau, Grund-Erinnerung, 3-Zyklen-Bericht); nie Werbe-Mitteilungen.
4. **Arzt-Bericht nur Premium, nur iOS, max. 6 Zyklen; Export nur per Support**: unser Grundbericht gratis, Export selbst in 3 Tipps.
5. **Datenverlust beim Handywechsel**: Daten im iPhone-Backup; zusätzlich „Sicherung als Datei“ anbieten (später), Wiederherstellen-Weg erklären.
6. **Vorausschau bei unregelmäßigen Zyklen**: Spanne statt falscher Tag, erklären „warum diese Schätzung“ (Rechnung offenlegen).
7. **Pille blendet alles aus / Eisprung trotz negativem LH**: Einträge sichtbar in die Schätzung einbeziehen und das sagen.
8. **Fehlende Feinheiten**: 4 Blutungsstufen, Schmerz-Skala, Fehlgeburt/Zyklus ausnehmen einfühlsam, funktionierendes Widget.
9. **Zu langer Fragebogen (bis 159 Bildschirme)**: unser Freigabetest – Periode in ≤ 2 Tipps nach kurzem Fragebogen.
10. **Kalender ohne Legende**: unsere Legende ist ein sichtbarer Vorteil für Einsteigerinnen.
11. **KI-Texte als „vorgefertigt“ empfunden**: wir versprechen keine KI, sondern ehrliche, kurze, eigene Texte.

## 5. Preise im Überblick (Abruf 2026-12-14)
| Anbieter | Preis | Quelle |
|---|---|---|
| Flo US | 59,99 $/Jahr (14 Tage Test), 14,99 $/Monat, Familie 79,99 $/Jahr; Austritts-Angebot 39,99 $/Jahr | Q56, Q60, Q58 |
| Flo DE | In-App-Liste 16,49 € · 16,99 € · 26,99 € · 39,99 € (Laufzeiten unklar) | Q1 |
| Clue Plus US | 9,99 $/Monat, 39,99 $/Jahr; DE-Nutzerin: 9 €/Monat bzw. 40 €/Jahr | Q70 |
| Natural Cycles | nur Abo (Monat/Jahr), Beträge nicht im Auszug | Q72 |
| Unser Plan (SOLL) | 35,99 €/Jahr, 6,99 €/Monat, 7 Tage Test | SOLL.md §10 – passt (unter Flo DE 39,99 €; Clue liegt bei ca. 40 €/Jahr, nicht mehr 9 €) |
