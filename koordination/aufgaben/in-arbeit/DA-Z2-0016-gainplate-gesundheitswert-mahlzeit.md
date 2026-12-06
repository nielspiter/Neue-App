# DA-Z2-0016 GainPlate: Gesundheitswert je Mahlzeit (Cal-AI-Gleichstand)

| Feld | Inhalt |
| --- | --- |
| Ziel | Nach YouTube-Recherche (PR 265): Cal AI zeigt je Mahlzeit einen Gesundheitswert 1–10 (auch im fertigen Plan). GainPlate bekommt einen eigenen, erklärten Wert je Mahlzeit aus vorhandenen Nährwerten (Regel in eigener Datei mit Tests, Erklärseite), ruhige Farben, kein Rot. Im Schutzfall und zahlenarm NIE (ProtectionGate), beim Abnehmen kein Lob für wenig Essen (G-A6). |
| Abnahmekriterien | Nur Apps/GainPlate; Stufe 2 über SurfaceStyle.isStage2; Farben/Maße nur style, Bewegung Z2Motion; eigene Texte DE+EN; Tests; X-Endprüfung (Essstörungs-Schutz) vor Übergabe. |
| Eingaben | rszyxa Kopf; PR 265; Zwischenziel Cal AI zu 100 % |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Opus-Helfer gebaut; Zugang 2 geprüft und X-Prüfung (Essstörungs-Schutz) selbst 23:07 UTC |
| Ergebnis | PR 267 (Basis rszyxa, nur Apps/GainPlate, 7 Dateien, +505). CI ec95ae34: App bauen (GainPlate) 2× grün (1909 bzw. 1943 Tests, 0 failures). Regel nur aus Anteilen (Start 5, Eiweiß bis +3, Fett ±1, Ballaststoffe/Zucker/ges. Fett nur wenn bekannt), Menge zählt nie (Test halbe bis dreifache Menge), keine Zahl bei fehlenden Werten, <15 kcal, Tages-Summe, Fastentag. X-Prüfung: Zugang isAvailable verlangt Stufe 2 + !gate.protection + !gate.numberFree + ProtectionGate.showsNumbers; beide Aufrufer (MealResultView, DiaryView) nutzen ihn; Farben nur style, kein Rot; Erklärtext „Weniger essen macht den Wert nicht besser“. Bestanden. Offen: Wort „Gesundheitswert“ (Niels-Geschmack), nicht im Plan, Gerät ungesehen. |
