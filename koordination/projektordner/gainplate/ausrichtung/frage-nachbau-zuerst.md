# Gutachten-Auftrag: „Erst funktional nachbauen, dann eigenständig machen“ (Stand 4.12.2026)

Du bist ein unabhängiger, sehr kritischer Gutachter für Produktentwicklung von iPhone-Apps (Abo-Modell) und kennst die
App-Store-Prüfrichtlinien und das deutsche/EU-Wettbewerbs- und Urheberrecht in Grundzügen. Kein Lob, keine Höflichkeit.
Sage offen, wo du nur schätzt. Antworte auf Deutsch, in einfacher Sprache, Markdown. Keine Rechtsberatung, aber klare
Risikoeinschätzung.

## Ausgangslage

Ein Einzelunternehmer (kein Entwickler, kein Marketingbudget) lässt eine Familie von Foto-KI-iPhone-Apps fast nur von
KI-Agenten bauen (SwiftUI, gemeinsamer Kern, je App eigenes Rezept). Erste App: ein Kalorienzähler mit Foto-Schätzung
(Arbeitsname „GainPlate“, neuer Name folgt), Zielgruppe seit 3.12.: alle Ziele (abnehmen, halten, Muskeln aufbauen).
Markt zuerst DACH, später UK/US/CA/AU. Test mit Bekannten über Weihnachten, Store-Start frühestens Januar 2027.

**Bisheriges Vorgehen (seit ca. 27.11.):** Der Inhaber filmt Konkurrenz-Apps (MacroFactor, Bulkr, Cal AI) und spricht
lange Sprachnachrichten. Agenten und ein zweites Modell (du) haben daraus „die Summe der Vorteile aller Konkurrenten“
abgeleitet: „absolut alle Funktionen von MacroFactor + beste Ideen von Cal AI, Bulkr u. a. + eigene Alleinstellung“,
dazu eine eigene Informationsarchitektur. Ergebnis: rund 52.000 Zeilen Swift, sehr großer Funktionsumfang (Foto,
Strichcode, Suche, Rezepte, Tagebuch, adaptiver Verbrauch, Programme, Wochenbudget, Mikronährstoffe, Essensplan,
Arztbericht, Gewohnheiten, Serien, Widgets, Uhr, Health, Schutz bei Essstörungen u. v. m.). Ruhiges Design.

**Befund des Inhabers am 4.12.** nach dem ersten kritischen Durchklicken (Zitat sinngemäß): „Ein komplettes
Durcheinander. Auf den ersten Blick clean, aber bis auf das ruhige Design vieles schlecht umgesetzt. Es ist nicht klar,
was welchen Zweck hat. Grund: Wir wollten aus verschiedenen Konkurrenten das Beste ziehen, aber jeder hatte andere
Schwerpunkte; wenn Claude, Astra und jeder etwas dazugibt, kommt Durcheinander heraus. Lange Sprachnachrichten +
Vergleichen + Auswahl durch die KI funktioniert so nicht.“

## Vorschlag des Inhabers

Für diese App und alle künftigen Apps in zwei Schritten:

1. **Schritt 1 – funktionaler Nachbau des Marktführers** (hier Cal AI, Marktführer Foto-Kalorien-App, > 30 Mio. $/Jahr):
   fast dieselben Funktionen und Abläufe, vielleicht 10–20 mehr oder andere; Aussehen „vom Stil her ähnlich“, aber
   nicht 1:1 (andere Farben, Hintergründe, Bilder). Vorteil laut Inhaber: Die Agenten wissen sofort, was zu tun ist,
   kaum Abstimmung, gut automatisierbar, man baut nie an Nutzen und Funktion vorbei.
2. **Schritt 2 – Entfremdung/Individualisierung:** eigene Funktionen betonen oder hinzunehmen, manches weglassen,
   Design weiter abheben.

## Was du wissen musst

- Apple-Richtlinie 4.1 („Copycats“): eigene Ideen; nicht einfach die neueste beliebte App kopieren oder nur Name/UI
  leicht ändern. 4.3 (Spam): viele ähnliche Apps desselben Entwicklers. 5.2 (geistiges Eigentum). Apple prüft bei der
  Einreichung, auch Folge-Versionen.
- In DE gibt es neben Urheber- und Markenrecht den wettbewerbsrechtlichen Nachahmungsschutz (UWG § 4 Nr. 3:
  Herkunftstäuschung, Rufausbeutung bei Produkten mit „wettbewerblicher Eigenart“). Funktionen und Abläufe als solche
  sind in der Regel frei; konkrete Gestaltung, Texte, Bilder, Icons, Namen nicht.
- Cal AI gehört seit 2025/26 zu MyFitnessPal. Bekannte Bausteine von Cal AI (aus öffentlichen Quellen und einer
  Bildschirmaufnahme): langer Fragebogen (Geburtsdatum, Herkunft, Gewicht per Lineal, Ziel, Zielgewicht, Tempo-Schieber
  mit Tieren, Zieldatum + Tageskalorien sofort, Vergleichsgrafik, Mitteilungs-Vorschau, Lade-Animation mit Abhakliste,
  Einladungscode), harte Bezahlschranke mit 3 Tagen Probe, Startseite mit großem Kalorien-Ring + drei Makro-Kacheln zum
  Wischen (Tagesscore, Health, Wasser), Liste „Kürzlich hochgeladen“, Kamera-Knopf, Strichcode, Suche mit „per KI
  erstellen“, Sprachprotokoll, eigene Lebensmittel/Mahlzeiten, Training eintragen, Fortschritt mit Wochen-Energiebilanz
  und BMI, Serien und 20 Abzeichen, Freunde werben, Gruppen, Familienplan, Widgets, PDF-Export.
  Rund 3 Hauptreiter, sehr wenige Ebenen. Schwächen: Genauigkeit, Abo-Ärger, viele englische Reste in DE, US-Datenbank,
  Tracking/Werbepartner.
- Die vorhandene App hat einen gemeinsamen Kern (Design, Fragebogen, Bezahlseite, Kamera-Ablauf, Abzeichen, Schutz,
  Profil, Menüleiste) und viel Logik (Ziele, Verbrauch, Datenbanken), die wiederverwendbar ist. Der Bau läuft über KI-
  Agenten; ein Mac steht nur in der CI zur Verfügung.
- Geplant sind 27 Apps in 8 Familien (z. B. Weiterverkauf/Preis schätzen, Pflanzen, Haut, Angeln). Jede soll echten
  eigenen Nutzen haben (4.3).

## Deine Aufgaben

1. **Ist die Diagnose richtig?** Warum ist das Durcheinander entstanden? Ist „Summe der Vorteile mehrerer Konkurrenten“
   das Kernproblem oder etwas anderes (z. B. fehlende Leit-App, fehlendes Bildschirm-Inventar, zu viele Mitentscheider,
   Funktionsmenge vor Ablauf)?
2. **Bewertung des Zwei-Schritte-Vorschlags**: Tempo, Qualität, Planbarkeit für KI-Agenten, Folgen für die Bindung von
   Nutzern. Was wird besser, was schlechter?
3. **Risiken**: Apple 4.1/4.3/5.2, UWG/Urheberrecht, Ruf (Bewertungen „Cal-AI-Klon“), und das Risiko, dass Schritt 2
   nie kommt. Was genau darf ähnlich sein, was nie (Liste)? Ab welchem Grad an Ähnlichkeit wird es gefährlich?
4. **Die bessere Fassung des Vorschlags**: Wie würdest du ihn umbauen, damit Tempo und Klarheit bleiben, die Risiken aber
   klein werden? (Z. B. Reihenfolge: eigene Gestaltung schon in Schritt 1? Nur Ablauf-Inventar übernehmen? Wann wird
   eingereicht – erst nach Schritt 2?)
5. **Umgang mit der vorhandenen App** (52.000 Zeilen): neu aufsetzen, Oberfläche neu auf vorhandener Logik, oder
   aufräumen? Was davon wegwerfen, was in Schicht 2/3 verschieben? Grobe Arbeitstage eines KI-Bauteams und Folgen für
   Weihnachts-Test / Januar-Start.
6. **Soll das die Regel für alle künftigen Apps werden?** Wenn ja, als konkrete Arbeitsregel in höchstens 8 Punkten
   (z. B. „eine Leit-App je App“, „Bildschirm-Inventar aus dem Video“, „Abweichung nur mit Begründung“). Wenn nein, warum.
7. **Wie soll der Inhaber künftig Rückmeldung geben**, statt langer Sprachnachrichten? (Höchstens 5 Punkte.)

Gliederung der Antwort:
## Kurzurteil in fünf Sätzen
## 1. Diagnose
## 2. Bewertung des Vorschlags (Tabelle: besser / schlechter)
## 3. Risiken (Tabelle: darf ähnlich sein / nie ähnlich)
## 4. Bessere Fassung
## 5. Umgang mit der vorhandenen App
## 6. Regel für alle Apps
## 7. Rückmeldung des Inhabers
