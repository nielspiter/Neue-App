# Wiederwert: Prüfplan Wiederholungsmessung (Messlatte A9, Soll F11)

Stand 8.12.2026, Konto 1 Dauerlauf Wiederwert (aus `Apps/Wiederwert/SOLL.md` 0.3). A9 verlangt: „Gleiches Foto, gleiches
Ergebnis: Ergebnisse werden gespeichert, die Auswertung ist stabil“; Beleg „Testfotos zweimal auswerten, Abweichung
messen“. Die letzte Messung (29.11., Prüf-Strang, Soll F11 „vermieden“) ist älter als der heutige Code (Bewertungen
seit 06:15: „Messung älter als der Stand“). Ausführen braucht echte Auswertungen über den Vermittler (Schlüssel), also
Zugang 2 oder Prüf-Strang; **kein Auftrag an den Inhaber.**

## 1. Was der Code heute zusagt (zum Abgleich)

- **Gespeichert:** Der Kern legt jedes Ergebnis unter einem Schlüssel aus App, Sprache, Region, Kontext und Fotos ab
  (`Packages/PhotoCore/Sources/PhotoCore/AI/AnalysisClient.swift`, `ResultCache.key`/`load`, Rückgabe `fromCache`; beim
  Streaming dieselbe Prüfung in `StreamingAnalysis.swift`). Dasselbe Foto mit demselben Kontext liefert also auf demselben
  Gerät dasselbe Ergebnis ohne neue Anfrage. Das ist der Teil „Ergebnisse werden gespeichert“.
- **Stabil:** Für ein neues Gerät, geänderten Kontext (z. B. andere Marktplätze/Ziel im Fragebogen) oder „Korrigieren“
  wird neu ausgewertet; hier misst der Test die Streuung des Modells.

## 2. Ablauf

1. **Fall A – Speicher (Gerät/Simulator mit Vermittler):** 5 Testfotos je einmal auswerten, App schließen, dasselbe Foto
   erneut wählen (gleicher Fragebogen). Erwartung: identisches Ergebnis, ohne Netz-Anfrage (am Vermittler-Protokoll bzw.
   mit Flugmodus prüfbar). Bestanden: 5 von 5 gleich.
2. **Fall B – Streuung (frischer Speicher):** 10 Testfotos aus dem Direktvergleichs-Satz
   (`docs/branche/zugang2/Wiederwert-direktvergleich-pruefplan.md`, Abschnitt 2) je zweimal mit geleertem Speicher
   auswerten (neu installieren oder Speicher löschen). Je Paar vergleichen:
   - Art (`item.category`) gleich oder Synonym,
   - Marke gleich oder beide „nicht belegt“,
   - Größe gleich oder beide offen,
   - Zustandsstufe höchstens eine Stufe Abstand,
   - Preis-Orientierung: Mitte der Spanne weicht höchstens 25 % ab, Spannen überlappen,
   - Sicherheitsstufe am Preis (`Selling.priceConfidence`) gleich.
   Bestanden: mindestens 8 von 10 Paaren in allen Merkmalen, keines mit anderer Art oder erfundener Marke.
3. **Modell notieren** (heute das kleine; Messlatte Nr. 25). Fällt B durch, einmal mit dem vorbereiteten stärkeren
   Modell wiederholen und als Geldentscheidung vorlegen.

## 3. Ablage

`docs/branche/zugang2/Wiederwert-wiederholung-<Datum>.md` auf `cznay1`: Tabelle je Foto (Fall A gleich ja/nein; Fall B
je Merkmal), Modell, Code-Stand, Vermittler-Stand. Die nächste Neubewertung hebt A9 erst mit diesem Beleg am geltenden
Code-Stand.
