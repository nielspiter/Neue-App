# Entscheidungen Foto-/Video-Bearbeitung


## Entscheidungsweg (Format ENTSCHEIDUNGSWEG.md, neueste oben)
- 2026-12-18 10:30 Wien · Bezahlseite: eigener „Preiszettel“ oder Kern-Variante? · A Preiszettel (Platz 1 Entwurf, braucht Kern-Haken), B Kern `.calm`, C Kern `.comparison` (entwuerfe/bilder/A-5-*.jpg) · **B** – kommt dem Preiszettel am nächsten, geprüft, neue Apps ändern den Kern nicht · Annahme ja · Zweig claude/fotobearbeitung-leitbild (Recipe.swift)
- 2026-12-18 10:30 Wien · Preise · A 3,99 €/Monat + 24,99 €/Jahr + 49,99 € einmal, 5 gratis/Woche; B nur Jahr mit 7 Tagen gratis; C 3 gratis/Woche · **A** – unter CapCut, Dauerkauf für Gelegenheitsnutzer, Gratis ohne Wasserzeichen (Klage Nr. 1 bei CapCut) · Annahme ja (Geld → FUER_NIELS_AM_ENDE) · Recipe.swift
- 2026-12-18 10:30 Wien · App-Datenschutz-Angabe · A „Keine Daten erfasst“; B „Fotos, nicht verknüpft“ · **A** – nichts verlässt das Gerät (Code: Fotoauswahl, Sichern nur hinzufügen, SwiftData lokal) · Annahme nein (aus Code belegt) · docs/lichtprobe/privacy.html
- 2026-12-18 10:30 Wien · Serie: wie Problemfotos zeigen? · A „ansehen“ zuerst + gelbes Ausrufezeichen + Knopf „N ansehen“; B Reihenfolge wie gewählt mit Punkt (bisher); C Filter-Umschalter · **A** – Zweitprüfer + Astra Runde 1 („5 ansehen gelb und zuerst“) · Annahme nein · Commit c9ee978a
- 2026-12-18 10:30 Wien · Erster Start · A Befund-Karte + „Mit Beispielfoto ausprobieren“ (zählt nicht gegen Gratis); B nur Fotoauswahl; C Beispiel automatisch laden · **A** – Astra-Wunsch „Prüfauftrag mit Beispiel“, ohne ungefragt etwas zu zeigen; hilft auch der Apple-Prüfung · Annahme nein · Commit c9ee978a
- 2026-12-18 10:30 Wien · Videos (Aufgabe 6/36) · A Internet-Recherche als Ersatz; B bezahlte Video-Auswertung · **A** – Video-Bremse des Inhabers (14.12. 23:10) · Annahme nein · Apps/Lichtprobe/RECHERCHE.md

## Frühere Einträge
- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 19:00 Steuerung: Bearbeitung möglichst auf dem Gerät.
- 14.12.2026 17:15 Chat (Annahme): Branchenführer CapCut (US-Führer und DE Platz 1 laut Report; Nebenquelle Lightroom für Regler-Logik). Grund: Report 4.12. und App-Store-Daten.
- 14.12.2026 17:15 Chat (Annahme): Arbeitsname „Lichtprobe“, Ordner Apps/Lichtprobe, Zweig claude/fotobearbeitung-leitbild. Nische gegen Apple 4.3: Befund + Ein-Tipp-Reparatur + Probestreifen, kein Schnittprogramm.
- 14.12.2026 17:15 Chat (Annahme): Alles auf dem Gerät (Vision/Core Image), Version 1 ohne KI-Server; „Zweite Meinung“ per KI erst später und nur mit Zustimmung.
- 14.12.2026 17:15 Chat (Annahme): Preise gratis 5 Befunde/Woche ohne Wasserzeichen; Voll 3,99 €/Monat, 24,99 €/Jahr, 49,99 € einmal (unter CapCut). Hürde Geld eingetragen.
- 14.12.2026 17:15 Chat (Annahme): Grundstil „Farbmischkopf“ und je Bildschirm die Empfehlung werden gebaut (Vorab-Zusage 17:00/18:15), Astra-Entwürfe beantragt, Abstimmung folgt.
- 14.12.2026 ca. 23:00 Chat Teil 2 (Annahme): Version 1 nur Foto; kurzes Video (SOLL 1.5) folgt in Version 1.1, weil Bild-Befund der Kern ist und der Prüflauf schlank bleibt.
- 14.12.2026 ca. 23:00 Chat Teil 2 (Annahme): Schrift vorerst Systemschrift in Mono-Ausführung für Köpfe/Werte (statt Sometype Mono + Hanken Grotesk), bis die Schriftdateien mit OFL-Lizenz beiliegen; Stilwerte zentral in Farbmischkopf.swift.
- 14.12.2026 ca. 23:00 Chat Teil 2 (Annahme): Bezahlseite vorerst Kern-Bezahlseite in Ausführung „Vergleich Gratis/Voll“ (ehrlich, geprüft); eigener „Preiszettel“ (Platz 1) folgt nach dem ersten Prüflauf.
- 14.12.2026 ca. 23:00 Chat Teil 2 (Annahme): Sichern als Kopie in Fotos (nur Recht „hinzufügen“), Original bleibt; nicht-zerstörende Bearbeitung in Fotos später. Gratis-Grenze 5 Befunde je Kalenderwoche zählt die App selbst.
- 14.12.2026 ca. 23:00 Chat Teil 2: Name „Lichtprobe“ fällt nach SOLL.md 19:50 durch (deutsch). Name + Symbol bei Astra angefragt (frage-name-lichtprobe-1), Claude-Vorschläge in Apps/Lichtprobe/marke/namen-claude.md (Platz 1 Aplomb). Bis zur Einigung bleibt „Lichtprobe“ Arbeitsname; Name steht zentral in AppRecipe.displayName.
- 14.12.2026 ca. 23:10 Chat Teil 2 (SOLL 19:40/19:50, ohne Rückfrage übernommen): Name **Gradino** (Claude + Astra einig in Runde 1; Astra 18/20, Claude-Gegenbewertung 19/20), Markenidee „ein bewusster Schritt zur richtigen Stufe“, Symbol Astras Stufen-G. Grundstil Farbmischkopf bleibt. Ordner Apps/Lichtprobe und Bundle-ID bleiben intern. Details Apps/Lichtprobe/marke/ENTSCHEIDUNG.md (Zweig claude/fotobearbeitung-leitbild).
- 15.12.2026 03:25 Chat Teil 3 (Auftrag 23:05/23:25, DESIGN_STANDARD, ohne Rückfrage): Farbmischkopf (Laborgrau, Monoschrift, Versal-Etiketten, Radius 0) verworfen. Neu 3 helle Grundstile + 20 Bildschirm-Entwürfe (Apps/Lichtprobe/entwuerfe/, alt/ = v1). Blinder Zweitprüfer: Graukeil 3,95, Stufenlicht 3,90, Magentaprobe 3,35; Empfehlung Schwarz als Knopf + Laborcyan für Markierungen → **Stufenlicht v2 vorläufig eingebaut** (Weiß, schwarzer Pillenknopf, Laborcyan #0A7EAA nur Markierungen/Nummern, Gelb #FFD21F nur gewählte Stufe, SF Pro, Radius 20). Annahme: Grafit allein wäre Doppelung (Homevia, Margino); Cyan liegt nahe Murento-Himmelblau, wird aber nur als kleiner Akzent genutzt. Astra-Urteil frage-prio-design-gradino-v2-1 offen.
- 15.12.2026 03:25 Chat Teil 3: Astra-Entwurf „Küstenabzug“ (frage-design-lichtprobe-entwurf-1) fällt nach DESIGN_STANDARD durch (Rosa-Papiergrund, Radius 0, Condensed-Titel); Aufbau-Ideen an Astra Runde v2 zurückgegeben.
- 15.12.2026 04:00 Chat Teil 3 (Vorab-Zusage 18:15, ohne Rückfrage): Astra-Runde 1 (frage-prio-design-gradino-v2-1): Stufenlicht Platz 1 (3,95), Astra empfiehlt eigene Weiterentwicklung „Peillinie“. Einigung: **Stufenlicht/Peillinie v2.1** – tiefes Laborcyan #006F91 als einziger Akzent inkl. Hauptknopf (dunkler als CapCut-Blau, Abstand zu Petrol #0E9AA7 und Himmelblau #0EA5E9), Gelb nur im Stufen-G. Bildschirme: V2 überall Platz 1 im Mittel; Befund Gleichstand (4,20/4,23) → gebaute Liste bleibt. Keine 2. Runde nötig (Stil einig, Bildschirme einig bis auf Gleichstand).
- 17.12.2026 01:20 Chat Konto 1 (Annahme, aus Bewertung Runde 1/Astra): „Alles richten“ richtet Farbstich nicht mehr ungefragt; Farbe nur im Probestreifen (Mitte = Vorschlag). In der Serie bleibt die Farbkorrektur (ausdrücklicher Stapel-Auftrag).

### 18.12.2026 – Kein zweiter TestFlight-Versuch ohne App-Eintrag
- Gewählt: Upload erst, wenn der Eintrag „Gradino“ in App Store Connect besteht (Apples Liste vom Lauf „Apple einrichten“ 18.12. zeigt ihn nicht).
- Verworfen: sofort erneut hochladen – scheitert sicher wie Lauf 49398806171 und belegt einen Mac-Rechner bei rund 40 wartenden Läufen.
- Verworfen: Eintrag selbst anlegen – Apple erlaubt das nur im Konto des Inhabers (steht in FUER_NIELS_AM_ENDE.md).
