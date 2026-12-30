# Soll-Konzept: Jagd-Karte

## Spitzenplan (30.12.2026)

**Hauptsache:** Auf einen Blick sehen, auf welchem Sitz mein Geruch heute nicht zum Wild zieht.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Karte | bester Sitz jetzt und später | besten Sitz antippen | Sitzseite |
| Sitz | passt der Wind, wie lange | Ansitz beginnen | laufender Ansitz |
| Laufender Ansitz | wie lange schon, wann dreht der Wind | Abschuss oder Sichtung | beenden, Strecke |
| Eintragen (Plus) | was und wo | Abschuss oder Sichtung | Formular |
| Formular | Angaben zum Eintrag | sichern | Strecke oder Karte |
| Strecke | das Jagdjahr | Eintrag antippen | ändern, teilen |
| Ansitz | wann passt welcher Sitz | Ansitz beginnen | laufender Ansitz |
| Ich | bei welchem Wind es Erfolg gab | nächster Sitz | Einstellungen |

**Signaturmoment:** Die Geruchsfahne dreht mit der gewählten Stunde. ✓ Neu: Beim Ziehen über das Lichtband spürt man die Stunde, in der der Wind
dreht, deutlicher als die übrigen. Dreht er schnell zweimal, beginnt die Fahne neu, statt zu flackern. 0,3 Sekunden, entfällt mit „Bewegung reduzieren“.

**Verstöße und Abhilfe**
- ✓ Das Kreuz in Abschuss, Sichtung, Einrichtung und „Sitz hier“ warf Eingaben samt Foto still weg. Jetzt „Eingaben verwerfen?“, aber nur, wenn
  etwas eingegeben ist. Ebenso beim Ändern eines Ansitzes; Wegwischen geht dann nicht.
- ✓ Kreuz beim Zeichnen: Ab zwei Punkten wird gefragt, mit der Zahl der Punkte.
- ✓ Scheiterte das Sichern (Speicher voll), schloss das Formular ohne Meldung. Jetzt bleibt es offen, und es steht da, was zu tun ist. Dasselbe beim
  Verschieben, Zeichnen, Umbenennen, Löschen und bei „Rückgängig“.
- ✓ Neu gezeichnete Grenze überschrieb die alte endgültig. Jetzt „Alte Grenze zurückholen“ in der Meldung danach.
- ✓ iOS fragte gleich beim ersten Start nach dem Standort. Jetzt erst, wenn er gebraucht wird.
- ✓ Einlesen bei vollem Speicher hieß „keine Sicherung“. Jetzt steht der richtige Grund da.
- ✓ Anzahl und Gewicht: gedrückt halten zählt weiter.
- Bewusst so: Löschen im Formular und ganzes Revier löschen fragen weiter nach. Ein einzelner Punkt oder eine Datei wird ohne Frage verworfen.

**Mögliche Probleme**
| Problem | Vorbeugung | Prüfung |
| --- | --- | --- |
| App wird beim Zeichnen von iOS beendet | offen: Punkte liegen nur im Arbeitsspeicher | am Gerät, bei Bedarf zwischenspeichern |
| Frage erscheint, obwohl nichts eingegeben ist | Wind und Ort von selbst zählen nicht | `testUntouchedHarvestIsNoChange` |
| Falscher Ort am Eintrag | Kartenstück oben, grobe Ortung zählt nicht | bestehende Tests |
| Alter Wind wirkt wie neuer | Uhrzeit steht dabei | bestehende Tests |
| Kein Netz im Wald | Einträge, Licht und Mond gehen ohne | Foto 23, 24, Gerät |
| Handyverlust | Sicherung als Datei, ohne Fotos, das steht dabei | am Gerät |
| Jagdrecht, Nachtzeit | nur Hinweis, Landesrecht geht vor; Jagdzeiten erst mit geprüfter Quelle | fachlich gegenlesen |
| Apple-Prüfung | Standort mit Grund, Abo klar, Wetterquelle genannt | vor dem Einreichen |
| KI-Ausfall | keine KI | entfällt |

**Am Gerät prüfen:** Frage am Kreuz auf iPhone SE und in größter Schrift; Flugmodus; Standort ablehnen und trotzdem eintragen; Speicher fast voll;
Gedrückthalten mit Handschuhen; Fahne beim schnellen Ziehen.

**Nur Niels:** Marke „VentoMap“ prüfen; eine Jägerin oder ein Jäger prüft Trittsiegel und Begriffe; Name und Anschrift für Datenschutz und Hilfe.

Stand 14.12.2026 · Art N (Karten, kein Foto-KI-Kern) · Leitbild `LEITBILD.md` (Jagdgefährte, Abgleich onX Hunt, Gegner Waidly).
Regel des Verfahrens: Kernfunktionen und Menüführung wie beim Leitbild, im ersten Schritt unverändert; eigenes Aussehen, eigener
Name, eigene Texte. Rahmen der Steuerung (14.12.): Apple-Karten (MapKit), Reviergrenzen, Hochsitze, Abschüsse/Strecke,
Wild-Sichtungen; keine Flurstücke/Katasterdaten; Daten bleiben auf dem Gerät.

## 1. Anspruch
Jägerinnen und Jäger in Deutschland, Österreich und der Schweiz haben ihr Revier mit Grenze, Hochsitzen, Strecke und Sichtungen
auf einer Karte im iPhone, sehen vor dem Ansitz Wind, Witterung, Büchsenlicht und Mond je Hochsitz und geben am Jagdjahresende die
Streckenliste aus, ohne Konto und ohne dass Daten das Gerät verlassen.

## 2. Bedarfsblatt
- Pächter und Begehungsscheininhaber mit einem bis drei Revieren: wollen Ordnung (wo steht welcher Sitz, was wurde erlegt) und
  zahlen für „welcher Sitz passt heute zum Wind“. Leitbild verlangt dafür 24,99 €/Jahr (PLUS).
- Jungjäger: wollen Jagdzeiten, Büchsenlicht und eine einfache Strecke.

## 3. Freigabetest
Revier in unter 1 Minute einzeichnen; Hochsitz mit 3 Tipps setzen; Abschuss mit 1 Tipp öffnen und mit höchstens 6 Auswahlen
speichern; vor dem Ansitz in 1 Tipp sehen, welche Sitze heute guten Wind haben; Streckenliste des Jagdjahres in 2 Tipps teilen.

## 4. Konkurrenten
Jagdgefährte (Leitbild), onX Hunt (Abgleich), Waidly (gleiches Versprechen „ohne Cloud“), Revierwelt (Verwaltung, Gruppen).

## 5. Pflicht (Kernfunktionen und Menü wie beim Leitbild)

### Menüleiste (fünf Plätze, Mitte ein Plus; Kern-Leiste `.dock`)
**Karte · Strecke · [+] · Ansitz · Ich**
- **Karte** (Start, wie Jagdgefährte und onX): Apple-Karte (Standard, Hybrid, Satellit) mit Reviergrenze, Einrichtungen, Abschüssen
  und Sichtungen. Oben: Revier-Wahl und Ebenen-Knopf (Einrichtungen, Abschüsse, Sichtungen, Grenze ein/aus). Rechts: eigener
  Standort, Kompass/Norden. Langer Druck auf die Karte setzt einen Punkt (wie onX) und fragt: Einrichtung, Abschuss oder Sichtung.
  Tipp auf einen Hochsitz: Karte mit Art, Name, Witterungspfeil für den aktuellen Wind, Entfernungsringe 100/200/300 m ein/aus,
  letzte Erlegungen und Sichtungen an diesem Sitz.
- **Strecke** (wie Tagebuch/Strecke beim Leitbild): Liste nach Jagdjahr (1.4. bis 31.3.), Umschalter Abschüsse/Sichtungen, Filter
  nach Wildart und Revier; Zusammenfassung oben (Stück, Arten); Streckenliste je Wildart, Geschlecht und Altersklasse als Text/CSV
  teilen (Vorlage für die amtliche Meldung, ausdrücklich keine Meldung an Behörden).
- **[+]**: Auswahl Abschuss · Sichtung · Einrichtung · Revier zeichnen. Abschuss/Sichtung übernehmen Ort (GPS oder Kartenmitte),
  Datum, Uhrzeit und den gewählten Sitz.
- **Ansitz** (bei Jagdgefährte „Wetter“): heute Sonnenauf-/-untergang, Büchsenlicht (bürgerliche Dämmerung), Mondphase und
  -aufgang, Wind (Richtung, Stärke) mit Liste der Sitze, an denen der Wind heute passt; Jagdzeiten „heute offen“ je Bundesland.
- **Ich**: Reviere verwalten, Einrichtungsarten, Region (Bundesland/Land) für Jagdzeiten und Altersklassen, Daten sichern/teilen,
  Abo, Datenschutz.

### Abschuss-Formular
Wildart (Liste der heimischen Arten, zuletzt benutzte oben) · Geschlecht · Altersklasse (je Wildart) · Gewicht aufgebrochen (kg,
optional) · Datum, Uhrzeit · Ort (Karte) · Sitz (optional) · Jagdart (Ansitz, Pirsch, Drückjagd) · Foto (optional, nur lokal) ·
Notiz. Sichtung: Wildart, Anzahl, Geschlecht/Alter optional, Uhrzeit, Ort, Sitz, Notiz.

### Einrichtungen
Arten: Hochsitz (offen), Kanzel (geschlossen), Drückjagdbock, Erdsitz/Schirm, Kirrung, Fütterung, Salzlecke, Wildkamera, Falle,
Wildacker, Suhle/Wasserstelle, Parkplatz, Rettungspunkt. Felder: Name, Art, gute Windrichtungen (Mehrfachauswahl aus 8 Richtungen;
daraus der Witterungspfeil), Schussrichtung (optional), Notiz, Zustand/letzte Kontrolle.

## 6. Vorsprung (sichtbar besser als der Gegner ohne Cloud)
1. **„Welcher Sitz heute?“**: Wind aus der Wetter-Vorhersage (Apple Wetter, nur gerundeter Ort) oder per Hand gegen die guten
   Windrichtungen jedes Sitzes: grün/gelb/rot auf der Karte und als Liste im Reiter Ansitz. Waidly zeigt nur den Kompass mit Wind.
2. **Büchsenlicht und Mond auf dem Gerät berechnet**, auch ohne Netz.
3. **Heatmap der Strecke je Sitz** und Sichtungen je Tageszeit (aus eigenen Einträgen, lokal).
4. **Großzügige Gratis-Stufe:** 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt (Gegner: 3 Stück/Jahr).

## 6a. Kein KI-Look (Inhaber 14.12.2026, SOLL-Nachtrag 18:15 B, bindend)
Die App darf nicht wie mit KI-Standard gebaut aussehen. Prüfung durch Claude-Unter-Agent ohne Vorwissen und Astra: „KI-Standard oder Agentur?“ und „ähnelt einer anderen App?“;
nur „Agentur“ und „nein“ bestehen (sonst nicht Platz 1).
- **Verboten** (höchstens 1, begründet): gleich runde Schattenkarten; 2×2-Kacheln mit Zahl + grauem Untertitel; Symbol im Farbkreis vor jeder Zeile; Begrüßung als Kopf;
  Fortschrittsring als Hauptelement; Verläufe/Glas; Emoji; Funkel-/KI-Symbole; nur Systemschrift; überall Titel + grauer Untertitel; gleiche Abstände überall;
  zentrierte Leer-Zustände (Symbol, Satz, Knopf); Creme mit Grün/Rost; jede Seite nach derselben Schablone.
- **Pflicht bei Jagd-Karte:** Schrift-Rangordnung in 3 Stufen (Anton groß für Wind/Zahlen/Sitznamen, Public Sans halbfett für Zeilen, Public Sans klein für Begründung);
  bewusste Ungleichheit (Wind-Kopf und Sitz-Ampel groß, Nebensachen klein); eigene Darstellungen zur Sache: Witterungsfahne am Sitz, Sitz-Ampel „passt / knapp / heute nicht“,
  Büchsenlicht-Countdown, Sonnenbogen, Strecken-Balken als Streckenlegung (Stückzahl als Striche statt Standard-Balken, Ziel Aufgabe 40); Details mit Absicht: Sitze als
  Nummernschild (01, 02 …), Absperrband-Schraffur als Kopfkante, 3-px-Linien; Tonfall der Jäger (Strecke, Anblick, Witterung, Büchsenlicht, weidmännische Namen).
- **Stand 14.12. (Prüfung der gebauten Fassung):** offen sind zwei zentrierte Leer-Zustände über `StateNotice` (Strecke leer, keine Sitze) → als Hinweiszeile mit
  Handlung am Platz des späteren Inhalts; Plus-Menü mit Titel + grauem Untertitel je Feld → nur Abschuss als großer Block, Rest als schlichte große Zeilen;
  „Ich“ nahe an gruppierter Liste → Revierfelder mit kleiner Revierkarte (aus Entwurf „Revier-Kacheln mit Karte“). Umsetzung in Aufgabe 40.
- Entwürfe-Prüfung 14.12.: Graustufen-Gegenprobe „klar andere App“, Urteil „Agentur“ (`entwuerfe/bewertung.md`).

## 6b. Marke und Gestaltung (Inhaber 14.12.2026, SOLL-Nachträge 19:40/19:50, bindend)
1. Internationaler Name: ein Name für alle Länder, sprechbar in DE, EN, FR, ES, IT, PT, NL, PL, keine unpassende Bedeutung, Marke EU/USA und App-Store-Name frei;
   Untertitel je Sprache übersetzt. „Jagd-Karte“ ist nur Arbeitsname (fällt durch: deutsch). Vorschläge und Prüfung: `marke/NAME.md` (Claude-Empfehlung Revira).
2. Mehrsprachig von Anfang an: 8 Sprachen und Sprachumschalter im Profil (gebaut), Store-Texte und Bildschirmfotos je Sprache.
3. Reihenfolge: Name → Markenidee (ein Satz) → Logo/App-Symbol → Grundstile → Bildschirm-Varianten, alles aus derselben Markenidee.
4. Jede Stufe: Claude und Astra schlagen unabhängig vor, bewerten blind gemeinsam, bis 3 Runden, dann Übernahme ohne Rückfrage; Zusatzkriterium „passt zu Name und Markenidee“.
5. Ergebnisse in `marke/` (Name, Markenidee, Logo-Dateien, abgeleitete Grundstile, verworfene Vorschläge).

## 7. Vermeiden
- Keine Flurstücke, keine Eigentümer, keine Behördenmeldung („Vorlage, bitte selbst melden“).
- Jagdzeiten nur mit Quelle und Prüfdatum, „ohne Gewähr, Landesrecht geht vor“; ungeprüfte Länder zeigen „nicht geprüft“.
- Kein Versprechen „Offline-Karten“ (MapKit kann keine Kartenpakete laden); ehrlich: „Ihre Einträge gehen immer ohne Netz“.
- Kein Wochenabo; Bezahlseite erst nach echtem Nutzen (Einstieg `planThenMain`).

## 8. Datenblatt
Alles lokal (SwiftData). Standort nur auf dem Gerät. Wetter: gerundeter Ort an Apples Wetterdienst (nur wenn eingeschaltet).
Kein Konto, keine Analyse-Dienste, keine KI.

## 9. Preis (Preis-Regel, Handbuch Teil E)
Leitbild Jagdgefährte PLUS 24,99 €/Jahr (hunterco.de/pricing, 14.12.2026); Umfeld: Waidly einmalig 12,99 €, onX 34,99 $/Jahr.
Vorschlag bis 10 % darunter: **22,99 €/Jahr** (7 Tage gratis) und **2,99 €/Monat**. Kein Wochenabo. Der Inhaber kann widersprechen.
Premium: unbegrenzt Reviere und Einrichtungen, „Welcher Sitz heute?“ mit Vorhersage, Heatmap, Streckenliste als CSV.

## 9a. Sprachen (Inhaber 14.12.2026, SOLL-Nachträge 04:30/04:40, bindend)
Erste Fassung in 8 Sprachen: DE, EN, FR, ES, IT, PT, NL, PL (`Resources/<sprache>.lproj`, Quelle `strings_gen.py` + `i18n/`).
Profil „Ich“ → „Sprache“: „Wie das iPhone“ (Standard) oder eine der 8 Sprachen im eigenen Namen; wirkt sofort, lokal gespeichert.
Übersetzungen von einem zweiten Modell gegengelesen (Jagd-Fachwörter je Land). App-Store-Texte und Bildschirmfotos je Sprache.
Kern-Bildschirme (Bezahlseite, Fragebogen) zeigen bis zur zentralen Kern-Aufgabe die iPhone-Sprache (de oder en).

## 9b. Zweiter Schritt: Webversion und Abgleich (Auftrag 14.12.2026 04:15)
Das Leitbild Jagdgefährte hat Konto, Abgleich zwischen Geräten und Web-Zugang (hunterco.de). Darum als 2. Schritt nach der
Veröffentlichung: Webversion + Anmeldung mit Apple-ID + Abgleich über die **iCloud des Nutzers** (CloudKit, privater Bereich).
So bleiben die Daten beim Nutzer (kein eigener Server, keine Weitergabe); Teilen mit Mitjägern erst danach und nur mit Ja des Inhabers.

## 10. Verlauf
- 14.12.2026: Leitbild und Soll (dieser Chat). Nächster Schritt: Entwürfe Platz 1–4 je Bildschirm.
- 14.12.2026 (Konto 1): 8 Sprachen mit Sprachauswahl im Profil; 2. Schritt Webversion + Apple-ID + iCloud-Abgleich eingetragen.
