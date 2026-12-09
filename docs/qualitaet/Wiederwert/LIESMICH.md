# Wiederwert: Belegfotos

Nach `docs/MESSLATTE.md` (Regelzweig `claude/project-thread-cznay1`), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“.

Auslegung (Koordinator, 8.12.2026, `koordination/STATUS.md` auf `cznay1`): Belege zeigen den Stand, der in den Store geht – die
neue Oberfläche. Ihre Fotos bleiben verschlüsselt (`privat-`, nie offen im Repo); geprüft werden sie von Zugang 2 mit dem
Leser-Schlüssel. Offene Fotos der alten Oberfläche liegen zusätzlich unter `docs/screenshots/`, zählen aber nicht als Beleg
für die neue.

- **Code-Stand der Fotos:** `claude/project-thread-e4wcma` @ `bc677e77` (9.12.2026, nach PR 571 WW-0185 und Kern PR 564 Kamera-Farben).
  Das ist zugleich der letzte Code-Stand von `Apps/Wiederwert` (`git log -1 -- Apps/Wiederwert`); die Fotos sind neuer.
- **Fotolauf:** `screenshots.yml`, Lauf [48282910745](https://github.com/nielspiter/Neue-App/actions/runs/48282910745)
  (alle Jobs grün, zwei Foto-Teile), abgelegt mit Commit `df27905e` (9.12.2026, 11:07 UTC).
- **Verschlüsselter Teil:** `qa/privat/Wiederwert-1.enc` (30,0 MB, 50 Fotos; die Fotos beider Lauf-Teile zusammen abgelegt),
  Fotos `Wiederwert-privat-beleg-*.png`. Seit WW-0161 zusätzlich `privat-beleg-2b-kamera-groesste-schrift` (Kamera mit
  Datenschutz-Satz bei größter Schrift, zu Pflichtfoto 2).
- **Schalter:** `Apps/Wiederwert/screenshots.txt`, Block „Belegfotos der Messlatte“ (WW-0137 und Kern-Belege, PR 405 und 406).

| Nr. | Pflichtfoto (Messlatte) | Foto im verschlüsselten Teil | Code-Stand | Lauf | Inhalt geprüft (Zugang 2) |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `bc677e77` | 48282910745 | offen |
| 2 | Kamera mit Datenschutz-Satz (Satz seit WW-0138) | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | `bc677e77` | 48282910745 | offen |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `bc677e77` | 48282910745 | offen |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `bc677e77` | 48282910745 | offen |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `bc677e77` | 48282910745 | offen |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `bc677e77` | 48282910745 | offen |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `bc677e77` | 48282910745 | offen |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `bc677e77` | 48282910745 | offen |

Bis zum Prüfvermerk von Zugang 2 gilt je Zeile: **Foto vorhanden, Inhalt ungeprüft.**

Zusätzlich offen, alte Oberfläche (App-Store-Stand ab Werk, kein Beleg für die neue), gleicher Lauf: `docs/screenshots/`
`Wiederwert-3-zustimmung.jpg`, `-4-ergebnis.jpg`, `-4-ergebnis-ende.jpg`, `-6-profil.jpg`, `-7-bezahlseite.jpg`,
`-8-ergebnis-dunkel.jpg`, `-16b-ergebnis-groesste-schrift.jpg`.

**Prüfvermerk Zugang 2:** [Datum] – [je Nr. sichtbar ja/nein, Auffälligkeiten].

Gültig, bis neuer Code in `Apps/Wiederwert` eingemischt wird (Messlatte: „Fotos neuer als der letzte Code-Stand“). Danach
neuer Fotolauf und neue Zeilen.
