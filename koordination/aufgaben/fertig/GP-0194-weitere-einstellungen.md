# GP-0194 GainPlate: „Weitere Einstellungen“ in Stufe 2 (Regel „keine Funktion fällt weg“, Messlatte Top 4)

| Feld | Inhalt |
| --- | --- |
| Ziel | Viele Einstellungen der alten Oberfläche hatten in Stufe 2 keinen Weg: Mein Ziel (Programm, Trainingstage, Phase und Sperre), Feineinstellungen, Mein Essen (Wochenplan, „Das esse ich nicht“, eigene Lebensmittel), Verbindungen (Siri), Eintragen (Alkohol). 38 Texte verwiesen trotzdem auf „Plan › …“. Neu: Zeile „Weitere Einstellungen“ unter Profil › Einstellungen mit diesen Seiten, gruppiert wie bisher. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; dieselben Schutzregeln wie `SettingsIndex`; jede sichtbare Plan-Seite ist direkt im Profil oder hier; nichts doppelt; DE+EN; Test `Z2Gp0194MoreSettingsTests`; CI grün. Folgepaket: Stufe-2-Fassungen der 38 „Plan ›“-Texte mit dem neuen Weg. |
| Eingaben | Selbstbewertung Messlatte 8.12. (Top 4), D29, Kaskade GP-0168. |
| Klasse und Modell | M |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0194-wege-stufe2` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/370 zusammengeführt 8.12.2026 05:44 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.
- 8.12.2026 05:44 UTC: PR 370 zusammengeführt.
