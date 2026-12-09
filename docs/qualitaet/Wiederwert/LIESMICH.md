# Wiederwert: Belegfotos

Nach `docs/MESSLATTE.md` (Regelzweig `claude/project-thread-cznay1`), Abschnitt „Belegfotos (Pflicht ab Fassung 2.1)“.

Auslegung (Koordinator, 8.12.2026, `koordination/STATUS.md` auf `cznay1`): Belege zeigen den Stand, der in den Store geht – die
neue Oberfläche. Ihre Fotos bleiben verschlüsselt (`privat-`, nie offen im Repo); geprüft werden sie von Zugang 2 mit dem
Leser-Schlüssel. Offene Fotos der alten Oberfläche liegen zusätzlich unter `docs/screenshots/`, zählen aber nicht als Beleg
für die neue.

- **Code-Stand der Fotos:** `claude/project-thread-e4wcma` @ `c02117ed` (9.12.2026, nach PR 577 WW-0188 und Kern PR 575 Bedienhilfen
  Runde 4: feste Leisten auf Bezahlseite und Zustimmung undurchsichtig, Kamera-Beschreibungsfeld mit Namen und bis 3 Zeilen; danach nur
  CI PR 581). Nach der Ablage eingemischt: PR 583 WW-0189 (Profil-Überschrift „Verkaufen“ lesbar) – das Profil-Foto (Pflichtfoto 5)
  ist darum älter als der Code; der nächste Fotolauf holt es nach.
- **Fotolauf:** `screenshots.yml`, Teil 2 aus Lauf [48316282511](https://github.com/nielspiter/Neue-App/actions/runs/48316282511),
  Teil 1 aus Lauf [48348170789](https://github.com/nielspiter/Neue-App/actions/runs/48348170789) (Teil 1 bekam vorher viermal keinen
  Mac), gleicher Code-Stand, abgelegt mit Commit `1985f499` (9.12.2026, 17:01 UTC).
- **Verschlüsselter Teil:** `qa/privat/Wiederwert-1.enc` (29,4 MB, 50 Fotos; die Fotos beider Lauf-Teile zusammen abgelegt),
  Fotos `Wiederwert-privat-beleg-*.png`. Seit WW-0161 zusätzlich `privat-beleg-2b-kamera-groesste-schrift` (Kamera mit
  Datenschutz-Satz bei größter Schrift, zu Pflichtfoto 2).
- **Schalter:** `Apps/Wiederwert/screenshots.txt`, Block „Belegfotos der Messlatte“ (WW-0137 und Kern-Belege, PR 405 und 406).

| Nr. | Pflichtfoto (Messlatte) | Foto im verschlüsselten Teil | Code-Stand | Lauf | Inhalt geprüft (Zugang 2) |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 2 | Kamera mit Datenschutz-Satz (Satz seit WW-0138) | `privat-beleg-2-kamera`, `privat-beleg-2b-kamera-groesste-schrift` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `c02117ed` | 48348170789 / 48316282511 | offen |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `c02117ed` | 48348170789 / 48316282511 | offen |

Bis zum Prüfvermerk von Zugang 2 gilt je Zeile: **Foto vorhanden, Inhalt ungeprüft.**

Zusätzlich offen, alte Oberfläche (App-Store-Stand ab Werk, kein Beleg für die neue), gleicher Lauf: `docs/screenshots/`
`Wiederwert-3-zustimmung.jpg`, `-4-ergebnis.jpg`, `-4-ergebnis-ende.jpg`, `-6-profil.jpg`, `-7-bezahlseite.jpg`,
`-8-ergebnis-dunkel.jpg`, `-16b-ergebnis-groesste-schrift.jpg`.

**Prüfvermerk Zugang 2:** [Datum] – [je Nr. sichtbar ja/nein, Auffälligkeiten].

Gültig, bis neuer Code in `Apps/Wiederwert` eingemischt wird (Messlatte: „Fotos neuer als der letzte Code-Stand“). Danach
neuer Fotolauf und neue Zeilen.
