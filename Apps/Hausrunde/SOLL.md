# Soll-Konzept: Hausrunde (Laufen & Rad)

## Spitzenplan (30.12.2026)
**Hauptsache:** Lapio erkennt deine Hausrunde von selbst und zeigt dir, ob du heute schneller warst als du selbst.
**Gewolltes Gefühl:** ruhig und ehrlich, wie ein Trainingspartner, der die Uhr hält und nichts schönredet.
**Signaturmoment:** Nach dem Speichern legt sich der Lauf als neuer Ring um die eigene Runde, Kilometer für Kilometer in seiner Farbe, mit leisem Tick am Ende. (Gebaut, unverändert.)

| Seite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Heute | meine wahrscheinliche Runde | Laufen starten | Aufzeichnen |
| Runden | alle Hausrunden mit Bestzeit | Runde öffnen | Start auf dieser Runde |
| Verlauf | Wochen und alle Einheiten | Einheit öffnen | Auswertung |
| Ich | Ziel, Daten, Plus | Wochenziel ändern | zurück zu Heute |
| Aufzeichnen | vor oder hinter der Bestzeit | Pause | Ende halten, Auswertung |

**Verletzte A-Regeln**
- S2 Berechtigung erst beim Auslöser: Der Standort wurde schon am Ende der Einführung abgefragt. ✓ fragt jetzt beim ersten Start.
- R1 Rückgängig statt Nachfrage: Einheit löschen und Runde auflösen fragten nur nach. ✓ „Rückgängig“ über der Menüleiste.
- R3 Fehlertext mit Ausweg: Kauf zeigte den Systemtext; Wiederherstellen ohne Netz sagte „Kein Kauf gefunden“. ✓
- K6 nichts geht verloren: Umbenennen, Auflösen, Löschen, eigene Angabe scheiterten still. ✓ alles bleibt wie vorher, Lapio sagt es.
- Übrige A-Regeln im Quelltext geprüft, keine weitere Verletzung gefunden. D3, D4, D18 brauchen noch das Gerät.

**Fehler behoben**
- Uhr und iPhone zeichnen denselben Lauf auf: Er zählte doppelt und bildete mit sich selbst eine Hausrunde. ✓
- „Ich“ las bei jedem Tipp auf das Wochenziel alle Spuren neu ein. ✓ einmal je Einheit, dazwischen bleibt die Seite bedienbar.
- Die Auswertung las beim Ziehen über die Runde die Spur mehrmals je Bild. ✓
- Tage nach islamischem Kalender bei Region Saudi-Arabien, Zahlen in fremder Schreibweise bei nicht unterstützter Sprache. ✓
- Nach einem Sprachwechsel blieben die Kern-Texte in der alten Sprache. ✓

**Mögliche Probleme und Vorbeugung**
- GPS schlecht oder spät: Lapio sagt, dass kein Vergleich möglich ist (Tests Runde 10 und 14).
- App wird unterwegs beendet: Zwischenstand alle 50 m oder 10 s, beim nächsten Öffnen anbieten.
- Speicher voll: Einheit bleibt gesichert, Knopf „Noch einmal speichern“.
- Apple-Prüfung: Standort im Hintergrund nur während einer Einheit, Health-Zugriff begründet, kein medizinischer Rat.
- KI-Ausfall: entfällt, Lapio nutzt keine KI.

**Am Gerät prüfen:** 30 Minuten gesperrt laufen; Uhr und iPhone gleichzeitig; Standort beim ersten Start ablehnen; „Rückgängig“ mit VoiceOver; „Ich“ mit 300 Einheiten.
**Nur Niels:** Namen und Anschrift für Datenschutz- und Hilfeseite; Freigabe zum Einreichen.

Arbeitsname „Hausrunde“ (Annahme 14.12.2026; Namensprüfung im App Store vor Einreichung). Leitbild: Strava (LEITBILD.md).

## 1. Anspruch
Das private Lauf- und Rad-Tagebuch für die eigenen Strecken: aufzeichnen ohne Konto und ohne Feed, wiederholte Runden automatisch erkennen und sich
nur mit sich selbst messen – alle Daten bleiben auf dem iPhone und bleiben auch ohne Abo vollständig.

## 2. Bedarfsblatt: Wer zahlt wofür
- Freizeitläufer und Alltags-/Hobby-Radfahrer, 25–60, die meist ab der Haustür dieselben Strecken nehmen. Zahlen für: „Bin ich auf meiner Runde schneller
  geworden?“ live und als Verlauf, Monats-/Jahresbilanz, einfache Pläne (5 km, 10 km, Rad-Arbeitsweg).
- Wechselgrund weg von Strava: Bezahlschranke wächst, Preis (79,99 $/Jahr), Datenschutz (Start/Ziel = Wohnung), Social-Druck. Viele nutzen Strava nur als Tagebuch.
- Preis (Annahme): Aufzeichnen + Verlauf + Hausrunden-Liste gratis; Plus 3,99 €/Monat oder 24,99 €/Jahr, 7 Tage gratis.

## 3. Freigabetest
Eine Testperson läuft zweimal dieselbe Runde: beim zweiten Mal zeigt die App ohne Einstellung „Seerunde erkannt“ und live den Abstand zur Bestzeit;
nach der Einheit steht die Zeit in der Runden-Tafel. Vom Öffnen bis Start ≤ 2 Tipps, bis gespeichert ≤ 3 Tipps.

## 4. Konkurrenten und Alternativen
Strava (Leitbild), komoot (Navigation), Nike Run Club (gratis, Lauf), Runna (Pläne), Apple Fitness/Workout-App (gratis, ohne Strecken-Vergleich), Garmin Connect.

## 5. Pflicht
GPS-Aufzeichnung Lauf/Rad/Gehen mit Auto-Pause, Live-Werte groß, Sperrbildschirm-Anzeige (Live Activity), Auswertung mit Karte, km-Abschnitten, Höhenprofil,
Bestleistungen (1 km, 5 km, 10 km, Halbmarathon; Rad 20/40 km), Import aus Apple Health (Apple Watch, Garmin über Health), Schreiben nach Apple Health,
Verlauf, Wochenziel, Export als GPX, Teilen als Bild (ohne Start/Ziel-Bereich der Wohnung), km/mi, 8 Sprachen mit Sprachauswahl.

## 6. Vorsprung (eigener Nutzen gegen Apple 4.3)
1. **Hausrunden** (Markenzeichen 1): wiederholte Strecken werden auf dem Gerät erkannt (Streckenvergleich der GPS-Spur), eigene Bestzeit, Verlauf je Runde,
   live „+12 s gegenüber deiner Bestzeit“ – Segmente ohne Ranglisten gegen Fremde.
2. **Wochenband** (Markenzeichen 2): die Woche als ein Band, Dicke = Kilometer je Tag, Wochenziel als Markierung.
3. **Privat ab Werk**: kein Konto, kein Server, Wohnungs-Schutzzone automatisch beim Teilen; Daten bleiben auch ohne Abo.
4. **Ehrlicher Preis**: Kern gratis, Plus günstig, Kündigen über Apple, nichts verschwindet.

## 7. Vermeiden
Social-Feed, Ranglisten gegen Fremde, Bezahlschranke vor eigenen Daten, Werbung, Daten auf Server, Gesundheits-Versprechen (kein Medizinprodukt,
keine Kalorien-„Diagnosen“), Nachbau des Strava-Aussehens (Orange/Weiß, runder Orange-Knopf, Kudos-Daumen).

## 7a. Kein KI-Look (SOLL.md Nachtrag 18:15 B, feste Anforderung)
Keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl + grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung als Kopf,
kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, kein Creme mit Grün/Rost. Stattdessen: eigenes Raster mit
bewusster Ungleichheit (eine große Zahl, Rest klein), ≥ 3 Schriftstufen, eigene Diagramme aus der Sache (Wochenband, Runden-Silhouetten, Abstand-Leiste),
echte Beispielinhalte, Tonfall knapp wie ein Trainingspartner. Prüfung blind durch Unter-Agent und Astra („Agentur oder KI-Standard?“).

## 7b. Eigenständig gegenüber Strava (Nachträge 17:15/17:30)
Platz 1 je Bildschirm: ≥ 4 von 6 sichtbaren Punkten und ≥ 3 von 6 Aufbau-Punkten anders; Start zeigt Hausrunden-Tafel + Wochenband statt Feed.
Gleich bleiben darf: Menüleiste unten mit Start in der Mitte, Reihenfolge Start → Live → Auswertung, übliche Begriffe (Tempo, Splits).

## 7c. Zweiter Schritt (leitbild_info)
Strava hat Webversion und Konto-Abgleich → 2. Schritt: Webansicht + Anmeldung mit Apple-ID + Abgleich über die iCloud des Nutzers (CloudKit privat), kein eigener Server.

## 8. Datenblatt (auch in APP.md)
Verlässt das Handy: nichts (keine KI-Auswertung nötig). Kartenkacheln kommen von Apple Karten (MapKit). Gelesen/geschrieben: Apple Health (Training, Strecke,
Herzfrequenz nur lesen, wenn erlaubt), Standort nur während der Aufzeichnung (und im Hintergrund während einer laufenden Einheit).

## 8a. Sprachen
DE, EN, FR, ES, IT, PT, NL, PL; Sprachauswahl im Profil (Wie das iPhone + 8), sofort wirksam; App-Store-Texte je Sprache, Gegenlesen durch zweites Modell.

## 9. Punktzahl
Noch keine (vor Testversion).

## 10. Verlauf der Runden
- 14.12.2026: Leitbild Strava, Soll, Entwürfe (5 Grundstile × 6 Bildschirme × 5 Varianten) in Arbeit, Astra-Entwurf beauftragt.

## 7d. Grundstil leicht und modern (SOLL.md Nachtrag 22:55/23:00, bindend)
Gebaut 14.12. 23:30: Grundstil „Leicht“ ersetzt „Startnummer“ (dicke Tuschekanten, Etiketten, dunkle Bänder fielen durch). Hintergrund #F4F6F9 (kühl, kein Beige),
Flächen #FFFFFF mit Radius 18, Linie 0,75 pt #E3E7ED und weichem Schatten; Schrift Jost (Grotesk), große Zahlen Jost Light; Akzent #2F5BFF, Minze #12B886 nur für
Bestzeit-Ich/Gewinn, Rot #E5484D nur für Zeitverlust. Wochenband als feine Kapsel-Säulen, Runden-Silhouetten in Blau. Abläufe und Aufbau aus Platz 1 bleiben.
15.12.: Entwürfe v2 (entwuerfe/v2/, 3 Claude-Stile, alte in alt/). Claude-Prüfer blind: „Reflex“ Platz 1 → vorläufig eingebaut: Grund #FFFFFF, Flächen #F6F7F9,
Schwarz #111318 als Hauptfarbe/Knöpfe, Reflexgelb #C8F031 nur als „Bestzeit-Ich“-Punkt mit schwarzem Ring (Markenzeichen, auch im App-Symbol), Radius 20.
Offen: Astra-Bewertung + 3 Astra-Stile (frage-prio-design-laufen-v2-1; OpenAI-Guthaben 15.12. 03:00 UTC leer → nachholen), danach ggf. Runde 2/3.
