# Fundwert: Design-Abnahme nach dem Premium-Leitfaden (4.12.2026)

Grundlage: `/mnt/project-files/design/PREMIUM_LEITFADEN.md` (30 Ja/Nein-Fragen). Die Fragen sind für einen Kalorienzähler
geschrieben; „Eintrag“ heißt hier „Stück“, „Teller“ heißt „Foto des Stücks“. Belegt ist nur, was der Code oder die
Bildschirmfotos aus der CI zeigen. Ein echtes iPhone und ein fremder Tester fehlen; was nur dort prüfbar ist, steht als
„nicht geprüft“ da und zählt nicht als Ja.

Ergebnis: **17 Ja, 4 teilweise, 2 entfällt, 7 nicht geprüft (Gerät oder fremder Tester nötig). Kein bekanntes Nein.**

## Ablauf

| Nr. | Frage (kurz) | Antwort | Beleg |
| --- | --- | --- | --- |
| 1 | Start beantwortet die Frage ohne Scrollen | Ja | Start: Einleitung, „Stück einschätzen“, Vitrine mit Gesamtwert, nächste Prüfung (`DiscoverView`, Bildschirmfoto `1-start`) |
| 2 | Kernhandlung einen Tipp entfernt, einzige farbige Taste | Ja | Start: eine Akzent-Taste oben; Sammlung: Kamera oben rechts; schwebender Knopf auf allen vier Tabs aus (`hidesScanButtonOn`) |
| 3 | Foto bis gespeichert höchstens drei Handlungen | Ja | Auslösen, Auswerten, „In die Sammlung“ |
| 4 | Vor dem Speichern den Wert nennen | Ja | Ergebnis zeigt Spanne oder „Noch nicht bestimmt“ vor dem Speichern |
| 5 | Nach dem Speichern genau dieses Stück, mit Rückgängig | Teilweise | Stück öffnet sich in der Sammlung; „Rückgängig“ als eigene Taste fehlt, Löschen im Stück-Menü |
| 6 | Doppeltipp erzeugt genau ein Stück | Nicht geprüft | Gerätetest nötig |
| 7 | Korrektur und Löschen wirken überall gleich | Ja | Eigener Wert und Löschen wirken über `Valuation` auf Summe, Liste, Regal, PDF, Tabelle (Tests `testCSVAndValueLineKeepUncertainty`) |
| 8 | Entwurf bleibt bei Netzfehler und Abbruch | Teilweise | Fotos bleiben im Kern-Ablauf bis zum erneuten Versuch; nach App-Ende nicht |
| 9 | Ohne Kamera ein anderer Weg | Ja | Galerie im Kern-Ablauf, Sammlung und Leitfäden ohne Kamera nutzbar |
| 10 | Früheres übernehmen und anpassen | Entfällt | Kein Wiederholen bei Einzelstücken; „Neu einschätzen“ mit eigenen Angaben deckt das Anpassen ab |
| 11 | Jede „noch nicht“-Stelle nennt Grund und nächsten Schritt | Ja | „Noch nicht bestimmt“ nennt das fehlende Foto; offene Prüfungen mit nächstem Schritt auf dem Start |
| 12 | Lücken bleiben Lücken | Ja | Unklare Stücke werden in der Summe getrennt gezählt, nicht als 0 € |
| 13 | Nichts Vorgeschlagenes zählt ohne Bestätigung | Ja | Ein Wert zählt erst als „nachgesehen“, wenn der Nutzer ihn einträgt; Merkmale erst nach Abhaken |

## Form

| Nr. | Frage (kurz) | Antwort | Beleg |
| --- | --- | --- | --- |
| 14 | Höchstens eine Akzent-Taste, kein Verlauf, kein Leuchten | Ja | Verläufe im Möbel-Bereich am 4.12. entfernt; Vitrine neutral mit feinem Messing-Rahmen |
| 15 | Texte in vier Rollen, Einheit an jeder Zahl | Teilweise | Beträge immer mit Währung; Schriftrollen über `theme.font`, Vitrinen-Zahl zusätzlich in Serifenschrift |
| 16 | Gemeinsame Kante, Abstände 16/8/12/24 | Teilweise | Seitenrand 20 statt 16 (eigene Aufbau-Variante); innen 8/12/16/24 |
| 17 | Höchstens drei Eckenradien, keine Schatten auf Listen | Ja | `theme.cornerRadius`, Vorschaubilder, Chips; Listen ohne Schatten |
| 18 | Zustände im Graustufenbild unterscheidbar | Ja | Urteil mit Symbol und Wort, nicht nur Farbe (`VerdictBanner`) |
| 19 | Dasselbe Stück am gleichen Bildausschnitt | Ja | Ein Foto je Stück in Ergebnis, Liste, Vitrine und PDF (`FindThumb`) |
| 20 | Diagramme mit Messgröße und Zeitraum | Entfällt | Keine Diagramme; Zeitstrahl nur als Liste |

## Bewegung und Zustände

| Nr. | Frage (kurz) | Antwort | Beleg |
| --- | --- | --- | --- |
| 21 | Druckreaktion höchstens 0,1 s am ältesten iPhone | Nicht geprüft | Gerät nötig |
| 22 | Foto bleibt bei langer Auswertung stehen | Ja | Analyse-Moment des Kerns zeigt das Foto fest |
| 23 | Genau ein Signatur-Moment, auch im Fehlerfall | Nicht geprüft | Etikett-Moment des Ergebnisses vorhanden; Fehlerfall am Gerät prüfen |
| 24 | „Bewegung reduzieren“ entfernt räumliche Übergänge | Nicht geprüft | Kern-Übergänge; Gerät nötig |
| 25 | Leer, Laden, Fehler, ohne Netz je Kernansicht | Ja | Leere Sammlung, leeres Regal und leere Suche gestaltet; Leitfäden ohne Netz; Fehler im Kern-Ablauf |
| 26 | Größte Schrift und VoiceOver | Nicht geprüft | Texte ohne feste Höhen, `fixedSize` für Umbrüche; Prüfung am Gerät nötig |
| 27 | Kontrast 4,5:1, Tippflächen 44 × 44 | Nicht geprüft | Tippflächen mit `minHeight: 44`; Kontrast der Ochsenblut-Farbe dunkel am Gerät messen |

## Erster Start, Bezahlseite, Store

| Nr. | Frage (kurz) | Antwort | Beleg |
| --- | --- | --- | --- |
| 28 | Ergebnis ohne vollständigen Plan, Kamera-Frage erst beim Auslöser | Ja | Fragebogen kurz, keine Bezahlseite vor dem ersten Ergebnis, Kamera-Erlaubnis im Kern erst beim Öffnen |
| 29 | Bezahlseite deckungsgleich mit dem Systemdialog | Ja (Code), Gerät offen | Preise, Zeitraum, Testtage und Abbuchungstag kommen zur Laufzeit von Apple (Kern `PaywallView`) |
| 30 | Erste drei Store-Bilder zeigen den echten Kernablauf | Nicht geprüft | Reihenfolge in `Apps/Fundwert/STORE.md` festgelegt; Bilder erst nach grünem Bau aussuchen |

## Was diese Runde geändert hat

- Keine Großbuchstaben als Schmuck in Überschriften (`CatalogHeading`), keine Verläufe, flache Platzhalter-Bilder.
- Start: genau eine Akzent-Taste, Vitrine neutral, Leitfäden als ruhige Zeile.
- Kopfleisten fest statt durchscheinend (`solidHeader`), damit Inhalte unter dem Titel nicht verschwimmen.
- Schwebender Aufnahme-Knopf auf allen Tabs aus, Aufnahme sitzt im Inhalt.

## Für den fremden Tester (Leitfaden, Abschnitt Prüfung)

Aufgabe auf frischer Installation: „Fotografiere diese Vase, leg sie ins Regal ‚Wohnzimmer‘ und schick den Bericht als PDF an
dich selbst.“ Messen: Zahl der Tipps, Stellen mit Zögern, ob die Spanne als „grob“ verstanden wurde.
