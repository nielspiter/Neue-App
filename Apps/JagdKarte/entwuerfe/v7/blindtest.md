# VentoMap Blindtest Runde 4 (Claude-Unter-Agent ohne Vorwissen, 17.12.2026 ~13:00 Wien, Bild `bilder/alle.png`)

- (a) **nein, 6/10** · (b) **eher KI** · → nicht bestanden. Verlauf: R1 6 · R2 7 · R3 7 · R4 6 (Prüfer wechseln, Urteil schwankt ±1). Astra ohne Guthaben.
- Gelobt: Strecke, Ansitz, Ich „nah an Cal AI“; Wind-Zifferblätter + großer Kompass „wirklich eigen“, Schwarz-Weiß mit Signalgelb.
- Wiederkehrende Kritik, die im **Kern** liegt (App darf ihn nicht ändern): runder schwarzer Plus-Knopf mitten in der Menüleiste (`TabShell .dock`),
  graue Großbuchstaben-Abschnittsköpfe der Apple-`Form`/`List`. → Meldung an Steuerung (Kern-Wunsch: Menüleiste ohne Mittel-Plus als Variante).
- App-seitig umsetzbar (Plan Runde 5):
  1. **Karte** heller/entsättigt wie topografisches Papier (Kartenstil `.standard` mit gedämpften Farben statt Hybrid als Vorgabe), Sitz-Namen frei statt graue Schildchen,
     Abschuss-Marker kleiner; oben Wind-Kopf ODER unten Sitz-Reihe (nicht beides groß).
  2. **Plus-Menü** als kompakte Liste mit 4 gleichwertigen Zeilen, Blatt auf echte Höhe.
  3. **Strecke**: Teilen in die Kopfzeile (Toolbar) statt schwebender Knöpfe; Zählfelder als ruhige Textzeilen mit rechtsbündiger Zahl.
  4. **Ansitz**: „heute“ nur einmal (Titel „Ansitz“), Kompass-Pfeil innerhalb des Rings.
  5. **Formulare/Listen**: eigene Abschnittsköpfe in Satzschreibung statt Großbuchstaben (`Section { } header: { Text(...).textCase(nil) }`).
- Nachbau-Fehler (nicht Code): Pfeil neben „SW 2“ vs. Kompassnadel – beide nutzen `scentDegrees`, im Code gleich; im Nachbau prüfen.
