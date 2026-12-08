# GainPlate: Belegfotos (MESSLATTE „Belegfotos“ 1–8, Teil B, Bildpaare)

Neue Oberfläche, Stufe 2 (`-newSurface YES -surfaceStage2 YES`), Beispieldaten, Simulator.

| Feld | Wert |
| --- | --- |
| Fotolauf | GitHub Actions „Bildschirmfotos“, Lauf 48063147429, Versuch 2 (8.12.2026, abgelegt mit `f279db47`) |
| Code-Stand | `6345e656` auf `claude/project-thread-rszyxa` (nach GP-0219, letzter App-Code vor den Fotos) |
| Auswahl | `[fotos:privat-s2-beleg-,privat-s2-foto-ergebnis-,privat-s2-xxl-,privat-s2-eintragen-s2-hell,privat-schutz-]` und die Bildpaare aus `Z2GesamtBildpaare.fotoAuswahl` |
| Ablage | verschlüsselt: `qa/privat/GainPlate-auswahl-1.enc` (89 Fotos, ein Teil) (nicht veröffentlichte Oberfläche, nie nach `docs/screenshots`) |
| Prüfstand | **Foto vorhanden, Inhalt ungeprüft.** Den Schlüssel zum Lesen hat dieser Zugang nicht. Was je Foto zu sehen sein muss: `Apps/GainPlate/Sources/Z2BelegChecklist.swift` (`mussZeigen`). |
| Vorgänger | Lauf 48023305149 am Stand `d2d517e6` (abgelöst; damals ohne Korrektur-Blatt, Abschnitte, dunkel/XXL je Belegfoto, Teil B) |

## Pflichtfotos

Zuordnung im Code: `Sources/Z2BelegShots.swift` (`pflichtfotos`), Tests `Z2Gp0199BelegShotsTests`, `Z2Gp0206…`, `Z2Gp0207…`, `Z2Gp0209…`.

| Nr. | Pflichtfoto | Fotos (Namen in `screenshots.txt`) | Prüfstand |
| --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-s2-beleg-1-zustimmung` | Foto vorhanden, Inhalt ungeprüft |
| 2 | Kamera mit Datenschutz-Satz | `privat-s2-beleg-2-kamera` (Satz aus GP-0201/GP-0205: einheitlicher Satz, Datenblatt-Fakten, Zusatz zum KI-Dienst) | Foto vorhanden, Inhalt ungeprüft |
| 3 | ganzes Ergebnis bis zum Ende | `privat-s2-foto-ergebnis-s2-hell`, `…-hell-2-posten`, `…-hell-3-ende` (GP-0209) | Foto vorhanden, Inhalt ungeprüft |
| 4 | Ergebnis korrigieren | `privat-s2-beleg-4-korrigieren` (Blatt „Mahlzeit ergänzen“, GP-0206) | Foto vorhanden, Inhalt ungeprüft |
| 5 | Profil mit „Abo kündigen“ | `privat-s2-beleg-5-abo` | Foto vorhanden, Inhalt ungeprüft |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-s2-beleg-6-bezahlseite` | Foto vorhanden, Inhalt ungeprüft |
| 7 | dunkle Darstellung | `privat-s2-foto-ergebnis-s2-dunkel`, `privat-s2-beleg-dunkel-1…6` (GP-0207) | Foto vorhanden, Inhalt ungeprüft |
| 8 | größte Schrift | `privat-s2-xxl-*`, `privat-s2-beleg-xxl-1…6` (GP-0207; große Zahlen wachsen seit GP-0214) | Foto vorhanden, Inhalt ungeprüft |

## Teil B (B1)

Zuordnung: `Sources/Z2BelegShotsTeilB.swift`, Test `Z2Gp0212BelegTeilBTests`.

| Punkt | Fotos | Prüfstand |
| --- | --- | --- |
| B1.1 Fett-Frage, Portion | `privat-s2-foto-ergebnis-s2-hell`, `privat-s2-beleg-4-korrigieren` | Foto vorhanden, Inhalt ungeprüft |
| B1.3 schnell nachtragen ohne Foto | `privat-s2-eintragen-s2-hell` | Foto vorhanden, Inhalt ungeprüft |
| B1.4 Essstörungs-Hilfe (Schutzfall) | `privat-schutz-heute-s2`, `privat-schutz-foto-ergebnis-s2`, `privat-schutz-plan-s2` | Foto vorhanden, Inhalt ungeprüft |

## Bildpaare Stufe 1 / Stufe 2 (D243, Grundlage für das zweite Urteil D214)

`Sources/Z2GesamtBildpaare.swift`, Test `Z2Gp0073GesamtBildpaareTests`: 12 Seiten je hell und dunkel. Ohne Startargument
(Durchklick am Gerät): Tagesübersicht, eigene Formulare.

## Grenzen

- „Foto vorhanden“ heißt nur: Der Lauf hat die Datei erzeugt, sie liegt verschlüsselt im Repo. Ob ein Bild den verlangten
  Inhalt zeigt, belegt erst das Ansehen durch einen Zugang mit Leseschlüssel (Prüfliste `mussZeigen`).
- Für private Belegfotos fehlt in der Messlatte eine Ablageregel (nur verschlüsselt, nicht unter `docs/qualitaet/`); bis zur
  Klärung im Messlatten-Strang ist diese Datei der Verweis.
- Jeder spätere Code, der einen dieser Bildschirme ändert, braucht einen neuen Lauf mit derselben Auswahl. Für die Messlatte
  zählt der Foto-Stand `6345e656`. Danach eingemischt: GP-0220 (PR 456, Nährwerte aus Open Food Facts), GP-0221
  (PR 457, Schweizer Zahlen in kJ) und GP-0222 (PR 458, Wochen-Abgleich); GP-0220 und GP-0221 ändern keinen dieser Belegbildschirme.
  **Berichtigung:** GP-0222 ändert, wann der Wochen-Abgleich als fällig gilt; das kann den Vorschlag auf „Fortschritt“
  verändern, und „Fortschritt“ ist in größter Schrift Teil von Belegfoto 8 (`privat-s2-xxl-fortschritt`). Dieses Foto
  ist darum nicht sicher am Stand; ein neuer Lauf mit derselben Auswahl behebt das.
