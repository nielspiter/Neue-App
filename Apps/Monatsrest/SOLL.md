# Soll-Konzept: Monatsrest (Projekt „haushaltsbuch“)

Stand 14.12.2026 · Grundlage: `Apps/Monatsrest/LEITBILD.md` (Leitbild Finanzguru für Aufbau und Übersicht, Money Manager für die Hand-Eingabe),
Branchenreport 4.12. (Kategorie „Haushaltsbuch & Budget“). Regel Leitbild-Verfahren Schritt 3: Funktionen und Menüführung des Leitbilds in den
Kernfunktionen; eigenes Aussehen, eigener Name, eigene Texte. Bankanbindung gibt es nicht (Lizenz und Geld; nur mit Ja des Inhabers).

## Spitzenplan (30.12.2026)
**Hauptsache:** Eine Zahl sagt jeden Tag, wie viel vom Monat noch übrig ist und was pro Tag noch geht. Fixkosten sind schon abgezogen. Ohne Bankzugang.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Monat | was noch übrig ist, was pro Tag geht | Plus | Tag auf der Linie, Buchungen, Fix |
| Tippen | eine Ausgabe in drei Tipps | Kategorie antippen bucht | zurück zu Monat mit „Rückgängig“ |
| Bon prüfen | gelesene Zahlen bestätigen | „13,80 € buchen“ | Monat mit „Rückgängig“ |
| Kontoauszug | Umsätze einer Datei übernehmen | offene Fragen beantworten, dann buchen | Monat mit „Rückgängig“ |
| Buchungen | finden und berichtigen | Zeile antippen | Bearbeiten, anderer Monat |
| Töpfe | Grenze je Kategorie, Vergleich zum Vormonat | Topf antippen oder anlegen | Buchungen der Kategorie |
| Fix | was fest abgeht, was kündbar ist | Kreis antippen, wenn bezahlt | Vertrag bearbeiten |
| Profil | Monatsbeginn, Geld, Sperre, Sicherung | Wert ändern | Abo, Daten löschen |

**Signaturmoment (bleibt):** Beim Tippen antwortet die Restkurve auf jede Ziffer: Man sieht vor dem Buchen, was danach pro Tag bleibt.
**Gefühl:** Ruhe: Ich weiß, was ich heute ausgeben kann.

**Gefunden und behoben**
- ✓ (K6) **Nicht gespeichert, ohne ein Wort:** War der Speicher voll, stand die Buchung nur in der laufenden App und war später weg. Jetzt bleibt eine
  Zeile mit „Noch einmal“ stehen, bis alles auf dem iPhone liegt. War die Datei beim Start verschlossen, ging Getipptes verloren; jetzt kommt es dazu.
- ✓ **Zwei schnelle Tipps auf „Rückgängig“** konnten eine Buchung doppelt zurückholen. Auch „buchen“ bei Bon und Auszug zählt nur noch einmal.
- ✓ **Bon in anderer Währung:** 23,40 Franken wurden still als 23,40 Euro gebucht. Jetzt steht die Währung da, gebucht wird erst der umgerechnete Betrag.
- ✓ **Vorab abgehakt, dann Fixkosten gelöscht:** Die Zahlung verschwand, der Rest war zu hoch, obwohl „Schon bezahlte bleiben stehen“ dastand.
- ✓ **Neuer Rhythmus** (monatlich auf jährlich): Die Seite zeigte einen Tag, abgezogen wurde an einem anderen. Jetzt zeigt sie sofort den richtigen.
- ✓ (R1) **Haken bei Fix weg** löschte die Buchung dahinter samt Notiz und Kennung der Bank. Topf entfernen war endgültig. Beides jetzt mit
  „Rückgängig“; Fixkosten löschen ebenso, statt vorher zu fragen.
- ✓ (K6) **Eingaben gingen beim Schließen still verloren** (Tippen, Buchung, Topf, Fixkosten, Kategorie, Monat, Bon, Auszug). Jetzt wird einmal gefragt.
- ✓ (K6) **Taste im Widget** schloss eine offene Buchung mit halben Änderungen. Jetzt bleibt sie offen.
- ✓ (K2) Fehlte der Tag auf dem Bon oder lag er in der Zukunft, stand heute da, ohne „bitte prüfen“.
- ✓ (K7) „Wird aufgeteilt gebucht“ stand auch da, wenn sich der Bon nicht teilen ließ.
- ✓ (R3) Datei nicht zu öffnen: gar keine oder eine falsche Meldung. Foto nicht zu speichern: jetzt gesagt. „1,2,3“ fiel in der Einrichtung still weg.
- ✓ Sprache aus dem Profil galt nicht für Kamera und Zustimmung. Fremder Kalender (Thailand, Saudi-Arabien): Monat, Fristen, Export jetzt gregorianisch.

**A-Regeln offen**
- K6: Beendet iOS die App während „Bon prüfen“ oder im Auszug, ist das Ungebuchte weg. Bon-Foto und Auszug liegen bis dahin mit Absicht nirgends.
- R1: Eigene Kategorie löschen, Sicherung einlesen und alle Daten löschen fragen vorher und haben kein „Rückgängig“.
- F1, T3, D3, D4, D18: nur am Bild und am Gerät zu belegen.

**Mögliche Probleme und Vorsorge**
| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| Lesen: Summe falsch erkannt | „bitte prüfen“ am Wert, Posten gegen Summe, nichts bucht von selbst | echte Bons, auch in Franken |
| Doppelt gezählt | Fixkosten und Auszug werden zugeordnet, im Zweifel gefragt | Tests, zweimal derselbe Auszug |
| Recht: wirkt wie Beratung | Hinweis im Profil „keine Beratung“ | Texte in 8 Sprachen |
| Apple-Prüfung | läuft ohne Konto und ohne Abo, Beispiel-Bon | Erststart ohne Netz |
| Daten: iPhone verloren | Sicherung als Datei, Tabelle | auf zweitem iPhone einlesen |

**Am echten iPhone prüfen:** neue Fassung über eine alte mit Daten laden; Widget-Taste bei geschlossener App, bei offener Buchung und mit App-Sperre; Haken bei
Fix weg und „Rückgängig“; Sprache umstellen, dann Kamera öffnen; Region Thailand; größte Schrift und VoiceOver.
**Nur Niels:** Preise und die Grenze von 150 Bons im Monat; Kennung und App-Gruppe für das Widget bei Apple.

## 1. Ein Satz
Kassenbon fotografieren oder Betrag tippen – Monatsrest ordnet ein und zeigt jeden Tag, wie viel vom Monat noch übrig ist und wie viel pro Tag
bleibt; Fixkosten und Verträge stehen schon drin. Kein Bankzugang, kein Konto, alles auf dem iPhone.

## 2. Menüleiste (Leitbild Finanzguru: Übersicht · Verträge · Analysen · Versicherungen · Mehr; Money Manager: Trans. · Stats · Accounts · More + schwebendes Plus; hier eigene Reihenfolge, Erfassen in der Mitte)
| Platz | Monatsrest | Leitbild (Finanzguru) | Inhalt |
| --- | --- | --- | --- |
| 1 | **Monat** (Start) | Übersicht/Dashboard | Monatsrest als große Zahl, „pro Tag noch“, Tagesstreifen des Monats, nächste Fixkosten, letzte Buchungen |
| 2 | **Buchungen** | Umsätze | Liste nach Tag, Suche, Filter Kategorie/Topf, Bearbeiten, Bon-Foto im Detail (nur lokal) |
| Mitte | **＋** | (bei Finanzguru keine Eingabe, bei Money Manager Plus) | Bon fotografieren · Ausgabe tippen · Einnahme tippen |
| 3 | **Töpfe** | Analysen (Budgets nur mit Plus) | Töpfe je Kategorie mit Stand, Monatsvergleich, Kategorien-Auswertung |
| 4 | **Fix** | Verträge | Fixkosten und Verträge von Hand: Betrag, Rhythmus, nächster Termin, Kündigungsfrist, Jahressumme |
| – | Profil (oben rechts) | Mehr/Profil | Monatsbeginn (z. B. Gehaltstag), Währung, Sprache, Sicherung/Export CSV, Abo, Datenschutz, Hilfe |

## 3. Kernabläufe (Tipps: Leitbild → Monatsrest)
| Ablauf | Leitbild | Monatsrest (Ziel) |
| --- | --- | --- |
| Ausgabe von Hand | Money Manager 5–6 (Plus, Betrag, Kategorie, Konto, Speichern) | 3 (＋, Betrag, Kategorie-Tipp speichert sofort; Datum heute, letzte Kategorie oben) |
| Kassenbon | (keiner der Führer mit Bon-KI) | 3 (＋ → Bon, Auslösen, „Stimmt“) – Summe, Geschäft, Kategorie vorausgefüllt, „bitte prüfen“ |
| Monatsstand ansehen | 1 (Start) | 0 (Start zeigt Monatsrest und pro Tag) |
| Topf (Budget) setzen | 4–5 | 3 (Töpfe → Topf → Betrag) |
| Fixkosten eintragen | Finanzguru automatisch aus Bank | 4 (Fix → ＋ → Betrag/Rhythmus/Tag → fertig), Vorschläge häufiger Verträge (Miete, Strom, Handy, Streaming) |
| Export | 4–6 | 3 (Profil → Export → Teilen) |

## 4. Übernommen / weggelassen / eigener Nutzen
- **Übernommen (Ablauf):** Monatsübersicht mit Einnahmen/Ausgaben, Kategorien mit Auswertung, Budgets je Kategorie, Vertragsliste mit
  Rhythmus und Kündigungsfrist, Prognose „Was bleibt am Monatsende“ (Finanzguru: Kontostandsprognose), schnelle Plus-Eingabe (Money Manager),
  Monatsbeginn frei wählbar, CSV-Export.
- **Weggelassen:** Bankanbindung, Konto/Anmeldung, Web, Kündigungsdienst, Versicherungs-/Kredit-Vermittlung (Finanzguru-Geschäftsmodell),
  Werbung; keine Bilder, Farben, Texte oder Namen der Leitbilder.
- **Eigener Nutzen (Apple 4.3):** Kassenbon-Foto mit KI (Summe, Geschäft, Kategorie, auf Wunsch Posten) ohne Bankzugang; die Kernzahl
  „Monatsrest“ und „pro Tag noch“ statt Kontostand; Tagesstreifen statt Kreisdiagramm; Fixkosten sind vorab vom Rest abgezogen;
  rein lokal ohne Konto, Familie/Paar teilt höchstens per Export. Nische: Menschen, die ihr Bankkonto keiner App geben wollen.

## 5. Erster Stand (Testversion 1)
Monat, Buchungen, ＋ (Hand + Bon-Foto mit Proxy-Rezept `receipt`), Töpfe, Fix, Profil mit Monatsbeginn/Währung/Sprache/Export,
Ersteinrichtung (Monatsbeginn, Einkommen grob, 2–3 Fixkosten), ehrliche Bezahlseite, 8 Sprachen. Später: Haushalt teilen per Datei,
Widget „pro Tag noch“, wiederkehrende Einnahmen, Sparziele.

## 6. Aufbau-Variante (`docs/VARIANTEN.md`)
Eigene Menüleiste wie Wegbuch (eigener Stil, Leiste unten mit ＋ in der Mitte), Kern-Bausteine für Bezahlseite, Profil-Unterseiten,
Kamera (ScanFlow mit einem Foto). Zeile für `docs/VARIANTEN.md` meldet der App-Chat an die Steuerung.

## 7. Preis (Vorschlag, Geld entscheidet der Inhaber)
Jahr 29,99 €, Monat 3,99 €, 7 Tage gratis, kein Wochenabo. Gratis: Hand-Eingabe unbegrenzt, Monat, Buchungen, 3 Töpfe, 10 Bon-Fotos im Monat.
Premium: unbegrenzt Bon-Fotos, beliebig viele Töpfe, Fix-Erinnerungen an Kündigungsfristen, Export, Posten-Ansicht.

## 8. Design-Regeln 14.12.2026 (SOLL.md Nachträge 15:40–18:35)
- **Kein KI-Look** (Nachtrag 18:15 B, feste Anforderung): keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster, keine Symbole
  im farbigen Kreis, keine Begrüßung als Kopf, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji- oder Funkel-Symbole,
  keine Creme-Grün-Welt, keine zentrierten Standard-Leerzustände. Pflicht: bewusste Ungleichheit, mind. 3 Schriftstufen, eigene Symbole,
  Diagramme aus der Sache (Kassenbon-Streifen, Tagesstreifen, Topf-Füllstand, Kalender der Fixkosten), echte Beispielinhalte (REWE-ähnliche
  Bons ohne fremde Marken: „Markt am Eck“, „Bäckerei Kranz“), Tonfall: nüchtern, freundlich, nie belehrend.
- **Eigenständig** (15:40–17:30): 5 eigene Grundstile mit eigenem Schriftpaar (Stilregister), je Bildschirm 5 Varianten inkl. Marktführer-Nachzeichnung
  (Finanzguru); Platz 1 nur mit ≥ 4/6 sichtbaren und ≥ 3/6 Aufbau-Unterschieden, 2 Markenzeichen auf dem Start (Monatsrest-Zahl mit „pro Tag noch“,
  Tagesstreifen), Bewertung A25 B20 C15 D10 E20 F10.
- **Design-Team Claude + Astra** (17:45/18:15/18:35): Astra entwirft unabhängig mit, gemeinsame Bewertung, bis zu 3 Runden; Platz 1 wird ohne
  Rückfrage gebaut. Alle anderen Entwürfe bleiben in `entwuerfe/` und sind über zentrale Stil-Werte austauschbar.

## 9. Schutz und Ehrlichkeit
Keine Finanz- oder Anlageberatung, keine Schuldnerberatung; bei sehr negativem Monatsrest ruhiger Hinweis auf kostenlose Schuldnerberatung
(Verbraucherzentrale) ohne Druck. KI-Bonlesung ist eine Schätzung („bitte prüfen“), nie automatisch gebucht ohne Bestätigung.

## Grundstil leicht und modern (Inhaber 14.12.2026 22:55/23:00, bindend)
Hell und luftig wie eine aktuelle Spitzen-App (Stil-Vorbild Cal AI, nicht kopieren): reines Weiß oder kühles Hellgrau, moderne Grotesk, große leichte Zahlen,
feine Linien oder dezente Schatten, sanft gerundete Flächen, wenige Akzente. Verboten: schwere Bänder/Rahmen, harte Kanten als Grundmotiv, Papier-/Stempel-/
Formular-Optik (der bisherige Stil „Überweisungsträger“ fällt deshalb weg), Folien-Optik, Beige/Creme/Papyrus, Buch-Serifen. Sperrkriterium in E: wirkt ein
Entwurf schwer oder altbacken, kann er nicht Platz 1 werden (Blindprüfung Claude-Unter-Agent + Astra).
