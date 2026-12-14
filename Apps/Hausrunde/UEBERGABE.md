# Übergabe Hausrunde (Laufen & Rad) – Konto 2

Stand 14.12.2026 21:25 Wien. Zweig claude/laufen-leitbild (von claude/project-thread-hebc7k). Projekt-id laufen.

## Erledigt
- LEITBILD.md (Strava), SOLL.md (Hausrunden, Wochenband, privat, Kein KI-Look), APP.md (Steckbrief, Varianten-Vorschlag).
- cznay1: projekte/laufen.json (37 Aufgaben, Meilensteine), entscheidungen/laufen.md, HUERDEN.md (3 Zeilen), Video-Auftrag, Meldung an Steuerung.

- Sources/Track/RouteMath.swift (GeoPoint, Länge, Splits, Tempo, RouteMatcher.isSameRoute + Live-Abstand gap, WeekBand) + Tests/RouteMathTests.swift (ungeprüft, kein Mac; CI baut erst mit project.yml).
- entwuerfe/: 5 Stile (Empfehlung **Startnummer**: #2433E8 auf #E6E8EB, Reflexgelb #E4FF2E nur Zielfahne, Oswald/Jost, 2-px-Ecken, 3-px-Tuschekanten), 6 Bildschirme × 5 Varianten,
  bilder/, auswahl.html, bewertung.md (zwei Bewerter blind), abstimmung.md, frage.json (= cznay1 fragen/laufen-entwuerfe.json), Erzeuger werkzeug/ (node werkzeug/build.js alle; node werkzeug/ausgabe.js).
- **Platz 1 (freigegeben, sofort bauen):** Heute-5 „Drei Startfelder“ · Aufzeichnen-2 (größte Zahl +12 s, Bestzeit-Ich-Leiste, Pause-Block, Ende halten) ·
  Auswertung-4 „Heute gegen Bestzeit“ (Abweichungsbalken je km, Höhenprofil, Speichern-Block) · Runden-2 (Startnummer-Zeilen, Mini-Striche, Start aus Zeile) ·
  Verlauf-2 (gestapelte Wochenbänder, Liste mit Herkunft) · Ich-2 (Wochenziel −/+, Plus mit beiden Preisen, „Daten bleiben“). HTML in entwuerfe/quellen/.

## Nächste Schritte (Teil 2)
1. Auftrage + SOLL.md Nachträge lesen (koordination/auftraege.md).
2. App-Gerüst nach docs/NEUE_APP_HINZUFUEGEN.md (Vorlage Apps/Restlos; theme.system = .premium, .textRole): project.yml (com.nielspiter.hausrunde, Standort-/Health-Texte,
   UIBackgroundModes location), Recipe.swift (keine KI nötig; appID hausrunde; Abo hausrunde.premium.yearly/monthly), L10n.swift mit Sprachauswahl (8 Sprachen),
   Stil-Werte zentral (Startnummer), Menüleiste Heute · Runden · [Start] · Verlauf · Ich. Kein Proxy-Rezept nötig (falls CI eines verlangt: prüfen).
3. Bildschirme nach Platz 1; GPS-Aufzeichnung (CoreLocation, Auto-Pause), SwiftData-Modelle (Einheit, Punkte, Hausrunde), Hausrunden-Erkennung mit RouteMatcher, HealthKit-Import.
4. Verbesserungen aus bewertung.md (Zweitbewerter) einbauen; Stile Zielfoto + Höhenlinie ersetzen (KI-Standard) und Stilregister nachziehen.
5. check_strings, Push ohne [skip ci] → CI prüfen; danach TestFlight-Lauf (einmal).
6. Astra-Lauf frage-design-laufen-entwurf-1 nachziehen, sobald OpenAI-Guthaben da ist (Hürde in HUERDEN.md).
7. Varianten-Zeile (APP.md) und scripts/aktive_apps.txt: Bitte an Steuerung schon gemeldet.

## Meilensteine (Schätzung)
Entwürfe fertig 14.12. (erledigt) · TestFlight 22.12. · Rückmeldung/Sprachen 8.1.2027 · App Store 25.1.2027 (nach Ja des Inhabers).

## Wecker
„Wecker › Laufen & Rad (Teil 2) (stündlich)“ (trig_015zt4jhhn3sYSy5SGkX5xWf) weckt Teil 2 (session_017o49zBmDB41XsvfG6G8v13). Alter Wecker von Teil 1 (trig_01MjEYe1LXAUKADEAsBxz1ri) soll die Steuerung löschen. Keinen weiteren anlegen.
