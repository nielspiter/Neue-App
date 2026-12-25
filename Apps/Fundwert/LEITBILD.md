# Leitbild: Fundwert (Antiquitäten bestimmen)

Stand 14.12.2026 · Verfahren: `docs/LEITBILD_VERFAHREN.md` (Zweig `claude/project-thread-cznay1`), Rang 15 der Rangliste ohne Kapital
(Eintrag `x_antik`). Alles in eigenen Worten. Keine Bilder, Logos, Texte oder Namen des Leitbilds werden übernommen (Apple 4.1).

**Grenzen der Recherche:** App Store und Herstellerseiten sind aus der Arbeitsumgebung nur als Suchauszug lesbar (14.12.2026).
Grundlage sind zusätzlich die Konkurrenz-Erfassung vom 4.12.2026 (`koordination/projektordner/konkurrenz-erfassen/apps/03-fundwert.md`
auf cznay1, Bildschirm-Sammlungen von screensdesign.com, dort „sicher“ markiert) und die Funktionsliste `docs/branche/funktionen/Fundwert.md`.
Was nur vermutet ist, steht als „vermutet“. Videos sind beim Video-Chat beauftragt (`docs/leitbild/videos/auftraege.md`, Ordner `Fundwert`).

## 1. Branchenführer bestätigen

| App | Kernleistung | Zahlen (Abruf 14.12.2026) | Quelle |
| --- | --- | --- | --- |
| WorthPoint (WorthPoint Corp., id1472512649) | Preisdatenbank aus Auktionen und Marktplätzen (rund 20 Jahre), Marken-Bibliothek (über 227.000 Marken, Signaturen, Muster), Fachbuch-Bibliothek (über 15.000 Bücher) | App US **2,1 Sterne / 104 Bewertungen**; 26,99 $/Monat, 249,99 $/Jahr; AT-Store 28,99 €/Monat | App-Store-Auszug US, YouTube-Kanal WorthPoint |
| **AntiqSnap: Antique ID & Value** (Next Vision Ltd., id6752929120, DE „AntiqSnap: Antik-Erkenner“) | Foto → Bestimmung, Wertspanne, Seltenheit, Geschichte, ähnliche Stücke; KI-Helfer (Chat); Sammlung mit Gesamtwert; Lernartikel | US **4,7 / ca. 32.000**, DE **4,4 / 403** (einzige DE-App der Rangliste); 3,99–39,99 $, 7 Tage gratis, dann Jahr | App-Store-Auszug, justuseapp.com, Rangliste ohne Kapital |
| Curio – Antique Identifier (Dionysus Labs, id6520380757) | Foto → Zeit, Herkunft, Wert; Geschichte; „Visual Matches“; Angaben ergänzen; mehrere Sammlungen mit PDF | US 4,8 / ca. 11.000–17.000 (je nach Abruf) | App-Store-Auszug, chrome-stats (8/2026), appgoblin |
| Google Lens | Bildersuche gratis, kein Wert, keine Einordnung | – | Videos |

**Entscheidung (Chat, 14.12.2026):** Die Steuerung nannte WorthPoint als vorläufigen Branchenführer (US-Führer der Rangliste nach Umsatz).
Für den **Nachbau der Bedienung** taugt WorthPoint nicht: Es ist ein Nachschlagewerk ohne Foto-Bestimmung, die App ist schwach bewertet (2,1)
und sehr teuer. **Leitbild für Menü und Abläufe ist AntiqSnap** (meistbewertete Foto-App der Nische, in DE die einzige gelistete,
gleiche Aufgabe wie Fundwert). Curio dient als zweiter Abgleich (Ergebnis-Aufbau, Angaben ergänzen, Sammlungen).
Von WorthPoint übernehmen wir nur den Gedanken „Marke nachschlagen“ (bei uns: kurzer Weg „Marke zeigen“, schon gebaut).
Das Feld `leitbild` auf der Projektseite wird auf „AntiqSnap (Abgleich Curio; WorthPoint nur Marken-Suche)“ gesetzt.

`leitbild_info` (AntiqSnap): Anmeldung mit Apple-ID: unklar (Konto löschen in den Einstellungen belegt → es gibt ein Konto);
iCloud-Abgleich: nicht belegt; Webversion: keine gefunden; weitere Geräte: iPhone, iPad, Android. Curio hat seit Fassung 1.8 ein Konto mit
Sicherung über Geräte. WorthPoint hat eine Webversion (worthpoint.com). → Folge im Soll: 2. Schritt Sicherung über die eigene iCloud des
Nutzers und Anmeldung mit Apple-ID (Daten beim Nutzer, nicht bei uns); Webversion nicht nötig, weil das Leitbild keine hat.

## 2. Was das Leitbild macht (AntiqSnap, Abgleich Curio)

### Einstieg (sicher, Bildschirm-Sammlung)
Willkommen mit Hinweis auf Nutzungsbedingungen → Tracking-Frage → 3 Einführungsseiten (Bilderkennung, Wert vom Fachmann, Raster von
Karten) → „Dein Plan wird erstellt“ mit Haken-Liste → **Foto-Tipps** mit Gut/Schlecht-Beispielen (richtig, zu nah, zu weit, unscharf) →
Bezahlseite (7 Tage gratis, dann Jahr) → Mitteilungs-Frage → Willkommen nach dem Kauf. Bezahlseite kommt **vor** der ersten Auswertung.

### Menüleiste (teils sicher)
Untere Leiste mit **schwebendem runden Kamera-Knopf in der Mitte** (sicher). Reiter (Namen vermutet, Videos klären es):
**Start · Helfer (Chat) · [Kamera] · Sammlung · Einstellungen**. Curio hat keine Leiste: Startseite mit großer Karte „Bestimmen“,
darunter Sammlungen, Einstellungen über ein Symbol.

### Startseite (sicher)
1. Große Karte „Bestimmen“ mit Kamera-Knopf.
2. Werkzeugkasten: kleine Kacheln für Zusatzwerkzeuge (u. a. **Zustand prüfen**).
3. „Antiquitäten-Grundwissen“: Lernartikel und Anfänger-Leitfäden als Karten.

### Kernablauf „Stück bestimmen“ (sicher; Tipps gezählt aus der Bildschirmfolge)
1. Kamera-Knopf (1 Tipp) → Kamera mit Hinweis „Stück in den Rahmen“, Zoom-Regler, Galerie.
2. Auslöser (1 Tipp) → Auswertung mit Foto und Schritt-Liste (Erkennen, Einordnen, Preise suchen).
3. Ergebnis (von oben nach unten): Foto, Name, **Wertspanne**, Einstufung/Zustand, Knöpfe „Zur Sammlung“ und „Sammlung ansehen“,
   **ähnliche Stücke** (Karussell mit Quelle), **Seltenheit** als Regler, Geschichte, Wert-Einblicke, Rückmelde-Fenster.
4. „Zur Sammlung“ (1 Tipp).
→ **3 Tipps** vom Start bis gespeichert. Curio: gleich, dazu unten Leiste „Neu · Teilen · Angaben ergänzen“.

### Helfer (Chat, sicher)
Vorschlagsfragen, Textzeile, Kamera-Knopf; beantwortet Echtheit, Pflege, Verkauf. Unterpunkt „Zustand prüfen“: Prüfanleitung
Schritt für Schritt mit Foto-Hochladen.

### Sammlung (sicher)
Oben **Gesamtwert** und Kennzahlen (Zahl der Stücke), Filter nach Art (Schmuck, Spielzeug, Porzellan …) und Preisbereich, Sortieren
(Preis, Datum), Suche, Mehrfachwahl mit Löschen und Exportieren (bei AntiqSnap per E-Mail), „Verlauf“ aller bisherigen Auswertungen.
Curio: mehrere benannte Sammlungen, Stück verschieben, Sammlung als PDF.

### Einstellungen (sicher)
Mitgliedschaft mit Kündigungshilfe, **Währung**, **Sprache**, App-Symbol wählen, Konto löschen, Info, App teilen.

### Bezahlseite und Preise
AntiqSnap: gratis laden, Premium 3,99 $ (Woche) und 39,99 $ (Jahr), 7 Tage gratis, Bezahlseite nach der Einführung und vor dem ersten
Ergebnis. Curio: Jahr 39,99 $, wenige Gratis-Auswertungen mit Zähler in der Kamera. WorthPoint: 26,99 $/Monat, 249,99 $/Jahr.

### Was Nutzer loben und bemängeln (Bewertungs-Auszüge 2025–2026)
- Lob: schnelle Antwort, Geschichte zum Stück, „hat alle meine Fragen beantwortet“, einfache Bedienung.
- Kritik (häufigste zuerst): **Werte zu hoch** („grobe Überschätzung“, Kündigung), **Preise vor der Einführung unklar**, Wochenabo,
  Silber und Marken falsch bis man Angaben ergänzt, Export kommt erst nach Minuten per E-Mail. WorthPoint: Abstürze, Suche setzt sich zurück.

## 3. Funktionsliste (Leitbild → Fundwert heute → Soll)

| Nr | Funktion beim Leitbild | Fundwert heute (Sammelzweig) | Soll |
| --- | --- | --- | --- |
| F1 | Schwebender Kamera-Knopf in der Mitte der Leiste | Knopf je Seite im Inhalt, Leiste ohne Mitte | übernehmen (Mitte, verdeckt keinen Inhalt) |
| F2 | Reiter Start · Helfer · Kamera · Sammlung · Einstellungen | Entdecken · Sammlung · Flohmarkt · Profil | Start · Fragen · [Kamera] · Sammlung · Profil; Flohmarkt wird Werkzeug-Kachel auf Start |
| F3 | Foto-Tipps mit Gut/Schlecht-Beispielen vor der ersten Aufnahme | Tipps im Kern-Ablauf | übernehmen als Einstiegsseite |
| F4 | Startseite: große Karte „Bestimmen“, Werkzeugkasten, Lernartikel | Start mit Kacheln (Flohmarkt, Möbel, Marke) | Karte + Werkzeugkasten (Flohmarkt-Preis, Möbel, Marke zeigen, Zustand prüfen) + Leitfäden |
| F5 | Ergebnis: Name, Wertspanne, Seltenheit, Geschichte, ähnliche Stücke | Spanne, Datierung, Merkmale, zwei Märkte, verkaufte Stücke (eBay-Link) | Reihenfolge des Leitbilds; Seltenheit als Stufe; ähnliche Stücke = Link „verkaufte ansehen“ (keine fremden Bilder) |
| F6 | Angaben ergänzen / neu einschätzen | vorhanden („Ich weiß mehr“) | bleibt |
| F7 | Helfer-Chat zum Stück | „Frage zum Stück“ (eine Frage je Stück) | eigener Reiter „Fragen“: Liste aller Fragen, neue Frage mit Stückwahl oder Foto |
| F8 | Zustand prüfen mit Anleitung | Merkmal-Checkliste je Stück | Werkzeug „Zustand prüfen“ öffnet die Checkliste |
| F9 | Sammlung: Gesamtwert, Filter, Sortieren, Suche, Export | Vitrine mit Gesamtspanne, Regale, Suche, PDF/CSV | bleibt; Filter/Sortieren sichtbar oben |
| F10 | Verlauf aller Auswertungen | Flohmarkt-Verlauf | Verlauf in der Sammlung |
| F11 | Einstellungen: Währung, Sprache, Kündigungshilfe | Profil (Kern) | **Sprache (8 Sprachen)**, Abo verwalten |
| F12 | Lernartikel / Leitfäden | Merkmal-Fibel (Möbel) | Leitfäden offline (Marken, Silber, Porzellan, Möbel, Nachbauten, Fotos) |
| F13 | Bezahlseite vor dem ersten Ergebnis | 3 gratis, dann Bezahlseite | **nicht übernehmen** (Kritikpunkt; unsere ehrliche Bezahlseite bleibt) |
| F14 | Wochenabo | kein Wochenabo | **nicht übernehmen** (Messlatte Nr. 23) |
| F15 | Konto über Geräte | Sicherung als Datei | 2. Schritt: iCloud des Nutzers |

**Unser Vorsprung bleibt** (Apple 4.3, eigener Nutzen): nur Spannen mit Sicherheit in Worten, Original-oder-Nachbau-Hinweis,
Flohmarkt-Urteil zum Standpreis, Bereich Möbel mit Herrichten-Rechnung, Mappe für den Gutachter, alles nur auf dem iPhone.

## 4. Quellen (Abruf 14.12.2026)

- https://apps.apple.com/us/app/-/id1472512649 (WorthPoint) · https://www.youtube.com/@WorthPoint
- https://apps.apple.com/us/app/-/id6752929120 (AntiqSnap) · https://justuseapp.com/en/app/6752929120/antiqsnap-antik-erkenner/reviews
- https://screensdesign.com/discover/apps/antiqsnap-antique-id-value/
- https://apps.apple.com/us/app/6520380757 (Curio) · https://chrome-stats.com/d/id6520380757 · https://appgoblin.info/apps/6520380757
- https://screensdesign.com/discover/apps/curio-antique-identifier/
- Konkurrenz-Erfassung 4.12.2026 (cznay1) und `docs/branche/funktionen/Fundwert.md`

## 5. Abgleich mit den Video-Auswertungen (16.12.2026, Konto 1)

Grundlage: `docs/leitbild/videos/Fundwert/` (cznay1): 31 Einzel-Auswertungen + `ZUSAMMENFASSUNG.md` (maschinell, Gemini; Stichproben gegen die
Einzeldateien geprüft). Was sich gegenüber Abschnitt 2 ändert oder bestätigt:

- **Bestätigt (AntiqSnap, Video 2):** Kernablauf 2 Tipps (Foto, „Zur Sammlung“); Auswertung mit 4 sichtbaren Schritten (ca. 15–20 s);
  Ergebnis mit Wertspanne in Euro, Zustandsnote, „Ähnliche Antiquitäten“ mit Quelle (eBay/Etsy) und Link; Helfer-Chat mit Vorschlagsfragen und
  Eingabezeile mit Kamera.
- **Neu (AntiqSnap):** Rückfrage im Ergebnis „Ist der Referenzpreis plausibel? Ja/Nein“. Für uns brauchbar als rein lokale Rückmeldung
  (nichts verlässt das iPhone), um falsche Spannen sichtbar zu machen.
- **Nicht belegt:** Die Menüleiste mit schwebendem Kamera-Knopf ist in keinem Video zu sehen (nur in der Bildschirm-Sammlung, Abschnitt 2).
  Curio (neuere Fassung, Video 4) hat gar keine Leiste: Startseite mit Kamera-Modul und Sammlungen, Zahnrad oben rechts. Unser Menü bleibt, weil es
  die Bedienung trägt (Messlatte: Hauptaufgabe in wenigen Tipps), nicht weil das Leitbild es so hat.
- **Bezahlseite (Curio, Videos 3/4):** direkt nach der Einführung vor dem ersten Scan, 3 Gratis-Scans, Jahr 39,99 $ oder Woche 4,99 $, kein Probezeitraum.
  WorthPoint (Web): 29,99 $/Monat oder 305,90 $/Jahr, 7 Tage Test mit höchstens 7 Abfragen. Unsere Entscheidung bleibt: keine Bezahlseite vor dem
  ersten Ergebnis, kein Wochenabo.
- **Genauigkeit (Testerurteile):** Stil und Herkunft meist richtig; bei seltenen, wertvollen Stücken setzen die Apps Standardpreise an (z. B. unter
  140 $ für ein Stück, das vergleichbar über 1.000 $ erzielt). Für uns bestätigt: bei hoher Seltenheit oder geringer Sicherheit Hinweis auf Fachleute
  („Ein Gutachter lohnt sich“, schon gebaut) und nie eine scheinbar genaue Zahl.
- **Einstellungen:** Sprache/Währung in keinem Video bei den Foto-Apps zu sehen; unsere Sprachauswahl (8 Sprachen) ist damit ein Vorsprung.

## 6. Stand der Bedienung (25.12.2026)

Der schwebende Kamera-Knopf (F1) und die Werkzeug-Kacheln (F4) sind wieder entfallen: Fotografieren und „Preis prüfen“ stehen als Knöpfe auf dem
Start, Möbel und Marke wählt man in der Kamera. Eigenes Zeichen ist das Preisbrett (`APP.md`, „Markenzeichen“); es kommt bei keinem der
drei Vorbilder vor. Alle übernommenen Funktionen aus Abschnitt 3 sind weiter da.
