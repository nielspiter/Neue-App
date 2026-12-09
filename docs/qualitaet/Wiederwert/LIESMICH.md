# Wiederwert: Belegfotos

Nach `docs/MESSLATTE.md` (Regelzweig `claude/project-thread-cznay1`), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“.

Auslegung (Koordinator, 8.12.2026, `koordination/STATUS.md` auf `cznay1`): Belege zeigen den Stand, der in den Store geht – die
neue Oberfläche. Ihre Fotos bleiben verschlüsselt (`privat-`, nie offen im Repo); geprüft werden sie von Zugang 2 mit dem
Leser-Schlüssel. Offene Fotos der alten Oberfläche liegen zusätzlich unter `docs/screenshots/`, zählen aber nicht als Beleg
für die neue.

- **Code-Stand der Fotos:** `claude/project-thread-e4wcma` @ `c33cfcf1` (9.12.2026, nach PR 535 und 536; Kern mit PR 532).
  Das ist zugleich der letzte Code-Stand von `Apps/Wiederwert` (`git log -1 -- Apps/Wiederwert`); die Fotos sind neuer.
- **Fotolauf:** `screenshots.yml`, Lauf [48207402311](https://github.com/nielspiter/Neue-App/actions/runs/48207402311)
  (alle Jobs grün, zwei Foto-Teile), abgelegt mit Commit `0b95e8c1` (9.12.2026, 02:15 UTC).
- **Verschlüsselter Teil:** `qa/privat/Wiederwert-1.enc` (36,3 MB; die Fotos beider Lauf-Teile zusammen abgelegt),
  Fotos `Wiederwert-privat-beleg-*.png`. Seit WW-0161 zusätzlich `privat-beleg-2b-kamera-groesste-schrift` (Kamera mit
  Datenschutz-Satz bei größter Schrift, zu Pflichtfoto 2).
- **Schalter:** `Apps/Wiederwert/screenshots.txt`, Block „Belegfotos der Messlatte“ (WW-0137 und Kern-Belege, PR 405 und 406).

| Nr. | Pflichtfoto (Messlatte) | Foto im verschlüsselten Teil | Code-Stand | Lauf | Inhalt geprüft (Zugang 2) |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `c33cfcf1` | 48207402311 | offen |
| 2 | Kamera mit Datenschutz-Satz (Satz seit WW-0138) | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | `c33cfcf1` | 48207402311 | offen |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `c33cfcf1` | 48207402311 | offen |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `c33cfcf1` | 48207402311 | offen |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `c33cfcf1` | 48207402311 | offen |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `c33cfcf1` | 48207402311 | offen |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `c33cfcf1` | 48207402311 | offen |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `c33cfcf1` | 48207402311 | offen |

Bis zum Prüfvermerk von Zugang 2 gilt je Zeile: **Foto vorhanden, Inhalt ungeprüft.**

Zusätzlich offen, alte Oberfläche (App-Store-Stand ab Werk, kein Beleg für die neue), gleicher Lauf: `docs/screenshots/`
`Wiederwert-3-zustimmung.jpg`, `-4-ergebnis.jpg`, `-4-ergebnis-ende.jpg`, `-6-profil.jpg`, `-7-bezahlseite.jpg`,
`-8-ergebnis-dunkel.jpg`, `-16b-ergebnis-groesste-schrift.jpg`.

**Prüfvermerk Zugang 2:** [Datum] – [je Nr. sichtbar ja/nein, Auffälligkeiten].

Gültig, bis neuer Code in `Apps/Wiederwert` eingemischt wird (Messlatte: „Fotos neuer als der letzte Code-Stand“). Danach
neuer Fotolauf und neue Zeilen.
