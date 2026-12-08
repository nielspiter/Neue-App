# GainPlate: Belegfotos (MESSLATTE „Belegfotos“ 1–8)

Neue Oberfläche, Stufe 2 (`-newSurface YES -surfaceStage2 YES`), Beispieldaten, Simulator.

| Feld | Wert |
| --- | --- |
| Fotolauf | GitHub Actions „Bildschirmfotos“, Lauf 48023305149 (8.12.2026) |
| Code-Stand | `d2d517e6` auf `claude/project-thread-rszyxa` (= GP-0201, letzter App-Code vor den Fotos) |
| Auswahl | `[fotos:privat-s2-beleg-,privat-s2-foto-ergebnis-,privat-gp0152-eintrag-detail-,privat-s2-xxl-]`, 18 Fotos |
| Ablage | verschlüsselt: `qa/privat/GainPlate-auswahl-1.enc` (nicht veröffentlichte Oberfläche, nie nach `docs/screenshots`) |
| Prüfstand | **Foto vorhanden, Inhalt ungeprüft.** Den Schlüssel zum Lesen hat dieser Zugang nicht; ein Blick auf die Bilder steht aus. |

## Pflichtfotos

Zuordnung wie im Code: `Apps/GainPlate/Sources/Z2BelegShots.swift` (`pflichtfotos`), Test `Z2Gp0199BelegShotsTests`.

| Nr. | Pflichtfoto | Foto (Name in `screenshots.txt`) | Teil | Stand | Lauf | Prüfstand |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-s2-beleg-1-zustimmung` | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 2 | Kamera mit Datenschutz-Satz | `privat-s2-beleg-2-kamera` (eigener Satz aus GP-0201) | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 3 | ganzes Ergebnis bis zum Ende | `privat-s2-foto-ergebnis-s2-hell` | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 4 | Ergebnis korrigieren | `privat-gp0152-eintrag-detail-s2-hell` | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 5 | Profil mit „Abo kündigen“ | `privat-s2-beleg-5-abo` | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-s2-beleg-6-bezahlseite` | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 7 | dunkle Darstellung | `privat-s2-foto-ergebnis-s2-dunkel` (dazu `privat-gp0152-eintrag-detail-s2-dunkel`) | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |
| 8 | größte Schrift | `privat-s2-xxl-*` (heute, wasser-blatt, eintragen, fortschritt, profil, bmi) | GainPlate-auswahl-1.enc | d2d517e6 | 48023305149 | Foto vorhanden, Inhalt ungeprüft |

Im Teil liegen außerdem die Stufe-1-Gegenstücke (`*-s1-hell`, `*-s1-dunkel`) zum Vergleich.

## Grenzen

- „Foto vorhanden“ heißt: Der Lauf hat die Datei erzeugt und sie liegt verschlüsselt im Repo. Ob jedes Bild den
  verlangten Inhalt zeigt (etwa den Satz auf der Kamera oder den Preis auf der Bezahlseite), ist erst nach dem Ansehen
  durch einen Zugang mit Leseschlüssel belegt. Bis dahin zählen die Punkte nicht als „Foto belegt“.
- Nach den Fotos kam noch App-Code dazu: GP-0202 (PR 413, Seite „Wünsche“ im Einstieg der Stufe 2 aus). Er ändert
  nur den Fragebogen, keinen der acht Bildschirme oben. Für jeden späteren Code, der einen dieser Bildschirme ändert,
  ist ein neuer Lauf mit derselben Auswahl nötig (Regel: Fotos neuer als der Code).
- Der volle Satz aller Fotos (316, Lauf 47996121281) liegt getrennt als `qa/privat/GainPlate-1.enc` bis `-3.enc`.
