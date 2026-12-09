# GainPlate: Belegfotos (MESSLATTE „Belegfotos“ 1–8, Teil B, Bildpaare)

Neue Oberfläche, Stufe 2 (`-newSurface YES -surfaceStage2 YES`), Beispieldaten, Simulator.

| Feld | Wert |
| --- | --- |
| Fotolauf | GitHub Actions „Bildschirmfotos“, Lauf 48190145779 (8.12./9.12.2026, abgelegt mit `2a512c2d`; Vorlauf 48189990381 vom Koordinator abgebrochen, weil danach noch PR 520 kam) |
| Code-Stand | `92444a54` auf `claude/project-thread-rszyxa` (nach GP-0258 „Kamera ohne Wege-Reihe bei den Bedienungshilfen-Größen“, PR 518, und Doku GP-0259; zwischen Lauf-Stand und Ablage nur Doku, PR 522) |
| Auswahl | `[fotos:privat-s2-beleg-,privat-s2-foto-ergebnis-,privat-s2-xxl-,privat-s2-eintragen-s2-hell,privat-schutz-,privat-gp0152-gewichtsverlauf-s2-,privat-d291-erinnerungen-s2-]` und die Bildpaare aus `Z2GesamtBildpaare.fotoAuswahl` |
| Ablage | verschlüsselt: `qa/privat/GainPlate-auswahl-1.enc` (101 Fotos, ein Teil; Anzahl und alle Belegnamen im Protokoll geprüft) (nicht veröffentlichte Oberfläche, nie nach `docs/screenshots`) |
| Prüfstand | **Foto vorhanden, Inhalt ungeprüft.** Den Schlüssel zum Lesen hat dieser Zugang nicht. Was je Foto zu sehen sein muss: `Apps/GainPlate/Sources/Z2BelegChecklist.swift` (`mussZeigen`, seit GP-0234 für alle Nummern 1–8; Kern-Texte in `kernZeigt`). Den Leseschlüssel hat Zugang 2; die Sichtprüfung ist dort beantragt. |
| Vorgänger | Lauf 48175146681 am Stand `5725ecac` (abgelöst; damals XXL-Kamera noch mit Wege-Reihe, vor GP-0258); davor 48134594068, 48116867167, 48081453466, 48063147429, 48023305149 |

## Pflichtfotos

Zuordnung im Code: `Sources/Z2BelegShots.swift` (`pflichtfotos`), Tests `Z2Gp0199BelegShotsTests`, `Z2Gp0206…`, `Z2Gp0207…`, `Z2Gp0209…`.

| Nr. | Pflichtfoto | Fotos (Namen in `screenshots.txt`) | Prüfstand |
| --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-s2-beleg-1-zustimmung` | Foto vorhanden, Inhalt ungeprüft |
| 2 | Kamera mit Datenschutz-Satz | `privat-s2-beleg-2-kamera` (Satz aus GP-0201/GP-0205: einheitlicher Satz, Datenblatt-Fakten, Zusatz zum KI-Dienst; seit GP-0245 mit der Reihe Strichcode, Suchen, Gemerkte unter dem Auslöser, sofern die Kamera-Vorschau des Kerns sie zeigt) | Foto vorhanden, Inhalt ungeprüft |
| 3 | ganzes Ergebnis bis zum Ende | `privat-s2-foto-ergebnis-s2-hell`, `…-hell-2-posten`, `…-hell-3-ende` (GP-0209; Quelle und Stand am Ende seit GP-0225) | Foto vorhanden, Inhalt ungeprüft |
| 4 | Ergebnis korrigieren | `privat-s2-beleg-4-korrigieren` (Blatt „Mahlzeit ergänzen“, GP-0206) | Foto vorhanden, Inhalt ungeprüft |
| 5 | Profil mit „Abo kündigen“ | `privat-s2-beleg-5-abo` | Foto vorhanden, Inhalt ungeprüft |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-s2-beleg-6-bezahlseite` | Foto vorhanden, Inhalt ungeprüft |
| 7 | dunkle Darstellung | `privat-s2-foto-ergebnis-s2-dunkel`, `…-dunkel-2-posten`, `…-dunkel-3-ende`, `privat-s2-beleg-dunkel-1…6` (GP-0207, GP-0226) | Foto vorhanden, Inhalt ungeprüft |
| 8 | größte Schrift | `privat-s2-xxl-*` (darunter `privat-s2-xxl-ergebnis-1-oben`, `-2-posten`, `-3-ende`), `privat-s2-beleg-xxl-1…6` (GP-0207, GP-0226; große Zahlen wachsen seit GP-0214) | Foto vorhanden, Inhalt ungeprüft |

## Teil A (Punkte mit Foto-Beleg)

Zuordnung: `Sources/Z2BelegShotsTeilA.swift`, Test `Z2Gp0227BelegTeilATests`.

| Punkt | Fotos | Prüfstand |
| --- | --- | --- |
| A14 ein klarer Hauptschritt im Ergebnis | `privat-s2-foto-ergebnis-s2-hell`, `…-hell-3-ende` | Foto vorhanden, Inhalt ungeprüft |
| A15 Verlauf und Erinnerung | `privat-gp0152-gewichtsverlauf-s2-hell`, `privat-d291-erinnerungen-s2-hell` | Foto vorhanden, Inhalt ungeprüft |
| A17 Datenschutz-Satz vor dem Foto; Export ohne Abo | `privat-s2-beleg-2-kamera`, `privat-s2-beleg-a-daten-gratis` (ohne Abo, GP-0232) | Foto vorhanden, Inhalt ungeprüft |
| A21 Zustimmung vor dem ersten Foto, Rücknahme unter Daten | `privat-s2-beleg-1-zustimmung`, `privat-s2-beleg-a-daten` | Foto vorhanden, Inhalt ungeprüft |

## Teil B (B1)

Zuordnung: `Sources/Z2BelegShotsTeilB.swift`, Test `Z2Gp0212BelegTeilBTests`; Prüfliste je Foto `Sources/Z2BelegChecklistTeilB.swift` (GP-0230).

| Punkt | Fotos | Prüfstand |
| --- | --- | --- |
| B1.2 gemischte Gerichte unsicherer | `privat-s2-beleg-b2-gemischt` (Haferbrei, Werte aus `BasicFoods`, GP-0233) | Foto vorhanden, Inhalt ungeprüft |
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
  zählt der Foto-Stand `92444a54`; zwischen ihm und der Ablage `2a512c2d` liegt kein App-Code (nur PR 522 unter `docs/gainplate/`).
  Alle 101 Namen stehen im Protokoll, dieselben wie im Vorlauf, darunter `privat-s2-beleg-xxl-2-kamera` (jetzt ohne Wege-Reihe,
  GP-0258). Die Fotos sind damit neuer als der App-Code (Bedingung 2 der Messlatte „Belegfotos“ erfüllt), aber weiter ungesehen
  (Bedingung 1).
- **Nachtrag 9.12.2026 (Kern, PR 525, nach der Ablage):** Der Kern begrenzt den Datenschutz-Satz an der Kamera bei sehr großer
  Schrift und macht ihn scrollbar (`CaptureView.swift`, ohne neuen Text). Betroffen ist nur `privat-s2-beleg-xxl-2-kamera`. Für
  alle anderen Fotos gilt Bedingung 2 weiter. Der nächste Fotolauf mit derselben Auswahl erneuert das XXL-Kamerafoto; dazu
  kommen dann die neuen Fotos aus GP-0261 (`privat-gp0261-`, Store-Bilder 5 und 7), die mit PR 523 ebenfalls nach der Ablage
  eingemischt wurden.
