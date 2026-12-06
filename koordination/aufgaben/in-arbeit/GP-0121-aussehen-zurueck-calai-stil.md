# GP-0121 GainPlate: Stufe-2-Aussehen zurück auf den Cal-AI-Stil (Funktionen bleiben)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die TestFlight-Fassung sieht wieder im Stil von Cal AI aus (Stufe 1, nahe Fassung), mit nur leichten Verbesserungen; alle Funktionen hinter Stufe 2 bleiben. Regel Niels 6.12.2026, `koordination/zugang2/apps/GainPlate.md` Abschnitt „Zwischenziel Cal AI zu 100 %“. |
| Abnahmekriterien | In `Apps/GainPlate/Sources/Design/SurfaceStyle.swift` die Werte von `stage2` auf die Stufe-1-Werte setzen: Farben (Hintergrund, Karte, Hauptknopf schwarz/weiß, Text, Nährwert-Farben wie Stufe 1), `cardRadius` 20, `buttonRadius` 28, `buttonShape .capsule`, `cardStyle` Schatten statt Rand, `buttonHeight` 56. Behalten (leichte Verbesserungen): `numberDesign .rounded`, Kontrast-Grau für Nebentext (neutral wie Stufe 1, aber ≥ 4,5:1, `SurfaceContrastTests` grün), `fatRingTrackOpacity` nur falls nötig für Ring-Kontrast. Der Schalter `surfaceStage2` und `isStage2` bleiben unverändert (sonst fallen Funktionen weg). `Z2Plate` (Teller statt Ring) bleibt aus, Startargument darf bleiben. Feste Farben in Z2*/New*-Ansichten, die an der Stufe-2-Farbwelt hängen, auf `style` umstellen. Tests: Kontrast hell/dunkel, Gleichstand-Test D259 grün. Bildpaare Stufe 1 / neu (privat) für Heute, Foto-Ergebnis, Fortschritt, Profil. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern, Bezahlseite, `Estimate.swift` nicht ändern. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar, vor GP-0114 ff. bevorzugt) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Übernahme GainPlate-Strang |
| Ergebnis | Geliefert 2026-12-06 17:27 UTC: PR https://github.com/nielspiter/Neue-App/pull/218 (Kopf 80e58a92). SurfaceStyle.stage2 auf Stufe-1-Werte (Farben, Karte 20, Knopf 28 Kapsel, Schatten statt Rand, Höhe 56, Fett-Spur 0,2); behalten: gerundete Zahlen, Nebentext-Grau hell 0x65656A und KH-Farbe hell 0xBA801C (sonst Kontrast unter 4,5:1 bzw. 2,07:1); dunkel wie Stufe 1. Tests mit alten Stufe-2-Werten begründet angepasst (nichts gelöscht), Test stage2 ≠ stage1 sichert den Schalter. 16 private Bildpaare. CI „App bauen (GainPlate)“ grün, 1705 Tests, 0 Fehler (Log von Zugang 2 gelesen). |

Angelegt von Zugang 1 (Koordinator) am 6.12.2026. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
