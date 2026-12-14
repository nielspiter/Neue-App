# Übergabe Börse / Depotlupe (Konto 2) – Stand 14.12.2026 23:30 Wien (Teil 2)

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

## Offen (Reihenfolge)
0. Name/Marke (SOLL §10): Astra-Lauf frage-name-boerse-1 abholen, eigene 8 Namen (marke/name-claude.md) prüfen (Websuche App Store/Marken/Domains), blind gemeinsam bewerten, übernehmen; danach Symbol und Stil abstimmen; Anzeigename in project.yml/Recipe/Texten ersetzen.
1. CI-Lauf 49335283530 (erster Prüflauf) auswerten, Kompilierfehler beheben (unsicher: @Model get/set, Vision-Ergebnis-Typ, VNDocumentCamera-Delegate, @Bindable, Paywall aus fullScreenCover).
2. Astra-Entwurfslauf `frage-design-boerse-entwurf-1` → Ergebnis docs/qualitaet/gegenlesen/ auf cznay1 lesen, HTML rendern nach entwuerfe/astra/, gemeinsame Bewertung aller Entwürfe (Claude + Astra, bis 3 Runden), Ergebnis entwuerfe/abstimmung.md, Kosten in docs/qualitaet/kosten.md.
3. Platz 1 je Bildschirm + Grundstil in Stil.swift und die Views einbauen (vorab freigegeben, 18:15 A); Entwurfs-Frage als „erledigt – vorab freigegeben“ mit Bildern (fragen/boerse-entwuerfe.json).
4. docs/depotlupe/ (Datenschutz, Hilfe) anlegen; Aufbau-Variante in docs/VARIANTEN.md melden (an Steuerung).
5. Übersetzungen gegenlesen lassen; TestFlight-Testversion.

## Meilensteine (Schätzung)
Leitbild+Soll 15.12. · Abstimmung/Platz 1 16.12. · Testversion 20.12. · 8 Sprachen + Store-Texte 23.12. · Hürden 10.1.2027 · App Store 20.1.2027.
