# Rezeptheft (Arbeitsname)

**Zweck:** Rezepte aus Instagram, TikTok, YouTube, Webseiten, Kochbüchern und Notizen an einem Ort sammeln, die Woche
planen und daraus eine Einkaufsliste bekommen, die gleiche Zutaten zusammenzählt. Alles auf dem iPhone, ohne Konto.

**Zielgruppe:** Menschen, die zu Hause kochen und Rezepte online sammeln (DACH, GB/IE, FR, ES, IT, PT, NL, PL).

**Leitbild:** ReciMe (Menü und Abläufe wie dort, Aussehen, Name und Texte eigen; `LEITBILD.md`, `SOLL.md`).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.rezeptheft` (Teilen-Erweiterung `com.nielspiter.rezeptheft.share`) |
| Proxy-ID | keine (keine KI-Auswertung, nichts verlässt das Gerät) |
| Abos | `rezeptheft.premium.yearly` 35,99 € (7 Tage Test), `rezeptheft.premium.monthly` 5,49 € (kein Wochenabo) |
| Gratis | 5 Importe pro Woche (nur gelungene zählen); von Hand schreiben, Kochbücher, Plan, Einkaufsliste, Kochmodus unbegrenzt |
| Plus | unbegrenzte Importe, Foto/Kochbuch-Seite und Bildschirmfoto lesen, Widget (später), eigene Gänge-Reihenfolge |
| Aufbau | Leiste mit Plus-Knopf in der Mitte, Fragebogen in Abschnitten, Kacheln, mittig, Fragen → App, Bezahlseite „ruhig“, Ring beim Lesen, runder Rahmen, Punkte-Leiste, umrandete Karten, runde Knöpfe mit Verlauf, gruppierter Hintergrund, Serifenschrift sehr fett (`SOLL.md` §10) |
| Farben | Tomate `#C2553A`, Basilikum `#3F6B4A`, Papier `#FBF7F0` |
| Bereiche | Start · Kochbücher · (+) · Plan · Einkauf; Profil oben rechts |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Auswahl im Profil („Wie das iPhone“ + 8) |

## Eigener Nutzen (Apple 4.3)
- Einkaufsliste zählt gleiche Zutaten über Rezepte zusammen und rechnet Einheiten um (g/kg, ml/l, EL/TL, Tassen).
- „Habe ich immer“-Vorrat: Grundzutaten erscheinen nie wieder auf der Liste.
- Rezepte lesen ohne Server: Rezept-Daten der Webseite und Apple-Texterkennung auf dem iPhone.
- Abgrenzung zu Restlos (ruht, Reste-Rezepte aus Vorrat per Foto-KI) und GainPlate (Kalorien): keine KI, kein Kalorienzählen;
  Rezeptsammlung + Wochenplan + Einkauf.

## Datenblatt
Gespeichert nur auf dem iPhone. An uns oder eine KI geht **nichts**. Beim Import eines Links lädt das iPhone nur diese eine
Webseite und ihr Rezeptbild (wie ein Browser). Texterkennung mit Apple Vision auf dem Gerät. Käufe über Apple.
Datenschutz-Angabe im App Store: „Keine Daten erfasst“.

## Offene Punkte (Niels)
- Name „Rezeptheft“ ist ein Arbeitsname: vor dem Start prüfen, ob er frei ist.
- App-ID, App in App Store Connect und die zwei Abos anlegen (`docs/EINRICHTUNG.md`), erst bei der Einreichung.
