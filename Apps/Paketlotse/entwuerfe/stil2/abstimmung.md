# Design-Abstimmung Claude ⇄ Astra (SOLL.md Nachträge 17:45, 18:35)

## Runde 1 (blind) – Ergebnis 14.12.2026 15:57 UTC, Kosten 0,38 $
Bericht: `docs/qualitaet/gegenlesen/frage-design-paket-1.md` (cznay1). Kandidat A = Runde 2 „Briefmarke“, B = frühere Empfehlung „Kontrast-Violett“.
- Astra: **Gesamtsieger A** (Ø 3,74 gegen 3,41; 6 von 8 Bildschirmen), Stilrang 1 Briefmarke, 2 Frachtbrief, 3 Luftpost, 4 Packstation, 5 Sortierband (generisch).
  Abstand zu pkge: A 5/6 sichtbare Punkte, alle 8 Bildschirme „klar andere App“; KI-Look: A „eher Design-Agentur“, 0 verbotene Muster; B 2 Muster (gesperrt).
- Astra-Platz 1: Start = B funktional im Stil von A; Hinzufügen A; Detail A; Abholen A („bester Einzelbildschirm“); Rücksendungen = B-Logik im Stil von A;
  Ich A; Einstieg A; Menü A. Freigabe Runde 1: „A zur Überarbeitung freigeben, keinen Kandidaten unverändert bauen.“
- Claude (App-Chat + Unter-Agent): Platz 1 A auf allen Bildschirmen. **Stellungnahme:** Astras Einwände sind fachlich richtig und werden übernommen;
  damit fällt Astras Start- und Retouren-Wahl mit A (überarbeitet) zusammen → **Einigung auf A (überarbeitet) für alle 8 Bildschirme**; Runde 2 prüft die Überarbeitung.

## Übernommen (Bau-Liste, Stand Runde 1)
1. [gebaut 14.12. 21:35] Start: direkt unter dem Satz die heutigen Sendungen konkret (Name, Dienst, Stand); Wochenband darunter, bei großer Schrift Liste; abholbereite Pakete
   nicht als „kommt“ zählen; Stationen-Striche in Zeilen raus, stattdessen klarer Stand; Beispieldaten widerspruchsfrei.
2. [geprüft 14.12. 21:55: „Ändern“, Einfügen ohne Kamera, Abbrechen waren schon da; Stempel „Erkannt“ und Wertziffern-Schrift ergänzt] Hinzufügen: neben „Erkannt: DHL“ immer „Ändern“; Einfügen/Manuell ohne Kamera-Erlaubnis sofort; Abbrechen sichtbar; Nummer ohne ungünstigen Umbruch.
3. [gebaut 16.12. 12:30, Konto 1] Detail: „Laut DHL · zuletzt abgerufen …“ bzw. „von Ihnen eingetragen“; Uhrzeit-Zusage nur mit Datenquelle („Heute erwartet“/„Termin unbekannt“);
   „Als erhalten markieren“ als Nebenaktion; „Sendungsverlauf“ statt „Fahrplan“; Stationen nur, wenn passend; Ausnahmen (Zustellversuch, Verzögerung).
4. [gebaut 14.12. 20:25, Konto 1] Abholen: konkretes Datum „bis Fr., 18.12.“ neben den Tagen; Antippen → Vollbild-Code mit Helligkeit; Codeart (PIN/Barcode/App des Dienstes) unterscheiden;
   „Abgeholt“ im Vollbild. Produktrisiko (DHL dynamische Codes) in SOLL.md vermerken.
5. [gebaut 14.12. 21:25, Konto 1] Retouren: Frist-Lineale raus; zwei Summen („noch zurückzuschicken“ / „Erstattung ausstehend“); Zustände geplant → abgeschickt → angekommen → erstattet;
   je Vorgang die nächste Handlung („Bis Freitag abschicken“ / „Erstattung prüfen“); Rückgabefrist ≠ Erstattungsfrist; Teilerstattung.
6. [gebaut 16.12. 13:25, Konto 1] Ich: „4 von 5 aktiven Sendungen“ + wann ein Platz frei wird; „Plus ansehen“/„Abo verwalten“; „Datenschutz“ statt „Datenblatt“, „Einstellungen“ statt „Ihr Lotse“.
7. Einstieg: Titel „Heute geliefert. Rechtzeitig abgeholt.“; ehrlicher Datensatz („Ohne Konto. Deine Paketliste bleibt auf diesem iPhone.“ – Ansprache an App anpassen);
   Gratisgrenze nennen; „Paket hinzufügen“.
8. Plus: kompaktes Aktionsblatt von unten (Scannen, Einfügen prominent), Schließen eindeutig, keine Kürzel SCAN/TEXT; Tab-Name einheitlich „Retouren“.
9. [erledigt mit „Leicht“, geprüft 16.12. 14:25] Allgemein: Zackenrand sparsamer (nur Start/Einstieg), weniger erfundene Begriffe („Schein“, „Hell drehen“, „Fahrplan“), Dunkelmodus aus Briefmarke ableiten.

## Runde 2 (offen)
Überarbeitete Entwürfe (`gen_stil2.py`) neu rendern, zusammen mit Astras eigenen Entwürfen (`frage-design-paket-entwurf-1`, sobald da) blind bewerten lassen.

## Runde 2 „Leicht“ (DESIGN_STANDARD.md) – Ergebnis 15.12.2026, Bericht `docs/qualitaet/gegenlesen/frage-design-paket-leicht-1.md`
- Kandidat A = unser Entwurf „Leicht“ (Pink), B = Astras eigene Entwürfe (Violett). Astra: **A gewinnt 7:1** (Ø 75,0 gegen 67,4), **Pink** vor Violett,
  A „menschlich“, keine verbotenen Muster; Pflichtfrage „leicht/hochwertig wie Spitzen-App“ für beide noch „nein“ (zu kleine Beschriftungen, gedrängt, Menü unfertig).
  Claude-Unter-Agent: „ja, mit Abstrichen“. **Einigung: Platz 1 = A in Pink**, mit Bedienlogik aus B (Plus als helles Aktionsblatt, Retouren-Gruppen, Erinnerungen).
- Eingebaut 15.12. 03:40: Beschriftungen größer (14/12/12,5 pt), Dringlichkeit ohne Orange (nur Gewicht/Text), Pink nur für Handlung/Auswahl, „Datenblatt“ → „Datenschutz“.
- Eingebaut 15.12. 04:35: Plus-Aktionsblatt.
- Offen für Runde 3: Erinnerungen bearbeiten [gebaut 16.12. 14:25, Konto 1], Einstieg neu („Heute geliefert. Rechtzeitig abgeholt.“), mehr Luft oben [gebaut 16.12. 16:25, Konto 1];
  danach Bilder neu und Astra Runde 3 (letzte).

## Runde 3 – entfallen (17.12.2026, Konto 1)
Astra-Guthaben erschöpft (Steuerung 17.12. 01:10, HUERDEN.md); `frage-design-paket-leicht-3` bleibt unbeantwortet. Nach SOLL.md 19:40 Nr. 4 gilt das Ergebnis aus Runde 2 (Einigung A „Leicht“ in Pink) mit allen seither gebauten Punkten als Platz 1, ohne Rückfrage. Aktuelle Ansicht: https://claude.ai/artifact/9g6QJHjatFsMKWmnQCo28S (Version 3). Kommt Astra wieder, Runde 3 nachholen.
