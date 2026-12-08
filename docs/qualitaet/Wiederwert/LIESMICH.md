# Wiederwert: Belegfotos

Nach `docs/MESSLATTE.md` (Regelzweig `claude/project-thread-cznay1`), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“.

Auslegung (Koordinator, 8.12.2026, `koordination/STATUS.md` auf `cznay1`): Belege zeigen den Stand, der in den Store geht – die
neue Oberfläche. Ihre Fotos bleiben verschlüsselt (`privat-`, nie offen im Repo); geprüft werden sie von Zugang 2 mit dem
Leser-Schlüssel. Offene Fotos der alten Oberfläche liegen zusätzlich unter `docs/screenshots/`, zählen aber nicht als Beleg
für die neue.

- **Code-Stand der Fotos:** `claude/project-thread-e4wcma` @ `5988c179` (8.12.2026, 12:19 UTC, WW-0144 bis WW-0151 eingemischt).
  Das ist zugleich der letzte Code-Stand von `Apps/Wiederwert` (`git log -1 -- Apps/Wiederwert`); die Fotos sind neuer.
- **Fotolauf:** `screenshots.yml`, Lauf [48058440160](https://github.com/nielspiter/Neue-App/actions/runs/48058440160)
  (alle Jobs grün, zwei Foto-Teile), abgelegt mit Commit `29066637` (8.12.2026, 13:10 UTC).
- **Verschlüsselter Teil:** `qa/privat/Wiederwert-1.enc` (32,7 MB; die Fotos beider Lauf-Teile zusammen abgelegt),
  Fotos `Wiederwert-privat-beleg-*.png`.
- **Schalter:** `Apps/Wiederwert/screenshots.txt`, Block „Belegfotos der Messlatte“ (WW-0137 und Kern-Belege, PR 405 und 406).

| Nr. | Pflichtfoto (Messlatte) | Foto im verschlüsselten Teil | Code-Stand | Lauf | Inhalt geprüft (Zugang 2) |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `5988c179` | 48058440160 | offen |
| 2 | Kamera mit Datenschutz-Satz (Satz seit WW-0138) | `privat-beleg-2-kamera` | `5988c179` | 48058440160 | offen |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `5988c179` | 48058440160 | offen |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `5988c179` | 48058440160 | offen |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `5988c179` | 48058440160 | offen |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `5988c179` | 48058440160 | offen |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `5988c179` | 48058440160 | offen |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `5988c179` | 48058440160 | offen |

Bis zum Prüfvermerk von Zugang 2 gilt je Zeile: **Foto vorhanden, Inhalt ungeprüft.**

Zusätzlich offen, alte Oberfläche (App-Store-Stand ab Werk, kein Beleg für die neue), gleicher Lauf: `docs/screenshots/`
`Wiederwert-3-zustimmung.jpg`, `-4-ergebnis.jpg`, `-4-ergebnis-ende.jpg`, `-6-profil.jpg`, `-7-bezahlseite.jpg`,
`-8-ergebnis-dunkel.jpg`, `-16b-ergebnis-groesste-schrift.jpg`.

**Prüfvermerk Zugang 2:** [Datum] – [je Nr. sichtbar ja/nein, Auffälligkeiten].

Gültig, bis neuer Code in `Apps/Wiederwert` eingemischt wird (Messlatte: „Fotos neuer als der letzte Code-Stand“). Danach
neuer Fotolauf und neue Zeilen.
