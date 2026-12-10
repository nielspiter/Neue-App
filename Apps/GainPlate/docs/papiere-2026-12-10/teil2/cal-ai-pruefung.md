# GainPlate gegen Cal AI: Prüfung je Bildschirm (empfohlene Vorschau-Fassung)

Stand: `origin/claude/gp-0341-zunehmen` (788851d82). Nur gelesen, nichts geändert.
Geprüfte Fassung: Aussehen „Hafer und Tanne“ (`stage2Oat`) bzw. „Tiefgrün“ (`stage2Deep`), Heute Platz 1 mit Sollbereich-Karte,
Mahlzeiten Platz 1, Fortschritt Gewichtsstrecke/Messstreifen, Profil Platz 1, GP-0338 (weniger Ringe), GP-0339 (eigener
Ergebnis-Kopf), GP-0340 (Eintragen-Blatt).
Vergleich nur mit allgemein bekanntem Cal-AI-Bild (weiß/schwarz, große Kalorienzahl im Ring, drei Nährwert-Karten mit kleinen
Ringen, schwarze Kapsel-Knöpfe, Gesundheitswert, schwebendes Plus, Einstieg mit vielen Ein-Frage-Seiten und Diagrammen).
„(unsicher)“ = mein Bild von Cal AI ist an dieser Stelle nicht sicher.

## Querschnitt (gilt für fast alle Bildschirme)

- **Nährwert-Farben** Eiweiß rot / Kohlenhydrate ocker / Fett blau bleiben auch in beiden neuen Aussehen unverändert
  (`Sources/Design/SurfaceStyle.swift:252-254` und `:220-222` übernehmen `stage1`). Diese Dreiergruppe ist ein Cal-AI-Merkmal
  (unsicher in den genauen Tönen, sicher in der Rot/Orange/Blau-Logik). Stärkster verbliebener Wiedererkennungswert über alle Seiten.
- Gerundete Zahlenschrift (`numberDesign: .rounded`) wie im Vorbild; neutral, aber verstärkt den Eindruck.
- Eigen: Hafer-Grund, Karten mit Linie statt Schatten, tannengrüner Hauptknopf mit Ecken 16 statt schwarzer Kapsel.
- Unstimmigkeit: Der Foto-Knopf der Menüleiste nimmt weiter das Orange aus `Recipe.theme` (`Sources/Recipe.swift:14`),
  nicht das Tannengrün des Aussehens. Kein Cal-AI-Problem, aber sichtbar uneinheitlich.

## Tabellen je Bildschirm

### Heute (Platz 1, Sollbereich)
| Ähnlichkeit | Merkmale wie Cal AI | Eigenes |
|---|---|---|
| **mittel** | Kopf: Wortmarke links, Serien-Zähler (Platz 1: neben der Datumszeile); Wochenleiste mit sieben Tageskreisen, gewählter Tag gefüllt (`Views/NewTodayView.swift:629-680`, auch mit „weniger Ringe“ bleibt der Kreis um die Zahl); Einträge mit Foto-Vorschaubild links, Name, Farbpunkte für Nährwerte, kcal rechts (`:1171-1213`); drei Nährwerte rot/ocker/blau | Kein großer Kalorienring mehr: Sollbereich-Leiste mit Band, Bedarfsstrich und Wort-Lage („im Bereich“, „noch x“) (`Views/Z2RangeViews.swift:9-170`); Nährwerte als Balken „nur zur Orientierung“; Serie mit Blatt statt Flamme; Gruppen nach Tageszeit; Ideen-Karte |

### Tagesblatt (Tagesübersicht)
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering** | Balken je Wert in Nährwert-Farben | Mit Sollbereich keine „x von 10“-Tageswertung (`Views/NewDaySheet.swift:75-76`); Lage zum Bereich, ruhiger Satz „Keine Bewertung“, Erklärseite |
| (ohne Sollbereich: **mittel**) | „Tageswertung x von 10“ mit 10-Stufen-Balken (`Views/NewDayScoreViews.swift:16-28`) ähnelt dem Gesundheitswert | – |

### Kalender
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering** | Wochenleiste als Einstieg (siehe Heute) | Klappt an Ort und Stelle zu Monat/Jahr auf (`Views/Z2CalendarSheet.swift:51`), Punkte nur „eingetragen“, Monat in acht Stufen auf Fortschritt; so bei Cal AI nicht bekannt (unsicher) |

### Mahlzeiten-Reiter (Platz 1)
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering bis mittel** | Hauptknopf oben voll breit; Suchfeld; Listen „Gemerkt“/„Zuletzt“ (Grundmuster vieler Zähler-Apps) | „Heute noch x kcal frei“, „Passt noch in deinen Tag“, Balken je Mahlzeit (Anteil am Rest), ein Tipp trägt wieder ein, Gruppen nach Tageszeit (`Views/Z2MealsTabView.swift:41-150`) |

### Suche + Lebensmittel-Detail
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **mittel bis hoch** | Segment-Reiter „Alle / Mahlzeiten / Lebensmittel / Gemerkt“ (`Views/NewSearchSheet.swift:123-126`) entspricht der Reiter-Aufteilung der Cal-AI-Datenbank (unsicher in der Reihenfolge); Auswahl-Chips mit dunkler Füllung (`:344`); Detail mit wischbarer zweiter Karte „Ballaststoffe / Zucker / Natrium“ und Seitenpunkten (`Views/Z2FoodDetailHeader.swift:30-50`), genau die Dreiergruppe der zweiten Cal-AI-Startseite (unsicher) | Ergebnis-Kopf GP-0339: Zahl links, ein geteilter Nährwert-Balken; Grundlebensmittel-Liste (deutsch), eigene Lebensmittel/Gerichte, Herkunft und Quelle je Wert, „weniger Ringe“ macht aus den drei Ringen Balken mit Richtwert |

### Strichcode
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering bis mittel** | Große Zahl + Nährwerte, Hauptknopf „Eintragen“ | Kamera in einer Karte statt Vollbild, geteilter Balken (GP-0339), unbekannter Code → Etikett lesen/von Hand, Produkt berichtigen, klarer Offline-Hinweis (`Views/NewBarcodeFlowView.swift`) |

### Foto: Kamera
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **mittel bis hoch** | Vollbild-Kamera mit Eckrahmen, runder Auslöser, Reihe der Wege „Strichcode / Suchen / Gemerkte“ als helle Knöpfe unter dem Auslöser (Kern `Capture/CaptureView.swift:426-470`, befüllt von `Sources/Z2MiddleCamera.swift:39`); entspricht der Modus-Reihe unter dem Cal-AI-Auslöser | Bis zu vier Fotos, Tiefensensor, Datenschutz-Satz direkt unter dem Auslöser, Mitte öffnet ohne Test/Premium das Blatt statt einer Kaufseite |

### Foto: Ergebnis (mit GP-0339)
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **mittel** | **Gesundheitswert „x von 10“** bleibt, nur als Satzzeile (`Views/MealResultView.swift:272-281`, Text `gp339.score.line`); Begriff und 10er-Skala sind Cal-AI-Kennzeichen; Abschluss mit zwei Knöpfen unten | Zahl mit „ca.“ und Spanne als Band (GP-0339), kleines Foto, Fettfrage „Öl, Butter, Soße?“, Menge in ½-Schritten, Grund der Unsicherheit, Quelle und Zeitpunkt, Zunehm-Tipp/„Teller aufwerten“, Rückmeldung, Beleg statt Formular nach dem Eintragen |

### Eintragen-Blatt (GP-0340)
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering** | – (die alten 2×2-Kacheln waren das Cal-AI-Muster; in der Vorschau weg) | Foto als großer Hauptknopf, Zeilen mit Erklärsatz und Pfeil, „Zuletzt“ als Liste (`Sources/Z2PlusSheet.swift:90-160`), Tätigkeitswörter („Foto machen“, „Gemerkte wählen“) |

### Fortschritt (Gewichtsstrecke / Messstreifen)
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering bis mittel** | Gewichtskarte mit Kurve und „Gewicht eintragen“, Wochen-Kalorienbalken, BMI (ohne Messstreifen als Farbskala-Karte, sehr nahe am Cal-AI-BMI-Kasten) | Sollbereich oben mit „Tage im Bereich“, Strecke Start → Jetzt → Ziel, fünf gleich gebaute Messstreifen (`Views/Z2MeasureStripsCard.swift`), Soll-Ist-Verlauf mit schraffiertem Abstand, Monat in acht Stufen, Training hier statt im Plus |

### Profil (Platz 1) + Unterseiten
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **mittel** | Gruppierte Zeilen-Karten mit Symbol und Pfeil, große Überschrift (Grundmuster, auch bei Cal AI) | Kopfkarte mit Ziel in Worten, Plan-Karte, „ehrliche Datenkarte“ (was das Gerät verlässt), Schutz-Gruppe, Hilfe-Zentrum, Arzt-Bericht, Sicherung; Gruppentitel Ich / Ziele / Daten / Hilfe |

### Menüleiste
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering** | Foto als Hauptweg | Kein schwebendes Plus rechts: ruhige Leiste mit vier Reitern und Foto-Taste (abgerundetes Rechteck) in der Mitte (Kern `Shell/TabShell.swift:150-176`, `shell: .quiet`); Reiter „Mahlzeiten“ gibt es bei Cal AI nicht |

### Fragebogen / Einstieg / fertiger Plan
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **hoch** | Viele Ein-Frage-Seiten mit Fortschrittsbalken; ausdrücklich „Seiten wie beim ersten Start von Cal AI“ (`Sources/NewQuestionnaire.swift:21`): „Hast du schon andere Kalorien-Apps benutzt?“, „Was hat dich bisher abgehalten?“ (`:273-274`), „Wie bist du auf GainPlate gekommen?“ (`:270`), Vorname-Seite, Mut-Seite; Tempo-Seite mit großer Zahl, Schieber und „Ziel erreicht in …“ (`Views/Z2StartViews.swift:116`); Plan-Aufbau mit mitlaufendem Prozent-Ring und Haken-Liste (`Views/PlanRevealView.swift:56-72`), danach Plan mit direkt änderbaren Werten | Ab 18, Essstörungs-Frage, Schutzfall blendet Seiten aus, Zustimmung zur KI-Auswertung mit genauer Liste, Orange/Kern-Gestaltung statt Schwarz, GP-0341 ein einziges „Zunehmen“ |

### Bezahlseite
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **mittel** | Inhalt wie Cal-AI-Testseite: Testdauer, Abbuchungstag, Erinnerung vor Testende, Jahr/Monat | Ruhige Faktenliste statt Zeitleiste (`paywall: .calm`, Kern `Paywall/PaywallView.swift:247-290`), „was gratis bleibt“, 14 Tage, Gutschein, kein Druck/Rabattrad |

### Leer- und Fehlerzustände
| Ähnlichkeit | Merkmale | Eigenes |
|---|---|---|
| **gering** | Leer auf Heute: Satz + „Mahlzeit eintragen“ (allgemeines Muster) | Gemeinsame Karte mit Symbol (`Sources/Z2EmptyStates.swift`), Foto-Fehlerkarte mit „Nochmal“ und „Von Hand eintragen“, ruhiger Hinweis zu abgelaufenen Auswertungen, „Speichern fehlgeschlagen“-Karte, Plan-Verlauf wartet auf zwei Wiegungen |

## Rangfolge: größter Abstandsbedarf

1. **Fragebogen / Einstieg (hoch).** Einzige Stelle, an der der Code das Vorbild selbst nennt; Fragen und Ablauf sind fast Seite für
   Seite nachgebaut. **Vorschlag:** `Sources/NewQuestionnaire.swift:273-274` (`otherAppsPage()`, `hurdlesPage()`) durch die schon
   vorhandene Appetit-Frage ersetzen („Fällt es dir schwer, genug zu essen?“, Texte `q.appetite.*`, vom Plan schon gelesen in
   `Sources/Plan.swift:229`). Das ist die Kernfrage des Zunehmens, ändert den Plan wirklich und ersetzt zwei reine Marketing-Seiten.
2. **Foto-Ergebnis (mittel, aber Hauptbildschirm).** Der „Gesundheitswert x von 10“ ist auch als Satzzeile ein Cal-AI-Kennzeichen
   und passt nicht zum Zunehmen. **Vorschlag:** in `Sources/Views/MealResultView.swift:276-281` statt `Z2MealScoreLine` /
   `Z2MealScoreCard` eine Zeile „Energiedichte: ca. x kcal je 100 g“ mit einem Satz, was das fürs Zunehmen heißt (aus den schon
   bekannten Gramm und kcal der Posten; keine neue Rechnung beim Vermittler). Eigener Nutzen statt Kopie.
3. **Suche + Lebensmittel-Detail (mittel bis hoch).** Reiter-Aufteilung und die wischbare Karte „Ballaststoffe / Zucker / Natrium“
   mit Seitenpunkten erinnern am stärksten an Cal AI. **Vorschlag:** in `Sources/Views/Z2FoodDetailHeader.swift:30-50` das Wischen
   mit Punkten aufgeben und die weiteren Nährwerte als ausklappbare Zeile „Mehr Nährwerte“ unter den Kopf stellen (so wie die
   gestapelte Fassung bei großer Schrift es schon tut, `:31-35`).

Knapp dahinter: **Heute** (Wochenleiste mit Tageskreisen + rot/ocker/blau). Größter Einzelhebel quer über alle Seiten wäre eine
eigene Nährwert-Farbgruppe im Hafer-Aussehen (`Sources/Design/SurfaceStyle.swift:252-254`), nur mit Kontrastprüfung
(`Z2Gp0318LookTests`); als Wochenleiste ohne Kreise steht `.capsules` schon bereit (`Sources/Z2PreviewFlags.swift:74-76`).
