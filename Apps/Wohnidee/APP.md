# Wohnidee (Arbeitsname)

**Zweck:** Zimmer, Hausfassade oder Garten fotografieren, Stil wählen und Vorschläge für genau diesen Raum bekommen:
Farben, Möbel, Licht, Deko, mit Umsetzungsliste, grobem Preis und Fahrplan bis zum Nachher-Foto. Fenster, Türen und
Grundriss bleiben, wie sie sind. Leitbild: Home AI (HUBX), Abgleich AI Decor (`LEITBILD.md`).

**Zielgruppe:** Mieter und Eigentümer in Europa (DE, EN, FR, ES, IT, PT, NL, PL) vor Umzug, Renovierung oder Möbelkauf.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.wohnidee` (Vorschlag) |
| Proxy-ID | `interior` (`proxy/src/recipes/interior.ts`, neu) |
| Abos | `wohnidee.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `wohnidee.premium.monthly` (5,99 €); kein Wochenabo (Messlatte A4) |
| Gratis | 3 Vorschläge; Meine Räume, Fahrplan, Teilen ohne Abo |
| Aufbau | schwebende Pille mit Kamera rechts, Fragebogen mit Balken, Kacheln, mittig, kurze Begrüßung → sofort erstes Foto, Bezahlseite „Vergleich“, Analyse ruhig (Foto, Satz, Balken), ohne Kamerarahmen, Fahrplan als Punkte-Leiste, gefüllte Karten, Kapsel-Knöpfe mit Verlauf, gruppierter Hintergrund, Serifenschrift fett. Abstand zu jeder vergebenen Zeile in `docs/VARIANTEN.md`: 9 von 15 (Skript 14.12.) |
| Farben | Grunddesign „Pflaume & Rosé“ (Empfehlung, Entwurfsseite Fassung 3): Pflaume `#7A2E63`, Rosé `#E58C8A`, Hellrosa `#FBF4F1`; bis zur Wahl des Inhabers |
| Bereiche | Ideen (Werkzeuge) · Meine Räume · (Kamera) · Fahrplan · Profil |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (Wie das iPhone + 8) |

## Eigener Nutzen (Apple 4.3)
- Raumtreue: Ergebnis nennt, was erhalten bleibt (Fenster, Türen, Heizkörper, Schrägen).
- Umsetzungsliste: je Schritt selbst machbar ja/nein, Preis von–bis, Reihenfolge; Budget-Regler 100 € / 500 € / 2.000 € / frei.
- Fahrplan „Vom Foto zum fertigen Raum“ mit Abhaken und Nachher-Foto.
- Abgrenzung: Leichtraum (Ausmisten), Wandklar (Schimmel), Fundwert (Möbelwert) – Wohnidee gestaltet, bewertet nicht.

## Datenblatt
Raumfoto(s), bei „Stil aus einem Foto“ das Vorbild-Bild, Stil, Raumtyp, Budget, Sprache gehen beim Tipp auf „Vorschlag machen“ an den Proxy und von dort an die KI; nichts
wird gespeichert. Alles andere bleibt auf dem iPhone.
