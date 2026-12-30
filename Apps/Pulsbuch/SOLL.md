# Soll-Konzept: Pulsbuch (Blutdruck- und Werte-Tagebuch)

Stand 14.12.2026 · Grundlage `LEITBILD.md` (Leitbild SmartBP, DE-Abgleich „Blutdruck App“ von Folkerts) ·
Verfahren `docs/LEITBILD_VERFAHREN.md` Schritt 3 (Funktionen und Menüführung wie Leitbild, eigenes Aussehen).

## Spitzenplan (30.12.2026)
**Hauptsache:** Drei Zahlen und ein Tipp, dann steht der Strich da; die Arztpraxis bekommt den Bericht.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Heute | neueste Messung neben dem eigenen Ziel, darunter die Woche | Wert eintragen | Pause zählt herunter, dann zweite Messung |
| Eintragen | drei Zahlen, Rest meist schon richtig | Speichern | zurück zu Heute, der Strich wächst |
| Verlauf | jeder Tag in Zahlen | Tag antippen | Messung ändern oder löschen |
| Bericht | Mittel und Diagramm für die Praxis | PDF ansehen | Name ergänzen, teilen |
| Einstellungen | Ziel, Erinnerungen, Personen, Medikamente, Apple Health | Zeile antippen | je eine kurze Seite |

**Signaturmoment:** Nach dem Speichern wächst auf Heute der eigene Strich vom oberen zum unteren Wert (knapp 1 Sekunde) und kommt leise
spürbar an. ✓ jetzt auch bei der allerersten Messung. Nicht bei einem sehr hohen Wert, nicht beim Löschen, nicht bei „Bewegung reduzieren“.

**Gefunden und behoben**
- ✓ Schnelle Änderungen derselben Messung schrieben zweimal gleichzeitig nach Apple Health. Jetzt geht eine nach der anderen, immer der gespeicherte
  Stand. Was nicht ankam (iPhone gesperrt, App geschlossen), kommt beim nächsten Öffnen dran; Einstellungen, Apple Health sagt es.
- ✓ „Nichts gefunden“ stand kurz da, während der Abgleich noch lief. Jetzt steht dort „Apple Health wird gelesen“. Nach dem Einschalten liest die
  App auch dann noch einmal, wenn schon ein Abgleich vor der Erlaubnis begonnen hatte.
- ✓ Wird die Erlaubnis zum Ablegen später entzogen, sagt die Seite es dort und nennt den Weg.
- ✓ Messung löschen: sofort, danach „Rückgängig“ statt Nachfrage. Zurück kommt alles: Zeit, Notiz, Hinweis bei sehr hohem Wert, Apple Health.
- ✓ Medikament entfernen ging ohne Nachfrage und ohne Zurück. Jetzt „Rückgängig“, es kommt an seinen alten Platz.
- ✓ Medikament, Ziel und Name: Eine Wischgeste schloss die Seite und nahm Eingetipptes still mit. Geht jetzt nur über „Abbrechen“ oder „Fertig“.
- ✓ Schrift im Kopf des Verlaufs konnte unter 11 Punkt schrumpfen. Kurze Wörter („Alles“) haben jetzt genug Tippfläche.

**Bleibt mit Nachfrage** (nicht zurückzuholen): alle Daten löschen, Person mit allen Messungen entfernen, angefangene Eingabe verwerfen.

**Mögliche Probleme und Vorsorge**
| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| Apple Health doppelt oder veraltet | eine Warteschlange, gleiche Kennung, erst weg, dann neu | `SpitzenTests`; am Gerät zweimal schnell ändern |
| Datenverlust | Schreiben ganz oder gar nicht, Fehler wird gemeldet | `SicherheitTests` |
| Sehr hoher Wert wird übersehen | Hinweis bleibt bis zum Schließen, keine Feier | Bilder z7, z8 |
| App wirkt wie ein Medizinprodukt | misst nicht, deutet nicht, nur eigenes Ziel | Texte in 8 Sprachen |
| Apple prüft Health-Nutzung | beides ab Werk aus, Grund steht dabei | Prüfhinweis vor dem Einreichen |
| KI-Ausfall | betrifft die App nicht, sie nutzt keine KI | – |

**Am echten iPhone prüfen:** Apple Health einschalten, ändern, löschen, zurückholen, Erlaubnis entziehen; Vibration am Ende des Strichs;
VoiceOver sagt „gelöscht, Rückgängig“ einmal; größte Schrift mit der Zeile „Rückgängig“ auf dem SE.

**Nur Niels:** Name und Marke; Anschrift im Impressum; fachliches Gegenlesen (Grenze 145/85, Schwangerschaft, Notruf-Liste).

## 1. Anspruch
Blutdruck und Puls in unter 10 Sekunden eintragen und dem Arzt einen sauberen Bericht (PDF/CSV) mitgeben – ohne Konto,
ohne Werbung, alles bleibt auf dem iPhone. **Kein Medizinprodukt:** misst nicht, deutet nicht, empfiehlt keine Behandlung.

## 2. Bedarfsblatt: Wer zahlt wofür
- Menschen mit Bluthochdruck (in DE ca. 20–30 Mio. Betroffene), die auf Anweisung des Arztes zweimal täglich messen und
  Werte notieren sollen. Schmerz: Zettelwirtschaft, Werbung und Kaufaufforderungen in Gratis-Apps, Bericht kostet extra.
- Angehörige, die für Eltern Werte führen (mehrere Personen = Abo).
- Zahlt für: mehrere Personen, Auswertungen (Morgen/Abend-Muster, Zeiträume vergleichen), weitere Werte (Gewicht,
  Blutzucker), Apple-Watch-Anzeige später. **Nicht** hinter dem Abo: eintragen, Verlauf, einfacher Arzt-Bericht.

## 3. Freigabetest
Eine Person ohne Erklärung trägt einen Wert in höchstens 3 Zahlen + 1 Tipp ein, findet ihn im Verlauf, erstellt den
PDF-Bericht für 30 Tage und schickt ihn per Mail – in unter 2 Minuten. Kein Satz der App deutet einen Wert als Krankheit.

## 4. Stärkste Konkurrenten
SmartBP (Leitbild), „Blutdruck App“ (Folkerts, gratis, schlicht), OMRON connect (Gerät), Withings (Gerät),
Blood Pressure Log (Custom Arts). Apple Health selbst speichert Werte, hat aber keinen bequemen Eintrage-Ablauf und keinen Arzt-Bericht.

## 5. Pflicht
- Menü wie Leitbild, eigene Namen: **Heute · Verlauf · [+] · Bericht · Ich** (Leiste `.dock`, Plus mittig).
- Eintragen: oberer Wert → springt weiter → unterer Wert → Puls; Gewicht optional; Stichwort-Chips (linker/rechter Arm,
  sitzend/liegend/stehend, morgens/abends automatisch, Medikament genommen); Notiz; Zeit = jetzt, änderbar; Speichern.
  Eingaben auf Plausibilität prüfen (oberer > unterer, Bereiche 50–300 / 30–200 / 30–250), sonst Hinweis „Bitte prüfen“.
- Heute: letzter Wert groß, 7-Tage-Mittel morgens und abends, Knopf „Wert eintragen“, nächste Erinnerung.
- Verlauf: Liste nach Tagen, Filter Zeitraum (7/30/90/alles) und Stichwort, Mittel der Auswahl, bearbeiten, löschen.
- Bericht: Diagramm 7/30/90 Tage (oberer/unterer Wert, Puls), Morgen/Abend-Mittel, Pulsdruck; PDF und CSV teilen (gratis). Medikamentenliste je Person (Name, Dosis, seit wann) oben im PDF, ohne Deutung und Empfehlung.
- Einordnung: ab Werk nur das **eigene Ziel für Messungen zu Hause** als zwei Obergrenzen (vom Arzt, vom Nutzer eingetragen; Vorgabe leer).
  Ein Ziel über 135/85 bleibt gespeichert, wird aber erst verglichen, wenn die Person bestätigt, dass es für zu Hause genannt wurde (höchstens 145/85); die App sagt, warum. Leitlinien-Farben
  (ESH 2023, mit Quelle) nur auf Wunsch, Satz „Orientierung, keine Diagnose“ (Frage an den Inhaber, bis dahin so).
- Ich: Mess-Erinnerungen morgens/abends (lokale Mitteilungen), Apple Health lesen und schreiben, Einheiten
  fest (mmHg, kg), Ziel, Export, Hinweis „misst nicht, ersetzt keinen Arzt“, Datenschutz, Abo verwalten.
- Hinweis „misst nicht, ersetzt keinen Arzt“ sichtbar im Fragebogen und im PDF-Bericht. Bei sehr hohen Werten
  (oberer ≥ 180 oder unterer ≥ 110) nur, was zu tun ist, nach dem Patientenblatt der Nationalen VersorgungsLeitlinie
  Hypertonie (leitlinien.de): ruhig bleiben, nach etwa 30 Minuten erneut messen, sonst Praxis, bei Warnzeichen der Notruf nach dem Land des iPhones
  (`EmergencyCall`), sonst „örtlicher Notruf“. Der Hinweis steht auf „Heute“, bis er geschlossen wird; an solchen Tagen keine Bewertungsfrage, keine Feier.

## 6. Vorsprung
1. Keine Werbung, kein Konto, keine Cloud, keine Kaufaufforderung beim Start (Hauptkritik am Leitbild).
2. Arzt-Bericht (PDF/CSV) gratis.
3. Eintragen in 3 Zahlen + 1 Tipp (Leitbild 3 Zahlen + 2 bis 4 Tipps, offen).
4. Ehrliche Bezahlseite `.calm` mit Abbuchungstag und „was gratis bleibt“.

## 7. Vermeiden
Werbung; Kaufaufforderung bei jedem Start; Abo schwer kündbar (Knopf „Abo verwalten oder kündigen“ in „Ich“);
Datenverlust nach Update (SwiftData lokal, Export jederzeit); Farbampel ohne Quelle; Aussagen wie „gesund“/„krank“.

## 8. Datenblatt
Werte, Stichworte, Notizen nur auf dem iPhone (SwiftData). Kein Server, keine KI-Auswertung, kein Konto. Apple Health nur
nach Zustimmung (auf dem Gerät). Bericht verlässt das Gerät nur, wenn der Nutzer ihn selbst teilt.
Optional später (Frage an den Inhaber): Foto des Messgeräts ablesen – Foto ginge zur Auswertung an den Proxy.

## 9. Preis (Preis-Regel, Handbuch Teil E)
Marktführer SmartBP: LU 44,99 €/Jahr, US 39,99 $/Jahr, 14,99 $/Monat (apppricinglab.com, Stand März 2026); Umfeld OMRON
79,99 €/Jahr, 9,99 €/Monat. Gewählt: **Jahr 39,99 €** (gut 10 % unter 44,99 €), **Monat 6,99 €** (unter Umfeld), 7 Tage
Test, kein Wochenabo. DE-Preis von SmartBP noch offen (Store gesperrt) → nachprüfen.

## 10. Aufbau-Variante (Abstand 8 von 15 zu jeder vergebenen Zeile, `docs/VARIANTEN.md` cznay1 + Vorschlag Jagd-Karte)
dock · segments · rows · links · planThenMain · calm · calm · rounded · stepper · filled · block, gradient · grouped · rounded, semibold.
Meldung an Zugang 1 zum Eintragen.

## 11. Verlauf der Runden
- 14.12.2026: Soll angelegt (Konto 2).
- 24.12.2026: Funktionsprüfung. Neu: Apple Health lesen und schreiben, mehrere Personen, Vergleich mit dem Zeitraum davor,
  Messwoche und zweite Messung, Anleitung „So messen Sie richtig“. Der Bereich „Ich“ heißt „Einstellungen“.

## Kein KI-Look (Inhaber 14.12.2026, SOLL-Nachtrag 18:15 B, feste Anforderung)
- Verbotene KI-Standardmuster meiden (höchstens eines, begründet). Heute noch vorhanden und umzubauen: gleich runde Karten mit
  weichem Schatten überall, Titel + grauer Untertitel überall, Kachel-Raster mit Zahl + Untertitel (Morgen/Abend-Mittel),
  zentrierte Leer-Zustände, gleiche Abstände.
- Pflicht: bewusste Ungleichheit (letzter Wert sehr groß, Nebensachen klein), mind. 3 klar verschiedene Schriftstufen, eigene
  Symbole im Stil eines Messheftes, Diagramm aus der Sache erfunden (z. B. Messheft-Spalten morgens/abends mit Zielstrich statt
  Standard-Linien), Details mit Absicht (Linien eines Heftes, Datumsstempel, Etiketten für Stichworte), Tonfall ruhig und klar
  für Menschen ab 50.
- Prüfung: blinde Frage „KI-Standard oder Agentur?“ an einen Claude-Unter-Agenten ohne Vorwissen und an Astra; nur „Agentur“ besteht.
- Funktionen und Abläufe bleiben; nur Aussehen und Aufbau der Bildschirme werden umgestaltet.

## Marke und Gestaltung (23.12.2026, Abstimmung Claude + Astra, SOLL 19:40/19:50)
- Name: **TensiNote** (gemeinsame Summe 39: Astra 20 + Claude blind 19), Ersatz **Pulsario** (36), falls die Markenprüfung scheitert.
  Belege: `docs/qualitaet/gegenlesen/frage-name-pulsbuch-1.md`, `-2.md` (cznay1), `marke/blind-claude-1.md`.
- Markenidee: ruhig festhalten statt messen – „Tensi“ (Blutdruck in FR/ES/PT/IT) + „Note“ (Notiz).
- Symbol: zwei Messpunkte auf einer Zeitlinie (morgens gefüllt, abends offen), Dunkelgrau auf kühlem Hellgrau (`icon_motif.py`).
- Vor Veröffentlichung Pflicht: Markenprüfung (EUIPO/TMview/DPMA, Klasse 9 und 10; Nähe zu „Tensoval“) und App-Store-Namensprüfung (Hürde).
- Technischer Name bleibt `Pulsbuch` (Ordner, Bundle-ID `com.nielspiter.pulsbuch`, Abo-IDs) – für Nutzer unsichtbar.
