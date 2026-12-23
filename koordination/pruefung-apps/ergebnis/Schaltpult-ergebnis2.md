# Schaltpult (Zapuno) – Ergebnis Lauf 2
Zweig `claude/fernbedienung-leitbild`, Commit 2ff73e9d13b29730544175ed8d655d50a311ece9 · Bau und Tests: Lauf 51041286585 **grün** (49 Tests) · Bilder: Lauf 51041543380 (alle Bilder) auf `claude/pruef-schaltpult` (Vorrunde 50995238246) · Kern unverändert

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| N1 stumme Tasten | umgesetzt | TV/TVSocket.swift: Verbindung steht nach 2,5 s oder Fehler; nach 10 s Ruhe Anklopfen mit 1,5 s Frist. TV/Store.swift `press`: nach einem Fehlschlag werden wartende Tasten verworfen; ab 0,7 s steht „Verbinden …“ im Umriss. Tests `StummerFernseherTests` gegen einen Nachbau, der nie antwortet (je Taste unter 4 s, fünf Tasten unter 5 s), dazu tote Leitung | echte Dauer am Gerät messen; ob jeder Fernseher das Anklopfen beantwortet, ist nur am Gerät prüfbar (wenn nicht: eine Neuverbindung, kein Fehler) |
| N2 neue Adresse | umgesetzt | Discovery.swift `FoundTV.match`, Store.swift `move`, `step`, `findAgain`. Gleiche Kennung: still übernommen; unklar: Rückfrage „Ist das …?“ statt Bezahlseite; antwortet der alte noch: echter zweiter. Das Pult sucht von selbst nach, wenn der Fernseher nicht antwortet. Tests `NeueAdresseTests` | Kennungen (LG, Samsung, Roku) stammen aus der Schnittstellen-Beschreibung, am Gerät bestätigen; Sony, Philips, Google TV verraten keine, dort Name/Modell oder Rückfrage |
| N3 „Gesendet“ ohne Feld | umgesetzt | AndroidTV.swift `ATVState`, `type`; `err.field`, `kb.sent` = „Gesendet.“ in 8 Sprachen. Tests `GoogleTVTextTests` (ohne Feld: nein, nichts gesendet; mit Feld: Text kommt an) | am Gerät: meldet jeder Google TV das Feld |
| D1 Bild des Fernsehers | umgesetzt | Views/TVFrame.swift; Bilder 4-pult, 14-pult-dunkel, 18-pult-aus. Zeigt nur Bestätigtes (LG, Roku, Sony, Philips, Beispiel), sonst das Modell; Lichtpunkt 0,2 s, bei „Bewegung reduzieren“ aus; Tasten reichen bis an die Leiste | Sender („ARD“) meldet kein Fernseher zurück, deshalb steht er nie da; der Lichtpunkt ist im Standbild nicht zu sehen |
| D2 Bezahlseite | umgesetzt | Views/FullView.swift; Bilder 13, 16, 27, 32. Zwei echte Zusatzleistungen (nicht drei: mehr gibt es nicht), überall „Zapuno Voll“ | Bei erschöpften Gratis-Prüfungen und aus dem Profil öffnet der Kern seine eigene Seite (Bild 23): Texte angepasst, Aufbau dort Sache des Kerns |
| D3 Apps | umgesetzt | Views/AppsView.swift; Bild 6-apps; Reihenfolge wird gemerkt; Test | – |
| D4 Geräte | umgesetzt | Views/DevicesView.swift; Bilder 3, 7, 19–22 | – |
| D5 Sie, ein Grundton, Schild | umgesetzt | Kern-Texte in „Sie“ (Recipe `coreTexts`), Grund überall #F2F2F7 (Ton des Kerns, der ist fest), eigene Zustimmungsseite, Schild mit umrandeter Modellnummer (Texterkennung auf dem iPhone); Bilder 10, 11 | Kern-Texte in Spanisch, Italienisch, Niederländisch, Polnisch duzen teils noch |
| D6 gleiche Anordnung | umgesetzt | Bilder 4 und 14 deckungsgleich; Quelle/123/Tastatur unten, 52 pt | – |

Zusätzlich: Menüleiste, Knöpfe und Bezahlseite bei größter Schrift ohne Abschneiden (Bilder 25–28); Beispielfoto ist ein gezeichnetes Schild mit Muster-Nummer. Neue Bilder 17–33.
Offen beim Inhaber: P8 Test mit echten Fernsehern (Samsung, LG, Google TV, Sony, Roku).
