# Übergabe Börse / Belego (Konto 2) – Stand 14.12.2026 23:30 Wien (Teil 5 → 6)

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

## Teil 4 (14.12. ca. 22:00–22:20 UTC)
- Alter Prüflauf 49391452105 abgebrochen (veralteter Stand); neuer Lauf **49405366769** (Stand a8b3dcf, Grundstil Lagune) – Ergebnis prüfen.
- Blinde Claude-Bewertung aller neuen Entwürfe: entwuerfe/bewertung-claude-blind-v2.md → Grundstil **Lagune**; Platz 1 je Bildschirm
  s1 v5, s2 v3, s3 v4, s4 v3, s5 v3, s6 v2, s7 v4. Stand in entwuerfe/abstimmung.md (Runde 1).
- Eingebaut: Stil.swift Lagune (Weiß, Karte #F1F7F8, Petrol #005C6F, Magenta #9C2C63 nur „bitte prüfen“, Sora + Figtree als Dateien in
  Resources/Fonts, Anmeldung per CTFontManager, OFL-Lizenzen), papierGrund → grundFlaeche, messing → akzent, Marke ohne Versalien,
  Karten ohne Rahmen + schwebeKarte. Start: Kopf als Satz („Ihr Depot ist … wert. Bezahlt haben Sie … Steuerfrei sind … noch …“),
  Freibetrag+Kosten in einer Karte, Zählwerk ohne Fenster, Positionen mit Summenzeile, „Auswertung ›“ im Abschnittskopf.
  Prüfmaske: Haken bzw. „bitte prüfen“ je Feld, Rechenprobe Stück × Kurs. 10 neue Texte × 8 Sprachen.
- App-Symbol neu (weißes „b“, Bauch = Beleg mit 2 Zeilen, Petrol): marke/icon_belego.py, icon_motif.py; AccentColor Petrol.
- STORE.md: App-Store-Texte 8 Sprachen (Längen geprüft).
- cznay1: Stilregister (Lagune GEWÄHLT vorläufig, Sparbuch-Zeilen abgelöst), fragen/boerse-entwuerfe-v2.json (Bilder, Lagune empfohlen, erledigt),
  projekte/boerse.json, Meldung. Astra **frage-prio-abstimmung-boerse-1** (Übersichtsbilder eingabe/design-boerse-abstimmung/) in anfrage.txt.

## Teil 4, Runde 2 (15.12. 01:50–02:40 UTC)
- Prüflauf 49405366769 GRÜN. TestFlight 49411460114 scheiterte: „Error Downloading App Information“ = App-Eintrag bei Apple fehlt
  (com.nielspiter.depotlupe). Hürde in HUERDEN.md, Frage koordination/projektseite/fragen/boerse-appstore-eintrag.json (Inhaber legt an).
- Neuer Projektstandard koordination/DESIGN_STANDARD.md (Weiß, eine Akzentfamilie je App, Petrol-Türkis erlaubt) – Lagune passt.
- Astra abgeholt: Abstimmung Runde 1 + eigener Entwurf 2 (entwuerfe/astra/, gerendert). Runde 2 blind (entwuerfe/runde2/). Ergebnis in entwuerfe/abstimmung.md.
- Eingebaut: Ich „Was die App von Ihnen weiß“ (3 Zähler, 5 Texte × 8 Sprachen). Astra Runde 3 (frage-prio-abstimmung-boerse-2) für s1/s4/s6 angefragt.

## Teil 5 (15.12. ab ca. 03:00 UTC)
- Eingebaut (cda8645): s3 Wissen nach astra-x (Begriff am eigenen Beleg, Suche), s5 Auswertung „Von je 100 €“ (100 Punkte, „offen“, Kosten je 100 €,
  Quelle/Stand; Rechner.jeHundert/offenProzent + Tests), s2 Prüfmaske (unsichere Felder einzeln bestätigen, Speichern erst danach,
  Originalzeile des Dokuments; Entwurf.unsichereFelder/originalZeile + Tests). Streuungsfarben nur Petrol-Familie. 27 Texte × 8 Sprachen.
- Prüflauf 49442917577 (Stand cda8645) gestartet.
- Astra frage-uebersetzung-boerse-1 (332 Punkte) liegt vor → Unter-Agent arbeitet ein (Liste marke/uebersetzung-astra-1.md).
- Astra frage-prio-abstimmung-boerse-2 noch nicht da (anfrage.txt Zeile ~411).

- Prüflauf 49442917577 GRÜN (Stand cda8645).
- Astra-Übersetzung eingearbeitet: 307/322 übernommen, IT Lei, PL neutral, DE „Anschaffungswert“/„Kostenübersicht“/„Steuerübersicht“,
  NL „portefeuille“, ES „distribuciones“; STORE.md angeglichen; Liste marke/uebersetzung-astra-1.md.
- Astra Runde 3 (1A 4B 6A): Platz 1 s1/s4/s6 = astra-y (s4-Patt per Rangsumme), entwuerfe/abstimmung.md Runde 3; fragen/boerse-entwuerfe-v2.json Endstand (cznay1).
- Eingebaut c3d99b5: s1 Depot (Wert, Verteilung je Position ohne „seit Kauf“, Karte Freistellungsauftrag + direkt bezahlte Gebühren, Link „Unterlage fotografieren“),
  s4 Position (Was ist das?, Was habe ich? = Zeitleiste der Käufe, Was habe ich bezahlt? ohne Prozente; Felder/Buchungen in PositionAngabenView),
  s6 Ausschüttungen (Jahr ‹ ›, netto/Steuer, Monatsliste, „Noch nicht im Auszug“, keine Prognose). Rechner: ausschuettungsJahr, netto, erhalteneAusschuettungen,
  ausschuettend, bestandsEntstehung (+3 Tests). Abweichungen: „laut Ihren Unterlagen“ statt „laut Depotauszug“ (Quelle des Kurses wird nicht gespeichert);
  kein Link zum Originalbeleg (Originale werden nicht gespeichert). Prüflauf **49451006109** (Stand c3d99b5) läuft → auswerten.

- Nachfolger „Börse (Teil 6)“ angelegt (session_017o49zBRieioWBauC7nagfy), Start wegen Sitzungsgrenze vorerst abgelehnt;
  Wecker bleibt so lange auf Teil 5 und wird umgestellt, sobald Teil 6 läuft.

## Offen (Reihenfolge, Teil 6)
1. Prüflauf 49451006109 („App bauen (Boerse)“) auswerten; bei Fehlern Log lesen (gh api .../actions/jobs/<id>/logs), beheben, Commit OHNE [skip ci], erneut.
2. TestFlight (gh api -X POST repos/nielspiter/neue-app/actions/workflows/testflight.yml/dispatches -f ref=claude/boerse-leitbild -f "inputs[app]=Boerse")
   erst, wenn koordination/projektseite/antworten/ eine Antwort auf boerse-appstore-eintrag mit „Erledigt“ hat.
3. Prüfmaske: Originalausschnitt als Bild (Vision-Rahmen der Zeile, Ausschnitt aus dem Foto) statt Textzeile – nachrüsten.
4. Stilregister/HUERDEN prüfen; Video-/Bildschirm-Katalog-Nachbesserung laut auftraege.md, falls neue Aufträge.

## Meilensteine (Schätzung)
Leitbild+Soll 15.12. · Abstimmung/Platz 1 16.12. · Testversion 20.12. · 8 Sprachen + Store-Texte 23.12. · Hürden 10.1.2027 · App Store 20.1.2027.
