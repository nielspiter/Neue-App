# GP-0131 GainPlate: Eintragen wie Cal AI: Plus-Menü, Training, Suche, Mengen, Eintrag-Detail

| Feld | Inhalt |
| --- | --- |
| Ziel | Inventar Nr. 49 Plus-Menü als Kacheln; Nr. 51 Training-Art mit „Beschreiben“ (Text, KI schätzt) und „Manuell“; Nr. 52 Intensität per Schieber und Dauer-Chips; Nr. 53 Ergebnis mit änderbaren kcal; Nr. 57 Suche mit Vorschlägen und Leiste „Manuell hinzufügen / Sprechen“ über der Tastatur; Nr. 61 Lebensmittel-Detail mit „Weitere Nährwerte“; Nr. 62 Portion als Zahlfeld mit Bruchteil; Nr. 63 „Zurücksetzen“ auf den Ursprungswert (Ursprungswert speichern); Nr. 74 Eintrag-Detail mit Umschalter Portion/g/oz. Anlass: Niels 6.12.2026 ~17:15 UTC: „Ich will nicht die 10.000. Liste, sondern dass es fertig wird.“ Zwischenziel „Cal AI zu 100 %“ (`koordination/zugang2/apps/GainPlate.md`). |
| Abnahmekriterien | Nur neue Oberfläche, Aussehen nach Stufe 1 (GP-0121), Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte oder Bilder, keine erfundenen Zahlen. Tests. Bildpaare privat. Keine neue Liste und kein Bericht: bauen. Ein PR je Paket, gern in Teil-PRs. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Lückenliste mit Codestellen: `koordination/projektordner/gainplate/neuaufbau/abgleich-calai-6-12.md` Abschnitt 3 und 4, Bildschirmbeschreibung: `calai-bildschirm-inventar.md` (cznay1). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | GP-0121 (Aussehen) zuerst; Pakete, die dieselbe Datei ändern, nacheinander. |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 17:37 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 17:20 UTC. Ersetzt das zurückgezogene Listen-Paket GP-0130. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
