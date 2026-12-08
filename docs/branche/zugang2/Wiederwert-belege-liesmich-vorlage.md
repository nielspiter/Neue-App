# Vorlage: docs/qualitaet/Wiederwert/LIESMICH.md (Belegfotos nach Messlatte, Abschnitt „Belegfotos (Pflicht)“)

Vorbereitet von Konto 1 Dauerlauf Wiederwert am 08.12.2026. Ziel liegt außerhalb `Apps/Wiederwert` (mein Rahmen):
einsetzen durch den Koordinator oder nach seiner Freigabe. Die eckigen Klammern füllt der Fotolauf aus.

---

# Wiederwert: Belegfotos

Auslegung (Koordinator, 8.12.2026, STATUS.md): Belege zeigen den Stand, der in den Store geht – die neue Oberfläche.
Ihre Fotos bleiben verschlüsselt (`privat-`, nie offen im Repo); geprüft werden sie von Zugang 2 mit dem Leser-Schlüssel.
Offene Fotos der alten Oberfläche dürfen zusätzlich hier liegen, zählen aber nicht als Beleg für die neue.

Code-Stand der Fotos: `claude/project-thread-e4wcma` @ [Commit] · Fotolauf: [Lauf-ID] ([Datum, Uhrzeit UTC]) ·
verschlüsselter Teil: `qa/privat/Wiederwert.enc` (Fotos `Wiederwert-privat-beleg-*.png`).

| Nr. | Pflichtfoto (Messlatte) | Foto im verschlüsselten Teil | Schalter (`Apps/Wiederwert/screenshots.txt`) | Code-Stand | Lauf |
| --- | --- | --- | --- | --- | --- |
| 1 | Zustimmung vor dem ersten Foto | `privat-beleg-1-zustimmung` | `-newSurface YES -shotScan YES -shotConsent YES` | [Commit] | [Lauf-ID] |
| 2 | Kamera mit Datenschutz-Satz | `privat-beleg-2-kamera` | `-newSurface YES -shotCameraPreview YES` (Kern-Belege) | [Commit] | [Lauf-ID] |
| 3 | ganzes Ergebnis bis zum Ende | `privat-beleg-3a-ergebnis-anfang`, `privat-beleg-3b-ergebnis-ende` | `-newSurface YES -shotScan YES` / `… -shotScrollTo end` | [Commit] | [Lauf-ID] |
| 4 | Ergebnis korrigieren | `privat-beleg-4-korrigieren` | `-newSurface YES -shotScan YES -shotCorrect YES` (Kern-Belege) | [Commit] | [Lauf-ID] |
| 5 | Profil mit „Abo kündigen“ | `privat-beleg-5-profil` | `-newSurface YES -startTab profile -shotScrollTo subscription` | [Commit] | [Lauf-ID] |
| 6 | Bezahlseite mit sichtbarem Preis | `privat-beleg-6-bezahlseite` | `-newSurface YES -showPaywall YES` | [Commit] | [Lauf-ID] |
| 7 | dunkle Darstellung | `privat-beleg-7-dunkel-ergebnis` | `-newSurface YES -shotScan YES -AppleInterfaceStyle Dark` | [Commit] | [Lauf-ID] |
| 8 | größte Schrift | `privat-beleg-8-groesste-schrift-ergebnis` | `-newSurface YES -shotScan YES` + AccessibilityXXXL | [Commit] | [Lauf-ID] |

Zusätzlich offen (alte Oberfläche, App-Store-Stand ab Werk, kein Beleg für die neue): `3-zustimmung`, `4-ergebnis`,
`4-ergebnis-ende`, `6-profil`, `7-bezahlseite`, `8-*-dunkel`, `16b/16c/16d` (größte Schrift) in `docs/screenshots/Wiederwert/`.

Prüfvermerk Zugang 2: [Datum] – [je Nr. sichtbar ja/nein, Auffälligkeiten].

Gültig, solange kein neuerer Code-Stand der App eingemischt ist (Messlatte: „Fotos neuer als der letzte Code-Stand“).
