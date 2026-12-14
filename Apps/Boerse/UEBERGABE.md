# Übergabe Börse / Belego (Konto 2) – Stand 14.12.2026 23:30 Wien (Teil 2)

Zweig: `claude/boerse-leitbild` (von hebc7k). Koordination: cznay1 (`koordination/projektseite/projekte/boerse.json`, `koordination/entscheidungen/boerse.md`).
Wecker „Wecker › Börse (stündlich)“ besteht bereits (keinen neuen anlegen).

## Erledigt
- LEITBILD.md (TradingView Branchenführer; getquin/Parqet Kernablauf; App-Store-Seiten hier gesperrt → [V]-Stellen per Video prüfen, Auftrag in docs/leitbild/videos/auftraege.md).
- SOLL.md Fassung 1 (Nische Depot-Begleiter, keine Kurse in Fassung 1, Kein KI-Look, Hürden).
- Entwürfe: entwuerfe/stile.json (5 Stile, Empfehlung „Sparbuch“), html/s1..7-v1..5 (v1 = getquin-Nachzeichnung), bilder/, auswahl.html; Stilregister eingetragen.
- Bewertung Runde 1 blind (entwuerfe/bewertung.md, bewertung-unteragent.md): vorläufig S1 v4, S2 v5, S3 v4, S4 v5, S5 v3, S6 v2, S7 v2.
- Grundgerüst App (Sources, Resources 8 Sprachen, Tests); scripts/aktive_apps.txt auf diesem Zweig um Boerse ergänzt.

## Teil 2 (14.12. 23:30)
- Namensprüfung Claude Runde 1: Nummo, Orvio, Ledgo raus, Clarivo heikel; engere Wahl Folivo, Belego, Kapira (marke/name-claude.md).
- docs/depotlupe/privacy.html + support.html angelegt (nach Namenswahl Ordner und Texte umbenennen).
- Aufbau-Variante an die Steuerung gemeldet; Hürde Markenregister in HUERDEN.md.
- Übersetzungs-Gegenlesen (Astra sprachen-boerse-1) erst NACH der Namenswahl stellen (Name steckt in den Texten).
- Prüflauf 49335283530 stand um 23:30 noch in der Warteschlange (Mac-Rechner knapp).

## Teil 2, Runde 2 (14.12. ca. 22:30 UTC)
- Prüflauf 49335283530: Boerse-Job bekam keinen Mac-Rechner, nach 1,5 h abgebrochen (keine Fehler bekannt) → rerun-failed-jobs gestartet, steht in Warteschlange (Stand des Laufs = alter Commit 0d742f9!). Danach einen NEUEN Lauf auf dem aktuellen Stand anstoßen (Commit ohne [skip ci]), weil seither Swift geändert wurde.
- Video-Auswertung (45 Videos, docs/leitbild/videos/Depotlupe/ auf cznay1) gegen das Soll abgeglichen → SOLL.md §11 (9 Punkte Fassung 1).
- Eingebaut (ungeprüft kompiliert!): Kosten-Röntgen → „Kosten-Beleg“ (8 Sprachen); Freibetrag zählt Verkaufsgewinne (Rechner.verkaeufe/realisierteGewinne, Test); App-Sperre (Sources/AppSperre.swift, Profil-Schalter, NSFaceIDUsageDescription); Auge „Beträge ausblenden“ (BetraegeAusblenden in L10n.swift); Ausschüttungen: Monat antippen, erwartet wie Vorjahr (gestrichelt), Kennzahlen (Rechner.erwartetProMonat/ausschuettungsKennzahlen, Test).
- Noch offen aus §11: (2) mehrere Fotos/PDFs auf einmal, (8) Buchungsart Kapitalmaßnahme, (9) Handeingabe eingeklappt + „Speichern und nächste“, Liste „Verkaufte Positionen“ (Rechner.verkaeufe vorhanden).
- Astra frage-name-boerse-1 und frage-design-boerse-entwurf-1: Ergebnis noch nicht da (Konzept-Gegenlesen lief/wartete; nie parallel starten).

## Teil 3 (14.12. ca. 22:10 UTC)
- Alter Prüflauf 49335283530 (Stand 0d742f9) abgebrochen; neuer Lauf 49391452105 auf aktuellem Stand (9999956), Boerse-Job wartet auf Mac.
- Vorab behoben: Namensgleichheit `let einstand = einstand(...)` in Rechner.ausschuettungsKennzahlen (Kompilierfehler).
- SOLL §11 vollständig: (2) mehrere Fotos/PDFs auf einmal (Reihe „Dokument x von y“, überspringen), (8) Buchungsart Kapitalmaßnahme
  (stueck = Bestand danach, Einstand bleibt; Erkennung per Stichwort; Test), (9) Handeingabe: Gebühren/Steuern/Uhrzeit eingeklappt + „Speichern und nächste“,
  Liste „Verkaufte Positionen“ (Views/VerkaufteView.swift, Link im Depot). 20 neue Texte in 8 Sprachen.
- Namensprüfung Runde 2 (marke/name-claude.md): vorläufig Belego > Folivo > Kapira. Astra frage-name-boerse-1 und frage-design-boerse-entwurf-1
  liegen in anfrage.txt, Gegenlesen-Läufe arbeiten die Warteschlange ab (nicht selbst dispatchen, solange einer läuft).

## Teil 3, Runde 2 (21:50 UTC)
- Auftrag 23:05 Wien: ALLE Grundstile/Varianten neu, leicht+modern (Cal AI), kein Beige → alte Entwürfe in entwuerfe/alt/, SOLL §12.
  Claude-Entwürfe neu (Unter-Agent: 4 Grundstile, 7×5 Varianten, bilder/, auswahl.html) – Ergebnis prüfen, committen.
  Astra: frage-design-boerse-entwurf-1 aus anfrage.txt ersetzt durch frage-design-boerse-entwurf-2 (3 Grundstile, leicht/modern).
  Danach blinde Abstimmung (Claude-Unter-Agent + Astra, Sperrkriterien leicht/modern + kein Claude-Look), Platz 1 in Stil.swift (Papier-Grund raus!),
  Frage koordination/projektseite/fragen/boerse-entwuerfe-v2.json mit Bildern (vorab freigegeben).
- Name: Astra frage-name-boerse-1 gelesen (Favorit Foluma). Blinde Runde 2: Claude-Unter-Agent Belego 3,90 > Kapira 3,70 > Notavo 3,65
  (marke/runde2-claude-blind.md); Astra frage-name-boerse-2 angefragt. Danach übernehmen: CFBundleDisplayName, Kamera/FaceID-Texte (project.yml),
  Recipe displayName + Links, 8× Localizable/InfoPlist, docs/depotlupe → docs/<name>; interne Kennungen (Bundle-ID, Produkt-IDs, Swift-Typen) bleiben.

## Teil 3, Runde 3 (22:05 UTC) – Stand für Teil 4
- NAME: **Belego** entschieden und übernommen (beide blind Platz 1; marke/name-claude.md „Ergebnis“, runde2-*-blind.md). docs/belego/. Hürde Marke (LEGO-Zeichenfolge) in HUERDEN.md.
- Astra frage-uebersetzung-boerse-1 angefragt (Texte-Datei auf cznay1 eingabe/uebersetzung-boerse-texte.md) → Ergebnis einarbeiten (8× Localizable/InfoPlist), check_strings.
- Astra frage-design-boerse-entwurf-2 in der Warteschlange (3 Grundstile, leicht/modern).
- Claude-Entwürfe neu: entwuerfe/stile.json, html/, bilder/, varianten.json, auswahl.html, stile-pruefung.md (vom Unter-Agenten, in Teil 3 committet – falls fehlen, neu erzeugen nach SOLL §12).

## Offen (Reihenfolge, Teil 4)
1. Prüflauf 49391452105 (Stand 9999956) auswerten: Job „App bauen (Boerse)“; bei Fehlern beheben und neuen Lauf (Commit OHNE [skip ci] auf claude/boerse-leitbild).
   Seither ungeprüft: Kapitalmaßnahme-Anzeige PositionView, Umbenennung (nur Texte), keine weiteren Swift-Änderungen.
2. Abstimmung Entwürfe: alle Claude-Entwürfe + Astra-Entwurf-2 blind bewerten (Claude-Unter-Agent + Astra-Runde frage-design-boerse-abstimmung-1, Gewichte A25 B20 C15 D10 E20 F10,
   Sperre „leicht & modern“, „kein KI-/Claude-Look“, Abstand getquin), bis 3 Runden → entwuerfe/abstimmung.md, bewertung.md.
3. Platz 1 einbauen: Stil.swift (Farben/Schriften/Radien; papierGrund → heller kühler Grund), Views nach Platz-1-Aufbau; App-Symbol neu (icon_motif.py) passend zu Belego.
   Frage koordination/projektseite/fragen/boerse-entwuerfe-v2.json mit Bildern (vorab freigegeben, status erledigt). Stilregister-Eintrag (leicht/modern geprüft, Hintergrund-Hex).
4. Übersetzungs-Ergebnis einarbeiten; App-Store-Texte 8 Sprachen; TestFlight.
## Meilensteine (Schätzung)
Leitbild+Soll 15.12. · Abstimmung/Platz 1 16.12. · Testversion 20.12. · 8 Sprachen + Store-Texte 23.12. · Hürden 10.1.2027 · App Store 20.1.2027.
