# Nachprüfung Zutatenklar (Listinta) · Zweig claude/zutatenklar-leitbild

## 28.12., Funktion nach Umbau
Frischer Prüfer, nichts gebaut, kein Mac-Lauf. Pfade ohne Zusatz: `Apps/Zutatenklar/Sources`. Ein früherer Funktionsbericht (`pruefung-apps/Zutatenklar.md`) liegt nicht vor.

| Stand | Commit | Beleg |
|---|---|---|
| Geprüft (jüngster Stand) | `8dd60fdf5`, 26.12., 17:14 UTC | kein Prüflauf zu diesem Stand (`[skip ci]`) |
| Letzter grüner CI-Lauf | `6ac03008c`, 18.12. | Lauf 50259845319 |
| Letzter grüner Mac-Lauf | `40faa92d1`, 25.12. | 228 Tests grün, nur laut Commit-Text; danach mehr als 12 Commits, einige ausdrücklich „ungetestet“ |

**Urteil: nicht bestanden.** Keine Hauptfunktion ging verloren, und bei Zweifel bleibt das Ergebnis fast immer offen. Es gibt aber Wege zu einer falschen Entwarnung (N1 bis N4), und Blätterteig gilt für Veganer neuerdings fälschlich als „passt nicht“ (N5).

**Zum Auftrag:** Listinta prüft halal, koscher, vegetarisch und vegan. Sie ist keine Allergie-App, hat keine Einstellung für Unverträglichkeiten und keinen Strichcode. Beides wird nirgends versprochen (Strichcode: SOLL F10, bewusst weggelassen). Diese Prüfpunkte habe ich sinngemäß auf Ernährungsweise und Foto angewandt.

### 1. Funktionen vorher und heute
| Funktion | Ergebnis | Beleg |
|---|---|---|
| Kamera zuerst, Urteil groß oben, Verlauf zweiter Reiter, keine Punktzahl | bestanden | `Views/RootView.swift:22-37`, `ResultVerdict` |
| Ernährungsweise und Strenge wirken überall sofort | bestanden | Start, Ergebnis, Verlauf, Lexikon, Liste und Export rechnen mit demselben Profil |
| Teilweise lesbares Foto: „Das Ende fehlt“, keine Entwarnung | bestanden | `Rules.status`, `testOnlyTheUserCanConfirmAnIncompleteList` |
| Rest fotografieren | **nicht bestanden** | N1, N2, N6 |
| Vermutung der KI nie als „passt“ | bestanden | `NoFalseClearanceTests`; Probe mit unbekannten Zutaten: immer „offen“ |
| Zusatzstoffe und E-Nummern | bestanden, Tabelle lückenhaft | rund 130 E-Nummern geprobt: keine falsche Zuordnung gefunden; viele häufige fehlen und bleiben offen (N8) |
| Zutaten-Namen richtig zugeordnet | **nicht bestanden** | N4, N5 |
| Urteil passt zu den gezeigten Gründen | bestanden | beide kommen aus denselben Ergebnissen (`Rules.results`) |
| Quelle und Stand, keine Panikmache, keine Gesundheitsversprechen | bestanden | Tabelle Stand 2026-11, gültig bis 2027-11; danach keine Entwarnung mehr |
| „Kann Spuren enthalten“ | halb | steht im Ergebnis, fehlt beim Teilen und im Verlauf (N7) |
| Andere Sprachen | halb | Tabelle kennt acht Sprachen; Fremdes bleibt offen; echte Lesung nicht prüfbar |
| Kein Netz oder Fehler: nichts erfunden, nichts gezählt | bestanden | Fehlerseite des Kerns; ohne Proxy-Adresse siehe N9 |
| Herstellerfrage, Erinnerung, Antwort eintragen | bestanden, kleiner Mangel | N11 |
| Text berichtigen, Nachfragen, Lexikon, Einkaufsliste, Export, Löschen | bestanden im Quelltext | `ListintaResultTests`, `DataSheetTests` |
| Verlauf bleibt erhalten | bestanden im Quelltext | neue Felder haben Vorgabewerte; Umstieg am Gerät nicht geprüft; Speicherfehler siehe N11 |
| 10 Gratis-Prüfungen, Bezahlseite, Wiederherstellen | bestanden, ein Mangel | Preise von Apple, Tag und Betrag der Abbuchung stehen da; N6 |
| Was an die KI geht, steht im Datenblatt | bestanden | `docs/zutatenklar/privacy.html`: Foto, Sprache, Land, Nachfragen, Kennung; das Profil bleibt auf dem iPhone |

**Beim Umbau weggefallen, ohne Schaden:** Feld „E-Nummer nachschlagen“ auf dem Start (Suche weiter im Lexikon), Anzeige der Strenge auf dem Start, die vierte „letzte Prüfung“, die Kamera in der Leiste (jetzt nur auf dem Start).

### 2. Neue Mängel
**N1, schwer: Nach „Rest fotografieren“ entwarnt die App ohne Bestätigung.** Häufigkeit: bei langen oder gewölbten Etiketten.
- Ablauf: erstes Foto unvollständig. Das zweite Foto zeigt nur das Ende, die Mitte fehlt auf beiden. Nennt die KI das zweite Foto „vollständig“, steht „Nichts Fragliches“ da.
- Ursache: `Models.swift:47` setzt die ganze Liste auf vollständig, sobald das Restfoto es für sich ist. APP.md Zeile 39-40 verspricht das Gegenteil: Der Nutzer bestätigt, bis dahin bleibt es offen. `ListintaResultTests` (`testRestIsAppendedWithoutLosingAnything`, letzte Zeile) schreibt das falsche Verhalten fest.
- Lösung: nach dem Anhängen immer unvollständig, bis der Nutzer „Ja, alles da“ tippt.
- Test: `first.appending(reading([Salz], full)).readable == .partial`, Status `.incomplete`; erst nach `confirmedComplete` `.fits`.

**N2, mittel: Nach einem unlesbaren Restfoto wird das nächste Foto eine eigene Prüfung.** Häufigkeit: gelegentlich.
- Ablauf: Rest fotografieren, unscharf, „Neu fotografieren“. Das neue Foto hängt nicht mehr an der alten Prüfung. Das Ende allein kann „Nichts Fragliches“ ergeben.
- Ursache: `Views/RootView.swift:86-89` löscht `restOf`.
- Lösung: `restOf` behalten, solange das Foto unbrauchbar war. Test: nach unlesbarem Rest und neuem Foto gibt es eine Prüfung mit allen Zutaten.

**N3, mittel: Übersieht die KI eine Zutat in ihrer Aufzählung, merkt die App es nicht.** Häufigkeit: unbekannt, hängt von der KI ab.
- Ablauf: Im gelesenen Volltext steht „Gelatine“, in der Aufzählung fehlt sie. Die App entwarnt.
- Ursache: Die Regeln lesen nur `ingredients`, nie `raw_text`.
- Lösung: die Tabelle auch über den Volltext laufen lassen; ein Treffer ohne Zutat ergibt „unvollständig“ mit Hinweis. Test: Volltext mit Gelatine, Aufzählung ohne, Status nicht `.fits`.

**N4, mittel: Einzelne Zutaten werden falsch entwarnt.** Nachgerechnet mit den echten Regeln der App, Herkunft unbekannt. Häufigkeit: selten bis gelegentlich. Bestand schon vor dem Umbau.
- „Eierlikör“ gilt als vegan passend, weil nur „Likör“ erkannt wird. Nur wenn die KI selbst „Ei, steht auf der Packung“ meldet, stimmt es.
- „Honigwein“ und „Rumaroma“ gelten bei halal als passend, ohne Hinweis auf Alkohol.
- Lösung: eigene Schreibweisen in der Tabelle (Eierlikör = Ei und Alkohol, Honigwein/Met = Honig und Alkohol, Rumaroma = offen). Test: je Zutat das Ergebnis für alle vier Ernährungsweisen.

**N5, mittel: Häufige Zutaten gelten fälschlich als „passt nicht“.** Häufigkeit: oft, vor allem bei Backwaren und veganen Ersatzprodukten.
- **Neu durch den Umbau:** Blätterteig, Lorbeerblätter, Minzblätter, Teeblätter, Salatblätter und Weinblätter gelten als Milch, also als nicht vegan. Ursache: Das neue Suchwort „latte“ steckt in „b-latte-r“ (Blätter ohne Umlautpunkte). Vorher waren sie offen oder passend.
- **Neu:** „mantequilla de maní“ und „panna di soia“ gelten als Milch.
- **Schon vorher:** Butterschmalz, Entenschmalz, Pflanzenschmalz und Zwiebelschmalz gelten als Schwein, also für alle vier als „passt nicht“. Sojasahne, Hafersahne, Kokossahne, Sojajoghurt, „vegane Butter“, „veganer Käse“ und Butternusskürbis gelten als Milch.
- Lösung: „latte“ nur als ganzes Wort; Ausnahmen für pflanzliche Zusätze (Soja, Hafer, Kokos, Reis, vegan, pflanzlich); „Schmalz“ allein als Schwein, zusammengesetzt nach dem Vorderwort oder offen.
- Test: jede genannte Zutat einzeln, dazu eine Liste mit 200 häufigen Zutaten je Sprache gegen erwartete Ergebnisse.

**N6, mittel: Jedes brauchbare Restfoto kostet eine weitere der 10 Gratis-Prüfungen, ohne dass es dasteht.** Häufigkeit: bei jeder angehängten Liste.
- Ist das Kontingent leer, kommt beim Vollenden einer begonnenen Prüfung die Bezahlseite (`Views/RootView.swift:77`).
- Lösung: Restfotos nicht zählen und nicht sperren. Test: Prüfung plus Restfoto ergibt genau eine gezählte Prüfung; bei 10 von 10 bleibt der Rest möglich.

**N7, mittel: Der Spuren-Hinweis geht beim Teilen verloren.** Häufigkeit: bei jedem geteilten Produkt mit Spuren.
- „Kann Spuren enthalten“ steht nur im Ergebnis (`Views/ResultViews.swift:374-376`), nicht im geteilten Text, auf der Bildkarte, im Verlauf oder in der Einkaufsliste.
- Lösung: Zeile in Text und Bildkarte übernehmen. Test: Export einer Prüfung mit Spuren enthält sie.

**N8, mittel: Viele harmlose, häufige Zusatzstoffe bleiben „offen“.** Häufigkeit: sehr oft bei verpackten Lebensmitteln. Nicht gefährlich, macht aber viele Ergebnisse unentschieden.
- Die Tabelle hat 97 Einträge. Es fehlen unter anderem E220, E223, E296, E338, E392, E401, E418, E420, E460, E503, E509, E551, E952 und E954, dazu Kochsalz, Backpulver, Essig, Koffein und Vitamin B6/B12.
- Schreibweisen ohne „E“ („INS 120“, „Farbstoff (120)“) werden nicht der Tabelle zugeordnet; das Ergebnis bleibt richtig offen.
- Lösung: die vorbereiteten Einträge aus `docs/lexikon-kandidaten.md` nach fachkundigem Gegenlesen aufnehmen; „INS“ und „SIN“ erkennen.

**N9, klein bis mittel: Ohne eingerichteten KI-Dienst zeigt die App zu jedem Foto das Beispiel-Etikett und speichert es als echte Prüfung.** Betrifft nur falsch gebaute Fassungen. Kennzeichnung nur ganz unten im Ergebnis, im Verlauf keine.
- Lösung: Beispiele nicht speichern, Kennzeichnung nach oben, Hochladen ohne Proxy-Adresse abbrechen lassen.

**N10, klein bis mittel: Nirgends steht, dass die App nicht für Allergien gedacht ist.** Wer vegan und milchfrei gleichsetzt, könnte sich darauf verlassen.
- Lösung: ein Satz im Ergebnis und im Store-Text: „Nicht für Allergien: Lies dafür immer die Packung.“

**N11, klein:**
- Pflichtangabe C617.1 fehlt in `Resources/PrivacyInfo.xcprivacy` (nur CA92.1). Der Kern liest Dateizeiten in `AI/ResultCache.swift:40` und `:62`.
- Eine eingetragene Hersteller-Antwort gilt als Antwort auf alle Fragen und löscht die Erinnerung (`Views/ResultViews.swift:297`).
- Wird der Text einer Zutat berichtigt, geht eine eigene Angabe dazu still verloren.
- Scheitert das Speichern einer neuen Prüfung, erfährt es der Nutzer nicht (`Views/ResultViews.swift:59` und `:66`).

### 3. Übersetzung und Tests
- `scripts/check_strings.py`: fehlerfrei, acht Sprachen vollständig (je 357 Zeilen).
- Tests im Quelltext: 178 (18.12.), 228 (25.12.), heute 235. Entfernt wurden vier reine Gestaltungstests, zwei neue ersetzen sie. Keiner wurde abgeschwächt, mehrere sind strenger. Falsch ist nur die Erwartung unter N1.
- Regeln und Tabelle unter Linux übersetzt und mit mehreren hundert Zutaten geprobt, alte und neue Fassung verglichen. Die ganze App habe ich nicht übersetzt.

### 4. Offene Punkte der letzten Nachprüfung
Keine: Dies ist die erste Funktionsprüfung.

### 5. Funde für alle Apps
- C617.1 fehlt nicht nur hier: Der Kern liest Dateizeiten, unter den App-Angaben auf diesem Zweig hat sie nur GainPlate.
- Suche nach Wortteilen ohne Umlautpunkte trifft falsche Wörter („Blätter“ enthält „latte“). Betrifft jede App mit eingebauter Wortliste.

### 6. Nicht prüfbar
- Echte Lesung durch die KI (unscharf, gewölbt, fremde Schrift), Kauf, Erinnerungen, Umstieg alter Daten am Gerät.
- Ob der heutige Stand sich bauen lässt und alle Tests grün sind.
- Fachliche Richtigkeit der religiösen Einstufung (Gegenlesen steht aus).
- Wartet auf Fotos: Ergebnis je Zustand, Rest-Ablauf, Bezahlseite, größte Schrift.
